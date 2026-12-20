@echo off
setlocal
title OnexOptimizer
set "ONEX_BAT=%~f0"
powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -STA -Command "$file = $env:ONEX_BAT; $raw = [IO.File]::ReadAllText($file); $marker = '#' + '<POWERSHELL>'; $offset = $raw.IndexOf($marker, [StringComparison]::Ordinal); if ($offset -lt 0) { exit 1 }; Invoke-Expression $raw.Substring($offset + $marker.Length)"
exit /b %errorlevel%
#<POWERSHELL>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$colors = @{
    Background = [System.Drawing.Color]::FromArgb(11, 18, 32)
    Sidebar    = [System.Drawing.Color]::FromArgb(15, 25, 43)
    Card       = [System.Drawing.Color]::FromArgb(21, 33, 53)
    CardHover  = [System.Drawing.Color]::FromArgb(29, 44, 68)
    Text       = [System.Drawing.Color]::FromArgb(239, 244, 252)
    Muted      = [System.Drawing.Color]::FromArgb(151, 166, 188)
    Accent     = [System.Drawing.Color]::FromArgb(67, 141, 255)
    Green      = [System.Drawing.Color]::FromArgb(54, 201, 145)
    Border     = [System.Drawing.Color]::FromArgb(42, 57, 79)
}
$font = 'Segoe UI'

function New-Label {
    param([string]$Text, [int]$Size = 10, [bool]$Bold = $false, [System.Drawing.Color]$Color = $colors.Text)
    $label = New-Object System.Windows.Forms.Label
    $label.Text = $Text
    $label.Font = New-Object System.Drawing.Font($font, $Size, $(if ($Bold) { [System.Drawing.FontStyle]::Bold } else { [System.Drawing.FontStyle]::Regular }))
    $label.ForeColor = $Color
    $label.BackColor = [System.Drawing.Color]::Transparent
    $label.AutoSize = $true
    return $label
}

function Add-Log {
    param([string]$Message, [System.Drawing.Color]$Color = $colors.Text)
    $logBox.SelectionStart = $logBox.TextLength
    $logBox.SelectionColor = $Color
    $logBox.AppendText("[$(Get-Date -Format 'HH:mm:ss')]  $Message`r`n")
    $logBox.SelectionColor = $logBox.ForeColor
    $logBox.ScrollToCaret()
}

function Set-RegistryValue {
    param([string]$Path, [string]$Name, $Value)
    if (-not (Test-Path -LiteralPath $Path)) {
        New-Item -Path $Path -Force -ErrorAction Stop | Out-Null
    }
    Set-ItemProperty -LiteralPath $Path -Name $Name -Value $Value -ErrorAction Stop
}

function Confirm-Action {
    param([string]$Message, [string]$Title)
    $result = [System.Windows.Forms.MessageBox]::Show(
        $form, $Message, $Title,
        [System.Windows.Forms.MessageBoxButtons]::YesNo,
        [System.Windows.Forms.MessageBoxIcon]::Question
    )
    return $result -eq [System.Windows.Forms.DialogResult]::Yes
}

function New-ActionCard {
    param([string]$Title, [string]$Description, [string]$ButtonText, [scriptblock]$Operation)
    $card = New-Object System.Windows.Forms.Panel
    $card.Size = New-Object System.Drawing.Size(420, 104)
    $card.BackColor = $colors.Card
    $card.Margin = New-Object System.Windows.Forms.Padding(0, 0, 0, 12)

    $titleLabel = New-Label $Title 11 $true
    $titleLabel.Location = New-Object System.Drawing.Point(16, 14)
    $card.Controls.Add($titleLabel)

    $descriptionLabel = New-Label $Description 9 $false $colors.Muted
    $descriptionLabel.Location = New-Object System.Drawing.Point(16, 42)
    $descriptionLabel.Size = New-Object System.Drawing.Size(262, 48)
    $descriptionLabel.AutoSize = $false
    $card.Controls.Add($descriptionLabel)

    $button = New-Object System.Windows.Forms.Button
    $button.Text = $ButtonText
    $button.Size = New-Object System.Drawing.Size(106, 36)
    $button.Location = New-Object System.Drawing.Point(298, 34)
    $button.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $button.FlatAppearance.BorderSize = 0
    $button.BackColor = $colors.Accent
    $button.ForeColor = [System.Drawing.Color]::White
    $button.Font = New-Object System.Drawing.Font($font, 9, [System.Drawing.FontStyle]::Bold)
    $button.Cursor = [System.Windows.Forms.Cursors]::Hand
    $capturedOperation = $Operation
    $button.Add_Click({ & $capturedOperation }.GetNewClosure())
    $card.Controls.Add($button)
    return $card
}

$form = New-Object System.Windows.Forms.Form
$form.Text = 'OnexOptimizer'
$form.Size = New-Object System.Drawing.Size(1120, 760)
$form.MinimumSize = New-Object System.Drawing.Size(1000, 700)
$form.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterScreen
$form.BackColor = $colors.Background
$form.ForeColor = $colors.Text
$form.Font = New-Object System.Drawing.Font($font, 10)

$sidebar = New-Object System.Windows.Forms.Panel
$sidebar.Dock = [System.Windows.Forms.DockStyle]::Fill
$sidebar.Width = 238
$sidebar.Margin = New-Object System.Windows.Forms.Padding(0)
$sidebar.BackColor = $colors.Sidebar

$brand = New-Label 'ONEX' 23 $true $colors.Text
$brand.Location = New-Object System.Drawing.Point(25, 28)
$sidebar.Controls.Add($brand)
$brandSub = New-Label 'OPTIMIZER' 9 $true $colors.Accent
$brandSub.Location = New-Object System.Drawing.Point(28, 62)
$sidebar.Controls.Add($brandSub)
$sideCaption = New-Label 'OUTILS WINDOWS' 8 $true $colors.Muted
$sideCaption.Location = New-Object System.Drawing.Point(27, 119)
$sidebar.Controls.Add($sideCaption)

$navNames = @('Vue d''ensemble', 'Optimisation', 'Nettoyage', 'Santé du disque')
$navY = 151
foreach ($navName in $navNames) {
    $nav = New-Object System.Windows.Forms.Panel
    $nav.Location = New-Object System.Drawing.Point(16, $navY)
    $nav.Size = New-Object System.Drawing.Size(206, 39)
    $nav.BackColor = if ($navY -eq 151) { $colors.CardHover } else { $colors.Sidebar }
    $navLabel = New-Label $navName 9 ($navY -eq 151) $(if ($navY -eq 151) { $colors.Text } else { $colors.Muted })
    $navLabel.Location = New-Object System.Drawing.Point(13, 10)
    $nav.Controls.Add($navLabel)
    $sidebar.Controls.Add($nav)
    $navY += 48
}

$sideNote = New-Object System.Windows.Forms.Panel
$sideNote.Location = New-Object System.Drawing.Point(16, 586)
$sideNote.Size = New-Object System.Drawing.Size(206, 112)
$sideNote.Anchor = [System.Windows.Forms.AnchorStyles]::Bottom -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right
$sideNote.BackColor = $colors.Card
$sideLabel = New-Label 'CONÇU POUR WINDOWS' 8 $true $colors.Green
$sideLabel.Location = New-Object System.Drawing.Point(13, 15)
$sideNote.Controls.Add($sideLabel)
$sideText = New-Label 'Aucune fermeture forcée de processus ni désactivation des mises à jour.' 9 $false $colors.Muted
$sideText.Location = New-Object System.Drawing.Point(13, 40)
$sideText.Size = New-Object System.Drawing.Size(177, 56)
$sideText.AutoSize = $false
$sideNote.Controls.Add($sideText)
$sidebar.Controls.Add($sideNote)
$sideVersion = New-Label 'VERSION 2.0.0' 8 $false $colors.Muted
$sideVersion.Location = New-Object System.Drawing.Point(27, 696)
$sideVersion.Anchor = [System.Windows.Forms.AnchorStyles]::Bottom -bor [System.Windows.Forms.AnchorStyles]::Left
$sidebar.Controls.Add($sideVersion)

$content = New-Object System.Windows.Forms.Panel
$content.Dock = [System.Windows.Forms.DockStyle]::Fill
$content.Padding = New-Object System.Windows.Forms.Padding(0)
$content.Margin = New-Object System.Windows.Forms.Padding(0)
$content.BackColor = $colors.Background

$layout = New-Object System.Windows.Forms.TableLayoutPanel
$layout.Dock = [System.Windows.Forms.DockStyle]::Fill
$layout.Margin = New-Object System.Windows.Forms.Padding(0)
$layout.ColumnCount = 2
$layout.RowCount = 1
$layout.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Absolute, 238))) | Out-Null
$layout.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Percent, 100))) | Out-Null
$layout.RowStyles.Add((New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::Percent, 100))) | Out-Null
$layout.Controls.Add($sidebar, 0, 0)
$layout.Controls.Add($content, 1, 0)
$form.Controls.Add($layout)

$header = New-Object System.Windows.Forms.Panel
$header.Location = New-Object System.Drawing.Point(28, 22)
$header.Size = New-Object System.Drawing.Size(804, 88)
$header.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right
$content.Controls.Add($header)
$mainTitle = New-Label 'Votre PC, en toute simplicité.' 21 $true
$mainTitle.Location = New-Object System.Drawing.Point(0, 3)
$header.Controls.Add($mainTitle)
$mainSubtitle = New-Label 'Des outils essentiels dans une interface claire et maîtrisée.' 10 $false $colors.Muted
$mainSubtitle.Location = New-Object System.Drawing.Point(2, 42)
$header.Controls.Add($mainSubtitle)
$readyBadge = New-Label '●  PRÊT' 9 $true $colors.Green
$readyBadge.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Right
$readyBadge.Location = New-Object System.Drawing.Point(690, 18)
$header.Controls.Add($readyBadge)

$stats = New-Object System.Windows.Forms.FlowLayoutPanel
$stats.Location = New-Object System.Drawing.Point(28, 110)
$stats.Size = New-Object System.Drawing.Size(804, 112)
$stats.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right
$stats.WrapContents = $false
$stats.Padding = New-Object System.Windows.Forms.Padding(0, 0, 0, 14)
$stats.BackColor = $colors.Background
$content.Controls.Add($stats)

$osName = 'Windows'
try {
    $osInfo = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
    if ($osInfo.Caption) { $osName = $osInfo.Caption -replace '^Microsoft\s+', '' }
} catch {}
$freeSpace = 'Indisponible'
try {
    $drive = Get-PSDrive -Name C -ErrorAction Stop
    $freeSpace = '{0:N1} Go libres' -f ($drive.Free / 1GB)
} catch {}
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
$accessText = if ($isAdmin) { 'Administrateur' } else { 'Session standard' }
$statValues = @(@('SYSTÈME', $osName), @('ESPACE SUR C:', $freeSpace), @('SESSION', $accessText))
foreach ($stat in $statValues) {
    $statCard = New-Object System.Windows.Forms.Panel
    $statCard.Size = New-Object System.Drawing.Size(232, 82)
    $statCard.BackColor = $colors.Card
    $statCard.Margin = New-Object System.Windows.Forms.Padding(0, 0, 12, 0)
    $statCaption = New-Label $stat[0] 8 $true $colors.Muted
    $statCaption.Location = New-Object System.Drawing.Point(15, 13)
    $statCard.Controls.Add($statCaption)
    $statValue = New-Label $stat[1] 10 $true
    $statValue.Location = New-Object System.Drawing.Point(15, 38)
    $statCard.Controls.Add($statValue)
    $stats.Controls.Add($statCard)
}

$lower = New-Object System.Windows.Forms.TableLayoutPanel
$lower.Location = New-Object System.Drawing.Point(28, 222)
$lower.Size = New-Object System.Drawing.Size(804, 447)
$lower.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Bottom -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right
$lower.ColumnCount = 2
$lower.RowCount = 1
$lower.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Percent, 56))) | Out-Null
$lower.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Percent, 44))) | Out-Null
$lower.BackColor = $colors.Background
$content.Controls.Add($lower)

$actionsPanel = New-Object System.Windows.Forms.Panel
$actionsPanel.Dock = [System.Windows.Forms.DockStyle]::Fill
$actionsPanel.Margin = New-Object System.Windows.Forms.Padding(0)
$actionsPanel.Padding = New-Object System.Windows.Forms.Padding(0, 8, 12, 0)
$lower.Controls.Add($actionsPanel, 0, 0)
$actionsHeading = New-Label 'Actions rapides' 14 $true
$actionsHeading.Location = New-Object System.Drawing.Point(0, 8)
$actionsPanel.Controls.Add($actionsHeading)
$actionsIntro = New-Label 'Choisissez ce que vous souhaitez faire.' 9 $false $colors.Muted
$actionsIntro.Location = New-Object System.Drawing.Point(1, 36)
$actionsPanel.Controls.Add($actionsIntro)

$actionList = New-Object System.Windows.Forms.FlowLayoutPanel
$actionList.Location = New-Object System.Drawing.Point(0, 70)
$actionList.Size = New-Object System.Drawing.Size(432, 360)
$actionList.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right -bor [System.Windows.Forms.AnchorStyles]::Bottom
$actionList.FlowDirection = [System.Windows.Forms.FlowDirection]::TopDown
$actionList.WrapContents = $false
$actionList.AutoScroll = $true
$actionList.BackColor = $colors.Background
$actionsPanel.Controls.Add($actionList)

$actionList.Controls.Add((New-ActionCard 'Optimisation recommandée' 'Réduit les animations, active le mode performance et désactive la capture de jeux.' 'Optimiser' {
    if (-not (Confirm-Action 'Cette action modifie des réglages visuels et de capture, et active le mode de performance maximale. Ce mode peut augmenter la consommation électrique. Continuer ?' 'Confirmer l''optimisation')) { return }
    try {
        & powercfg.exe /setactive SCHEME_MAX
        if ($LASTEXITCODE -ne 0) { throw 'Impossible d''activer le mode de performance maximale.' }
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
        Add-Log 'Réglages visuels et capture de jeux mis à jour.' $colors.Green
        [System.Windows.Forms.MessageBox]::Show($form, 'Les réglages sélectionnés ont été appliqués à votre compte.', 'Optimisation terminée', 'OK', 'Information') | Out-Null
    } catch {
        Add-Log "Échec de l''optimisation : $($_.Exception.Message)" [System.Drawing.Color]::Tomato
        [System.Windows.Forms.MessageBox]::Show($form, $_.Exception.Message, 'Erreur', 'OK', 'Error') | Out-Null
    }
}))

$actionList.Controls.Add((New-ActionCard 'Nettoyer les fichiers temporaires' 'Supprime les fichiers temporaires accessibles sans supprimer votre dossier Temp.' 'Nettoyer' {
    if (-not (Confirm-Action 'Les fichiers actuellement présents dans votre dossier temporaire seront supprimés. Certains fichiers utilisés pourront être conservés. Continuer ?' 'Confirmer le nettoyage')) { return }
    $removed = 0
    $failed = 0
    $tempPath = [IO.Path]::GetTempPath()
    try {
        $files = Get-ChildItem -LiteralPath $tempPath -File -Force -Recurse -ErrorAction SilentlyContinue
        foreach ($file in $files) {
            try {
                Remove-Item -LiteralPath $file.FullName -Force -ErrorAction Stop
                $removed++
            } catch {
                $failed++
            }
        }
        $directories = Get-ChildItem -LiteralPath $tempPath -Directory -Force -Recurse -ErrorAction SilentlyContinue | Sort-Object { $_.FullName.Length } -Descending
        foreach ($directory in $directories) {
            try { Remove-Item -LiteralPath $directory.FullName -Force -ErrorAction Stop } catch {}
        }
        Add-Log "Nettoyage terminé : $removed fichier(s) supprimé(s), $failed ignoré(s)." $colors.Green
        [System.Windows.Forms.MessageBox]::Show($form, "$removed fichier(s) supprimé(s). $failed fichier(s) occupé(s) ou non accessibles ont été ignorés.", 'Nettoyage terminé', 'OK', 'Information') | Out-Null
    } catch {
        Add-Log "Échec du nettoyage : $($_.Exception.Message)" [System.Drawing.Color]::Tomato
        [System.Windows.Forms.MessageBox]::Show($form, $_.Exception.Message, 'Erreur', 'OK', 'Error') | Out-Null
    }
}))

$actionList.Controls.Add((New-ActionCard 'Vérifier et réparer le disque' 'Lance chkdsk sur C:. Une autorisation administrateur peut être demandée.' 'Vérifier' {
    if (-not (Confirm-Action 'CHKDSK sera lancé sur le lecteur C: avec réparation. La vérification peut durer un certain temps et nécessiter un redémarrage. Continuer ?' 'Vérification du disque')) { return }
    try {
        Start-Process -FilePath (Join-Path $env:SystemRoot 'System32\chkdsk.exe') -ArgumentList 'C: /f' -Verb RunAs | Out-Null
        Add-Log 'CHKDSK a été lancé dans une fenêtre séparée.' $colors.Green
    } catch {
        Add-Log "Lancement de CHKDSK annulé ou impossible : $($_.Exception.Message)" [System.Drawing.Color]::Tomato
        [System.Windows.Forms.MessageBox]::Show($form, $_.Exception.Message, 'CHKDSK non lancé', 'OK', 'Warning') | Out-Null
    }
}))

$actionList.Controls.Add((New-ActionCard 'Paramètres Windows' 'Accédez directement aux paramètres système de Windows.' 'Ouvrir' {
    try {
        Start-Process 'ms-settings:system' -ErrorAction Stop
        Add-Log 'Paramètres système de Windows ouverts.' $colors.Green
    } catch {
        Add-Log "Impossible d''ouvrir les paramètres : $($_.Exception.Message)" [System.Drawing.Color]::Tomato
        [System.Windows.Forms.MessageBox]::Show($form, $_.Exception.Message, 'Erreur', 'OK', 'Error') | Out-Null
    }
}))

$activityPanel = New-Object System.Windows.Forms.Panel
$activityPanel.Dock = [System.Windows.Forms.DockStyle]::Fill
$activityPanel.Margin = New-Object System.Windows.Forms.Padding(0)
$activityPanel.Padding = New-Object System.Windows.Forms.Padding(12, 8, 0, 0)
$lower.Controls.Add($activityPanel, 1, 0)
$activityHeading = New-Label 'Activité' 14 $true
$activityHeading.Location = New-Object System.Drawing.Point(12, 8)
$activityPanel.Controls.Add($activityHeading)
$activitySubtitle = New-Label 'Historique de cette session' 9 $false $colors.Muted
$activitySubtitle.Location = New-Object System.Drawing.Point(13, 36)
$activityPanel.Controls.Add($activitySubtitle)
$logBox = New-Object System.Windows.Forms.RichTextBox
$logBox.Location = New-Object System.Drawing.Point(12, 70)
$logBox.Size = New-Object System.Drawing.Size(340, 470)
$logBox.Anchor = [System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Bottom -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right
$logBox.BackColor = $colors.Card
$logBox.ForeColor = $colors.Text
$logBox.BorderStyle = [System.Windows.Forms.BorderStyle]::None
$logBox.ReadOnly = $true
$logBox.Font = New-Object System.Drawing.Font('Consolas', 9)
$activityPanel.Controls.Add($logBox)

$footer = New-Object System.Windows.Forms.Panel
$footer.Location = New-Object System.Drawing.Point(28, 689)
$footer.Size = New-Object System.Drawing.Size(804, 26)
$footer.Anchor = [System.Windows.Forms.AnchorStyles]::Bottom -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right
$content.Controls.Add($footer)
$footerText = New-Label 'Les réglages système sont appliqués uniquement après confirmation.' 8 $false $colors.Muted
$footerText.Location = New-Object System.Drawing.Point(0, 5)
$footer.Controls.Add($footerText)

Add-Log 'OnexOptimizer est prêt. Aucune action n''est lancée automatiquement.' $colors.Green
[void]$form.ShowDialog()
