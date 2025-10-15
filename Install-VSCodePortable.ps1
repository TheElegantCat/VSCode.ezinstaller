<#!
Synopsis: Installe VS Code en mode portable dans %TEMP% et lance VS Code.
Usage:    Exécuter ce script (clic-droit > Exécuter avec PowerShell)

Fonctions clés:
- Télécharge et extrait l’archive portable de VS Code dans %TEMP%\VSCode-Portable
- Utilise un dossier data (portable) pour tout stocker (extensions, user-data)
- Installe des extensions depuis des .vsix présents dans .\extensions (si dispo)
- Sinon, installe une liste d’extensions par ID (modifiable)
- Lance VS Code automatiquement à la fin

Paramètres:
-Force        : Force le re-téléchargement si nécessaire
-NoLaunch     : N’ouvre pas VS Code à la fin

Note: Ce script n’exige pas les droits admin.
!#>

[CmdletBinding()]
param(
    [switch]$Force,
    [switch]$NoLaunch
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Write-Info($msg) { Write-Host "[INFO] $msg" -ForegroundColor Cyan }
function Write-Warn($msg) { Write-Host "[WARN] $msg" -ForegroundColor Yellow }
function Write-Err ($msg) { Write-Host "[ERREUR] $msg" -ForegroundColor Red }

function Get-TempDir {
    $t = [IO.Path]::GetTempPath()
    if (-not $t) { throw 'Impossible de déterminer le dossier Temp.' }
    return $t.TrimEnd('\\')
}

function Get-ArchInfo {
    # Retourne @{ Url = <url zip stable>; ArchName = 'x64'|'ia32'|'arm64' }
    $arch = $env:PROCESSOR_ARCHITECTURE
    switch -Regex ($arch) {
        'ARM64' { return @{ ArchName = 'arm64'; Url = 'https://update.code.visualstudio.com/latest/win32-arm64-archive/stable' } }
        'AMD64|X86_64' { return @{ ArchName = 'x64'; Url = 'https://update.code.visualstudio.com/latest/win32-x64-archive/stable' } }
        default { return @{ ArchName = 'ia32'; Url = 'https://update.code.visualstudio.com/latest/win32-archive/stable' } }
    }
}

function Ensure-Dir($path) {
    if (-not (Test-Path -LiteralPath $path)) {
        New-Item -ItemType Directory -Path $path | Out-Null
    }
}

function Download-File($Url, $OutFile) {
    Write-Info "Téléchargement: $Url"
    try {
        # Forcer TLS 1.2+
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 -bor [Net.SecurityProtocolType]::Tls13
    } catch {}

    try {
        Invoke-WebRequest -UseBasicParsing -Uri $Url -OutFile $OutFile -Headers @{ 'User-Agent' = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)' }
    } catch {
        Write-Warn "Invoke-WebRequest a échoué, tentative via curl.exe"
        $curl = (Get-Command curl.exe -ErrorAction SilentlyContinue)
        if ($curl) {
            & $curl $Url -L -o $OutFile
        } else {
            throw $_
        }
    }

    if (-not (Test-Path -LiteralPath $OutFile) -or (Get-Item $OutFile).Length -lt 1024) {
        throw "Téléchargement incomplet: $OutFile"
    }
}

function Expand-Zip($ZipPath, $DestDir) {
    Write-Info "Extraction de l’archive dans: $DestDir"
    try {
        if (Test-Path -LiteralPath $DestDir) {
            # Ne pas effacer si existe déjà
        } else {
            New-Item -ItemType Directory -Path $DestDir | Out-Null
        }
        Expand-Archive -Path $ZipPath -DestinationPath $DestDir -Force
    } catch {
        Write-Warn "Expand-Archive a échoué, tentative via COM Shell.Application"
        $shell = New-Object -ComObject Shell.Application
        $zip = $shell.NameSpace($ZipPath)
        if (-not $zip) { throw "Impossible d’ouvrir l’archive: $ZipPath" }
        $dest = $shell.NameSpace($DestDir)
        if (-not $dest) { throw "Dossier de destination invalide: $DestDir" }
        $dest.CopyHere($zip.Items(), 0x10) # 0x10: Répondre Oui à tout
    }
}

function Get-ScriptRoot {
    if ($PSScriptRoot) { return $PSScriptRoot }
    return Split-Path -Parent $MyInvocation.MyCommand.Path
}

function Install-Extensions-FromVsix($CodeExe, $PortableData, $VsixDir) {
    if (-not (Test-Path -LiteralPath $VsixDir)) { return 0 }
    $files = Get-ChildItem -LiteralPath $VsixDir -Filter *.vsix -Recurse -File -ErrorAction SilentlyContinue
    if (-not $files -or $files.Count -eq 0) { return 0 }
    Write-Info "Installation des extensions (.vsix) depuis: $VsixDir"
    $count = 0
    foreach ($f in $files) {
        Write-Info "Extension .vsix: $($f.Name)"
        $args = @('--install-extension', $f.FullName, '--force', '--user-data-dir', $PortableData, '--extensions-dir', (Join-Path $PortableData 'extensions'))
        $p = Start-Process -FilePath $CodeExe -ArgumentList $args -PassThru -WindowStyle Hidden -Wait
        if ($p.ExitCode -ne 0) { Write-Warn "Échec installation: $($f.Name) (code=$($p.ExitCode))" } else { $count++ }
    }
    return $count
}

function Install-Extensions-ById($CodeExe, $PortableData, [string[]]$ExtensionIds) {
    if (-not $ExtensionIds -or $ExtensionIds.Count -eq 0) { return }
    Write-Info "Installation des extensions par ID depuis Marketplace"
    foreach ($id in $ExtensionIds) {
        Write-Info "Extension: $id"
        $args = @('--install-extension', $id, '--force', '--user-data-dir', $PortableData, '--extensions-dir', (Join-Path $PortableData 'extensions'))
        $p = Start-Process -FilePath $CodeExe -ArgumentList $args -PassThru -WindowStyle Hidden -Wait
        if ($p.ExitCode -ne 0) { Write-Warn "Échec installation: $id (code=$($p.ExitCode))" }
    }
}

try {
    $temp = Get-TempDir
    $root = Join-Path $temp 'VSCode-Portable'
    $appDir = Join-Path $root 'App'
    $zipPath = Join-Path $root 'vscode.zip'

    Ensure-Dir $root

    $archInfo = Get-ArchInfo
    $codeExe = Join-Path $appDir 'Code.exe'

    if ($Force -or -not (Test-Path -LiteralPath $codeExe)) {
        Write-Info "Préparation de l’installation dans: $root"
        if (-not (Test-Path -LiteralPath $zipPath) -or $Force) {
            Download-File -Url $($archInfo.Url) -OutFile $zipPath
        } else {
            Write-Info "Archive déjà présente: $zipPath"
        }

        Ensure-Dir $appDir
        # L’archive contient déjà un dossier (VSCode-win32-x64-*) ; extraire directement dans App et aplatir si besoin
        # Pour éviter les extractions imbriquées répétées, on détecte si Code.exe existe déjà.
        if (-not (Test-Path -LiteralPath $codeExe) -or $Force) {
            Expand-Zip -ZipPath $zipPath -DestDir $appDir
            # Certains ZIP créent un sous-dossier, détectons Code.exe
            $codeCandidates = Get-ChildItem -LiteralPath $appDir -Recurse -Filter Code.exe -File -ErrorAction SilentlyContinue | Select-Object -First 1
            if ($codeCandidates -and $codeCandidates.DirectoryName -ne $appDir) {
                Write-Info "Réorganisation de l’arborescence..."
                $innerDir = $codeCandidates.DirectoryName
                Get-ChildItem -LiteralPath $innerDir -Force | ForEach-Object {
                    Move-Item -LiteralPath $_.FullName -Destination $appDir -Force
                }
                try { Remove-Item -LiteralPath $innerDir -Force -Recurse } catch {}
            }
        }
    } else {
        Write-Info "VS Code déjà présent: $codeExe"
    }

    if (-not (Test-Path -LiteralPath $codeExe)) { throw 'Installation de VS Code incomplète: Code.exe introuvable.' }

    $portableData = Join-Path $appDir 'data'
    Ensure-Dir $portableData
    Ensure-Dir (Join-Path $portableData 'extensions')

    # Extensions: .\extensions (aux côtés du script) et fallback par IDs
    $scriptRoot = Get-ScriptRoot
    $localVsixDir = Join-Path $scriptRoot 'extensions'

    # Charger la liste d’IDs si disponible
    $idsFile = Join-Path $localVsixDir 'extensions.txt'
    $defaultIds = @(
        # OpenAI ChatGPT (officiel)
        'openai.chatgpt',
        # Python
        'ms-python.python',
        'ms-toolsai.jupyter',
        # HTML/CSS/JS (choix populaires)
        'esbenp.prettier-vscode',
        'dbaeumer.vscode-eslint',
        'ritwickdey.LiveServer',
        # Java (pack complet)
        'vscjava.vscode-java-pack',
        # micro:bit (MicroPython)
        'microbit-foundation.microbit-micropython'
    )
    if (Test-Path -LiteralPath $idsFile) {
        $fileIds = Get-Content -LiteralPath $idsFile | Where-Object { $_ -and (-not $_.StartsWith('#')) } | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' }
        if ($fileIds -and $fileIds.Count -gt 0) { $defaultIds = $fileIds }
    }

    $installedViaVsix = Install-Extensions-FromVsix -CodeExe $codeExe -PortableData $portableData -VsixDir $localVsixDir
    if ($installedViaVsix -eq 0) {
        Write-Info 'Aucun .vsix trouvé dans .\\extensions – installation via IDs.'
    } else {
        Write-Info "Extensions .vsix installées: $installedViaVsix — vérification/complément via IDs."
    }
    # Toujours tenter d’installer les IDs pour compléter les extensions manquantes
    Install-Extensions-ById -CodeExe $codeExe -PortableData $portableData -ExtensionIds $defaultIds

    if (-not $NoLaunch) {
        Write-Info 'Lancement de VS Code (portable)'
        $args = @('--user-data-dir', $portableData, '--extensions-dir', (Join-Path $portableData 'extensions'))
        Start-Process -FilePath $codeExe -ArgumentList $args -WorkingDirectory $appDir
    } else {
        Write-Info 'Installation terminée (lancement désactivé par -NoLaunch).'
    }

    Write-Info "Terminé. VS Code est installé dans: $root"
} catch {
    Write-Err $_
    exit 1
}
