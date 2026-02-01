export interface BlockSchema {
    name: string;
    description: string;
    category: 'layout' | 'content' | 'interaction';
    importPath?: string;
    properties: Record<string, {
        type: 'string' | 'number' | 'boolean' | 'color' | 'enum';
        description: string;
        options?: string[];
    }>;
}

// These are core Flutter primitives that are not part of any scanned package
// but are essential for layout and basic content.
export const PRIMITIVE_BLOCKS: BlockSchema[] = [
    {
        name: 'Container',
        description: 'A box that can contain other elements. Good for background colors, padding, and layout.',
        category: 'layout',
        properties: {
            color: { type: 'color', description: 'Background color hex code (e.g., 0xFF0000)' },
            width: { type: 'number', description: 'Width in pixels' },
            height: { type: 'number', description: 'Height in pixels' },
            padding: { type: 'number', description: 'Padding around content' },
            alignment: {
                type: 'enum',
                description: 'How to align the child',
                options: ['center', 'centerLeft', 'centerRight', 'topCenter', 'bottomCenter']
            }
        }
    },
    {
        name: 'Row',
        description: 'Lays out children horizontally.',
        category: 'layout',
        properties: {
            mainAxisAlignment: {
                type: 'enum',
                description: 'Alignment along the horizontal axis',
                options: ['start', 'center', 'spaceBetween', 'end']
            }
        }
    },
    {
        name: 'Column',
        description: 'Lays out children vertically.',
        category: 'layout',
        properties: {
            mainAxisAlignment: {
                type: 'enum',
                description: 'Alignment along the vertical axis',
                options: ['start', 'center', 'spaceBetween', 'end']
            }
        }
    },
    {
        name: 'Text',
        description: 'Displays a run of text.',
        category: 'content',
        properties: {
            text: { type: 'string', description: ' The content string' },
            fontSize: { type: 'number', description: 'Font size in pixels' },
            fontWeight: { type: 'enum', description: 'Font weight', options: ['normal', 'bold'] },
            color: { type: 'color', description: 'Text color hex code' }
        }
    }
];
