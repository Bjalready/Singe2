# ==============================================================================
# BLOC 1 : CONFIGURATION, COULEURS VERT BOIS & BRUN, ET FENETRE PRINCIPALE
# ==============================================================================
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$BaseDir        = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$EmuPath        = Join-Path $BaseDir "Singe.exe"
$RomPath        = if (Test-Path (Join-Path $BaseDir "Roms")) { Join-Path $BaseDir "Roms" } else { $BaseDir }
$BgDir          = Join-Path $BaseDir "backgrounds"
$XmlPath        = Join-Path $BaseDir "Singe2.xml"
$Xpadder        = Join-Path $BaseDir "Xpadder\Xpadder.exe"
$XpadderProfile = Join-Path $BaseDir "Xpadder\Singe2.xpadderprofile"
$LogFile        = Join-Path $BaseDir "singe2_launcher.log"

function Write-Log ([string]$Message) {
    Add-Content -Path $LogFile -Value "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] $Message" -Encoding UTF8
}

Write-Log "=== DEMARRAGE DU LANCEUR SINGE 2 (THEME VERT BOIS & BRUN) ==="

if ((Test-Path $Xpadder) -and (Test-Path $XpadderProfile)) {
    Start-Process -FilePath $Xpadder -ArgumentList "`"$XpadderProfile`" /M"
    Write-Log "Xpadder démarré : $XpadderProfile"
}

# --- Palette de couleurs Vert Bois & Brun ---
$ColorBgMain      = [System.Drawing.Color]::FromArgb(30, 24, 19)    # #1E1813 (Brun écorce foncé)
$ColorBgSecondary = [System.Drawing.Color]::FromArgb(46, 37, 29)    # #2E251D (Brun bois moyen)
$ColorWoodGreen   = [System.Drawing.Color]::FromArgb(46, 111, 64)   # #2E6F40 (Vert forêt profond)
$ColorGreenLight  = [System.Drawing.Color]::FromArgb(104, 163, 87)  # #68A357 (Vert mousse clair)
$ColorTextPrimary = [System.Drawing.Color]::FromArgb(245, 242, 235) # #F5F2EB (Blanc crème chaud)
$ColorTextMuted   = [System.Drawing.Color]::FromArgb(184, 173, 158) # #B8AD9E (Beige grisâtre)
$ColorError       = [System.Drawing.Color]::FromArgb(217, 83, 79)   # #D9534F (Rouge brique)

# --- Fenêtre Principale ---
$Form = New-Object System.Windows.Forms.Form
$Form.Text = "Singe 2 Launcher — Forest Wood Edition"
$Form.Size = New-Object System.Drawing.Size(740, 550)
$Form.StartPosition = "CenterScreen"
$Form.BackColor = $ColorBgMain
$Form.ForeColor = $ColorTextPrimary
$Form.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::FixedSingle
$Form.MaximizeBox = $false
$Form.BackgroundImageLayout = [System.Windows.Forms.ImageLayout]::Zoom

# --- Bandeau Supérieur ---
$HeaderPanel = New-Object System.Windows.Forms.Panel
$HeaderPanel.Dock = "Top"
$HeaderPanel.Height = 65
$HeaderPanel.BackColor = [System.Drawing.Color]::FromArgb(220, 46, 37, 29)
$Form.Controls.Add($HeaderPanel)

$AccentLine = New-Object System.Windows.Forms.Panel
$AccentLine.Dock = "Bottom"
$AccentLine.Height = 3
$AccentLine.BackColor = $ColorWoodGreen
$HeaderPanel.Controls.Add($AccentLine)

$TitleLabel = New-Object System.Windows.Forms.Label
$TitleLabel.Text = "🌲 LANCEUR SINGE 2"
$TitleLabel.Font = New-Object System.Drawing.Font("Segoe UI", 16, [System.Drawing.FontStyle]::Bold)
$TitleLabel.ForeColor = $ColorGreenLight
$TitleLabel.BackColor = [System.Drawing.Color]::Transparent
$TitleLabel.AutoSize = $true
$TitleLabel.Location = New-Object System.Drawing.Point(20, 12)
$HeaderPanel.Controls.Add($TitleLabel)

$SubTitleLabel = New-Object System.Windows.Forms.Label
$SubTitleLabel.Text = "Sélectionnez un jeu d'arcade LaserDisc à exécuter en plein écran"
$SubTitleLabel.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Regular)
$SubTitleLabel.ForeColor = $ColorTextMuted
$SubTitleLabel.BackColor = [System.Drawing.Color]::Transparent
$SubTitleLabel.AutoSize = $true
$SubTitleLabel.Location = New-Object System.Drawing.Point(24, 42)
$HeaderPanel.Controls.Add($SubTitleLabel)

# --- Liste des Jeux (Avec surbrillance personnalisée) ---
$GameListView = New-Object System.Windows.Forms.ListView
$GameListView.Location = New-Object System.Drawing.Point(20, 85)
$GameListView.Size = New-Object System.Drawing.Size(684, 345)
$GameListView.View = [System.Windows.Forms.View]::Details
$GameListView.FullRowSelect = $true
$GameListView.GridLines = $false
$GameListView.MultiSelect = $false
$GameListView.OwnerDraw = $true
$GameListView.HeaderStyle = [System.Windows.Forms.ColumnHeaderStyle]::Nonclickable
$GameListView.BackColor = $ColorBgSecondary
$GameListView.ForeColor = $ColorTextPrimary
$GameListView.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
$GameListView.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Regular)

[void]$GameListView.Columns.Add("Titre du Jeu", 500)
[void]$GameListView.Columns.Add("Statut", 160)
$Form.Controls.Add($GameListView)

$GameListView.Add_DrawColumnHeader({
    $evt = $args[1]
    $BrushBg = New-Object System.Drawing.SolidBrush($ColorBgMain)
    $BrushText = New-Object System.Drawing.SolidBrush($ColorGreenLight)
    $FontHeader = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
    
    $evt.Graphics.FillRectangle($BrushBg, $evt.Bounds)
    $RectText = New-Object System.Drawing.RectangleF(($evt.Bounds.X + 8), ($evt.Bounds.Y + 4), ($evt.Bounds.Width - 10), $evt.Bounds.Height)
    $evt.Graphics.DrawString($evt.Header.Text, $FontHeader, $BrushText, $RectText)
    
    $BrushBg.Dispose(); $BrushText.Dispose(); $FontHeader.Dispose()
})

$GameListView.Add_DrawSubItem({
    $evt = $args[1]
    if ($evt.Item.Selected) {
        $BrushRow = New-Object System.Drawing.SolidBrush($ColorWoodGreen)
        $evt.Graphics.FillRectangle($BrushRow, $evt.Bounds)
        $PenBorder = New-Object System.Drawing.Pen($ColorGreenLight, 1)
        $evt.Graphics.DrawLine($PenBorder, $evt.Bounds.Left, $evt.Bounds.Top, $evt.Bounds.Right, $evt.Bounds.Top)
        $evt.Graphics.DrawLine($PenBorder, $evt.Bounds.Left, ($evt.Bounds.Bottom - 1), $evt.Bounds.Right, ($evt.Bounds.Bottom - 1))
        $BrushRow.Dispose(); $PenBorder.Dispose()

        $TextColor = [System.Drawing.Color]::White
        $RowFont = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Bold)
    } else {
        $RowBgColor = if ($evt.ItemIndex % 2 -eq 0) { $ColorBgSecondary } else { [System.Drawing.Color]::FromArgb(38, 30, 24) }
        $BrushRow = New-Object System.Drawing.SolidBrush($RowBgColor)
        $evt.Graphics.FillRectangle($BrushRow, $evt.Bounds)
        $BrushRow.Dispose()

        $TextColor = if ($evt.SubItem.Text -like "✕*") { $ColorTextMuted } else { $ColorTextPrimary }
        $RowFont = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Regular)
    }

    $BrushText = New-Object System.Drawing.SolidBrush($TextColor)
    $Format = New-Object System.Drawing.StringFormat
    $Format.LineAlignment = [System.Drawing.StringAlignment]::Center
    $Format.Trimming = [System.Drawing.StringTrimming]::EllipsisCharacter

    $TextRect = New-Object System.Drawing.RectangleF(($evt.Bounds.X + 10), $evt.Bounds.Y, ($evt.Bounds.Width - 14), $evt.Bounds.Height)
    $evt.Graphics.DrawString($evt.SubItem.Text, $RowFont, $BrushText, $TextRect, $Format)
    
    $BrushText.Dispose(); $RowFont.Dispose(); $Format.Dispose()
})

# --- Panneau des Boutons ---
$ButtonPanel = New-Object System.Windows.Forms.Panel
$ButtonPanel.Location = New-Object System.Drawing.Point(20, 445)
$ButtonPanel.Size = New-Object System.Drawing.Size(684, 45)
$ButtonPanel.BackColor = [System.Drawing.Color]::Transparent
$Form.Controls.Add($ButtonPanel)

$BtnPlay = New-Object System.Windows.Forms.Button
$BtnPlay.Text = "▶  Lancer le jeu"
$BtnPlay.Size = New-Object System.Drawing.Size(180, 40)
$BtnPlay.Location = New-Object System.Drawing.Point(0, 0)
$BtnPlay.BackColor = $ColorWoodGreen
$BtnPlay.ForeColor = $ColorTextPrimary
$BtnPlay.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
$BtnPlay.FlatAppearance.BorderSize = 0
$BtnPlay.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
$BtnPlay.Cursor = [System.Windows.Forms.Cursors]::Hand
$ButtonPanel.Controls.Add($BtnPlay)

$BtnLog = New-Object System.Windows.Forms.Button
$BtnLog.Text = "📄  Voir le Log"
$BtnLog.Size = New-Object System.Drawing.Size(150, 40)
$BtnLog.Location = New-Object System.Drawing.Point(195, 0)
$BtnLog.BackColor = $ColorBgSecondary
$BtnLog.ForeColor = $ColorTextPrimary
$BtnLog.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
$BtnLog.FlatAppearance.BorderColor = $ColorWoodGreen
$BtnLog.FlatAppearance.BorderSize = 1
$BtnLog.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Regular)
$BtnLog.Cursor = [System.Windows.Forms.Cursors]::Hand
$ButtonPanel.Controls.Add($BtnLog)

$BtnQuit = New-Object System.Windows.Forms.Button
$BtnQuit.Text = "Quitter"
$BtnQuit.Size = New-Object System.Drawing.Size(110, 40)
$BtnQuit.Location = New-Object System.Drawing.Point(574, 0)
$BtnQuit.BackColor = $ColorBgSecondary
$BtnQuit.ForeColor = $ColorTextMuted
$BtnQuit.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
$BtnQuit.FlatAppearance.BorderSize = 0
$BtnQuit.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Regular)
$BtnQuit.Cursor = [System.Windows.Forms.Cursors]::Hand
$ButtonPanel.Controls.Add($BtnQuit)

# ==============================================================================
# BLOC 2 : CHARGEMENT DES DONNEES XML & IMAGE DE FOND DYNAMIQUE
# ==============================================================================
function Update-GameBackground {
    if ($GameListView.SelectedItems.Count -eq 0) { return }

    $Selected = $GameListView.SelectedItems[0].Tag
    $NomXml   = $Selected.NomXml

    $ImgFile = $null
    $SearchPaths = @()
    if (Test-Path $BgDir) { $SearchPaths += $BgDir }
    if ($Selected.Match)  { $SearchPaths += $Selected.Match.FullName }

    foreach ($Path in $SearchPaths) {
        $Found = Get-ChildItem -Path $Path -File -ErrorAction SilentlyContinue |
                 Where-Object { $_.BaseName -eq $NomXml -or $_.Name -match "^(background|fanart|logo)\.(png|jpg|jpeg)$" } |
                 Select-Object -First 1
        if ($Found) { $ImgFile = $Found.FullName; break }
    }

    if (-not $ImgFile -and (Test-Path $BgDir)) {
        $DefaultImg = Get-ChildItem -Path $BgDir -Include "default.png","default.jpg" -File -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($DefaultImg) { $ImgFile = $DefaultImg.FullName }
    }

    if ($Form.BackgroundImage) {
        $OldBg = $Form.BackgroundImage
        $Form.BackgroundImage = $null
        $OldBg.Dispose()
    }

    if ($ImgFile -and (Test-Path $ImgFile)) {
        try {
            $Bytes = [System.IO.File]::ReadAllBytes($ImgFile)
            $Stream = New-Object System.IO.MemoryStream(,$Bytes)
            $RawImg = [System.Drawing.Image]::FromStream($Stream)

            $Canvas = New-Object System.Drawing.Bitmap($Form.ClientSize.Width, $Form.ClientSize.Height)
            $G = [System.Drawing.Graphics]::FromImage($Canvas)
            $G.Clear($ColorBgMain)
            $G.DrawImage($RawImg, 0, 0, $Canvas.Width, $Canvas.Height)

            $OverlayBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(165, 30, 24, 19))
            $G.FillRectangle($OverlayBrush, 0, 0, $Canvas.Width, $Canvas.Height)

            $OverlayBrush.Dispose()
            $G.Dispose()
            $RawImg.Dispose()
            $Stream.Dispose()

            $Form.BackgroundImage = $Canvas
        } catch {
            Write-Log "[WARN] Erreur chargement fond : $ImgFile"
        }
    }
    $GameListView.Invalidate()
}

if (-not (Test-Path $XmlPath)) {
    [System.Windows.Forms.MessageBox]::Show("Fichier Singe2.xml introuvable dans :`n$BaseDir", "Erreur critique", "OK", "Error") | Out-Null
    exit
}

[xml]$XmlData = Get-Content -Path $XmlPath -Encoding UTF8
$ListeJeux    = @($XmlData.menu.game | Where-Object { $_.enabled -eq "Yes" })
$DossiersReel = @(Get-ChildItem -Path $RomPath -Directory -ErrorAction SilentlyContinue)

foreach ($Jeu in $ListeJeux) {
    $NomXml = $Jeu.name
    $Titre  = if ($Jeu.description) { $Jeu.description } else { $NomXml }
    $Match  = $DossiersReel | Where-Object { $_.Name -like "*$NomXml*" } | Select-Object -First 1

    $Item = New-Object System.Windows.Forms.ListViewItem($Titre)
    $Item.Tag = @{ NomXml = $NomXml; Match = $Match; Titre = $Titre }

    if ($Match) {
        [void]$Item.SubItems.Add("● Prêt")
    } else {
        [void]$Item.SubItems.Add("✕ Dossier absent")
    }
    [void]$GameListView.Items.Add($Item)
}

$GameListView.Add_SelectedIndexChanged({ Update-GameBackground })

if ($GameListView.Items.Count -gt 0) {
    $GameListView.Items[0].Selected = $true
    Update-GameBackground
}
# ==============================================================================
# BLOC 3 : FONCTIONS D'EXECUTION, LOGS, EVENEMENTS ET AFFICHAGE
# ==============================================================================
function Show-LogWindow {
    $LogForm = New-Object System.Windows.Forms.Form
    $LogForm.Text = "Journal d'exécution — singe2_launcher.log"
    $LogForm.Size = New-Object System.Drawing.Size(680, 420)
    $LogForm.StartPosition = "CenterParent"
    $LogForm.BackColor = $ColorBgMain
    $LogForm.ForeColor = $ColorTextPrimary

    $TxtLog = New-Object System.Windows.Forms.TextBox
    $TxtLog.Multiline = $true
    $TxtLog.ReadOnly = $true
    $TxtLog.ScrollBars = "Vertical"
    $TxtLog.Dock = "Fill"
    $TxtLog.BackColor = $ColorBgSecondary
    $TxtLog.ForeColor = $ColorGreenLight
    $TxtLog.Font = New-Object System.Drawing.Font("Consolas", 10)
    $TxtLog.BorderStyle = [System.Windows.Forms.BorderStyle]::None

    if (Test-Path $LogFile) {
        $TxtLog.Text = (Get-Content $LogFile -Tail 50) -join "`r`n"
    } else {
        $TxtLog.Text = "Aucun log disponible."
    }

    $LogForm.Controls.Add($TxtLog)
    [void]$LogForm.ShowDialog($Form)
}

function Launch-SelectedGame {
    if ($GameListView.SelectedItems.Count -eq 0) { return }
    
    $Selected = $GameListView.SelectedItems[0].Tag
    $NomXml   = $Selected.NomXml
    $Match    = $Selected.Match

    if (-not $Match) {
        Write-Log "[ERREUR] Aucun dossier correspondant à $NomXml"
        [System.Windows.Forms.MessageBox]::Show("Le dossier pour « $($Selected.Titre) » est introuvable.", "Dossier absent", "OK", "Warning") | Out-Null
        return
    }

    $DossierJeu = $Match.FullName
    $DataDir    = if (Test-Path (Join-Path $DossierJeu "Index")) { Join-Path $DossierJeu "Index" } else { $DossierJeu }

    $Singe = Get-ChildItem -Path $DossierJeu -Filter "*.singe" -Recurse |
             Where-Object { $_.Name -notmatch "^(hscore|menu|framework|service|globals|save)" } |
             Select-Object -First 1

    $Video = $null
    if ($Singe) {
        $BaseName = $Singe.BaseName
        $Video = Get-ChildItem -Path $DossierJeu -Include "$BaseName.txt","$BaseName.mp4","$BaseName.m2v","$BaseName.avi" -Recurse |
                 Where-Object { $_.DirectoryName -notmatch "\\Script$" -and $_.Name -notmatch "snap|attract" } |
                 Select-Object -First 1
    }
    if (-not $Video) {
        $Video = Get-ChildItem -Path $DossierJeu -Include "*.txt","*.mp4","*.m2v","*.avi" -Recurse |
                 Where-Object { $_.DirectoryName -notmatch "\\Script$" -and $_.Name -notmatch "snap|attract" } |
                 Select-Object -First 1
    }

    if ($Singe -and $Video) {
        $RelData  = $DataDir.Substring($BaseDir.Length).TrimStart('\')
        $RelVideo = $Video.FullName.Substring($BaseDir.Length).TrimStart('\')
        $RelSinge = $Singe.FullName.Substring($BaseDir.Length).TrimStart('\')

        $ArgsList = "-k -z -f -d `"$RelData`" -v `"$RelVideo`" `"$RelSinge`""
        Write-Log "Lancement $NomXml : Singe.exe $ArgsList"

        $TempOut = Join-Path $env:TEMP "singe_out.txt"
        $TempErr = Join-Path $env:TEMP "singe_err.txt"

        $Form.Hide()

        $Proc = Start-Process -FilePath $EmuPath -ArgumentList $ArgsList -WorkingDirectory $BaseDir `
                              -RedirectStandardOutput $TempOut -RedirectStandardError $TempErr -Wait -PassThru

        if ((Test-Path $TempOut) -and (Get-Item $TempOut).Length -gt 0) { Get-Content $TempOut | ForEach-Object { Write-Log "[OUT] $_" } }
        if ((Test-Path $TempErr) -and (Get-Item $TempErr).Length -gt 0) { Get-Content $TempErr | ForEach-Object { Write-Log "[ERR] $_" } }
        Remove-Item $TempOut, $TempErr -Force -ErrorAction SilentlyContinue

        Write-Log "Fin de $NomXml (Code retour : $($Proc.ExitCode))"

        $Form.Show()
        $Form.Activate()

        if ($Proc.ExitCode -ne 0) {
            $LastLogs = (Get-Content $LogFile -Tail 10) -join "`n"
            [System.Windows.Forms.MessageBox]::Show("Singe.exe s'est fermé avec le code d'erreur $($Proc.ExitCode).`n`nDerniers logs :`n$LastLogs", "Erreur d'exécution", "OK", "Error") | Out-Null
        }
    }
    else {
        Write-Log "[ERREUR] Fichier .singe ou video introuvable dans $DossierJeu"
        [System.Windows.Forms.MessageBox]::Show("Fichier .singe ou vidéo introuvable dans :`n$DossierJeu", "Fichiers manquants", "OK", "Error") | Out-Null
    }
}

# --- Gestion des événements (Survol corrigé avec Vert Bois / Vert Clair) ---
$BtnPlay.Add_MouseEnter({ $BtnPlay.BackColor = $ColorGreenLight })
$BtnPlay.Add_MouseLeave({ $BtnPlay.BackColor = $ColorWoodGreen })

$BtnPlay.Add_Click({ Launch-SelectedGame })
$GameListView.Add_DoubleClick({ Launch-SelectedGame })
$BtnLog.Add_Click({ Show-LogWindow })
$BtnQuit.Add_Click({ Write-Log "Fermeture du lanceur."; $Form.Close() })

$GameListView.Add_KeyDown({
    if ($_.KeyCode -eq "Enter") { Launch-SelectedGame }
})

# --- Affichage de la fenêtre ---
[void]$Form.ShowDialog()
$Form.Dispose()
