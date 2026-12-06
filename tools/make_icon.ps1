Add-Type -AssemblyName System.Drawing

function New-RoundedPath([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = $r * 2
    $p.AddArc($x, $y, $d, $d, 180, 90)
    $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
    $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $p.CloseFigure()
    return $p
}

function New-Logo([int]$size, [string]$outPath) {
    $bmp = New-Object System.Drawing.Bitmap($size, $size)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.Clear([System.Drawing.Color]::Transparent)

    $scale = $size / 1024.0

    # Rounded background with gradient
    $bgPath = New-RoundedPath (0) (0) $size $size (220 * $scale)
    $rect = New-Object System.Drawing.Rectangle(0, 0, $size, $size)
    $c1 = [System.Drawing.Color]::FromArgb(255, 43, 27, 74)
    $c2 = [System.Drawing.Color]::FromArgb(255, 92, 46, 140)
    $bgBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush($rect, $c1, $c2, 90)
    $g.FillPath($bgBrush, $bgPath)

    # Soft glow
    $glow = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(30, 120, 230, 170))
    $g.FillEllipse($glow, (180 * $scale), (180 * $scale), (664 * $scale), (664 * $scale))

    # Tile layout: plus/flower of 5 rounded tiles
    $tile = 210 * $scale
    $step = 236 * $scale
    $cx = $size / 2.0
    $cy = $size / 2.0
    $half = $tile / 2.0

    $tiles = @(
        @{ x = $cx; y = $cy; c = [System.Drawing.Color]::FromArgb(255, 255, 201, 60) },          # center yellow
        @{ x = $cx; y = ($cy - $step); c = [System.Drawing.Color]::FromArgb(255, 255, 107, 107) }, # top coral
        @{ x = $cx; y = ($cy + $step); c = [System.Drawing.Color]::FromArgb(255, 76, 217, 123) },  # bottom green
        @{ x = ($cx - $step); y = $cy; c = [System.Drawing.Color]::FromArgb(255, 74, 168, 255) },  # left sky
        @{ x = ($cx + $step); y = $cy; c = [System.Drawing.Color]::FromArgb(255, 176, 124, 255) }  # right violet
    )

    foreach ($t in $tiles) {
        $tx = $t.x - $half
        $ty = $t.y - $half
        # shadow
        $shadow = New-RoundedPath ($tx + 6 * $scale) ($ty + 10 * $scale) $tile $tile (52 * $scale)
        $sb = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(90, 0, 0, 0))
        $g.FillPath($sb, $shadow)
        # tile
        $tp = New-RoundedPath $tx $ty $tile $tile (52 * $scale)
        $tb = New-Object System.Drawing.SolidBrush($t.c)
        $g.FillPath($tb, $tp)
        # glossy highlight
        $hp = New-RoundedPath ($tx + 22 * $scale) ($ty + 20 * $scale) ($tile - 44 * $scale) ($tile * 0.34) (26 * $scale)
        $hb = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(70, 255, 255, 255))
        $g.FillPath($hb, $hp)
    }

    $bmp.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose()
    $bmp.Dispose()
}

$dir = "C:\Users\ASUS\GridBloom\assets\images"
New-Item -ItemType Directory -Force -Path $dir | Out-Null
New-Logo 1024 (Join-Path $dir "logo.png")
New-Logo 512  (Join-Path $dir "icon_512.png")
New-Logo 192  (Join-Path $dir "icon_192.png")
Get-ChildItem $dir -Filter "*.png" | Select-Object Name, Length | Format-Table -AutoSize
"DONE"
