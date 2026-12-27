/**
 * Project-local OpenCode 2 tools for the Sharabha GTK theme.
 *
 * This local plugin directory is explicitly loaded by .opencode/opencode.jsonc.
 * V2 tools are registered through ctx.tool.transform; a bare file in
 * .opencode/tools is not discovered as a V1-style tool module.
 */

import { spawn } from "node:child_process"
import { existsSync } from "node:fs"
import { resolve } from "node:path"

const TARGETS: Record<string, string[]> = {
  gtk3: [
    "src/main/gtk-3.0/gtk-Dark.scss",
    "src/sass/gtk/_common-3.0.scss",
    "src/sass/gtk/_drawing-3.0.scss",
    "src/sass/gtk/apps/",
    "themes/sharabha-gtk-theme/gtk-3.0/gtk.css",
  ],
  gtk4: [
    "src/main/gtk-4.0/gtk-Dark.scss",
    "src/sass/gtk/_common-4.0.scss",
    "src/sass/gtk/_drawing-4.0.scss",
    "src/sass/gtk/apps/",
    "themes/sharabha-gtk-theme/gtk-4.0/gtk.css",
  ],
  "gnome-shell": [
    "src/main/gnome-shell/",
    "src/sass/gnome-shell/",
  ],
  cinnamon: [
    "src/main/cinnamon/",
    "src/sass/cinnamon/",
  ],
  gtk2: [
    "themes/sharabha-gtk-theme/gtk-2.0/",
  ],
  all: [
    "DESIGN.md",
    "src/sass/",
    "src/main/",
    "themes/sharabha-gtk-theme/",
    "tests/visual/",
    "Makefile",
    "parse-sass.sh",
  ],
}

function runVisualTest(directory: string, timeoutSeconds: number): Promise<string> {
  return new Promise((resolveResult) => {
    const env = { ...process.env, GDK_BACKEND: "x11", GTK_A11Y: "none", NO_AT_BRIDGE: "1" }
    delete env.WAYLAND_DISPLAY
    delete env.DISPLAY
    delete env.DBUS_SESSION_BUS_ADDRESS
    delete env.SHARABHA_VISUAL_ISOLATED

    const child = spawn("make", ["visual-test"], {
      cwd: directory,
      env,
      detached: true,
      stdio: ["ignore", "pipe", "pipe"],
    })

    let output = ""
    let finished = false
    let timedOut = false
    const append = (chunk: Buffer) => {
      output = (output + chunk.toString()).slice(-24000)
    }
    child.stdout?.on("data", append)
    child.stderr?.on("data", append)

    const finish = (message: string) => {
      if (finished) return
      finished = true
      clearTimeout(timer)
      resolveResult(message)
    }

    const timer = setTimeout(() => {
      timedOut = true
      if (child.pid) {
        try {
          process.kill(-child.pid, "SIGTERM")
        } catch {
          child.kill("SIGTERM")
        }
      }
      setTimeout(() => {
        if (!finished && child.pid) {
          try {
            process.kill(-child.pid, "SIGKILL")
          } catch {
            child.kill("SIGKILL")
          }
        }
      }, 3000)
    }, timeoutSeconds * 1000)

    child.on("error", (error) => finish(`Could not start make visual-test: ${error.message}`))
    child.on("close", (code, signal) => {
      const status = timedOut
        ? `Timed out after ${timeoutSeconds} seconds; stopped the isolated test process.`
        : `Exited with ${signal ? `signal ${signal}` : `status ${code ?? "unknown"}`}.`
      finish(`${status}\nThe harness was requested with WAYLAND_DISPLAY and DISPLAY removed and GDK_BACKEND=x11.\n\n${output.trim()}`)
    })
  })
}

export default {
  id: "sharabha-gtk-theme-tools",
  async setup(ctx: any) {
    const directory: string = ctx?.location?.directory ?? process.cwd()

    await ctx.tool.transform((editor: any) => {
      editor.namespace({
        name: "gtk_theme",
        description: "Read-only source mapping and isolated GTK theme verification for this repository.",
      })

      editor.add({
        name: "source_map",
        description: "Show the source, generated, and packaged paths for a GTK theme target. Read-only; does not modify files.",
        input: {
          type: "object",
          properties: {
            target: {
              type: "string",
              enum: ["gtk3", "gtk4", "gnome-shell", "cinnamon", "gtk2", "all"],
              description: "Target family to map.",
            },
          },
          required: ["target"],
          additionalProperties: false,
        },
        options: { namespace: "gtk_theme", codemode: true },
        async execute(input: { target: string }) {
          const paths = TARGETS[input.target]
          if (!paths) return { content: `Unknown target: ${input.target}` }
          const details = paths.map((path) => {
            const fullPath = resolve(directory, path)
            const exists = existsSync(fullPath)
            return `- ${path}${exists ? "" : " (not present)"}`
          })
          const build = input.target === "gtk3" || input.target === "gtk4"
            ? "GTK3/GTK4 visual check: make visual-test (isolated Xvfb harness)"
            : input.target === "all"
              ? "Build entrypoint: make build (inspect parse-sass.sh first; it may attempt package installation if sassc is missing)"
              : "Build entrypoint: make build (inspect parse-sass.sh before running)"
          return { content: `${input.target} source map for ${directory}\n${details.join("\n")}\n\n${build}` }
        },
      })

      editor.add({
        name: "visual_test",
        description: "Run make visual-test in the repository's private Xvfb harness. Never updates baselines and strips live display variables.",
        input: {
          type: "object",
          properties: {
            timeoutSeconds: {
              type: "integer",
              minimum: 60,
              maximum: 900,
              description: "Maximum runtime; defaults to 600 seconds.",
            },
          },
          additionalProperties: false,
        },
        options: { namespace: "gtk_theme", codemode: true },
        async execute(input: { timeoutSeconds?: number }) {
          const visualRunner = resolve(directory, "tests/visual/run.sh")
          if (!existsSync(visualRunner)) {
            return { content: `Cannot run visual test: ${visualRunner} is missing.` }
          }
          const timeoutSeconds = input.timeoutSeconds ?? 600
          const result = await runVisualTest(directory, timeoutSeconds)
          return { content: result }
        },
      })
    })
  },
}
