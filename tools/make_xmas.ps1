Add-Type -AssemblyName System.Drawing

$outDir = "C:\Users\ASUS\GridBloom\assets\images"
$W = 720
$H = 1280
$rand = New-Object System.Random(1225)

# ---------------- Christmas night background ----------------
$bmp = New-Object System.Drawing.Bitmap($W, $H)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic

$rect = New-Object System.Drawing.Rectangle(0, 0, $W, $H)
$skyTop = [System.Drawing.Color]::FromArgb(255, 7, 16, 38)
$skyMid = [System.Drawing.Color]::FromArgb(255, 18, 38, 72)
$skyLow = [System.Drawing.Color]::FromArgb(255, 33, 62, 96)
$bg = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
    $rect,
    $skyTop,
    $skyLow,
    90)
$blend = New-Object System.Drawing.Drawing2D.ColorBlend(3)
$blend.Colors = @($skyTop, $skyMid, $skyLow)
$blend.Positions = @(0.0, 0.55, 1.0)
$bg.InterpolationColors = $blend
$g.FillRectangle($bg, $rect)
$bg.Dispose()

# Soft aurora ribbons
for ($i = 0; $i -lt 3; $i++) {
    $alpha = 12 - $i * 3
    $brush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb($alpha, 70, 220, 190))
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $path.AddBezier(0, 180 + $i * 70, 220, 60 + $i * 60, 480, 300 + $i * 50, 720, 130 + $i * 70)
    $path.AddLine(720, 240 + $i * 70, 0, 300 + $i * 70)
    $path.CloseFigure()
    $g.FillPath($brush, $path)
    $brush.Dispose()
    $path.Dispose()
}

# Stars
for ($i = 0; $i -lt 280; $i++) {
    $sx = $rand.Next(0, $W)
    $sy = $rand.Next(0, 980)
    $sr = $rand.NextDouble() * 1.9 + 0.5
    $alpha = $rand.Next(35, 225)
    $col = if ($rand.NextDouble() -lt 0.2) {
        [System.Drawing.Color]::FromArgb($alpha, 180, 220, 255)
    } else {
        [System.Drawing.Color]::FromArgb($alpha, 255, 255, 255)
    }
    $br = New-Object System.Drawing.SolidBrush($col)
    $g.FillEllipse($br, $sx, $sy, $sr, $sr)
    $br.Dispose()
}
# A few bigger sparkle stars
for ($i = 0; $i -lt 14; $i++) {
    $sx = $rand.Next(40, $W - 40)
    $sy = $rand.Next(40, 760)
    $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(150, 255, 255, 255), 1.4)
    $g.DrawLine($pen, $sx - 4, $sy, $sx + 4, $sy)
    $g.DrawLine($pen, $sx, $sy - 4, $sx, $sy + 4)
    $pen.Dispose()
}

# Moon glow
for ($i = 3; $i -ge 1; $i--) {
    $r = 70 + $i * 34
    $br = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(10, 220, 235, 255))
    $g.FillEllipse($br, 560 - $r, 150 - $r, $r * 2, $r * 2)
    $br.Dispose()
}
$moon = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 247, 240, 208))
$g.FillEllipse($moon, 500, 90, 130, 130)
$moonShade = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(28, 180, 190, 210))
$g.FillEllipse($moonShade, 520, 110, 108, 108)
$moon.Dispose()
$moonShade.Dispose()
# Moon craters
$crater = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(22, 150, 150, 160))
$g.FillEllipse($crater, 536, 128, 20, 20)
$g.FillEllipse($crater, 566, 156, 14, 14)
$g.FillEllipse($crater, 552, 100, 10, 10)
$crater.Dispose()

# Distant snowy hills
$hill1 = New-Object System.Drawing.Drawing2D.GraphicsPath
$hill1.AddBezier(0, 1080, 170, 1010, 360, 1130, 720, 1050)
$hill1.AddLine(720, 1280, 0, 1280)
$hill1.CloseFigure()
$h1 = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 30, 58, 86))
$g.FillPath($h1, $hill1)
$h1.Dispose()
$hill1.Dispose()

$hill2 = New-Object System.Drawing.Drawing2D.GraphicsPath
$hill2.AddBezier(0, 1160, 210, 1105, 430, 1200, 720, 1130)
$hill2.AddLine(720, 1280, 0, 1280)
$hill2.CloseFigure()
$h2 = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 22, 45, 70))
$g.FillPath($h2, $hill2)
$h2.Dispose()
$hill2.Dispose()

# Snow caps on hills
$capPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(150, 205, 228, 248), 3.0)
$g.DrawBezier($capPen, 0, 1080, 170, 1010, 360, 1130, 720, 1050)
$g.DrawBezier($capPen, 0, 1160, 210, 1105, 430, 1200, 720, 1130)
$capPen.Dispose()

# Pine tree silhouettes
$treeBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 12, 31, 44))
function Draw-Pine($cx, $baseY, $treeH, $treeW) {
    $tiers = 3
    for ($t = 0; $t -lt $tiers; $t++) {
        $topY = $baseY - $treeH + ($treeH / $tiers) * $t * 0.72
        $half = $treeW * (0.40 + 0.22 * $t)
        $bottomY = $baseY - $treeH + ($treeH / $tiers) * ($t + 1) * 0.72
        $pts = @(
            [System.Drawing.PointF]::new($cx, $topY),
            [System.Drawing.PointF]::new($cx - $half, $bottomY),
            [System.Drawing.PointF]::new($cx + $half, $bottomY)
        )
        $script:g.FillPolygon($script:treeBrush, [System.Drawing.PointF[]]$pts)
    }
    $trunkPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 12, 31, 44), 7)
    $script:g.DrawLine($trunkPen, $cx, $baseY - 10, $cx, $baseY + 16)
    $trunkPen.Dispose()
}
Draw-Pine 60 1210 170 140
Draw-Pine 150 1240 130 105
Draw-Pine 640 1225 160 130
Draw-Pine 560 1255 110 92
Draw-Pine 690 1270 105 88

# Snow ground
$ground = New-Object System.Drawing.Drawing2D.GraphicsPath
$ground.AddBezier(0, 1210, 200, 1185, 430, 1235, 720, 1195)
$ground.AddLine(720, 1280, 0, 1280)
$ground.CloseFigure()
$gBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
    (New-Object System.Drawing.Rectangle(0, 1180, $W, 100)),
    [System.Drawing.Color]::FromArgb(255, 184, 210, 234),
    [System.Drawing.Color]::FromArgb(255, 120, 156, 190),
    90)
$g.FillPath($gBrush, $ground)
$gBrush.Dispose()
$ground.Dispose()

# Bokeh snow
for ($i = 0; $i -lt 55; $i++) {
    $bx = $rand.Next(0, $W)
    $by = $rand.Next(0, $H)
    $br = $rand.Next(2, 8)
    $alpha = $rand.Next(10, 42)
    $b = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb($alpha, 236, 246, 255))
    $g.FillEllipse($b, $bx, $by, $br, $br)
    $b.Dispose()
}
$treeBrush.Dispose()

$bmp.Save((Join-Path $outDir "xmas_bg.png"), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose()
$bmp.Dispose()

# ---------------- Christmas logo (santa hat + snowflakes) ----------------
$logoPath = Join-Path $outDir "logo.png"
$logo = [System.Drawing.Image]::FromFile($logoPath)
$size = 1024
$bmp = New-Object System.Drawing.Bitmap($size, $size)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.Clear([System.Drawing.Color]::Transparent)
$g.DrawImage($logo, 0, 0, $size, $size)

# Snowflakes on the indigo background
$snowPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(170, 220, 240, 255), 5.0)
$flakeSpots = @(
    @(160, 210), @(850, 250), @(150, 760), @(880, 740),
    @(250, 120), @(790, 120), @(120, 520), @(900, 510)
)
foreach ($spot in $flakeSpots) {
    $fx = $spot[0]
    $fy = $spot[1]
    $g.DrawLine($snowPen, $fx - 22, $fy, $fx + 22, $fy)
    $g.DrawLine($snowPen, $fx, $fy - 22, $fx, $fy + 22)
    $g.DrawLine($snowPen, $fx - 15, $fy - 15, $fx + 15, $fy + 15)
    $g.DrawLine($snowPen, $fx - 15, $fy + 15, $fx + 15, $fy - 15)
}
$snowPen.Dispose()

# Santa hat
$red = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 214, 40, 52))
$redDark = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 160, 20, 32))
$white = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 250, 252, 255))
$whiteShade = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 214, 226, 240))
$outline = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(90, 60, 10, 18), 6.0)

$hat = New-Object System.Drawing.Drawing2D.GraphicsPath
$hat.AddBezier(388, 310, 410, 190, 470, 130, 545, 118)
$hat.AddBezier(545, 118, 600, 118, 640, 165, 648, 232)
$hat.AddBezier(648, 232, 655, 285, 645, 320, 628, 340)
$hat.AddLine(628, 340, 405, 340)
$hat.CloseFigure()
$g.FillPath($red, $hat)
$g.DrawPath($outline, $hat)

# Right-side hat shading
$shade = New-Object System.Drawing.Drawing2D.GraphicsPath
$shade.AddBezier(600, 150, 635, 175, 650, 240, 628, 340)
$shade.AddLine(628, 340, 575, 340)
$shade.AddBezier(575, 340, 615, 280, 608, 210, 575, 165)
$shade.CloseFigure()
$g.FillPath($redDark, $shade)

# White brim
$brim = New-Object System.Drawing.Drawing2D.GraphicsPath
$brim.AddArc(374, 300, 64, 64, 90, 180)
$brim.AddLine(406, 300, 614, 300)
$brim.AddArc(582, 300, 64, 64, 270, 180)
$brim.AddLine(614, 364, 406, 364)
$brim.CloseFigure()
$g.FillPath($white, $brim)
$g.DrawPath($outline, $brim)
$g.FillRectangle($whiteShade, 410, 348, 200, 16)

# Pom-pom
$g.FillEllipse($white, 506, 78, 78, 78)
$g.DrawEllipse($outline, 506, 78, 78, 78)
$g.FillEllipse($whiteShade, 520, 118, 42, 24)

$hat.Dispose()
$shade.Dispose()
$brim.Dispose()
$red.Dispose()
$redDark.Dispose()
$white.Dispose()
$whiteShade.Dispose()
$outline.Dispose()

# Gold sparkles
$sparkle = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(220, 255, 214, 90))
foreach ($p in @(@(300, 400), @(730, 420), @(340, 690), @(700, 670), @(250, 330), @(780, 350))) {
    $g.FillEllipse($sparkle, $p[0], $p[1], 12, 12)
}
$sparkle.Dispose()

$bmp.Save((Join-Path $outDir "logo_xmas.png"), [System.Drawing.Imaging.ImageFormat]::Png)

# Scaled launcher icons
foreach ($target in @(512, 192)) {
    $ib = New-Object System.Drawing.Bitmap($target, $target)
    $ig = [System.Drawing.Graphics]::FromImage($ib)
    $ig.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $ig.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $ig.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $ig.Clear([System.Drawing.Color]::Transparent)
    $ig.DrawImage($bmp, 0, 0, $target, $target)
    $ib.Save((Join-Path $outDir ("icon_xmas_" + $target + ".png")), [System.Drawing.Imaging.ImageFormat]::Png)
    $ig.Dispose()
    $ib.Dispose()
}

$g.Dispose()
$bmp.Dispose()
$logo.Dispose()

Get-ChildItem $outDir -Filter "*xmas*" | Select-Object Name, Length | Format-Table -AutoSize
"DONE"
