@echo off
setlocal
title OnexOptimizer 2.0.1
color 0B
set "ONEX_BAT=%~f0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -Command "$file = $env:ONEX_BAT; $raw = [IO.File]::ReadAllText($file); $marker = '#' + '<POWERSHELL>'; $offset = $raw.IndexOf($marker, [StringComparison]::Ordinal); if ($offset -lt 0) { exit 1 }; Invoke-Expression $raw.Substring($offset + $marker.Length)"
exit /b %errorlevel%
#<POWERSHELL>

function Write-MenuLine {
    param([string]$Text = '', [switch]$Center)
    if ($Center) {
        $left = [Math]::Max(0, [int]((72 - $Text.Length) / 2))
        $Text = (' ' * $left) + $Text
    } else {
        $Text = '  ' + $Text
    }
    Write-Host ('|' + $Text.PadRight(72) + '|')
}

function Write-Rule {
    Write-Host ('+' + ('=' * 72) + '+') -ForegroundColor Cyan
}

function Show-Menu {
    Clear-Host
    Write-Rule
    Write-MenuLine 'ONEX OPTIMIZER 2.0.1' -Center
    Write-MenuLine 'OUTIL DE MAINTENANCE WINDOWS' -Center
    Write-Rule
    Write-MenuLine
    Write-MenuLine ' [1]  Optimisation recommandee'
    Write-MenuLine ' [2]  Nettoyer les fichiers temporaires'
    Write-MenuLine ' [3]  Verifier et reparer le disque C:'
    Write-MenuLine ' [4]  Ouvrir les parametres Windows'
    Write-MenuLine ' [5]  A propos de cet outil'
    Write-MenuLine ' [0]  Quitter'
    Write-MenuLine

    $freeSpace = 'Unavailable'
    try {
        $drive = Get-PSDrive -Name C -ErrorAction Stop
        $freeSpace = '{0:N1} Go libres sur C:' -f ($drive.Free / 1GB)
    } catch {}
    Write-MenuLine ('STATUS: ' + $freeSpace)
    Write-Rule
}

function Read-Confirmation {
    param([string]$Prompt)
    $answer = Read-Host ($Prompt + ' [O/N]')
    return $answer -match '^(?i:o|oui)$'
}

function Pause-Menu {
    Write-Host ''
    [void](Read-Host 'Appuyez sur ENTREE pour revenir au menu')
}

function Set-RegistryValue {
    param([string]$Path, [string]$Name, $Value)
    if (-not (Test-Path -LiteralPath $Path)) {
        New-Item -Path $Path -Force -ErrorAction Stop | Out-Null
    }
    Set-ItemProperty -LiteralPath $Path -Name $Name -Value $Value -ErrorAction Stop
}

function Invoke-Optimization {
    Write-Host ''
    if (-not (Read-Confirmation 'Appliquer les reglages visuels, desactiver la capture de jeux et activer le mode performance ?')) {
        Write-Host 'Operation annulee.' -ForegroundColor Yellow
        Pause-Menu
        return
    }

    try {
        Write-Host '[1/2] Activation du mode de performance maximale...' -ForegroundColor Cyan
        & powercfg.exe /setactive SCHEME_MAX
        if ($LASTEXITCODE -ne 0) {
            throw 'Impossible d''activer le mode de performance maximale.'
        }

        Write-Host '[2/2] Application des reglages visuels du compte...' -ForegroundColor Cyan
        Set-RegistryValue 'HKCU:\Control Panel\Desktop\WindowMetrics' 'MinAnimate' '0'
        Set-RegistryValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects' 'VisualFXSetting' 2
        Set-RegistryValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'ListviewAlphaSelect' 0
        Set-RegistryValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'TaskbarAnimations' 0
        Set-RegistryValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'ListviewShadow' 0
        Set-RegistryValue 'HKCU:\Control Panel\Desktop' 'DragFullWindows' '0'
        Set-RegistryValue 'HKCU:\System\GameConfigStore' 'GameDVR_Enabled' 0
        Set-RegistryValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR' 'AppCaptureEnabled' 0
        Set-RegistryValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR' 'GameDVR_FSEBehavior' 2
        Set-RegistryValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR' 'GameDVR_HonorUserFSEBehaviorMode' 1
        Write-Host 'Optimisation terminee.' -ForegroundColor Green
    } catch {
        Write-Host ('ERROR: ' + $_.Exception.Message) -ForegroundColor Red
    }
    Pause-Menu
}

function Invoke-TempCleanup {
    Write-Host ''
    if (-not (Read-Confirmation 'Supprimer les fichiers accessibles du dossier temporaire ?')) {
        Write-Host 'Operation annulee.' -ForegroundColor Yellow
        Pause-Menu
        return
    }

    $removed = 0
    $skipped = 0
    $tempPath = [IO.Path]::GetTempPath()
    try {
        $files = Get-ChildItem -LiteralPath $tempPath -File -Force -Recurse -ErrorAction SilentlyContinue
        foreach ($file in $files) {
            try {
                Remove-Item -LiteralPath $file.FullName -Force -ErrorAction Stop
                $removed++
            } catch {
                $skipped++
            }
        }

        $directories = Get-ChildItem -LiteralPath $tempPath -Directory -Force -Recurse -ErrorAction SilentlyContinue |
            Sort-Object { $_.FullName.Length } -Descending
        foreach ($directory in $directories) {
            try {
                Remove-Item -LiteralPath $directory.FullName -Force -ErrorAction Stop
            } catch {}
        }
        Write-Host ("Nettoyage termine : {0} fichier(s) supprime(s), {1} ignore(s)." -f $removed, $skipped) -ForegroundColor Green
    } catch {
        Write-Host ('ERROR: ' + $_.Exception.Message) -ForegroundColor Red
    }
    Pause-Menu
}

function Invoke-DiskRepair {
    Write-Host ''
    Write-Host 'CHKDSK peut prendre du temps et necessiter un redemarrage.' -ForegroundColor Yellow
    if (-not (Read-Confirmation 'Lancer CHKDSK avec reparation sur le disque C: ?')) {
        Write-Host 'Operation annulee.' -ForegroundColor Yellow
        Pause-Menu
        return
    }

    try {
        Write-Host 'Demarrage de CHKDSK. Autorisez la demande administrateur si elle apparait.' -ForegroundColor Cyan
        $process = Start-Process -FilePath (Join-Path $env:SystemRoot 'System32\chkdsk.exe') `
            -ArgumentList 'C: /f' -Verb RunAs -Wait -PassThru
        Write-Host ('CHKDSK termine avec le code de sortie {0}.' -f $process.ExitCode) -ForegroundColor Green
    } catch {
        Write-Host ('CHKDSK n''a pas demarre : ' + $_.Exception.Message) -ForegroundColor Red
    }
    Pause-Menu
}

function Open-SystemSettings {
    try {
        Start-Process 'ms-settings:system' -ErrorAction Stop
        Write-Host 'Parametres Windows ouverts.' -ForegroundColor Green
    } catch {
        Write-Host ('Impossible d''ouvrir les parametres Windows : ' + $_.Exception.Message) -ForegroundColor Red
    }
    Pause-Menu
}

function Show-About {
    Write-Host ''
    Write-Rule
    Write-MenuLine 'ONEX OPTIMIZER 2.0.1' -Center
    Write-Rule
    Write-MenuLine
    Write-MenuLine 'Lanceur BAT autonome avec PowerShell integre.'
    Write-MenuLine 'Aucun arret force de processus ni changement de service.'
    Write-MenuLine 'Windows Update reste toujours actif.'
    Write-MenuLine 'Chaque modification systeme demande confirmation.'
    Write-MenuLine
    Write-Rule
    Pause-Menu
}

do {
    Show-Menu
    $choice = Read-Host 'Select an option'
    switch ($choice) {
        '1' { Invoke-Optimization }
        '2' { Invoke-TempCleanup }
        '3' { Invoke-DiskRepair }
        '4' { Open-SystemSettings }
        '5' { Show-About }
        '0' {
            Clear-Host
            Write-Host 'Merci d''avoir utilise OnexOptimizer.' -ForegroundColor Cyan
            Start-Sleep -Seconds 1
            exit
        }
        default {
            Write-Host 'Option invalide. Choisissez un nombre de 0 a 5.' -ForegroundColor Red
            Start-Sleep -Seconds 1
        }
    }
} while ($true)
