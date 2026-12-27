# antigravity-mcp-config

Shared global MCP server configuration for [Google Antigravity](https://antigravity.google).

## Included MCP Servers

| Server | Purpose | Transport |
| --- | --- | --- |
| `chrome-devtools-mcp` | Chrome/Edge DevTools debugging & automation | stdio (`npx`) |
| `microsoft-learn` | Official Microsoft & Azure docs search | Streamable HTTP |
| `playwright` | Browser automation | stdio (`npx`) |
| `stackoverflow` | Stack Overflow Q&A search (OAuth, 100 calls/day) | stdio (`npx mcp-remote`) |
| `colab-mcp` | Bridge to Google Colab notebook in browser | stdio (`uvx`) |

## Files

- `mcp_config.json` — portable cross-platform config (macOS, Linux, Windows without hardcoded Edge path).
- `mcp_config.windows-edge.json` — Windows config pinning `chrome-devtools-mcp`, `playwright`, and `colab-mcp` to Microsoft Edge.
- `sync.ps1` — Windows pull + symlink (or copy fallback) + JSON validation script.
- `sync.sh` — macOS/Linux pull + symlink script.

## Prerequisites on Each Machine

- **Node.js / `npx`** (for `chrome-devtools-mcp`, `playwright`, `stackoverflow`)
- **`uv` / `uvx`** on `PATH` (for `colab-mcp`):
  - Windows: `powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"`
  - macOS/Linux: `curl -LsSf https://astral.sh/uv/install.sh | sh`
- **Microsoft Edge** (optional, used automatically by `sync.ps1` on Windows when found)

## First-Time Setup on a New Machine

### Windows (PowerShell)
```powershell
git clone https://github.com/nag9s/antigravity-mcp-config.git "$HOME\antigravity-mcp-config"
powershell -ExecutionPolicy Bypass -File "$HOME\antigravity-mcp-config\sync.ps1"
```
*(Pass `-Portable` to use `mcp_config.json` instead of the Edge config.)*

### macOS / Linux
```bash
git clone https://github.com/nag9s/antigravity-mcp-config.git ~/antigravity-mcp-config
chmod +x ~/antigravity-mcp-config/sync.sh && ~/antigravity-mcp-config/sync.sh
```

## Syncing Updates

- **Pull latest changes** on any machine:
  - Windows: `powershell -ExecutionPolicy Bypass -File "$HOME\antigravity-mcp-config\sync.ps1"`
  - macOS/Linux: `~/antigravity-mcp-config/sync.sh`
- **Push changes** you make locally:
  - **Windows (PowerShell):**
    ```powershell
    git -C "$HOME\antigravity-mcp-config" add -A; git -C "$HOME\antigravity-mcp-config" commit -m "Update MCP config"; git -C "$HOME\antigravity-mcp-config" push
    ```
  - **macOS / Linux:**
    ```bash
    git -C ~/antigravity-mcp-config add -A && git -C ~/antigravity-mcp-config commit -m "Update MCP config" && git -C ~/antigravity-mcp-config push
    ```

After syncing, restart Antigravity (or refresh in **Plugins > Installed > MCP Servers**).

## Post-Setup Note

- **`stackoverflow`**: OAuth tokens are stored locally per machine — complete the browser login once on each new laptop.
- **`colab-mcp`**: Requires client support for `notifications/tools/list_changed`; call `open_colab_browser_connection` to attach a Colab tab.
