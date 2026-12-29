<#
Stay Awake
Keeps this PC awake and Teams showing Available while you are away from the keyboard.

How it works
- Every 20 seconds it checks how long it has been since your last real keyboard or mouse input.
- Once that passes 60 seconds, it sends a zero-distance mouse nudge. The cursor does not move,
  but Windows (and so Teams) counts it as activity. While you are working it does nothing.
- While it is on, it also tells Windows not to sleep or turn the screen off.
- A green dot in the system tray shows it is on. Double-click it to pause or resume,
  right-click it to pause or quit. Grey dot = paused.
- It keeps running until you quit it.

Options
  -IdleSeconds 60   how long you must be idle before it nudges
#>
param(
    [int]$IdleSeconds = 60,
    [int]$CheckSeconds = 20
)

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

if (-not ('StayAwakeNative' -as [type])) {
    Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class StayAwakeNative {
    [StructLayout(LayoutKind.Sequential)]
    struct LASTINPUTINFO { public uint cbSize; public uint dwTime; }
    [DllImport("user32.dll")] static extern bool GetLastInputInfo(ref LASTINPUTINFO plii);
    [DllImport("user32.dll")] static extern void mouse_event(uint dwFlags, int dx, int dy, uint dwData, UIntPtr dwExtraInfo);
    [DllImport("kernel32.dll")] static extern uint SetThreadExecutionState(uint esFlags);

    public static double IdleSeconds() {
        LASTINPUTINFO lii = new LASTINPUTINFO();
        lii.cbSize = (uint)Marshal.SizeOf(lii);
        GetLastInputInfo(ref lii);
        return unchecked((uint)Environment.TickCount - lii.dwTime) / 1000.0;
    }
    // MOUSEEVENTF_MOVE with zero distance: counts as input, cursor stays put
    public static void Nudge() { mouse_event(0x0001, 0, 0, 0, UIntPtr.Zero); }
    // ES_CONTINUOUS | ES_SYSTEM_REQUIRED | ES_DISPLAY_REQUIRED
    public static void KeepAwake() { SetThreadExecutionState(0x80000003); }
    // ES_CONTINUOUS alone: back to normal power rules
    public static void Release() { SetThreadExecutionState(0x80000000); }
}
'@
}

# One copy at a time
$createdNew = $false
$mutex = New-Object System.Threading.Mutex($true, 'Local\StayAwakeTray', [ref]$createdNew)
if (-not $createdNew) { exit }

function New-DotIcon([System.Drawing.Color]$color) {
    $bmp = New-Object System.Drawing.Bitmap 32, 32
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.Clear([System.Drawing.Color]::Transparent)
    $brush = New-Object System.Drawing.SolidBrush $color
    $g.FillEllipse($brush, 3, 3, 26, 26)
    $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::White), 3
    $g.DrawEllipse($pen, 3, 3, 26, 26)
    $g.Dispose(); $brush.Dispose(); $pen.Dispose()
    [System.Drawing.Icon]::FromHandle($bmp.GetHicon())
}
$iconOn  = New-DotIcon ([System.Drawing.Color]::FromArgb(0x6B, 0xB7, 0x00))
$iconOff = New-DotIcon ([System.Drawing.Color]::FromArgb(0x9E, 0x9E, 0x9E))

$tray = New-Object System.Windows.Forms.NotifyIcon
$menu = New-Object System.Windows.Forms.ContextMenuStrip
$statusItem = $menu.Items.Add('')
$statusItem.Enabled = $false
[void]$menu.Items.Add((New-Object System.Windows.Forms.ToolStripSeparator))
$pauseItem = $menu.Items.Add('Pause')
$quitItem  = $menu.Items.Add('Quit')
$tray.ContextMenuStrip = $menu

$script:paused = $false

function Update-Ui {
    if ($script:paused) {
        [StayAwakeNative]::Release()
        $tray.Icon = $iconOff
        $tray.Text = 'Stay Awake: paused'
        $statusItem.Text = 'Paused (normal sleep and Away rules)'
        $pauseItem.Text = 'Resume'
    } else {
        [StayAwakeNative]::KeepAwake()
        $tray.Icon = $iconOn
        $tray.Text = 'Stay Awake: On'
        $statusItem.Text = 'On, keeping Teams Available'
        $pauseItem.Text = 'Pause'
    }
}

function Switch-Pause {
    $script:paused = -not $script:paused
    Update-Ui
}

function Stop-StayAwake {
    $timer.Stop()
    [StayAwakeNative]::Release()
    $tray.Visible = $false
    $tray.Dispose()
    [System.Windows.Forms.Application]::Exit()
}

$timer = New-Object System.Windows.Forms.Timer
$timer.Interval = [Math]::Max(5, $CheckSeconds) * 1000
$timer.Add_Tick({
    try {
        if ($script:paused) { return }
        if ([StayAwakeNative]::IdleSeconds() -ge $IdleSeconds) { [StayAwakeNative]::Nudge() }
    } catch { }
})

$pauseItem.Add_Click({ Switch-Pause })
$quitItem.Add_Click({ Stop-StayAwake })
$tray.Add_MouseDoubleClick({ Switch-Pause })

Update-Ui
$tray.Visible = $true
$tray.ShowBalloonTip(3000, 'Stay Awake is on', 'Green dot in the tray. Double-click to pause, right-click to quit.', [System.Windows.Forms.ToolTipIcon]::Info)
$timer.Start()
[System.Windows.Forms.Application]::Run()

[StayAwakeNative]::Release()
$mutex.ReleaseMutex()
