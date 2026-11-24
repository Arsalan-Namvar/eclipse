import assert from "node:assert/strict";
import { mkdtempSync, mkdirSync, readFileSync, rmSync, statSync, utimesSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { fileURLToPath } from "node:url";
import { spawnSync } from "node:child_process";
import test from "node:test";
import eclipse from "../home/.omp/agent/extensions/eclipse/index.ts";

test("desktop themes include the required side-conversation color", () => {
    const root = mkdtempSync(join(tmpdir(), "eclipse-theme-"));
    try {
        const generator = fileURLToPath(new URL("../home/.config/quickshell/scripts/omp_theme.py", import.meta.url));
        const palette = {
            background: "#111111", surface: "#222222", border: "#333333",
            text: "#eeeeee", accent: "#abcdef", red: "#ff0000",
            green: "#00ff00", yellow: "#ffff00", blue: "#0000ff",
        };
        const result = spawnSync("python3", ["-c", "import runpy, json, sys; runpy.run_path(sys.argv[1])['emit'](json.loads(sys.argv[2]))", generator, JSON.stringify(palette)], {
            env: { ...process.env, XDG_CONFIG_HOME: root }, encoding: "utf8",
        });
        assert.equal(result.status, 0, result.stderr);
        const theme = JSON.parse(readFileSync(join(root, "quickshell/omp-theme.json"), "utf8"));
        assert.equal(theme.colors.btwMode, palette.blue);
    } finally {
        rmSync(root, { recursive: true, force: true });
    }
});

test("a rejected desktop theme does not reset scrollback on every heartbeat", async () => {
    const root = mkdtempSync(join(tmpdir(), "eclipse-theme-"));
    const savedConfig = process.env.XDG_CONFIG_HOME;
    const savedRuntime = process.env.XDG_RUNTIME_DIR;
    process.env.XDG_CONFIG_HOME = root;
    delete process.env.XDG_RUNTIME_DIR;
    try {
        mkdirSync(join(root, "quickshell"));
        const source = join(root, "quickshell/omp-theme.json");
        writeFileSync(source, "rejected theme");
        const handlers = new Map();
        let heartbeat;
        let themeChanges = 0;
        let acceptTheme = false;
        eclipse({
            on: (event, handler) => handlers.set(event, handler),
            pi: { getAgentDir: () => join(root, "agent") },
            getSessionName: () => "test",
            logger: { warn: () => {} },
        });
        const ctx = {
            agent: { kind: "main" }, mode: "tui",
            sessionManager: {
                getSessionId: () => "session", getUsageStatistics: () => undefined,
                getCwd: () => root,
            },
            getContextUsage: () => undefined, isIdle: () => true,
            setInterval: (callback) => { heartbeat = callback; return 1; },
            clearTimer: () => {},
            ui: { setTheme: async () => {
                themeChanges++;
                return { success: acceptTheme, error: "Invalid theme" };
            } },
        };
        await handlers.get("session_start")({}, ctx);
        await heartbeat();
        await heartbeat();
        assert.equal(themeChanges, 1, "unchanged rejected theme must not keep repainting");
        acceptTheme = true;
        const next = new Date(statSync(source).mtimeMs + 1000);
        writeFileSync(source, "corrected theme");
        utimesSync(source, next, next);
        await heartbeat();
        assert.equal(themeChanges, 2, "a corrected theme must still be applied");
        await heartbeat();
        assert.equal(themeChanges, 2, "accepted theme must not be repeatedly applied");
    } finally {
        if (savedConfig === undefined) delete process.env.XDG_CONFIG_HOME;
        else process.env.XDG_CONFIG_HOME = savedConfig;
        if (savedRuntime === undefined) delete process.env.XDG_RUNTIME_DIR;
        else process.env.XDG_RUNTIME_DIR = savedRuntime;
        rmSync(root, { recursive: true, force: true });
    }
});
