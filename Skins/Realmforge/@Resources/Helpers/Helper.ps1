<#
  Realmforge on-demand helper.

  Runs only when the user triggers an action (browse, extract icon, detect
  hardware, sleep, media) and exits immediately; nothing stays resident.
  Started hidden by a RunCommand measure. Output goes to stdout as UTF-8
  and is read by Scripts\Realmforge.lua in the measure's FinishAction.

  Why it exists: Rainmeter has no native file/folder/save dialog, no icon
  extraction for arbitrary executables, no way to enumerate drives or
  display adapters, no access to the Windows media session (track details
  from any app), and no way to request sleep without the rundll32
  hibernate side effect. PowerShell 5.1 and .NET Framework ship with
  Windows 10/11, so there is nothing extra to install or redistribute.

  Modes:
    open    -Filter "<WinForms filter>" -Title "<title>" -Start "<dir>"
    folder  -Title "<title>"
    save    -Filter ... -Title ... -Name "<default file name>"
    icon    -Source "<file>" -Out "<png path>"
    avatar  -Title ... -Out "<png path>"       pick an image, save a 128 px square copy
    wallpapers -Out "<thumbnail folder>"       pick images, write 320x180 thumbnails
    drives
    gpu
    media   -Out "<art png path>"               current media session (any app)
    thumb   -Source "<image>" -Out "<png path>"   320x180 thumbnail
    sleep
    workarea -Name query|restore|reapply -Start "<Skins folder>" [-Source "x,y,w,h=l,t,r,b;..."]
            query: each monitor's screen rectangle and the Windows taskbar
            reservation on it, plus every visible Realmforge skin window.
            restore: also resets every monitor's work area to the Windows
            default (screen minus taskbar), then reports as query.
            reapply: sets the work area of each monitor named in -Source
            to screen minus taskbar minus the given margins, quietly (no
            broadcast), tells Rainmeter, and reports as query plus "A:<n>".
  Output: one line. A result, "~cancel" when the user cancelled, or
  "~error <message>". Empty output means PowerShell itself did not run
  (for example, blocked by policy); the caller reports that separately.
#>
param(
  [Parameter(Mandatory)][string]$Mode,
  [string]$Filter = 'All files|*.*',
  [string]$Title = 'Realmforge',
  [string]$Start = '',
  [string]$Name = '',
  [string]$Source = '',
  [string]$Out = ''
)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8

# Invisible topmost owner so dialogs appear in front of the desktop.
function New-Owner {
  $f = New-Object System.Windows.Forms.Form
  $f.TopMost = $true; $f.ShowInTaskbar = $false; $f.Opacity = 0
  $f.StartPosition = 'CenterScreen'; $f.Size = New-Object System.Drawing.Size 1, 1
  $f.Show(); $f.Activate(); return $f
}

function Pick-Files([string]$filter, [string]$title, [bool]$multi) {
  $d = New-Object System.Windows.Forms.OpenFileDialog
  $d.Filter = $filter; $d.Title = $title; $d.DereferenceLinks = $false; $d.Multiselect = $multi
  if ($Start -and (Test-Path -LiteralPath $Start)) { $d.InitialDirectory = $Start }
  $o = New-Owner
  $ok = $d.ShowDialog($o) -eq 'OK'
  $o.Close()
  # The leading comma keeps a one-item array an array: without it PowerShell
  # unrolls it to a string and the caller's $r[0] is just its first
  # character ("C" for C:\...).
  if ($ok) { return ,$d.FileNames } else { return $null }
}

# Scale and centre-crop an image to w x h and save it as PNG.
function Save-Thumb([string]$src, [string]$dst, [int]$w, [int]$h) {
  $img = [System.Drawing.Image]::FromFile($src)
  try {
    $scale = [Math]::Max($w / $img.Width, $h / $img.Height)
    $sw = [int]($w / $scale); $sh = [int]($h / $scale)
    $sx = [int](($img.Width - $sw) / 2); $sy = [int](($img.Height - $sh) / 2)
    $bmp = New-Object System.Drawing.Bitmap $w, $h
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.InterpolationMode = 'HighQualityBicubic'
    $g.DrawImage($img, (New-Object System.Drawing.Rectangle 0, 0, $w, $h), $sx, $sy, $sw, $sh, [System.Drawing.GraphicsUnit]::Pixel)
    $bmp.Save($dst, [System.Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose(); $bmp.Dispose()
  } finally { $img.Dispose() }
}

# Desktop work area (Scripts\WorkArea.lua). Rainmeter applies and undoes
# DesktopWorkArea itself; this measures the taskbar, re-applies a lost
# reservation for the keeper (WorkAreaKeeper.lua) and, for Restore,
# returns the work area to the Windows default without restarting Rainmeter.
# Physical pixels, like Rainmeter (per-monitor DPI aware).
# Output: M:l,t,r,b:tbL,tbT,tbR,tbB;... then S:<config>:l,t,r,b;...
$workAreaCode = @"
using System; using System.Text; using System.Collections.Generic; using System.Runtime.InteropServices;
public static class RFWorkArea {
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L, T, R, B; }
  [StructLayout(LayoutKind.Sequential)] struct MONITORINFO { public int cb; public RECT rcMonitor, rcWork; public int dwFlags; }
  [StructLayout(LayoutKind.Sequential)] struct APPBARDATA { public int cbSize; public IntPtr hWnd; public int msg, edge; public RECT rc; public IntPtr lParam; }
  delegate bool MonProc(IntPtr h, IntPtr dc, ref RECT r, IntPtr p);
  delegate bool WinProc(IntPtr h, IntPtr p);
  [DllImport("user32.dll")] static extern bool EnumDisplayMonitors(IntPtr dc, IntPtr clip, MonProc f, IntPtr p);
  [DllImport("user32.dll")] static extern bool GetMonitorInfo(IntPtr h, ref MONITORINFO mi);
  [DllImport("user32.dll")] static extern bool EnumWindows(WinProc f, IntPtr p);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetClassName(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] static extern bool SystemParametersInfo(int a, int b, ref RECT r, int f);
  [DllImport("user32.dll")] static extern bool SetProcessDpiAwarenessContext(IntPtr v);
  [DllImport("user32.dll")] static extern bool SetProcessDPIAware();
  [DllImport("shell32.dll")] static extern IntPtr SHAppBarMessage(int msg, ref APPBARDATA d);
  static string R(RECT r) { return r.L + "," + r.T + "," + r.R + "," + r.B; }

  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern IntPtr FindWindow(string c, string n);
  [DllImport("user32.dll")] static extern IntPtr SendMessageTimeout(IntPtr h, int m, IntPtr w, IntPtr l, int f, int t, out IntPtr r);
  [DllImport("user32.dll")] static extern bool IsZoomed(IntPtr h);
  [DllImport("user32.dll")] static extern int GetWindowLong(IntPtr h, int i);
  [DllImport("user32.dll")] static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int cx, int cy, int f);
  [DllImport("dwmapi.dll")] static extern int DwmGetWindowAttribute(IntPtr h, int a, out int v, int s);

  // spec (reapply only): "x,y,w,h=l,t,r,b;..." user margins per monitor
  // rectangle. Set without SPIF_SENDCHANGE, like Rainmeter: a broadcast
  // makes Explorer recompute and reset the work area. Only Rainmeter is told,
  // so its #WORKAREA# variables (and Realmforge's keeper) see the change.
  // Without the broadcast Windows does not re-fit maximized windows either,
  // so windows that were maximized to the old work area (normal windows with
  // a title bar; never borderless or fullscreen ones) are moved to the new one.
  public static string Run(bool restore, string skinsPath, string spec) {
    try { if (!SetProcessDpiAwarenessContext(new IntPtr(-4))) SetProcessDPIAware(); } catch { SetProcessDPIAware(); }
    var mons = new List<RECT>(); var works = new List<RECT>();
    EnumDisplayMonitors(IntPtr.Zero, IntPtr.Zero, (IntPtr h, IntPtr dc, ref RECT r, IntPtr p) => {
      var mi = new MONITORINFO(); mi.cb = Marshal.SizeOf(mi);
      if (GetMonitorInfo(h, ref mi)) { mons.Add(mi.rcMonitor); works.Add(mi.rcWork); }
      return true; }, IntPtr.Zero);
    var abd = new APPBARDATA(); abd.cbSize = Marshal.SizeOf(abd);
    bool autoHide = ((long)SHAppBarMessage(4, ref abd) & 1) != 0;   // ABM_GETSTATE, ABS_AUTOHIDE
    var bars = new List<RECT>(); var skins = new List<string>();
    var maxed = new List<KeyValuePair<IntPtr, RECT>>();
    string root = (skinsPath ?? "").TrimEnd('\\') + "\\";
    EnumWindows((h, p) => {
      if (!IsWindowVisible(h)) return true;
      var c = new StringBuilder(64); GetClassName(h, c, 64); string cls = c.ToString();
      RECT r; GetWindowRect(h, out r);
      int cloaked;
      if (cls == "Shell_TrayWnd" || cls == "Shell_SecondaryTrayWnd") bars.Add(r);
      else if (IsZoomed(h) && (GetWindowLong(h, -16) & 0xC00000) == 0xC00000 &&   // GWL_STYLE, WS_CAPTION
               !(DwmGetWindowAttribute(h, 14, out cloaked, 4) == 0 && cloaked != 0))  // DWMWA_CLOAKED
        maxed.Add(new KeyValuePair<IntPtr, RECT>(h, r));
      else if (cls == "RainmeterMeterWindow") {
        var t = new StringBuilder(1024); GetWindowText(h, t, 1024); string path = t.ToString();
        if (path.StartsWith(root + "Realmforge\\", StringComparison.OrdinalIgnoreCase)) {
          string cfg = path.Substring(root.Length); int cut = cfg.LastIndexOf('\\');
          if (cut > 0) skins.Add("S:" + cfg.Substring(0, cut) + ":" + R(r));
        }
      }
      return true; }, IntPtr.Zero);
    var want = new Dictionary<string, int[]>();
    foreach (string part in (spec ?? "").Split(';')) {
      string[] kv = part.Split('=');
      if (kv.Length != 2) continue;
      string[] v = kv[1].Split(',');
      if (v.Length == 4) want[kv[0]] = new int[] { int.Parse(v[0]), int.Parse(v[1]), int.Parse(v[2]), int.Parse(v[3]) };
    }
    int set = 0, fitted = 0;
    var outp = new List<string>();
    for (int i = 0; i < mons.Count; i++) {
      RECT m = mons[i], ow = works[i];
      int[] ins = new int[4];   // left, top, right, bottom
      if (!autoHide) foreach (RECT b in bars) {
        int l = Math.Max(m.L, b.L), t = Math.Max(m.T, b.T), r = Math.Min(m.R, b.R), bt = Math.Min(m.B, b.B);
        if (r <= l || bt <= t) continue;
        if (r - l >= bt - t) { if ((t + bt) / 2 < (m.T + m.B) / 2) ins[1] = Math.Max(ins[1], bt - m.T); else ins[3] = Math.Max(ins[3], m.B - t); }
        else { if ((l + r) / 2 < (m.L + m.R) / 2) ins[0] = Math.Max(ins[0], r - m.L); else ins[2] = Math.Max(ins[2], m.R - l); }
      }
      if (restore) {
        RECT w; w.L = m.L + ins[0]; w.T = m.T + ins[1]; w.R = m.R - ins[2]; w.B = m.B - ins[3];
        if (!SystemParametersInfo(0x2F, 0, ref w, 2)) return "~error Windows refused the work area change";  // SPI_SETWORKAREA, SPIF_SENDCHANGE
      }
      int[] mg;
      if (want.TryGetValue(m.L + "," + m.T + "," + (m.R - m.L) + "," + (m.B - m.T), out mg)) {
        RECT w; w.L = m.L + ins[0] + mg[0]; w.T = m.T + ins[1] + mg[1]; w.R = m.R - ins[2] - mg[2]; w.B = m.B - ins[3] - mg[3];
        if (w.R - w.L >= 200 && w.B - w.T >= 200 && SystemParametersInfo(0x2F, 0, ref w, 0)) {
          set++;
          foreach (var kv in maxed) {
            RECT r = kv.Value;
            int cx = (r.L + r.R) / 2, cy = (r.T + r.B) / 2;
            if (cx < m.L || cx >= m.R || cy < m.T || cy >= m.B) continue;
            // Fitted to the work area being replaced, or to the Windows
            // default (windows maximized before the reservation was applied).
            RECT d; d.L = m.L + ins[0]; d.T = m.T + ins[1]; d.R = m.R - ins[2]; d.B = m.B - ins[3];
            RECT o = ow;
            if (!(Math.Abs(r.L - o.L) <= 32 && Math.Abs(r.T - o.T) <= 32 && Math.Abs(r.R - o.R) <= 32 && Math.Abs(r.B - o.B) <= 32)) o = d;
            int dl = r.L - o.L, dt = r.T - o.T, dr = r.R - o.R, db = r.B - o.B;
            if (Math.Abs(dl) > 32 || Math.Abs(dt) > 32 || Math.Abs(dr) > 32 || Math.Abs(db) > 32) continue;
            if (SetWindowPos(kv.Key, IntPtr.Zero, w.L + dl, w.T + dt, (w.R + dr) - (w.L + dl), (w.B + db) - (w.T + dt), 0x214)) fitted++;  // NOZORDER|NOACTIVATE|NOOWNERZORDER
          }
        }
      }
      outp.Add("M:" + R(m) + ":" + ins[0] + "," + ins[1] + "," + ins[2] + "," + ins[3]);
    }
    if (set > 0) {
      IntPtr res; IntPtr rm = FindWindow("RainmeterSystem", "System");
      if (rm != IntPtr.Zero) SendMessageTimeout(rm, 0x1A, new IntPtr(0x2F), IntPtr.Zero, 2, 1000, out res);  // WM_SETTINGCHANGE, SMTO_ABORTIFHUNG
      outp.Add("A:" + set); outp.Add("F:" + fitted);
    }
    outp.AddRange(skins);
    return string.Join(";", outp);
  }
}
"@
$imageFilter = 'Images|*.png;*.jpg;*.jpeg;*.bmp;*.gif|All files|*.*'

try {
  Add-Type -AssemblyName System.Windows.Forms, System.Drawing
  switch ($Mode) {
    'open' {
      $r = Pick-Files $Filter $Title $false
      if ($r) { $r[0] } else { '~cancel' }
    }
    'folder' {
      $d = New-Object System.Windows.Forms.FolderBrowserDialog
      $d.Description = $Title; $d.ShowNewFolderButton = $true
      $o = New-Owner
      if ($d.ShowDialog($o) -eq 'OK') { $d.SelectedPath } else { '~cancel' }
      $o.Close()
    }
    'save' {
      $d = New-Object System.Windows.Forms.SaveFileDialog
      $d.Filter = $Filter; $d.Title = $Title; $d.FileName = $Name; $d.OverwritePrompt = $true
      $o = New-Owner
      if ($d.ShowDialog($o) -eq 'OK') { $d.FileName } else { '~cancel' }
      $o.Close()
    }
    'icon' {
      # Associated icon of an exe, file or shortcut, saved as PNG.
      # Bare names such as notepad.exe are resolved through PATH.
      if (-not (Test-Path -LiteralPath $Source -PathType Leaf)) {
        $cmd = Get-Command $Source -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $cmd) { '~error No icon found for this target'; return }
        $Source = $cmd.Source
      }
      $ico = [System.Drawing.Icon]::ExtractAssociatedIcon($Source)
      if ($ico) { $bmp = $ico.ToBitmap(); $bmp.Save($Out, [System.Drawing.Imaging.ImageFormat]::Png); $Out }
      else { '~error No icon found for this target' }
    }
    'avatar' {
      $r = Pick-Files $imageFilter $Title $false
      if (-not $r) { '~cancel'; return }
      Save-Thumb $r[0] $Out 128 128
      $Out
    }
    'wallpapers' {
      # Output: path*thumbnail|path*thumbnail...
      $r = Pick-Files $imageFilter $Title $true
      if (-not $r) { '~cancel'; return }
      $stamp = [DateTime]::Now.ToString('yyyyMMddHHmmss')
      $n = 0
      ($r | ForEach-Object {
        $n++
        $thumb = Join-Path $Out ("thumb_{0}_{1}.png" -f $stamp, $n)
        Save-Thumb $_ $thumb 320 180
        '{0}*{1}' -f $_, $thumb
      }) -join '|'
    }
    'thumb' {
      Save-Thumb $Source $Out 320 180
      $Out
    }
    'drives' {
      ([IO.DriveInfo]::GetDrives() | Where-Object { $_.IsReady -and $_.DriveType -in 'Fixed', 'Removable' } |
        ForEach-Object { $_.Name.TrimEnd('\') }) -join '|'
    }
    'gpu' {
      # name;dedicatedBytes per adapter (0 when Windows reports no size).
      $class = 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}'
      (Get-ChildItem $class -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match '^\d{4}$' } |
        ForEach-Object {
          $p = Get-ItemProperty $_.PSPath
          if ($p.DriverDesc) {
            $size = $p.'HardwareInformation.qwMemorySize'
            if ($size -is [byte[]]) { $size = [BitConverter]::ToUInt64($size, 0) }
            '{0};{1}' -f $p.DriverDesc, ([uint64]($size + 0))
          }
        }) -join '|'
    }
    'media' {
      # Windows media session (any app that reports to the system media
      # overlay). Read-only; playback keys are sent natively by the Media
      # module (MediaKey plugin). Output:
      #   status|app|title|artist|album|artPath   or  "none"
      Add-Type -AssemblyName System.Runtime.WindowsRuntime
      $asTask = [System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
        $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' } | Select-Object -First 1
      function Await($op, [Type]$t) { $task = $asTask.MakeGenericMethod($t).Invoke($null, @($op)); [void]$task.Wait(3000); $task.Result }
      [void][Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager, Windows.Media.Control, ContentType = WindowsRuntime]
      $mgr = Await ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager]::RequestAsync()) ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager])
      $s = $mgr.GetCurrentSession()
      if (-not $s) { 'none'; return }
      $p = Await ($s.TryGetMediaPropertiesAsync()) ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionMediaProperties])
      $art = ''
      if ($p.Thumbnail -and $Out) {
        try {
          # A new file name each time: Rainmeter caches images by path.
          $dir = Split-Path $Out; $base = [IO.Path]::GetFileNameWithoutExtension($Out)
          Get-ChildItem -LiteralPath $dir -Filter "$base*.png" -ErrorAction SilentlyContinue | Remove-Item -ErrorAction SilentlyContinue
          $Out = Join-Path $dir ('{0}_{1}.png' -f $base, [DateTime]::Now.ToString('HHmmssfff'))
          [void][Windows.Storage.Streams.IRandomAccessStreamWithContentType, Windows.Storage.Streams, ContentType = WindowsRuntime]
          $ras = Await ($p.Thumbnail.OpenReadAsync()) ([Windows.Storage.Streams.IRandomAccessStreamWithContentType])
          $stream = [System.IO.WindowsRuntimeStreamExtensions]::AsStreamForRead($ras)
          $img = [System.Drawing.Image]::FromStream($stream)
          $img.Save($Out, [System.Drawing.Imaging.ImageFormat]::Png); $img.Dispose(); $stream.Dispose()
          $art = $Out
        } catch { $art = '' }
      }
      $clean = { param($v) ("$v" -replace '[|\r\n]', ' ').Trim() }
      '{0}|{1}|{2}|{3}|{4}|{5}' -f $s.GetPlaybackInfo().PlaybackStatus, (& $clean $s.SourceAppUserModelId),
        (& $clean $p.Title), (& $clean $p.Artist), (& $clean $p.AlbumTitle), $art
    }
    'sleep' {
      # Suspend (not hibernate), without forcing applications closed.
      [void][System.Windows.Forms.Application]::SetSuspendState('Suspend', $false, $false)
      'ok'
    }
    'workarea' {
      Add-Type -TypeDefinition $workAreaCode
      [RFWorkArea]::Run($Name -eq 'restore', $Start, $(if ($Name -eq 'reapply') { $Source } else { '' }))
    }
    default { "~error Unknown mode $Mode" }
  }
} catch {
  '~error ' + ($_.Exception.Message -replace '[\r\n]+', ' ')
}
