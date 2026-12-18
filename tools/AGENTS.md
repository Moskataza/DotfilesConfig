# Project Map (`~/tools`)

- `AgentsView/`: local session viewer binary (`agentsview`) and runtime data (`data/`).
- `IPQuality/`: IP quality inspection shell toolkit (`ip.sh` main script, `ref/` reference scripts, `res/` static assets).
- `agy-gdrive/`: isolated Antigravity (`agy-gdrive` / `agy-gdrive-shim`) plugin and `rclone` boundary CLI (`gdrive-lib`) for managing the shared cross-account Google Drive workspace (`gdrive:gemini-workspace`, mounted at `gdrive-lib/`).
- `agy-reader/`: Antigravity transcript reader binary (`agy-reader`), shim preload library (`agy-pair-shim.so`), upstream pair runner (`agy-pair.py`), and shim launcher (`agy-shim`).
- `alignPstack4agy/`: zero-dependency Node.js CLI toolkit to fetch, transform, validate, and atomically install official `cursor/plugins/pstack` into an Antigravity CLI (`agy`) profile.

> **Self-Correct**: Whenever you add, move, or remove a top-level project/module or notice this Map is outdated, update this file in the same task.
