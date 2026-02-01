import fs from 'fs';
import path from 'path';
import { BlockSchema } from './blocks';

// Path to the Flutter packages root relative to this server
const FLUTTER_PACKAGES_ROOT = path.resolve(__dirname, '../../flutter');

export interface PackageInfo {
    name: string;
    path: string;
    description?: string;
}

/**
 * Lists all valid Flutter packages in the workspace.
 */
export function getPackages(): PackageInfo[] {
    if (!fs.existsSync(FLUTTER_PACKAGES_ROOT)) {
        return [];
    }

    const entries = fs.readdirSync(FLUTTER_PACKAGES_ROOT, { withFileTypes: true });
    const packages: PackageInfo[] = [];

    for (const entry of entries) {
        if (entry.isDirectory()) {
            const pkgPath = path.join(FLUTTER_PACKAGES_ROOT, entry.name);

            // Check for pubspec.yaml to confirm it's a package
            if (fs.existsSync(path.join(pkgPath, 'pubspec.yaml'))) {
                packages.push({
                    name: entry.name,
                    path: pkgPath,
                    description: `Flutter package: ${entry.name}` // Could parse pubspec for real description
                });
            }
        }
    }

    return packages;
}

/**
 * Scans a specific package for widgets.
 */
export function getWidgetsInPackage(packageName: string): BlockSchema[] {
    const pkgPath = path.join(FLUTTER_PACKAGES_ROOT, packageName);
    const libDir = path.join(pkgPath, 'lib');

    if (!fs.existsSync(libDir)) {
        // console.warn(`Package ${packageName} does not have a lib directory.`);
        return [];
    }

    return scanDirRecursive(libDir, packageName);
}

// Reuse recursive scanning logic
function scanDirRecursive(dir: string, pkgName: string): BlockSchema[] {
    const entries = fs.readdirSync(dir, { withFileTypes: true });
    const blocks: BlockSchema[] = [];

    for (const entry of entries) {
        const fullPath = path.join(dir, entry.name);

        if (entry.isDirectory()) {
            blocks.push(...scanDirRecursive(fullPath, pkgName));
        } else if (entry.isFile() && entry.name.endsWith('.dart')) {
            if (entry.name.endsWith('.g.dart') || entry.name.endsWith('.freezed.dart')) continue;

            const content = fs.readFileSync(fullPath, 'utf-8');
            try {
                const block = parseDartFile(entry.name, content, pkgName);
                if (block) blocks.push(block);
            } catch (e) {
            }
        }
    }
    return blocks;
}

function parseDartFile(filename: string, content: string, pkgName: string): BlockSchema | null {
    const classMatch = content.match(/class\s+(\w+)\s+extends\s+(StatelessWidget|StatefulWidget)/);
    if (!classMatch) return null;

    const className = classMatch[1];
    if (className.startsWith('_')) return null;

    const constructorRegex = new RegExp(`const\\s+${className}\\s*\\(\\{([\\s\\S]*?)\\}\\);`);
    const constructorMatch = content.match(constructorRegex);

    if (!constructorMatch) return null;

    const properties: BlockSchema['properties'] = {};

    const fieldRegex = /final\s+([\w\?<>]+)\s+(\w+);/g;
    let fieldMatch;

    while ((fieldMatch = fieldRegex.exec(content)) !== null) {
        const dartType = fieldMatch[1];
        const fieldName = fieldMatch[2];

        if (fieldName.startsWith('_')) continue;

        let schemaType = 'string';
        let options: string[] | undefined;

        if (dartType.includes('Color')) schemaType = 'color';
        else if (dartType.includes('double') || dartType.includes('int')) schemaType = 'number';
        else if (dartType.includes('bool')) schemaType = 'boolean';
        else if (dartType.includes('VoidCallback') || dartType.includes('Widget')) continue;

        if (!['String', 'bool', 'double', 'int', 'Color', 'Widget'].includes(dartType.replace('?', ''))) {
            const enumRegex = new RegExp(`enum\\s+${dartType.replace('?', '')}\\s*\\{([\\s\\S]*?)\\}`);
            const enumMatch = content.match(enumRegex);
            if (enumMatch) {
                schemaType = 'enum';
                options = enumMatch[1].split(',').map(s => s.trim()).filter(s => s.length > 0 && !s.startsWith('//'));
            }
        }

        properties[fieldName] = {
            type: schemaType as any,
            description: `Property extracted from ${dartType} ${fieldName}`,
            options
        };
    }

    return {
        name: className,
        description: `Auto-scanned widget from ${pkgName}/${filename}`,
        category: pkgName === 'design_system' ? 'interaction' : 'content',
        importPath: `package:${pkgName}/${filename}`,
        properties
    };
}
