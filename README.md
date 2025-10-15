# VSCode.ezinstaller

![Banner](docs/images/vscode-portable.svg)

- ![License](https://img.shields.io/badge/license-MIT-blue.svg)
- ![PowerShell](https://img.shields.io/badge/PowerShell-5%2B-5391FE)
- ![Windows](https://img.shields.io/badge/Windows-10%2F11-blue)

Overview
- PowerShell script that installs Visual Studio Code in portable mode into the Windows Temp folder (`%TEMP%\VSCode-Portable`).
- Downloads the official portable archive, extracts to `App/`, creates a portable `data/` profile, installs extensions (from local `.vsix` files and/or by Marketplace IDs), then launches VS Code.
- No admin privileges required — perfect for shared PCs (school, library, etc.).

Features
- Self-contained portable install (everything under `%TEMP%\VSCode-Portable`).
- Extensions installed from `extensions/` (.vsix) or by IDs via Marketplace.
- Includes useful defaults: `openai.chatgpt`, Python, HTML/CSS/JS, Java, micro:bit.
- Automatically launches VS Code with the portable profile.

Flow
![Flow](docs/images/installer-flow.svg)

Quick Start
- Right‑click `Install-VSCodePortable.ps1` > Run with PowerShell.
- Options: `-Force` (force re-download/reinstall), `-NoLaunch` (do not open VS Code).
- Offline usage: place your `.vsix` files in `extensions/`.

Paths
- VS Code: `%TEMP%\VSCode-Portable\App\Code.exe`
- Portable data/extensions: `%TEMP%\VSCode-Portable\App\data`

Default Extensions (IDs)
- ChatGPT (official): `openai.chatgpt`
- Python: `ms-python.python`, `ms-toolsai.jupyter`
- HTML/CSS/JS: `esbenp.prettier-vscode`, `dbaeumer.vscode-eslint`, `ritwickdey.LiveServer`
- Java: `vscjava.vscode-java-pack`
- micro:bit: `microbit-foundation.microbit-micropython`

Notes
- If the Marketplace is blocked on your network, use offline `.vsix` in `extensions/`.
- The installer downloads from `update.code.visualstudio.com` and falls back to `curl.exe` if needed.

Language
- Looking for French? See `README.fr.md`.

License
- MIT — see `LICENSE`.
