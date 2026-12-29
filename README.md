# Stay Awake

A small Windows tray tool that keeps the PC awake and Teams showing Available while you are away from the keyboard. It is one PowerShell script, with nothing to install.

## How it works

- Every 20 seconds it checks how long it has been since the last real keyboard or mouse input.
- After 60 seconds of no input, it sends a zero-distance mouse movement. The cursor stays where it is, but Windows counts it as activity.
- While it is on, it also tells Windows not to sleep or turn the screen off.

Tools that only block sleep do not stop Teams going to Away, because Teams looks at the time since the last input.

## Set up

1. On GitHub, click **Code**, then **Download ZIP**, and extract it.
2. Put the extracted folder somewhere permanent, for example `tools\stay-awake` in your user folder.
3. Double-click `Install.cmd` in that folder. Windows may warn you because the file came from the internet. The file is plain text, so you can open it in Notepad and read it first.
4. Open **Stay Awake** from the Start menu.

`Install.cmd` only adds a Start menu shortcut. It needs no administrator rights. If you move the folder later, run it again.

To remove Stay Awake, quit it from the tray, then delete the shortcut and the folder.

## Use

| Action | Result |
|---|---|
| Green dot in the system tray | On |
| Grey dot | Paused, normal sleep and Away rules apply |
| Double-click the dot | Pause or resume |
| Right-click the dot | Menu with Pause and Quit |

It keeps running until you quit it or sign out of Windows. Only one copy runs at a time. Opening it again while it is running does nothing.

## Options

Add these to the end of the shortcut's Target, or use them when running the script directly.

| Option | Default | What it does |
|---|---|---|
| `-IdleSeconds 60` | 60 | How long you must be idle before it sends a movement |
| `-CheckSeconds 20` | 20 | How often it checks (minimum 5) |

Example:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\StayAwake.ps1 -IdleSeconds 120
```

## Requirements

Windows with Windows PowerShell 5.1. Built and used on Windows 11.
