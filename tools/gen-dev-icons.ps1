# Dev-only: draws the neutral placeholder icon library for the Dev theme.
# Simple geometric glyphs, deliberately plain; a real theme replaces the
# whole Themes\<Theme>\Icons folder with its own art using the same names.
Add-Type -AssemblyName System.Drawing
$out = Join-Path $PSScriptRoot "..\Skins\Realmforge\@Resources\Themes\Dev\Icons"
New-Item -ItemType Directory -Force $out | Out-Null
$S = 48
$fg = [System.Drawing.Color]::FromArgb(255, 210, 214, 222)
$acc = [System.Drawing.Color]::FromArgb(255, 90, 160, 240)

function New-Icon($name, [scriptblock]$draw) {
  $bmp = New-Object System.Drawing.Bitmap $S, $S
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'
  $pen = New-Object System.Drawing.Pen $fg, 3
  $pen.LineJoin = 'Round'; $pen.StartCap = 'Round'; $pen.EndCap = 'Round'
  $brush = New-Object System.Drawing.SolidBrush $fg
  $abrush = New-Object System.Drawing.SolidBrush $acc
  & $draw $g $pen $brush $abrush
  $bmp.Save((Join-Path $out "$name.png"), [System.Drawing.Imaging.ImageFormat]::Png)
  $g.Dispose(); $bmp.Dispose()
}
function P([int[]]$c) { $a = New-Object 'System.Drawing.Point[]' ($c.Count / 2); for ($i = 0; $i -lt $a.Length; $i++) { $a[$i] = [System.Drawing.Point]::new($c[2*$i], $c[2*$i+1]) }; ,$a }
function Text($g, $brush, $t, $size) {
  $f = New-Object System.Drawing.Font 'Segoe UI', $size, ([System.Drawing.FontStyle]::Bold), ([System.Drawing.GraphicsUnit]::Pixel)
  $sf = New-Object System.Drawing.StringFormat; $sf.Alignment = 'Center'; $sf.LineAlignment = 'Center'
  $g.DrawString($t, $f, $brush, (New-Object System.Drawing.RectangleF 0, 0, $S, $S), $sf)
}

New-Icon app      { param($g,$p,$b,$a) $g.DrawRectangle($p, 8, 10, 32, 28); $g.FillRectangle($a, 8, 10, 32, 7) }
New-Icon web      { param($g,$p,$b,$a) $g.DrawEllipse($p, 8, 8, 32, 32); $g.DrawEllipse($p, 17, 8, 14, 32); $g.DrawLine($p, 8, 24, 40, 24) }
New-Icon file     { param($g,$p,$b,$a) $g.DrawPolygon($p, (P 12,6,28,6,36,14,36,42,12,42)); $g.DrawLine($p, 17, 24, 31, 24); $g.DrawLine($p, 17, 32, 31, 32) }
New-Icon folder   { param($g,$p,$b,$a) $g.DrawPolygon($p, (P 6,14,18,14,22,18,42,18,42,38,6,38)) }
New-Icon empty    { param($g,$p,$b,$a) $p.DashStyle = 'Dash'; $p.Width = 2; $g.DrawRectangle($p, 8, 8, 32, 32); $p.DashStyle = 'Solid'; $g.DrawLine($p, 24, 18, 24, 30); $g.DrawLine($p, 18, 24, 30, 24) }
New-Icon terminal { param($g,$p,$b,$a) $g.DrawRectangle($p, 6, 10, 36, 28); $g.DrawLines($p, (P 13,18,19,24,13,30)); $g.DrawLine($p, 23, 31, 33, 31) }
New-Icon settings { param($g,$p,$b,$a) $g.DrawEllipse($p, 14, 14, 20, 20); foreach($k in 0..7){ $r=[math]::PI*$k/4; $g.DrawLine($p, [float](24+12*[math]::Cos($r)), [float](24+12*[math]::Sin($r)), [float](24+17*[math]::Cos($r)), [float](24+17*[math]::Sin($r))) } }
New-Icon media    { param($g,$p,$b,$a) $g.FillPolygon($b, (P 16,10,38,24,16,38)) }
New-Icon mail     { param($g,$p,$b,$a) $g.DrawRectangle($p, 7, 12, 34, 24); $g.DrawLines($p, (P 7,12,24,26,41,12)) }
New-Icon star     { param($g,$p,$b,$a) $pts = foreach($k in 0..9){ $r = -[math]::PI/2 + [math]::PI*$k/5; $rad = if($k%2){8}else{18}; [System.Drawing.PointF]::new([float](24+$rad*[math]::Cos($r)), [float](25+$rad*[math]::Sin($r))) }; $g.DrawPolygon($p, [System.Drawing.PointF[]]$pts) }
New-Icon code     { param($g,$p,$b,$a) $g.DrawLines($p, (P 16,14,8,24,16,34)); $g.DrawLines($p, (P 32,14,40,24,32,34)); $g.DrawLine($p, 27, 12, 21, 36) }
New-Icon image    { param($g,$p,$b,$a) $g.DrawRectangle($p, 7, 10, 34, 28); $g.DrawLines($p, (P 9,34,19,22,27,30,32,25,39,34)); $g.FillEllipse($a, 30, 14, 6, 6) }
New-Icon chat     { param($g,$p,$b,$a) $g.DrawPolygon($p, (P 7,9,41,9,41,31,20,31,12,39,12,31,7,31)) }
New-Icon game     { param($g,$p,$b,$a) $g.DrawRectangle($p, 6, 15, 36, 20); $g.DrawLine($p, 13, 25, 21, 25); $g.DrawLine($p, 17, 21, 17, 29); $g.FillEllipse($a, 30, 20, 5, 5); $g.FillEllipse($a, 34, 26, 5, 5) }
New-Icon lock     { param($g,$p,$b,$a) $g.DrawRectangle($p, 11, 22, 26, 18); $g.DrawArc($p, 16, 8, 16, 22, 180, 180) }
New-Icon sleep    { param($g,$p,$b,$a) $g.FillEllipse($b, 10, 8, 30, 30); $g.FillEllipse((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::Transparent)), 0,0,0,0); $g.CompositingMode = 'SourceCopy'; $g.FillEllipse((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(0,0,0,0))), 18, 4, 28, 28) }
New-Icon restart  { param($g,$p,$b,$a) $g.DrawArc($p, 9, 9, 30, 30, -60, 300); $g.FillPolygon($b, (P 31,4,40,14,28,16)) }
New-Icon power    { param($g,$p,$b,$a) $g.DrawArc($p, 9, 10, 30, 30, -60, 300); $g.DrawLine($p, 24, 6, 24, 22) }
New-Icon signout  { param($g,$p,$b,$a) $g.DrawLines($p, (P 26,8,10,8,10,40,26,40)); $g.DrawLine($p, 20, 24, 40, 24); $g.DrawLines($p, (P 33,17,40,24,33,31)) }
New-Icon taskmgr  { param($g,$p,$b,$a) $g.DrawRectangle($p, 7, 9, 34, 30); $g.DrawLines($p, (P 11,30,18,30,22,18,27,34,31,24,37,24)) }
New-Icon drive    { param($g,$p,$b,$a) $g.DrawRectangle($p, 6, 16, 36, 18); $g.FillEllipse($a, 33, 23, 5, 5) }
# ---- Phase D: profile, media, notifications, tasks, weather ----
New-Icon user     { param($g,$p,$b,$a) $g.DrawEllipse($p, 16, 7, 16, 16); $g.DrawArc($p, 8, 26, 32, 28, 180, 180) }
New-Icon pause    { param($g,$p,$b,$a) $g.FillRectangle($b, 14, 10, 7, 28); $g.FillRectangle($b, 27, 10, 7, 28) }
New-Icon next     { param($g,$p,$b,$a) $g.FillPolygon($b, (P 10,10,30,24,10,38)); $g.FillRectangle($b, 32, 10, 6, 28) }
New-Icon prev     { param($g,$p,$b,$a) $g.FillPolygon($b, (P 38,10,18,24,38,38)); $g.FillRectangle($b, 10, 10, 6, 28) }
New-Icon volume   { param($g,$p,$b,$a) $g.FillPolygon($b, (P 6,18,14,18,24,9,24,39,14,30,6,30)); $g.DrawArc($p, 22, 14, 12, 20, -60, 120); $g.DrawArc($p, 22, 8, 20, 32, -60, 120) }
New-Icon mute     { param($g,$p,$b,$a) $g.FillPolygon($b, (P 6,18,14,18,24,9,24,39,14,30,6,30)); $g.DrawLine($p, 30, 18, 42, 30); $g.DrawLine($p, 42, 18, 30, 30) }
New-Icon bell     { param($g,$p,$b,$a) $g.DrawPolygon($p, (P 12,34,14,20,18,12,24,10,30,12,34,20,36,34)); $g.DrawLine($p, 9, 34, 39, 34); $g.FillEllipse($b, 21, 37, 7, 7) }
New-Icon box      { param($g,$p,$b,$a) $g.DrawRectangle($p, 10, 10, 28, 28) }
New-Icon box_on   { param($g,$p,$b,$a) $g.DrawRectangle($p, 10, 10, 28, 28); $p.Color = $acc; $p.Width = 4; $g.DrawLines($p, (P 16,24,22,31,33,16)) }
New-Icon wx_clear { param($g,$p,$b,$a) $g.FillEllipse($b, 15, 15, 18, 18); foreach($k in 0..7){ $r=[math]::PI*$k/4; $g.DrawLine($p, [float](24+14*[math]::Cos($r)), [float](24+14*[math]::Sin($r)), [float](24+20*[math]::Cos($r)), [float](24+20*[math]::Sin($r))) } }
New-Icon wx_night { param($g,$p,$b,$a) $g.FillEllipse($b, 10, 8, 30, 30); $g.CompositingMode = 'SourceCopy'; $g.FillEllipse((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(0,0,0,0))), 19, 3, 28, 28) }
function Cloud($g, $p, $dy) { $g.DrawArc($p, 8, 18+$dy, 16, 16, 90, 180); $g.DrawArc($p, 16, 10+$dy, 18, 18, 180, 180); $g.DrawArc($p, 28, 18+$dy, 14, 16, 270, 180); $g.DrawLine($p, 16, 34+$dy, 35, 34+$dy) }
New-Icon wx_cloud  { param($g,$p,$b,$a) Cloud $g $p 2 }
New-Icon wx_partly { param($g,$p,$b,$a) $g.FillEllipse($b, 24, 6, 16, 16); Cloud $g $p 6 }
New-Icon wx_fog    { param($g,$p,$b,$a) foreach($y in 14,22,30,38){ $g.DrawLine($p, 8, $y, 40, $y) } }
New-Icon wx_rain   { param($g,$p,$b,$a) Cloud $g $p -4; foreach($x in 16,24,32){ $g.DrawLine($p, $x, 36, ($x-3), 44) } }
New-Icon wx_snow   { param($g,$p,$b,$a) Cloud $g $p -4; foreach($x in 16,24,32){ $g.FillEllipse($b, ($x-3), 37, 6, 6) } }
New-Icon wx_storm  { param($g,$p,$b,$a) Cloud $g $p -6; $g.FillPolygon($a, (P 25,30,17,40,23,40,19,47,31,36,25,36,29,30)) }
"icons: " + (Get-ChildItem $out -Filter *.png).Count
