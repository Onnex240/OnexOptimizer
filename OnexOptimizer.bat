@echo off
setlocal
title OnexTweak 2.1.0
color 0B
set "ONEX_BAT=%~f0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -Command "$file = $env:ONEX_BAT; $raw = [IO.File]::ReadAllText($file); $marker = '#' + '<POWERSHELL>'; $offset = $raw.IndexOf($marker, [StringComparison]::Ordinal); if ($offset -lt 0) { exit 1 }; Invoke-Expression $raw.Substring($offset + $marker.Length)"
exit /b %errorlevel%
#<POWERSHELL>

$script:TweakGroups = @(
    [pscustomobject]@{
        Name = 'Performance'
        Tweaks = @(
            [pscustomobject]@{
                Name = 'Plan haute performance'
                Description = 'Peut augmenter la consommation electrique.'
                Apply = {
                    & powercfg.exe /setactive SCHEME_MAX
                    if ($LASTEXITCODE -ne 0) { throw 'Impossible d''activer le plan haute performance.' }
                }
            }
            [pscustomobject]@{
                Name = 'Reduire les animations'
                Description = 'Reduit les animations et certains effets visuels.'
                Apply = {
                    Set-RegistryValue 'HKCU:\Control Panel\Desktop\WindowMetrics' 'MinAnimate' '0'
                    Set-RegistryValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects' 'VisualFXSetting' 2
                    Set-RegistryValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'ListviewAlphaSelect' 0
                    Set-RegistryValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'TaskbarAnimations' 0
                    Set-RegistryValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'ListviewShadow' 0
                    Set-RegistryValue 'HKCU:\Control Panel\Desktop' 'DragFullWindows' '0'
                }
            }
            [pscustomobject]@{
                Name = 'Desactiver la transparence'
                Description = 'Coupe les effets de transparence de Windows.'
                Apply = {
                    Set-RegistryValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' 'EnableTransparency' 0
                }
            }
            [pscustomobject]@{
                Name = 'Menus plus rapides'
                Description = 'Reduit le delai d''ouverture des menus.'
                Apply = {
                    Set-RegistryValue 'HKCU:\Control Panel\Desktop' 'MenuShowDelay' '100'
                }
            }
        )
    }
    [pscustomobject]@{
        Name = 'Explorateur et barre des taches'
        Tweaks = @(
            [pscustomobject]@{
                Name = 'Afficher les extensions'
                Description = 'Affiche les extensions .txt, .jpg, etc.'
                Apply = {
                    Set-RegistryValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'HideFileExt' 0
                }
            }
            [pscustomobject]@{
                Name = 'Afficher les fichiers caches'
                Description = 'Sauf les fichiers systeme proteges.'
                Apply = {
                    Set-RegistryValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'Hidden' 1
                }
            }
            [pscustomobject]@{
                Name = 'Masquer les elements recents'
                Description = 'Retire les fichiers recents de l''Acces rapide.'
                Apply = {
                    Set-RegistryValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer' 'ShowRecent' 0
                    Set-RegistryValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer' 'ShowFrequent' 0
                }
            }
            [pscustomobject]@{
                Name = 'Ouvrir l''Explorateur sur Ce PC'
                Description = 'Utilise Ce PC comme page de demarrage.'
                Apply = {
                    Set-RegistryValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'LaunchTo' 1
                }
            }
            [pscustomobject]@{
                Name = 'Masquer le bouton Affichage des taches'
                Description = 'Retire ce bouton de la barre des taches.'
                Apply = {
                    Set-RegistryValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'ShowTaskViewButton' 0
                }
            }
            [pscustomobject]@{
                Name = 'Masquer le bouton Widgets'
                Description = 'Retire ce bouton sous Windows 11.'
                Apply = {
                    Set-RegistryValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'TaskbarDa' 0
                }
            }
            [pscustomobject]@{
                Name = 'Afficher les secondes'
                Description = 'Ajoute les secondes a l''horloge de la barre des taches.'
                Apply = {
                    Set-RegistryValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'ShowSecondsInSystemClock' 1
                }
            }
        )
    }
    [pscustomobject]@{
        Name = 'Confidentialite et suggestions'
        Tweaks = @(
            [pscustomobject]@{
                Name = 'Desactiver astuces et suggestions'
                Description = 'Coupe certaines astuces Windows et suggestions d''apps.'
                Apply = {
                    $path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'
                    Set-RegistryValue $path 'SoftLandingEnabled' 0
                    Set-RegistryValue $path 'SystemPaneSuggestionsEnabled' 0
                    Set-RegistryValue $path 'SubscribedContent-338388Enabled' 0
                    Set-RegistryValue $path 'SubscribedContent-338389Enabled' 0
                }
            }
            [pscustomobject]@{
                Name = 'Desactiver l''identifiant publicitaire'
                Description = 'Desactive l''identifiant publicitaire du compte.'
                Apply = {
                    Set-RegistryValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo' 'Enabled' 0
                }
            }
            [pscustomobject]@{
                Name = 'Desactiver le suivi des apps'
                Description = 'Ne suit plus les apps frequentes dans Demarrer.'
                Apply = {
                    Set-RegistryValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'Start_TrackProgs' 0
                }
            }
        )
    }
    [pscustomobject]@{
        Name = 'Jeux'
        Tweaks = @(
            [pscustomobject]@{
                Name = 'Desactiver la capture Game DVR'
                Description = 'Coupe Game DVR et la capture en arriere-plan.'
                Apply = {
                    Set-RegistryValue 'HKCU:\System\GameConfigStore' 'GameDVR_Enabled' 0
                    Set-RegistryValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR' 'AppCaptureEnabled' 0
                    Set-RegistryValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR' 'GameDVR_FSEBehavior' 2
                    Set-RegistryValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR' 'GameDVR_HonorUserFSEBehaviorMode' 1
                }
            }
            [pscustomobject]@{
                Name = 'Activer le mode Jeu'
                Description = 'Autorise Windows a appliquer le mode Jeu.'
                Apply = {
                    Set-RegistryValue 'HKCU:\Software\Microsoft\GameBar' 'AutoGameModeEnabled' 1
                    Set-RegistryValue 'HKCU:\Software\Microsoft\GameBar' 'AllowAutoGameMode' 1
                }
            }
        )
    }
)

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

function Show-Header {
    Clear-Host
    Write-Rule
    Write-MenuLine '+--------[ O N E X   T W E A K ]--------+' -Center
    Write-MenuLine 'VERSION 2.1.0 - CENTRE DE TWEAKS WINDOWS' -Center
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

function Invoke-Tweak {
    param($Tweak)
    Write-Host ''
    Write-Host ('TWEAK : ' + $Tweak.Name) -ForegroundColor Cyan
    Write-Host $Tweak.Description
    if (-not (Read-Confirmation 'Appliquer ce tweak au compte courant ?')) {
        Write-Host 'Operation annulee.' -ForegroundColor Yellow
        Pause-Menu
        return
    }

    try {
        $action = $Tweak.Apply
        & $action
        Write-Host ('[OK] ' + $Tweak.Name) -ForegroundColor Green
    } catch {
        Write-Host ('[ERREUR] ' + $_.Exception.Message) -ForegroundColor Red
    }
    Pause-Menu
}

function Show-TweakGroup {
    param($Group)
    while ($true) {
        Show-Header
        Write-MenuLine ('CATEGORIE: ' + $Group.Name)
        Write-MenuLine
        for ($index = 0; $index -lt $Group.Tweaks.Count; $index++) {
            $number = $index + 1
            Write-MenuLine ('[' + $number + '] ' + $Group.Tweaks[$index].Name)
            Write-MenuLine ('    ' + $Group.Tweaks[$index].Description)
        }
        Write-MenuLine
        Write-MenuLine '[0] Retour'
        Write-Rule

        $choice = Read-Host 'Choisissez un tweak'
        if ($choice -eq '0') { return }
        if ($choice -match '^\d+$') {
            $index = [int]$choice - 1
            if ($index -ge 0 -and $index -lt $Group.Tweaks.Count) {
                Invoke-Tweak $Group.Tweaks[$index]
                continue
            }
        }
        Write-Host 'Choix invalide.' -ForegroundColor Red
        Start-Sleep -Seconds 1
    }
}

function Show-TweakCenter {
    while ($true) {
        Show-Header
        Write-MenuLine 'Choisissez une categorie. Chaque tweak demande confirmation.'
        Write-MenuLine
        for ($index = 0; $index -lt $script:TweakGroups.Count; $index++) {
            $number = $index + 1
            $count = $script:TweakGroups[$index].Tweaks.Count
            Write-MenuLine ('[' + $number + '] ' + $script:TweakGroups[$index].Name + ' (' + $count + ' tweaks)')
        }
        Write-MenuLine
        Write-MenuLine '[0] Retour'
        Write-Rule

        $choice = Read-Host 'Choisissez une categorie'
        if ($choice -eq '0') { return }
        if ($choice -match '^\d+$') {
            $index = [int]$choice - 1
            if ($index -ge 0 -and $index -lt $script:TweakGroups.Count) {
                Show-TweakGroup $script:TweakGroups[$index]
                continue
            }
        }
        Write-Host 'Choix invalide.' -ForegroundColor Red
        Start-Sleep -Seconds 1
    }
}

function Invoke-QuickOptimization {
    $selected = @(
        $script:TweakGroups[0].Tweaks[0]
        $script:TweakGroups[0].Tweaks[1]
        $script:TweakGroups[0].Tweaks[2]
        $script:TweakGroups[3].Tweaks[0]
    )
    Write-Host ''
    Write-Host 'Applique le plan performance, les effets visuels et le tweak Game DVR.' -ForegroundColor Yellow
    Write-Host 'Le mode performance peut augmenter la consommation electrique.'
    if (-not (Read-Confirmation 'Continuer avec ces tweaks recommandes ?')) {
        Write-Host 'Operation annulee.' -ForegroundColor Yellow
        Pause-Menu
        return
    }

    $failed = 0
    foreach ($tweak in $selected) {
        try {
            $action = $tweak.Apply
            & $action
            Write-Host ('[OK] ' + $tweak.Name) -ForegroundColor Green
        } catch {
            $failed++
            Write-Host ('[ERREUR] ' + $tweak.Name + ': ' + $_.Exception.Message) -ForegroundColor Red
        }
    }
    Write-Host ('Optimisation terminee. Tweaks en echec : {0}.' -f $failed)
    Pause-Menu
}

function Invoke-TempCleanup {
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
            try { Remove-Item -LiteralPath $directory.FullName -Force -ErrorAction Stop } catch {}
        }
        Write-Host ("Nettoyage termine : {0} fichier(s) supprime(s), {1} ignore(s)." -f $removed, $skipped) -ForegroundColor Green
    } catch {
        Write-Host ('[ERREUR] ' + $_.Exception.Message) -ForegroundColor Red
    }
    Pause-Menu
}

function Invoke-DiskRepair {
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
        Write-Host ('[ERREUR] CHKDSK n''a pas demarre : ' + $_.Exception.Message) -ForegroundColor Red
    }
    Pause-Menu
}

function Open-SystemSettings {
    try {
        Start-Process 'ms-settings:system' -ErrorAction Stop
        Write-Host 'Parametres Windows ouverts.' -ForegroundColor Green
    } catch {
        Write-Host ('[ERREUR] Impossible d''ouvrir les parametres Windows : ' + $_.Exception.Message) -ForegroundColor Red
    }
    Pause-Menu
}

function Show-About {
    Show-Header
    Write-MenuLine 'ONEX TWEAK 2.1.0' -Center
    Write-MenuLine
    Write-MenuLine 'Un seul fichier BAT avec PowerShell integre.'
    Write-MenuLine '16 tweaks optionnels repartis en quatre categories.'
    Write-MenuLine 'Aucun arret force de processus ni changement de service.'
    Write-MenuLine 'Windows Update reste toujours actif.'
    Write-MenuLine 'Chaque tweak systeme demande confirmation.'
    Write-MenuLine
    Write-Rule
    Pause-Menu
}

function Show-MainMenu {
    Show-Header
    Write-MenuLine '[1] Centre OnexTweak (16 tweaks individuels)'
    Write-MenuLine '[2] Optimisation rapide recommandee'
    Write-MenuLine '[3] Nettoyer les fichiers temporaires'
    Write-MenuLine '[4] Verifier et reparer le disque C:'
    Write-MenuLine '[5] Ouvrir les parametres Windows'
    Write-MenuLine '[6] A propos de OnexTweak'
    Write-MenuLine '[0] Quitter'
    Write-MenuLine

    $freeSpace = 'Indisponible'
    try {
        $drive = Get-PSDrive -Name C -ErrorAction Stop
        $freeSpace = '{0:N1} Go libres sur C:' -f ($drive.Free / 1GB)
    } catch {}
    Write-MenuLine ('ETAT: ' + $freeSpace)
    Write-Rule
}

do {
    Show-MainMenu
    $choice = Read-Host 'Choisissez une option'
    switch ($choice) {
        '1' { Show-TweakCenter }
        '2' { Invoke-QuickOptimization }
        '3' { Invoke-TempCleanup }
        '4' { Invoke-DiskRepair }
        '5' { Open-SystemSettings }
        '6' { Show-About }
        '0' {
            Clear-Host
            Write-Host 'Merci d''avoir utilise OnexTweak.' -ForegroundColor Cyan
            Start-Sleep -Seconds 1
            exit
        }
        default {
            Write-Host 'Option invalide. Choisissez un nombre de 0 a 6.' -ForegroundColor Red
            Start-Sleep -Seconds 1
        }
    }
} while ($true)
