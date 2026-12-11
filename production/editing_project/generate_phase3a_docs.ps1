Add-Type -AssemblyName PresentationCore, PresentationFramework, WindowsBase

$outDir = "CityOfEchoes\game\assets\phase3a\docs"
New-Item -ItemType Directory -Path $outDir -Force | Out-Null

function Make-DocImage {
    param(
        [string]$FileName,
        [string]$Header,
        [string]$SubHeader,
        [string]$Body,
        [string]$BgHex,
        [string]$AccentHex,
        [string]$TextHex,
        [string]$Stamp
    )
    $w = 720; $h = 520
    $visual = New-Object System.Windows.Media.DrawingVisual
    $dc = $visual.RenderOpen()

    $bc = New-Object System.Windows.Media.BrushConverter
    $bgBrush = $bc.ConvertFromString($BgHex)
    $accentBrush = $bc.ConvertFromString($AccentHex)
    $textBrush = $bc.ConvertFromString($TextHex)

    $dc.DrawRectangle($bgBrush, $null, (New-Object System.Windows.Rect(0, 0, $w, $h)))
    $pen = New-Object System.Windows.Media.Pen($accentBrush, 4)
    $dc.DrawRectangle($null, $pen, (New-Object System.Windows.Rect(18, 18, ($w - 36), ($h - 36))))

    # Subtle ruled lines for paper/blueprint feel
    $linePen = New-Object System.Windows.Media.Pen([System.Windows.Media.SolidColorBrush]::new([System.Windows.Media.Color]::FromArgb(30, 80, 90, 100)), 1)
    for ($y = 130; $y -lt ($h - 40); $y += 32) {
        $dc.DrawLine($linePen, (New-Object System.Windows.Point(40, $y)), (New-Object System.Windows.Point(($w - 40), $y)))
    }

    $tfBold = New-Object System.Windows.Media.Typeface((New-Object System.Windows.Media.FontFamily("Nirmala UI")), [System.Windows.FontStyles]::Normal, [System.Windows.FontWeights]::Bold, [System.Windows.FontStretches]::Normal)
    $tfReg  = New-Object System.Windows.Media.Typeface((New-Object System.Windows.Media.FontFamily("Consolas")), [System.Windows.FontStyles]::Normal, [System.Windows.FontWeights]::Normal, [System.Windows.FontStretches]::Normal)

    $ftH = New-Object System.Windows.Media.FormattedText($Header, [System.Globalization.CultureInfo]::InvariantCulture, [System.Windows.FlowDirection]::LeftToRight, $tfBold, 21, $textBrush, 96)
    $ftH.MaxTextWidth = $w - 80
    $dc.DrawText($ftH, (New-Object System.Windows.Point(40, 38)))

    $ftS = New-Object System.Windows.Media.FormattedText($SubHeader, [System.Globalization.CultureInfo]::InvariantCulture, [System.Windows.FlowDirection]::LeftToRight, $tfReg, 15, $accentBrush, 96)
    $ftS.MaxTextWidth = $w - 80
    $dc.DrawText($ftS, (New-Object System.Windows.Point(40, 80)))

    $ftB = New-Object System.Windows.Media.FormattedText($Body, [System.Globalization.CultureInfo]::InvariantCulture, [System.Windows.FlowDirection]::LeftToRight, $tfReg, 17, $textBrush, 96)
    $ftB.MaxTextWidth = $w - 80
    $dc.DrawText($ftB, (New-Object System.Windows.Point(40, 140)))

    # Stamp box bottom right
    $stampBrush = [System.Windows.Media.SolidColorBrush]::new([System.Windows.Media.Color]::FromArgb(190, 165, 48, 38))
    $stampPen = New-Object System.Windows.Media.Pen($stampBrush, 3)
    $dc.DrawRectangle($null, $stampPen, (New-Object System.Windows.Rect(($w - 245), ($h - 92), 200, 48)))
    $ftStamp = New-Object System.Windows.Media.FormattedText($Stamp, [System.Globalization.CultureInfo]::InvariantCulture, [System.Windows.FlowDirection]::LeftToRight, $tfBold, 16, $stampBrush, 96)
    $ftStamp.MaxTextWidth = 190
    $ftStamp.TextAlignment = [System.Windows.TextAlignment]::Center
    $dc.DrawText($ftStamp, (New-Object System.Windows.Point(($w - 240), ($h - 79))))

    $dc.Close()
    $rtb = New-Object System.Windows.Media.Imaging.RenderTargetBitmap($w, $h, 96, 96, [System.Windows.Media.PixelFormats]::Pbgra32)
    $rtb.Render($visual)
    $enc = New-Object System.Windows.Media.Imaging.PngBitmapEncoder
    $enc.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($rtb))
    $fs = [System.IO.File]::Create((Join-Path $outDir $FileName))
    $enc.Save($fs)
    $fs.Close()
}

Make-DocImage "community_drainage_complaint.png" `
    "WARD 04 RESIDENTS' PETITION" `
    "SUBMITTED TO: CHANDRAPUR MUNICIPAL COUNCIL  |  JULY 1996" `
    "Subject: Recurring Drain Overflow in Old Market`n`nSigned by 18 shopkeepers & Sabzi Mandi vendors.`n`nFor three weeks, storm drains along the west curb have`nbacked up after light rain. Construction rubble from the`nnearby site is being dumped beside the open grates.`n`n- Fatima Sheikh (Community Representative)" `
    "#EFE6CF" "#5C4B37" "#241E18" "RECEIVED WARD 04"

Make-DocImage "blocked_drain_rubble.png" `
    "FIELD INSPECTION: WEST DRAINAGE CHANNEL" `
    "LOCATION: OLD MARKET WEST CURB  |  EVIDENCE RECORD" `
    "Observation:`n`nBroken brickbats, hardened mortar lumps, and discarded`ncement sacks are wedged directly inside the open roadside`ndrainage channel.`n`nWater flow is visibly obstructed upstream of the market.`nMatches contractor rubble reported by residents." `
    "#E4E2DA" "#3D4F49" "#1E2220" "FIELD EVIDENCE"

Make-DocImage "construction_material_sample.png" `
    "SITE IRREGULARITY: CONSTRUCTION MATERIALS" `
    "LOCATION: WARD 04 WORK SITE  |  CONTRACTOR: BHALERAO" `
    "Observation:`n`nStacked pipes are narrower than the 450mm standard`nspecified for Ward 04 storm drainage.`n`nAggregate piles show high silt content and unsealed`ncement sacks stored directly beside the roadside drain." `
    "#EAE3D5" "#7A422B" "#231B16" "IRREGULARITY"

Make-DocImage "municipal_drainage_blueprint.png" `
    "CHANDRAPUR MUNICIPAL ENGINEERING — WARD 04" `
    "DRAWING NO. CMC/W4/1995-B  |  STORM DRAINAGE PLAN" `
    "SPECIFICATION:`n  - Main West Channel: 450mm reinforced concrete culvert`n  - Grate Interval: Every 4.0m with silt trap`n  - Prohibition: Zero debris dumping within 5.0m of channel`n`nAPPROVED BY: Chief Engineer Nair (14 Nov 1995)`nNOTE: Actual site pipes appear undersized vs. blueprint." `
    "#193852" "#9AC4E8" "#E8F2FA" "APPROVED 1995"

Make-DocImage "historical_approval_record.png" `
    "MUNICIPAL CONTRACT APPROVAL — FILE #409" `
    "CHANDRAPUR MUNICIPAL COUNCIL  |  ACCOUNTS & WORKS" `
    "Contractor: Bhalerao Constructions`nProject: Ward 04 Old Market Culvert & Paving`n`nPayment Tranche 1 & 2 cleared without completed`nsite inspection sign-off.`n`nRemarks: Expedited ahead of monsoon schedule." `
    "#F2EAD8" "#2C4A42" "#1D2421" "FILE #409"

Write-Output "Generated 5 Phase 3A document visuals."
