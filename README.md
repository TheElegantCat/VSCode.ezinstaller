# VSCode.ezinstaller

![Banner](docs/images/vscode-portable.svg)

Badges: 
- ![License](https://img.shields.io/badge/license-MIT-blue.svg)
- ![PowerShell](https://img.shields.io/badge/PowerShell-5%2B-5391FE)
- ![Windows](https://img.shields.io/badge/Windows-10%2F11-blue)

Description
- Script PowerShell pour installer Visual Studio Code en mode portable dans le dossier `Temp` de Windows (`%TEMP%\VSCode-Portable`).
- Télécharge l’archive portable officielle, extrait vers `App/`, configure un profil `data/`, installe les extensions (depuis `.vsix` locaux et/ou via IDs Marketplace), puis lance VS Code.
- Ne nécessite pas de droits administrateur. Idéal pour postes partagés (lycée, bibliothèques, etc.).

Fonctionnalités
- Installation portable auto-contenue (tout dans `%TEMP%\VSCode-Portable`).
- Extensions installées depuis `extensions/` ou via IDs (par défaut inclut `openai.chatgpt`, Python, HTML/CSS/JS, Java, micro:bit).
- Lancement automatique de VS Code avec le profil portable.

Aperçu
![Flow](docs/images/installer-flow.svg)

Utilisation rapide
- Clic droit sur `Install-VSCodePortable.ps1` > Exécuter avec PowerShell.
- Options: `-Force` (forcer re-téléchargement), `-NoLaunch` (ne pas lancer VS Code).
- Pour un usage hors-ligne: placez vos `.vsix` dans `extensions/`.

Documentation FR
- Voir `README.fr.md` pour plus de détails et les explications en français.

Licence
- Ce projet est proposé sous licence MIT. Voir `LICENSE`.
