@echo off
setlocal
title SpeedTune - Windows Performance and Power Optimizer
set "SELF_BAT=%~f0"

net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [INFO] Requesting Administrator privileges...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath $env:SELF_BAT -Verb RunAs"
    if %errorlevel% neq 0 (
        echo [ERROR] Administrator rights are required for power/performance changes.
        pause
    )
    exit /b
)

powershell -NoProfile -ExecutionPolicy Bypass -Command "$raw = [System.IO.File]::ReadAllText($env:SELF_BAT, [System.Text.Encoding]::ASCII); $parts = [regex]::Split($raw, '(?m)^#__PS_START__\r?$'); if ($parts.Length -lt 2) { Write-Host '[ERROR] Marker not found.'; pause; exit 1 }; Invoke-Expression $parts[1]"
exit /b

#__PS_START__
$ErrorActionPreference = "SilentlyContinue"
$Host.UI.RawUI.WindowTitle = "SpeedTune - Performance and Power Optimizer [Admin]"

function Pause-Return {
    Write-Host ""
    Write-Host "Press any key to return to menu..." -ForegroundColor DarkGray
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
}

function Show-Header {
    Clear-Host
    Write-Host "==================================================================" -ForegroundColor Magenta
    Write-Host "      SpeedTune - Performance & Power Optimizer  [ADMIN]          " -ForegroundColor Magenta
    Write-Host "==================================================================" -ForegroundColor Magenta
    Write-Host ("  Time: " + (Get-Date -Format "yyyy-MM-dd HH:mm:ss")) -ForegroundColor DarkGray
    Write-Host ""
}

function Get-BackupDir {
    $dir = Join-Path $env:LOCALAPPDATA "SpeedTune\Backups"
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
    return $dir
}

function Apply-VisualPerformancePreset {
    Write-Host "[*] Applying 'Adjust for best performance' visual preset..." -ForegroundColor Yellow
    Write-Host "    Keeping ENABLED: 'Show thumbnails instead of icons' & 'Smooth edges of screen fonts'." -ForegroundColor Cyan

    # Custom visual effects mode (3 = Custom)
    $vePath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects"
    if (-not (Test-Path $vePath)) { New-Item -Path $vePath -Force | Out-Null }
    Set-ItemProperty -Path $vePath -Name "VisualFXSetting" -Value 3 -Type DWord

    # Explorer Advanced: keep thumbnails (IconsOnly = 0), disable translucent selection/taskbar animations
    $advPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
    Set-ItemProperty -Path $advPath -Name "IconsOnly" -Value 0 -Type DWord
    Set-ItemProperty -Path $advPath -Name "TaskbarAnimations" -Value 0 -Type DWord
    Set-ItemProperty -Path $advPath -Name "ListviewAlphaSelect" -Value 0 -Type DWord
    Set-ItemProperty -Path $advPath -Name "ListviewShadow" -Value 0 -Type DWord

    # Control Panel Desktop: keep Smooth edges of screen fonts (FontSmoothing = 2)
    $deskPath = "HKCU:\Control Panel\Desktop"
    Set-ItemProperty -Path $deskPath -Name "FontSmoothing" -Value "2" -Type String
    Set-ItemProperty -Path $deskPath -Name "FontSmoothingType" -Value 2 -Type DWord
    Set-ItemProperty -Path $deskPath -Name "DragFullWindows" -Value "0" -Type String
    Set-ItemProperty -Path $deskPath -Name "MenuShowDelay" -Value "0" -Type String
    # UserPreferencesMask: disable menu/tooltip/combobox fade & shadows, keep font smoothing crisp
    [byte[]]$mask = 0x90, 0x12, 0x03, 0x80, 0x10, 0x00, 0x00, 0x00
    Set-ItemProperty -Path $deskPath -Name "UserPreferencesMask" -Value $mask -Type Binary

    # Disable window minimize/maximize animations
    $wmPath = "HKCU:\Control Panel\Desktop\WindowMetrics"
    Set-ItemProperty -Path $wmPath -Name "MinAnimate" -Value "0" -Type String

    # Disable Aero Peek / DWM thumbnails animation
    $dwmPath = "HKCU:\Software\Microsoft\Windows\DWM"
    if (-not (Test-Path $dwmPath)) { New-Item -Path $dwmPath -Force | Out-Null }
    Set-ItemProperty -Path $dwmPath -Name "EnableAeroPeek" -Value 0 -Type DWord
    Set-ItemProperty -Path $dwmPath -Name "AlwaysHibernateThumbnails" -Value 0 -Type DWord

    Write-Host "    [OK] Registry settings applied." -ForegroundColor Green
    $restart = Read-Host "Restart Explorer now to apply visual changes immediately? (Y/N)"
    if ($restart -in @("Y", "y")) {
        Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 1
        if (-not (Get-Process -Name explorer -ErrorAction SilentlyContinue)) {
            Start-Process explorer.exe
        }
        Write-Host "    [OK] Explorer restarted." -ForegroundColor Green
    }
}

function Restore-VisualDefaults {
    Write-Host "[*] Restoring default Windows visual effects (Let Windows choose)..." -ForegroundColor Yellow
    $vePath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects"
    Set-ItemProperty -Path $vePath -Name "VisualFXSetting" -Value 0 -Type DWord

    $advPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
    Set-ItemProperty -Path $advPath -Name "IconsOnly" -Value 0 -Type DWord
    Set-ItemProperty -Path $advPath -Name "TaskbarAnimations" -Value 1 -Type DWord
    Set-ItemProperty -Path $advPath -Name "ListviewAlphaSelect" -Value 1 -Type DWord
    Set-ItemProperty -Path $advPath -Name "ListviewShadow" -Value 1 -Type DWord

    $deskPath = "HKCU:\Control Panel\Desktop"
    Set-ItemProperty -Path $deskPath -Name "FontSmoothing" -Value "2" -Type String
    Set-ItemProperty -Path $deskPath -Name "DragFullWindows" -Value "1" -Type String
    Set-ItemProperty -Path $deskPath -Name "MenuShowDelay" -Value "400" -Type String
    [byte[]]$mask = 0x9E, 0x1E, 0x07, 0x80, 0x12, 0x00, 0x00, 0x00
    Set-ItemProperty -Path $deskPath -Name "UserPreferencesMask" -Value $mask -Type Binary

    $wmPath = "HKCU:\Control Panel\Desktop\WindowMetrics"
    Set-ItemProperty -Path $wmPath -Name "MinAnimate" -Value "1" -Type String

    $dwmPath = "HKCU:\Software\Microsoft\Windows\DWM"
    Set-ItemProperty -Path $dwmPath -Name "EnableAeroPeek" -Value 1 -Type DWord

    Write-Host "    [OK] Default visuals restored. Sign out or restart Explorer to refresh fully." -ForegroundColor Green
}

function Action-PowerAndHibernate {
    Show-Header
    Write-Host "--- [1] HIBERNATE, SLEEP & POWER PLAN MANAGER ---" -ForegroundColor White
    Write-Host ""
    Write-Host "[Current Sleep States]" -ForegroundColor Yellow
    powercfg /a | ForEach-Object { if ($_ -match "\S") { Write-Host "  $_" -ForegroundColor Gray } }
    Write-Host ""
    Write-Host "[Active Power Plan]" -ForegroundColor Yellow
    Write-Host ("  " + (powercfg /getactivescheme)) -ForegroundColor Cyan
    Write-Host ""
    Write-Host "  [1] Enable Hibernate (powercfg /hibernate on)"
    Write-Host "  [2] Disable Hibernate (frees hiberfil.sys disk space)"
    Write-Host "  [3] Enable Hibernate option in Start Menu Power button"
    Write-Host "  [4] Switch Power Plan: High Performance"
    Write-Host "  [5] Switch Power Plan: Balanced"
    Write-Host "  [6] Put PC to Sleep now"
    Write-Host "  [7] Put PC to Hibernate now"
    Write-Host "  [0] Back"
    Write-Host ""
    $ans = (Read-Host "Select (0-7)").Trim()
    switch ($ans) {
        "1" {
            powercfg /hibernate on
            Write-Host "[OK] Hibernate enabled." -ForegroundColor Green
        }
        "2" {
            powercfg /hibernate off
            Write-Host "[OK] Hibernate disabled (hiberfil.sys removed)." -ForegroundColor Green
        }
        "3" {
            powercfg /hibernate on
            $fly = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\FlyoutMenuSettings"
            if (-not (Test-Path $fly)) { New-Item -Path $fly -Force | Out-Null }
            Set-ItemProperty -Path $fly -Name "ShowHibernateOption" -Value 1 -Type DWord
            Set-ItemProperty -Path $fly -Name "ShowSleepOption" -Value 1 -Type DWord
            Write-Host "[OK] Hibernate and Sleep options enabled in Power menu." -ForegroundColor Green
        }
        "4" {
            powercfg /setactive SCHEME_MIN
            Write-Host "[OK] Switched to High Performance plan." -ForegroundColor Green
        }
        "5" {
            powercfg /setactive SCHEME_BALANCED
            Write-Host "[OK] Switched to Balanced plan." -ForegroundColor Green
        }
        "6" {
            Write-Host "[*] Entering Sleep mode..." -ForegroundColor Yellow
            Add-Type -AssemblyName System.Windows.Forms
            [System.Windows.Forms.Application]::SetSuspendState("Suspend", $false, $false) | Out-Null
        }
        "7" {
            Write-Host "[*] Entering Hibernate mode..." -ForegroundColor Yellow
            shutdown /h
        }
    }
    Pause-Return
}

function Action-VisualPerformance {
    Show-Header
    Write-Host "--- [2] VISUAL EFFECTS: BEST PERFORMANCE (+ THUMBNAILS & SMOOTH FONTS) ---" -ForegroundColor White
    Write-Host ""
    Write-Host "  [1] Apply Low-Resource Speed Preset" -ForegroundColor Green
    Write-Host "      (Best Performance + Keep Thumbnails + Keep Smooth Screen Fonts)"
    Write-Host "  [2] Restore Windows Default Visual Effects" -ForegroundColor Cyan
    Write-Host "  [0] Back"
    Write-Host ""
    $ans = (Read-Host "Select (0-2)").Trim()
    if ($ans -eq "1") { Apply-VisualPerformancePreset }
    elseif ($ans -eq "2") { Restore-VisualDefaults }
    Pause-Return
}

function Get-StartupItems {
    $items = @()
    $regKeys = @(
        "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run",
        "HKLM:\Software\Microsoft\Windows\CurrentVersion\Run",
        "HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Run"
    )
    foreach ($rk in $regKeys) {
        if (Test-Path $rk) {
            $props = (Get-ItemProperty -Path $rk).PSObject.Properties | Where-Object { $_.Name -notmatch "^PS" }
            foreach ($p in $props) {
                $items += [pscustomobject]@{
                    Type  = "Registry"
                    Scope = $rk
                    Name  = $p.Name
                    Value = [string]$p.Value
                }
            }
        }
    }
    return $items
}

function Action-StartupManager {
    Show-Header
    Write-Host "--- [3] STARTUP APPS AUDIT, BACKUP & DISABLE ---" -ForegroundColor White
    Write-Host ""
    $items = @(Get-StartupItems)
    if ($items.Count -eq 0) {
        Write-Host "[OK] No Registry Run startup entries found." -ForegroundColor Green
    } else {
        for ($i = 0; $i -lt $items.Count; $i++) {
            $it = $items[$i]
            Write-Host ("  [{0}] {1,-26} ({2})" -f ($i + 1), $it.Name, $it.Scope.Split('\')[0]) -ForegroundColor White
            Write-Host ("       {0}" -f $it.Value) -ForegroundColor DarkGray
        }
    }
    Write-Host ""
    Write-Host "  [A] Backup & Disable ALL listed startup entries" -ForegroundColor Yellow
    Write-Host "  [S] Backup & Disable a SINGLE entry by number"
    Write-Host "  [R] Restore latest startup backup" -ForegroundColor Cyan
    Write-Host "  [0] Back"
    Write-Host ""
    $cmd = (Read-Host "Select (A/S/R/0)").Trim().ToUpper()

    $bkDir = Get-BackupDir
    $bkFile = Join-Path $bkDir "startup-backup.json"

    if ($cmd -eq "A" -and $items.Count -gt 0) {
        $confirm = Read-Host "Disable ALL $($items.Count) startup entries (backup saved first)? (Y/N)"
        if ($confirm -in @("Y", "y")) {
            $items | ConvertTo-Json -Depth 4 | Set-Content -Path $bkFile -Encoding ASCII
            foreach ($it in $items) {
                Remove-ItemProperty -Path $it.Scope -Name $it.Name -ErrorAction SilentlyContinue
                Write-Host "  [DISABLED] $($it.Name)" -ForegroundColor Green
            }
            Write-Host "[SUCCESS] Backup saved to: $bkFile" -ForegroundColor Cyan
        }
    } elseif ($cmd -eq "S" -and $items.Count -gt 0) {
        $num = (Read-Host "Enter entry number to disable").Trim()
        if ($num -match '^\d+$') {
            $idx = [int]$num - 1
            if ($idx -ge 0 -and $idx -lt $items.Count) {
                $target = $items[$idx]
                $existing = @()
                if (Test-Path $bkFile) { $existing = @(Get-Content $bkFile -Raw | ConvertFrom-Json) }
                $existing += $target
                $existing | ConvertTo-Json -Depth 4 | Set-Content -Path $bkFile -Encoding ASCII
                Remove-ItemProperty -Path $target.Scope -Name $target.Name -ErrorAction SilentlyContinue
                Write-Host "[SUCCESS] Disabled '$($target.Name)' (backed up)." -ForegroundColor Green
            }
        }
    } elseif ($cmd -eq "R") {
        if (-not (Test-Path $bkFile)) {
            Write-Host "[WARN] No backup file found at $bkFile" -ForegroundColor Yellow
        } else {
            $saved = @(Get-Content $bkFile -Raw | ConvertFrom-Json)
            foreach ($s in $saved) {
                Set-ItemProperty -Path $s.Scope -Name $s.Name -Value $s.Value -Type String -ErrorAction SilentlyContinue
                Write-Host "  [RESTORED] $($s.Name)" -ForegroundColor Green
            }
            Write-Host "[SUCCESS] Startup entries restored from backup." -ForegroundColor Cyan
        }
    }
    Pause-Return
}

function Action-QuickBoost {
    Show-Header
    Write-Host "--- [4] ONE-CLICK LOW-RESOURCE SPEED BOOST ---" -ForegroundColor White
    Write-Host ""
    $osBefore = Get-CimInstance Win32_OperatingSystem
    $freeBeforeMB = [Math]::Round(($osBefore.FreePhysicalMemory * 1KB) / 1MB, 0)
    Write-Host ("  Free RAM Before: {0:N0} MB" -f $freeBeforeMB) -ForegroundColor Gray

    Write-Host "[*] Clearing user temp files..." -ForegroundColor Yellow
    Get-ChildItem -Path $env:TEMP -Force -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue

    Write-Host "[*] Applying best-performance visuals (keeping Thumbnails + Smooth Fonts)..." -ForegroundColor Yellow
    Apply-VisualPerformancePreset

    Write-Host "[*] Flushing DNS resolver cache..." -ForegroundColor Yellow
    ipconfig /flushdns | Out-Null

    $osAfter = Get-CimInstance Win32_OperatingSystem
    $freeAfterMB = [Math]::Round(($osAfter.FreePhysicalMemory * 1KB) / 1MB, 0)
    Write-Host ""
    Write-Host ("  Free RAM After : {0:N0} MB" -f $freeAfterMB) -ForegroundColor Green
    Write-Host "[SUCCESS] Speed boost completed." -ForegroundColor Green
    Pause-Return
}

function Action-SystemStatus {
    Show-Header
    Write-Host "--- [5] LIVE RAM / CPU / POWER STATUS ---" -ForegroundColor White
    Write-Host ""
    $os = Get-CimInstance Win32_OperatingSystem
    $cs = Get-CimInstance Win32_ComputerSystem
    $totalGB = [Math]::Round($cs.TotalPhysicalMemory / 1GB, 2)
    $freeGB  = [Math]::Round(($os.FreePhysicalMemory * 1KB) / 1GB, 2)
    $usedGB  = [Math]::Round($totalGB - $freeGB, 2)
    $cpuLoad = (Get-CimInstance Win32_Processor | Measure-Object -Property LoadPercentage -Average).Average

    Write-Host ("  CPU Load     : {0:N0}%" -f $cpuLoad) -ForegroundColor Cyan
    Write-Host ("  RAM Used     : {0} GB / {1} GB ({2} GB free)" -f $usedGB, $totalGB, $freeGB) -ForegroundColor Green
    Write-Host ("  Power Scheme : " + (powercfg /getactivescheme)) -ForegroundColor Yellow
    Write-Host ""
    Write-Host "  Top 10 Memory-Consuming Processes:" -ForegroundColor White
    Get-Process | Sort-Object WorkingSet64 -Descending | Select-Object -First 10 Name, Id, @{N="RAM(MB)";E={[Math]::Round($_.WorkingSet64/1MB,1)}} | Format-Table -AutoSize
    Pause-Return
}

function Action-CreateShortcut {
    Show-Header
    Write-Host "--- [6] CREATE DESKTOP SHORTCUT WITH SPEEDTUNE ICON ---" -ForegroundColor White
    Write-Host ""
    $scriptPath = $env:SELF_BAT
    $scriptDir = Split-Path -Parent $scriptPath
    $iconPath = Join-Path $scriptDir "assets\icon.ico"
    $shortcutPath = Join-Path ([Environment]::GetFolderPath("Desktop")) "SpeedTune.lnk"

    $wsh = New-Object -ComObject WScript.Shell
    $sc = $wsh.CreateShortcut($shortcutPath)
    $sc.TargetPath = $scriptPath
    $sc.WorkingDirectory = $scriptDir
    $sc.Description = "SpeedTune - Performance and Power Optimizer"
    if (Test-Path $iconPath) { $sc.IconLocation = "$iconPath,0" }
    $sc.Save()

    $bytes = [System.IO.File]::ReadAllBytes($shortcutPath)
    $bytes[0x15] = $bytes[0x15] -bor 0x20
    [System.IO.File]::WriteAllBytes($shortcutPath, $bytes)

    Write-Host "[SUCCESS] Desktop shortcut created: $shortcutPath" -ForegroundColor Green
    Pause-Return
}

while ($true) {
    Show-Header
    Write-Host "  [1] Hibernate, Sleep & Power Plan Manager" -ForegroundColor Cyan
    Write-Host "  [2] Visual Effects: Best Performance (+ Thumbnails & Smooth Fonts)" -ForegroundColor Green
    Write-Host "  [3] Startup Apps Audit, Backup & Disable ALL / Selected" -ForegroundColor Yellow
    Write-Host "  [4] One-Click Low-Resource Speed Boost"
    Write-Host "  [5] Live RAM / CPU / Power Status & Top Processes"
    Write-Host "  [6] Create Desktop Shortcut with SpeedTune Icon"
    Write-Host "  [0] Exit" -ForegroundColor DarkGray
    Write-Host ""
    Write-Host "==================================================================" -ForegroundColor Magenta
    $choice = (Read-Host "Select an option (0-6)").Trim()
    switch ($choice) {
        "1" { Action-PowerAndHibernate }
        "2" { Action-VisualPerformance }
        "3" { Action-StartupManager }
        "4" { Action-QuickBoost }
        "5" { Action-SystemStatus }
        "6" { Action-CreateShortcut }
        "0" { Write-Host "Bye." -ForegroundColor Gray; exit 0 }
        default { Write-Host "[WARN] Invalid selection: '$choice'" -ForegroundColor Red; Start-Sleep -Seconds 1 }
    }
}
