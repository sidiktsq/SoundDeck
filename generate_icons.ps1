Add-Type -AssemblyName System.Drawing

function Generate-SoundDeckIcon([int]$size, [string]$outputPath) {
    $bmp = New-Object System.Drawing.Bitmap($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.Clear([System.Drawing.Color]::Transparent)

    $scale = $size / 512.0
    $rect = New-Object System.Drawing.RectangleF(0, 0, $size, $size)

    # 1. Background Rounded Squircle with Crystal Deep Gradient
    $corner = 110.0 * $scale
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $path.AddArc(0, 0, $corner * 2, $corner * 2, 180, 90)
    $path.AddArc($size - $corner * 2, 0, $corner * 2, $corner * 2, 270, 90)
    $path.AddArc($size - $corner * 2, $size - $corner * 2, $corner * 2, $corner * 2, 0, 90)
    $path.AddArc(0, $size - $corner * 2, $corner * 2, $corner * 2, 90, 90)
    $path.CloseFigure()

    $cTop = [System.Drawing.Color]::FromArgb(255, 30, 24, 66)      # #1E1842
    $cBottom = [System.Drawing.Color]::FromArgb(255, 78, 56, 158)   # #4E389E
    $bgBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
        (New-Object System.Drawing.PointF(0, 0)),
        (New-Object System.Drawing.PointF($size, $size)),
        $cTop, $cBottom
    )
    $g.FillPath($bgBrush, $path)

    # Subtle crystal border glow
    $borderPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(90, 168, 199, 250), (4.0 * $scale))
    $g.DrawPath($borderPen, $path)

    # 2. Outer Audio Frequency Ring
    $ringRect = New-Object System.Drawing.RectangleF((70 * $scale), (70 * $scale), (372 * $scale), (372 * $scale))
    $ringPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(50, 0, 210, 225), (3.0 * $scale))
    $ringPen.DashStyle = [System.Drawing.Drawing2D.DashStyle]::Dash
    $g.DrawEllipse($ringPen, $ringRect)

    # 3. Crystal Diamond Polygon
    $cx = $size / 2.0
    $cy = $size / 2.0
    $diamondW = 140.0 * $scale
    $diamondH = 170.0 * $scale

    $pTop = New-Object System.Drawing.PointF($cx, ($cy - $diamondH))
    $pRight = New-Object System.Drawing.PointF(($cx + $diamondW), $cy)
    $pBottom = New-Object System.Drawing.PointF($cx, ($cy + $diamondH))
    $pLeft = New-Object System.Drawing.PointF(($cx - $diamondW), $cy)

    # Facet Left Top
    $fLt = New-Object System.Drawing.Drawing2D.GraphicsPath
    $fLt.AddPolygon(@($pTop, $pLeft, (New-Object System.Drawing.PointF($cx, $cy))))
    $bLt = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(140, 130, 117, 232)) # #8275E8
    $g.FillPath($bLt, $fLt)

    # Facet Right Top
    $fRt = New-Object System.Drawing.Drawing2D.GraphicsPath
    $fRt.AddPolygon(@($pTop, $pRight, (New-Object System.Drawing.PointF($cx, $cy))))
    $bRt = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(180, 0, 185, 205)) # Cyan
    $g.FillPath($bRt, $fRt)

    # Facet Left Bottom
    $fLb = New-Object System.Drawing.Drawing2D.GraphicsPath
    $fLb.AddPolygon(@($pBottom, $pLeft, (New-Object System.Drawing.PointF($cx, $cy))))
    $bLb = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(170, 75, 60, 170))
    $g.FillPath($bLb, $fLb)

    # Facet Right Bottom
    $fRb = New-Object System.Drawing.Drawing2D.GraphicsPath
    $fRb.AddPolygon(@($pBottom, $pRight, (New-Object System.Drawing.PointF($cx, $cy))))
    $bRb = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(130, 0, 120, 140))
    $g.FillPath($bRb, $fRb)

    # Diamond Outline
    $diamondPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(220, 255, 255, 255), (3.0 * $scale))
    $g.DrawPolygon($diamondPen, @($pTop, $pRight, $pBottom, $pLeft))

    # 4. Sound Wave Frequency Bars in the Center
    $bars = @(0.35, 0.65, 1.0, 0.70, 0.40)
    $barW = 14.0 * $scale
    $barGap = 10.0 * $scale
    $totalBarsW = (5 * $barW) + (4 * $barGap)
    $startX = $cx - ($totalBarsW / 2.0)
    $maxBarH = 130.0 * $scale

    for ($i = 0; $i -lt 5; $i++) {
        $bH = $maxBarH * $bars[$i]
        $bX = $startX + ($i * ($barW + $barGap))
        $bY = $cy - ($bH / 2.0)
        $barRect = New-Object System.Drawing.RectangleF($bX, $bY, $barW, $bH)
        
        $barPath = New-Object System.Drawing.Drawing2D.GraphicsPath
        $rad = $barW / 2.0
        $barPath.AddArc($bX, $bY, $barW, $barW, 180, 180)
        $barPath.AddArc($bX, ($bY + $bH - $barW), $barW, $barW, 0, 180)
        $barPath.CloseFigure()

        $barBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(245, 255, 255, 255))
        $g.FillPath($barBrush, $barPath)
    }

    # Save
    $dir = [System.IO.Path]::GetDirectoryName($outputPath)
    if (-not (Test-Path $dir)) {
        [System.IO.Directory]::CreateDirectory($dir) | Out-Null
    }
    $bmp.Save($outputPath, [System.Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose()
    $bmp.Dispose()
    Write-Host "Generated: $outputPath ($size x $size)"
}

$base = "c:\Users\SidikTsq\Documents\bypas\frontend"

# Android Launcher Mipmaps
Generate-SoundDeckIcon 48   "$base\android\app\src\main\res\mipmap-mdpi\ic_launcher.png"
Generate-SoundDeckIcon 72   "$base\android\app\src\main\res\mipmap-hdpi\ic_launcher.png"
Generate-SoundDeckIcon 96   "$base\android\app\src\main\res\mipmap-xhdpi\ic_launcher.png"
Generate-SoundDeckIcon 144  "$base\android\app\src\main\res\mipmap-xxhdpi\ic_launcher.png"
Generate-SoundDeckIcon 192  "$base\android\app\src\main\res\mipmap-xxxhdpi\ic_launcher.png"

# Web Icons
Generate-SoundDeckIcon 32   "$base\web\favicon.png"
Generate-SoundDeckIcon 192  "$base\web\icons\Icon-192.png"
Generate-SoundDeckIcon 512  "$base\web\icons\Icon-512.png"
Generate-SoundDeckIcon 512  "$base\web\icons\Icon-maskable-512.png"

Write-Host "All SoundDeck icons generated successfully!"
