**But**
- Installer VS Code en mode portable dans le dossier `Temp` de Windows, installer les extensions, puis lancer VS Code automatiquement.

**Comment ça marche**
- Le script télécharge l’archive portable officielle de VS Code (pas d’admin requis).
- Il extrait dans `%TEMP%\VSCode-Portable\App` et crée un dossier `data` à côté de `Code.exe` (mode portable).
- Les extensions sont installées soit à partir de `.vsix` placés dans `extensions/`, soit par leurs IDs depuis le Marketplace (fallback).
- VS Code est lancé avec son profil portable (`data`).

**Utilisation rapide**
- Clic droit sur `Install-VSCodePortable.ps1` > Exécuter avec PowerShell.
  - Optionnel: `-Force` pour forcer le re-téléchargement.
  - Optionnel: `-NoLaunch` pour ne pas lancer VS Code à la fin.

**Préparer les extensions hors-ligne (recommandé)**
- Placez vos fichiers `.vsix` dans le dossier `extensions/` (à côté du script).
- Le script les installera en priorité. Sinon il utilisera `extensions/extensions.txt` (modifiez cette liste si besoin).

**Chemins**
- VS Code portable: `%TEMP%\VSCode-Portable\App\Code.exe`
- Données / extensions: `%TEMP%\VSCode-Portable\App\data`

**Extensions par défaut incluses (IDs)**
- ChatGPT: `openai.chatgpt`
- Python: `ms-python.python`, `ms-toolsai.jupyter`
- HTML/CSS/JS: `esbenp.prettier-vscode`, `dbaeumer.vscode-eslint`, `ritwickdey.LiveServer`
- Java: `vscjava.vscode-java-pack`
- micro:bit: `microbit-foundation.microbit-micropython`

Vous pouvez remplacer/compléter cette liste dans `extensions/extensions.txt`.

**Notes**
- Le script n’écrit rien en dehors de `%TEMP%/VSCode-Portable`.
- Pour un usage répété au lycée: gardez `Install-VSCodePortable.ps1` et le dossier `extensions/` sur votre clé/OneDrive; lancez le script à chaque session.
- Si le réseau est filtré et que le Marketplace est bloqué, utilisez des `.vsix` hors-ligne.
