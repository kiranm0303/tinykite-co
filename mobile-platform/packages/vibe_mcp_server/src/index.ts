import { Server } from "@modelcontextprotocol/sdk/server/index.js";
import { StdioServerTransport } from "@modelcontextprotocol/sdk/server/stdio.js";
import {
    CallToolRequestSchema,
    ListToolsRequestSchema,
    Tool,
} from "@modelcontextprotocol/sdk/types.js";
import { z } from "zod";
import { PRIMITIVE_BLOCKS } from "./blocks.js";
import { getPackages, getWidgetsInPackage } from "./scanner.js";

const server = new Server(
    {
        name: "vibe-server",
        version: "0.2.0",
    },
    {
        capabilities: {
            tools: {},
        },
    }
);

// Helper to generate IDs
const generateId = () => Math.random().toString(36).substring(7);

// --- Tool Definitions ---

const LIST_PACKAGES_TOOL: Tool = {
    name: "list_packages",
    description: "Returns a list of all available Flutter packages in the workspace that might contain widgets.",
    inputSchema: { type: "object", properties: {} },
};

const LIST_WIDGETS_TOOL: Tool = {
    name: "list_widgets",
    description: "Returns a list of available widgets (blocks) within a specific package.",
    inputSchema: {
        type: "object",
        properties: {
            package_name: { type: "string", description: "The name of the package to scan (e.g., 'design_system')" }
        },
        required: ["package_name"]
    },
};

const GENERATE_UI_TOOL: Tool = {
    name: "generate_ui",
    description: "Generates a UI tree based on a prompt and available blocks.",
    inputSchema: {
        type: "object",
        properties: {
            prompt: { type: "string", description: "The user's request (e.g., 'Make a login form')" },
            current_node_context: { type: "object", description: "JSON of the current node being modified (optional)" },
        },
        required: ["prompt"],
    },
};

// --- Request Handlers ---

server.setRequestHandler(ListToolsRequestSchema, async () => {
    return {
        tools: [LIST_PACKAGES_TOOL, LIST_WIDGETS_TOOL, GENERATE_UI_TOOL],
    };
});

server.setRequestHandler(CallToolRequestSchema, async (request) => {
    const { name, arguments: args } = request.params;

    if (name === "list_packages") {
        const packages = getPackages();
        // Add virtual 'flutter' package for primitives
        packages.unshift({
            name: 'flutter',
            path: 'virtual',
            description: 'Core Flutter Primitives (Container, Row, Column, Text)'
        });
        return {
            content: [{ type: "text", text: JSON.stringify(packages, null, 2) }],
        };
    }

    if (name === "list_widgets") {
        const pkgName = String(args?.package_name || "");

        if (pkgName === 'flutter') {
            return {
                content: [{ type: "text", text: JSON.stringify(PRIMITIVE_BLOCKS, null, 2) }],
            };
        }

        const widgets = getWidgetsInPackage(pkgName);

        // If it's the 'vibe' package or 'design_system', we might want to include primitives to be safe, 
        // or assume primitives are always available globally.
        // For now, let's just return what's in the package.

        return {
            content: [{ type: "text", text: JSON.stringify(widgets, null, 2) }],
        };
    }

    if (name === "generate_ui") {
        const prompt = String(args?.prompt || "");
        const context = args?.current_node_context;

        // TODO: Connect to a Real LLM here.

        // Simulating LLM Logic:
        let resultTree: any = {};

        if (prompt.toLowerCase().includes("login")) {
            resultTree = {
                id: `login_${generateId()}`,
                type: "column",
                properties: { padding: 20, mainAxisAlignment: "center" },
                children: [
                    { id: "lbl_email", type: "text", properties: { text: "Email Address" } },
                    { id: "inp_email", type: "container", properties: { height: 50, color: 0xFFEEEEEE, width: 300 } },
                    { id: "spc_1", type: "container", properties: { height: 16 } },
                    { id: "lbl_pass", type: "text", properties: { text: "Password" } },
                    { id: "inp_pass", type: "container", properties: { height: 50, color: 0xFFEEEEEE, width: 300 } },
                    { id: "spc_2", type: "container", properties: { height: 24 } },
                    { id: "btn_login", type: "button", properties: { text: "Sign In" } }
                ]
            };
        } else if (prompt.toLowerCase().includes("red")) {
            // Simple modifier
            resultTree = context ? { ...context, properties: { ...(context as any)['properties'], color: 0xFFFFCDD2 } } : { id: "red_box", type: "container", properties: { color: 0xFFFFCDD2, width: 100, height: 100 } };
        } else {
            resultTree = {
                id: `generated_${generateId()}`,
                type: "text",
                properties: { text: `I heard: ${prompt}. (Real LLM integration needed for more)` }
            };
        }

        return {
            content: [{ type: "text", text: JSON.stringify(resultTree, null, 2) }],
        };
    }

    throw new Error(`Tool not found: ${name}`);
});

// --- Start Server ---

async function run() {
    const transport = new StdioServerTransport();
    await server.connect(transport);
    console.error("Vibe MCP Server 0.2.0 running on stdio");
}

run().catch((error) => {
    console.error("Fatal error running server:", error);
    process.exit(1);
});
