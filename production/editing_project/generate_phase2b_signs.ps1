Add-Type -AssemblyName PresentationCore, PresentationFramework, WindowsBase, System.Drawing

$outDir = "CityOfEchoes\game\assets\old_market\signs"
New-Item -ItemType Directory -Path $outDir -Force | Out-Null

function Make-Sign {
    param(
        [string]$FileName,
        [string]$Title,
        [string]$Subtitle,
        [string]$BgHex,
        [string]$BorderHex,
        [string]$TitleHex,
        [string]$SubHex
    )
    $w = 1024; $h = 320
    $visual = New-Object System.Windows.Media.DrawingVisual
    $dc = $visual.RenderOpen()

    $bgBrush = (New-Object System.Windows.Media.BrushConverter).ConvertFromString($BgHex)
    $borderBrush = (New-Object System.Windows.Media.BrushConverter).ConvertFromString($BorderHex)
    $titleBrush = (New-Object System.Windows.Media.BrushConverter).ConvertFromString($TitleHex)
    $subBrush = (New-Object System.Windows.Media.BrushConverter).ConvertFromString($SubHex)

    $dc.DrawRectangle($bgBrush, $null, (New-Object System.Windows.Rect(0, 0, $w, $h)))
    $pen = New-Object System.Windows.Media.Pen($borderBrush, 14)
    $dc.DrawRectangle($null, $pen, (New-Object System.Windows.Rect(14, 14, ($w - 28), ($h - 28))))

    # Subtle weathered grain lines
    $grainBrush = [System.Windows.Media.SolidColorBrush]::new([System.Windows.Media.Color]::FromArgb(20, 20, 15, 10))
    for ($y = 20; $y -lt $h; $y += 18) {
        $dc.DrawRectangle($grainBrush, $null, (New-Object System.Windows.Rect(0, $y, $w, 2)))
    }

    $tf = New-Object System.Windows.Media.Typeface(
        (New-Object System.Windows.Media.FontFamily("Nirmala UI")),
        [System.Windows.FontStyles]::Normal,
        [System.Windows.FontWeights]::Bold,
        [System.Windows.FontStretches]::Normal
    )
    $titleSize = if ($Title.Length -gt 22) { 54 } else { 72 }
    $ftTitle = New-Object System.Windows.Media.FormattedText(
        $Title,
        [System.Globalization.CultureInfo]::InvariantCulture,
        [System.Windows.FlowDirection]::LeftToRight,
        $tf,
        $titleSize,
        $titleBrush,
        96
    )
    $ftTitle.MaxTextWidth = $w - 80
    $ftTitle.TextAlignment = [System.Windows.TextAlignment]::Center
    $titleY = if ($Title.Length -gt 22) { 74 } else { 56 }
    $dc.DrawText($ftTitle, (New-Object System.Windows.Point(40, $titleY)))

    $tfSub = New-Object System.Windows.Media.Typeface(
        (New-Object System.Windows.Media.FontFamily("Nirmala UI")),
        [System.Windows.FontStyles]::Normal,
        [System.Windows.FontWeights]::SemiBold,
        [System.Windows.FontStretches]::Normal
    )
    $ftSub = New-Object System.Windows.Media.FormattedText(
        $Subtitle,
        [System.Globalization.CultureInfo]::InvariantCulture,
        [System.Windows.FlowDirection]::LeftToRight,
        $tfSub,
        36,
        $subBrush,
        96
    )
    $ftSub.MaxTextWidth = $w - 80
    $ftSub.TextAlignment = [System.Windows.TextAlignment]::Center
    $dc.DrawText($ftSub, (New-Object System.Windows.Point(40, 205)))

    $dc.Close()

    $rtb = New-Object System.Windows.Media.Imaging.RenderTargetBitmap($w, $h, 96, 96, [System.Windows.Media.PixelFormats]::Pbgra32)
    $rtb.Render($visual)
    $encoder = New-Object System.Windows.Media.Imaging.PngBitmapEncoder
    $encoder.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($rtb))
    $fs = [System.IO.File]::Create((Join-Path $outDir $FileName))
    $encoder.Save($fs)
    $fs.Close()
}

Make-Sign "sign_tea_stall.png"      "महाराष्ट्र चहा दुकान"        "MAHARASHTRA TEA STALL  •  CHAI & SNACKS"   "#C84628" "#F4E4C1" "#FFF5DC" "#FFE099"
Make-Sign "sign_kirana.png"         "चंद्रपूर किराणा स्टोअर्स"     "CHANDRAPUR KIRANA STORES  •  PROVISIONS"   "#1E4D45" "#E8C56E" "#FFF6DF" "#E8D59E"
Make-Sign "sign_cycle_repair.png"   "जनता सायकल रिपेअरिंग"       "JANATA CYCLE & SCOOTER REPAIR"             "#253F6B" "#F2D16B" "#FFFFFF" "#FFD966"
Make-Sign "sign_veg_market.png"     "गणेश भाजी मंडई"             "GANESH SABZI MANDI  •  OLD MARKET"         "#2B5E2E" "#F0D890" "#FFF8E4" "#DDF0B8"
Make-Sign "sign_pco.png"            "एस.टी.डी. / आय.एस.डी. / पी.सी.ओ." "STD  •  ISD  •  PCO  •  XEROX"             "#E6B800" "#1A1A1A" "#161616" "#282828"
Make-Sign "sign_municipal.png"      "चंद्रपूर नगर परिषद — प्रभाग ०४" "CHANDRAPUR MUNICIPAL COUNCIL • WARD 04"    "#183834" "#D9B86C" "#F8ECC9" "#DFC686"
Make-Sign "sign_noticeboard.png"    "सूचना फलक — प्रभाग ०४"      "WARD 04 NOTICE: DRAINAGE & ROAD WORK"      "#3B2E22" "#C9B68C" "#F5E9C9" "#E0CFA8"
Write-Output "Generated 7 Devanagari 1996 signs."
