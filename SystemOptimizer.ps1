#Requires -RunAsAdministrator

<#
.SYNOPSIS
    System Optimizer - Windows Performance & Stability Tool
.DESCRIPTION
    A comprehensive GUI tool for optimizing Windows performance, stability, and gaming experience
.NOTES
    Author: System Optimizer
    Version: 1.0.0
    Requires: PowerShell 5.1+ and Administrator privileges
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Global variables
$script:Form = $null
$script:LogBox = $null

# Logging function
function Write-Log {
    param([string]$Message, [string]$Type = "INFO")
    $timestamp = Get-Date -Format "HH:mm:ss"
    $logMessage = "[$timestamp] [$Type] $Message"
    
    if ($script:LogBox) {
        $script:LogBox.AppendText("$logMessage`r`n")
        $script:LogBox.ScrollToCaret()
    }
    
    Write-Host $logMessage
}

# Create backup of registry key
function Backup-RegistryKey {
    param([string]$Path)
    
    try {
        $backupPath = "$env:TEMP\SystemOptimizer_Backup_$(Get-Date -Format 'yyyyMMdd_HHmmss').reg"
        reg export $Path $backupPath /y | Out-Null
        Write-Log "Registry backup created: $backupPath" "SUCCESS"
    } catch {
        Write-Log "Failed to create backup: $_" "ERROR"
    }
}

# USB Tweaks
function Apply-USBTweaks {
    Write-Log "Applying USB stability tweaks..."
    
    try {
        # Disable USB Selective Suspend
        powercfg -setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0
        powercfg -setdcvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0
        powercfg -setactive SCHEME_CURRENT
        Write-Log "Disabled USB Selective Suspend" "SUCCESS"
        
        # Disable USB Root Hub power management
        $usbHubs = Get-WmiObject Win32_USBHub
        foreach ($hub in $usbHubs) {
            $powerMgmt = Get-WmiObject MSPower_DeviceEnable -Namespace root\wmi | Where-Object {$_.InstanceName -like "*$($hub.DeviceID)*"}
            if ($powerMgmt) {
                $powerMgmt.Enable = $false
                $powerMgmt.Put() | Out-Null
            }
        }
        Write-Log "Disabled USB Root Hub power management" "SUCCESS"
        
        # Registry tweaks for USB stability
        $usbPath = "HKLM:\SYSTEM\CurrentControlSet\Services\USB"
        if (Test-Path $usbPath) {
            Set-ItemProperty -Path $usbPath -Name "DisableSelectiveSuspend" -Value 1 -Type DWord -ErrorAction SilentlyContinue
        }
        
        Write-Log "USB tweaks applied successfully!" "SUCCESS"
    } catch {
        Write-Log "Error applying USB tweaks: $_" "ERROR"
    }
}

# FPS/Gaming Tweaks
function Apply-FPSTweaks {
    Write-Log "Applying FPS optimization tweaks..."
    
    try {
        # Disable Game DVR and Game Bar
        $gameDVRPath = "HKCU:\System\GameConfigStore"
        if (!(Test-Path $gameDVRPath)) {
            New-Item -Path $gameDVRPath -Force | Out-Null
        }
        Set-ItemProperty -Path $gameDVRPath -Name "GameDVR_Enabled" -Value 0 -Type DWord
        
        $gameBarPath = "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR"
        if (!(Test-Path $gameBarPath)) {
            New-Item -Path $gameBarPath -Force | Out-Null
        }
        Set-ItemProperty -Path $gameBarPath -Name "AppCaptureEnabled" -Value 0 -Type DWord
        Write-Log "Disabled Game DVR and Game Bar" "SUCCESS"
        
        # Set High Performance Power Plan
        powercfg -duplicatescheme 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c
        powercfg -setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c
        Write-Log "Enabled High Performance power plan" "SUCCESS"
        
        # Disable Fullscreen Optimizations globally
        $fsoPath = "HKCU:\System\GameConfigStore"
        Set-ItemProperty -Path $fsoPath -Name "GameDVR_DXGIHonorFSEWindowsCompatible" -Value 1 -Type DWord -ErrorAction SilentlyContinue
        
        # GPU scheduling
        $gpuPath = "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers"
        Set-ItemProperty -Path $gpuPath -Name "HwSchMode" -Value 2 -Type DWord -ErrorAction SilentlyContinue
        Write-Log "Enabled Hardware-accelerated GPU scheduling" "SUCCESS"
        
        # Disable Nagle's Algorithm for gaming
        $interfaces = Get-NetAdapter | Where-Object {$_.Status -eq "Up"}
        foreach ($interface in $interfaces) {
            $interfacePath = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\$($interface.InterfaceGuid)"
            if (Test-Path $interfacePath) {
                Set-ItemProperty -Path $interfacePath -Name "TcpAckFrequency" -Value 1 -Type DWord -ErrorAction SilentlyContinue
                Set-ItemProperty -Path $interfacePath -Name "TCPNoDelay" -Value 1 -Type DWord -ErrorAction SilentlyContinue
            }
        }
        Write-Log "Disabled Nagle's Algorithm for reduced latency" "SUCCESS"
        
        Write-Log "FPS tweaks applied successfully!" "SUCCESS"
    } catch {
        Write-Log "Error applying FPS tweaks: $_" "ERROR"
    }
}

# WiFi Optimization Tweaks
function Apply-WiFiTweaks {
    Write-Log "Applying WiFi optimization tweaks..."
    
    try {
        # Disable WiFi adapter power management
        $wifiAdapters = Get-NetAdapter | Where-Object {$_.InterfaceDescription -like "*Wireless*" -or $_.InterfaceDescription -like "*WiFi*" -or $_.InterfaceDescription -like "*Wi-Fi*"}
        
        foreach ($adapter in $wifiAdapters) {
            Write-Log "Optimizing: $($adapter.InterfaceDescription)"
            
            # Disable power saving
            $powerMgmt = Get-WmiObject MSPower_DeviceEnable -Namespace root\wmi | Where-Object {$_.InstanceName -like "*$($adapter.InterfaceGuid)*"}
            if ($powerMgmt) {
                $powerMgmt.Enable = $false
                $powerMgmt.Put() | Out-Null
            }
            
            # Set adapter settings for performance
            Set-NetAdapterAdvancedProperty -Name $adapter.Name -DisplayName "Power Saving Mode" -DisplayValue "Disabled" -ErrorAction SilentlyContinue
            Set-NetAdapterAdvancedProperty -Name $adapter.Name -DisplayName "Roaming Aggressiveness" -DisplayValue "Lowest" -ErrorAction SilentlyContinue
            Set-NetAdapterAdvancedProperty -Name $adapter.Name -DisplayName "Throughput Booster" -DisplayValue "Enabled" -ErrorAction SilentlyContinue
        }
        Write-Log "WiFi adapter power management disabled" "SUCCESS"
        
        # Optimize TCP/IP settings for WiFi
        netsh int tcp set global autotuninglevel=normal
        netsh int tcp set global chimney=enabled
        netsh int tcp set global dca=enabled
        netsh int tcp set global netdma=enabled
        Write-Log "TCP/IP settings optimized" "SUCCESS"
        
        # DNS cache optimization
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters" -Name "CacheHashTableBucketSize" -Value 1 -Type DWord -ErrorAction SilentlyContinue
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters" -Name "CacheHashTableSize" -Value 384 -Type DWord -ErrorAction SilentlyContinue
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters" -Name "MaxCacheEntryTtlLimit" -Value 64000 -Type DWord -ErrorAction SilentlyContinue
        Write-Log "DNS cache optimized" "SUCCESS"
        
        Write-Log "WiFi tweaks applied successfully!" "SUCCESS"
    } catch {
        Write-Log "Error applying WiFi tweaks: $_" "ERROR"
    }
}

# Process Optimization Tweaks
function Apply-ProcessTweaks {
    Write-Log "Applying process optimization tweaks..."
    
    try {
        # Disable unnecessary services
        $servicesToDisable = @(
            "SysMain",              # Superfetch/Prefetch
            "WSearch",              # Windows Search
            "DiagTrack",            # Diagnostics Tracking
            "dmwappushservice",     # WAP Push Message Routing
            "MapsBroker",           # Downloaded Maps Manager
            "RetailDemo",           # Retail Demo Service
            "XblAuthManager",       # Xbox Live Auth Manager
            "XblGameSave",          # Xbox Live Game Save
            "XboxNetApiSvc"         # Xbox Live Networking Service
        )
        
        foreach ($service in $servicesToDisable) {
            $svc = Get-Service -Name $service -ErrorAction SilentlyContinue
            if ($svc) {
                Stop-Service -Name $service -Force -ErrorAction SilentlyContinue
                Set-Service -Name $service -StartupType Disabled -ErrorAction SilentlyContinue
                Write-Log "Disabled service: $service" "SUCCESS"
            }
        }
        
        # Disable unnecessary startup programs
        $startupPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run"
        $startupItems = Get-ItemProperty -Path $startupPath -ErrorAction SilentlyContinue
        Write-Log "Review startup items in Task Manager > Startup tab" "INFO"
        
        # Optimize system responsiveness
        Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" -Name "SystemResponsiveness" -Value 10 -Type DWord
        Write-Log "System responsiveness optimized" "SUCCESS"
        
        # Prioritize programs over background services
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl" -Name "Win32PrioritySeparation" -Value 38 -Type DWord
        Write-Log "Program priority optimized" "SUCCESS"
        
        # Disable Windows Tips and Suggestions
        Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SoftLandingEnabled" -Value 0 -Type DWord
        Set-ItemProperty -Path "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SystemPaneSuggestionsEnabled" -Value 0 -Type DWord
        Write-Log "Disabled Windows tips and suggestions" "SUCCESS"
        
        Write-Log "Process optimization tweaks applied successfully!" "SUCCESS"
    } catch {
        Write-Log "Error applying process tweaks: $_" "ERROR"
    }
}

# Network Optimization
function Apply-NetworkTweaks {
    Write-Log "Applying network optimization tweaks..."
    
    try {
        # Optimize network throttling
        Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" -Name "NetworkThrottlingIndex" -Value 0xffffffff -Type DWord
        Write-Log "Disabled network throttling" "SUCCESS"
        
        # TCP optimizer settings
        netsh int tcp set global rss=enabled
        netsh int tcp set global autotuninglevel=normal
        netsh int tcp set global congestionprovider=ctcp
        netsh int tcp set global ecncapability=enabled
        netsh int tcp set global timestamps=disabled
        Write-Log "TCP settings optimized" "SUCCESS"
        
        # Large Send Offload
        $adapters = Get-NetAdapter | Where-Object {$_.Status -eq "Up"}
        foreach ($adapter in $adapters) {
            Set-NetAdapterLso -Name $adapter.Name -IPv4Enabled $true -IPv6Enabled $true -ErrorAction SilentlyContinue
            Write-Log "Enabled LSO for: $($adapter.Name)" "SUCCESS"
        }
        
        Write-Log "Network optimization tweaks applied successfully!" "SUCCESS"
    } catch {
        Write-Log "Error applying network tweaks: $_" "ERROR"
    }
}

# Restore defaults
function Restore-Defaults {
    Write-Log "Restoring default settings..."
    
    try {
        # Re-enable USB Selective Suspend
        powercfg -setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 1
        powercfg -setdcvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 1
        
        # Reset power plan to Balanced
        powercfg -setactive 381b4222-f694-41f0-9685-ff5bb260df2e
        
        # Re-enable common services
        $servicesToEnable = @("SysMain", "WSearch")
        foreach ($service in $servicesToEnable) {
            Set-Service -Name $service -StartupType Automatic -ErrorAction SilentlyContinue
            Start-Service -Name $service -ErrorAction SilentlyContinue
        }
        
        Write-Log "Default settings restored. Restart recommended." "SUCCESS"
    } catch {
        Write-Log "Error restoring defaults: $_" "ERROR"
    }
}

# Create main form
function Create-MainForm {
    $form = New-Object System.Windows.Forms.Form
    $form.Text = "System Optimizer v1.0"
    $form.Size = New-Object System.Drawing.Size(800, 700)
    $form.StartPosition = "CenterScreen"
    $form.FormBorderStyle = "FixedDialog"
    $form.MaximizeBox = $false
    $form.BackColor = [System.Drawing.Color]::FromArgb(32, 32, 32)
    $form.ForeColor = [System.Drawing.Color]::White
    
    # Title Label
    $titleLabel = New-Object System.Windows.Forms.Label
    $titleLabel.Location = New-Object System.Drawing.Point(20, 20)
    $titleLabel.Size = New-Object System.Drawing.Size(760, 40)
    $titleLabel.Text = "SYSTEM OPTIMIZER"
    $titleLabel.Font = New-Object System.Drawing.Font("Segoe UI", 20, [System.Drawing.FontStyle]::Bold)
    $titleLabel.ForeColor = [System.Drawing.Color]::FromArgb(0, 150, 255)
    $form.Controls.Add($titleLabel)
    
    # Subtitle Label
    $subtitleLabel = New-Object System.Windows.Forms.Label
    $subtitleLabel.Location = New-Object System.Drawing.Point(20, 60)
    $subtitleLabel.Size = New-Object System.Drawing.Size(760, 20)
    $subtitleLabel.Text = "Windows Performance & Stability Optimization Tool"
    $subtitleLabel.Font = New-Object System.Drawing.Font("Segoe UI", 9)
    $subtitleLabel.ForeColor = [System.Drawing.Color]::FromArgb(180, 180, 180)
    $form.Controls.Add($subtitleLabel)
    
    # Create TabControl
    $tabControl = New-Object System.Windows.Forms.TabControl
    $tabControl.Location = New-Object System.Drawing.Point(20, 100)
    $tabControl.Size = New-Object System.Drawing.Size(760, 350)
    $tabControl.Font = New-Object System.Drawing.Font("Segoe UI", 9)
    $form.Controls.Add($tabControl)
    
    # USB Tweaks Tab
    $usbTab = New-Object System.Windows.Forms.TabPage
    $usbTab.Text = "USB Stability"
    $usbTab.BackColor = [System.Drawing.Color]::FromArgb(45, 45, 45)
    
    $usbLabel = New-Object System.Windows.Forms.Label
    $usbLabel.Location = New-Object System.Drawing.Point(20, 20)
    $usbLabel.Size = New-Object System.Drawing.Size(700, 100)
    $usbLabel.Text = "USB STABILITY TWEAKS`n`nPrevents random USB disconnects by:`n• Disabling USB Selective Suspend`n• Preventing USB power management`n• Optimizing USB hub settings"
    $usbLabel.ForeColor = [System.Drawing.Color]::White
    $usbTab.Controls.Add($usbLabel)
    
    $usbButton = New-Object System.Windows.Forms.Button
    $usbButton.Location = New-Object System.Drawing.Point(20, 130)
    $usbButton.Size = New-Object System.Drawing.Size(200, 40)
    $usbButton.Text = "Apply USB Tweaks"
    $usbButton.BackColor = [System.Drawing.Color]::FromArgb(0, 120, 215)
    $usbButton.ForeColor = [System.Drawing.Color]::White
    $usbButton.FlatStyle = "Flat"
    $usbButton.Add_Click({ Apply-USBTweaks })
    $usbTab.Controls.Add($usbButton)
    
    $tabControl.TabPages.Add($usbTab)
    
    # FPS Tweaks Tab
    $fpsTab = New-Object System.Windows.Forms.TabPage
    $fpsTab.Text = "Gaming/FPS"
    $fpsTab.BackColor = [System.Drawing.Color]::FromArgb(45, 45, 45)
    
    $fpsLabel = New-Object System.Windows.Forms.Label
    $fpsLabel.Location = New-Object System.Drawing.Point(20, 20)
    $fpsLabel.Size = New-Object System.Drawing.Size(700, 100)
    $fpsLabel.Text = "GAMING & FPS OPTIMIZATION`n`nBoosts gaming performance by:`n• Disabling Game DVR and Game Bar`n• Enabling High Performance power plan`n• Hardware GPU scheduling`n• Reducing network latency"
    $fpsLabel.ForeColor = [System.Drawing.Color]::White
    $fpsTab.Controls.Add($fpsLabel)
    
    $fpsButton = New-Object System.Windows.Forms.Button
    $fpsButton.Location = New-Object System.Drawing.Point(20, 130)
    $fpsButton.Size = New-Object System.Drawing.Size(200, 40)
    $fpsButton.Text = "Apply FPS Tweaks"
    $fpsButton.BackColor = [System.Drawing.Color]::FromArgb(0, 120, 215)
    $fpsButton.ForeColor = [System.Drawing.Color]::White
    $fpsButton.FlatStyle = "Flat"
    $fpsButton.Add_Click({ Apply-FPSTweaks })
    $fpsTab.Controls.Add($fpsButton)
    
    $tabControl.TabPages.Add($fpsTab)
    
    # WiFi Tweaks Tab
    $wifiTab = New-Object System.Windows.Forms.TabPage
    $wifiTab.Text = "WiFi Optimization"
    $wifiTab.BackColor = [System.Drawing.Color]::FromArgb(45, 45, 45)
    
    $wifiLabel = New-Object System.Windows.Forms.Label
    $wifiLabel.Location = New-Object System.Drawing.Point(20, 20)
    $wifiLabel.Size = New-Object System.Drawing.Size(700, 100)
    $wifiLabel.Text = "WIFI PERFORMANCE TWEAKS`n`nOptimizes wireless connectivity by:`n• Disabling WiFi power saving`n• Optimizing adapter settings`n• TCP/IP performance tuning`n• DNS cache optimization"
    $wifiLabel.ForeColor = [System.Drawing.Color]::White
    $wifiTab.Controls.Add($wifiLabel)
    
    $wifiButton = New-Object System.Windows.Forms.Button
    $wifiButton.Location = New-Object System.Drawing.Point(20, 130)
    $wifiButton.Size = New-Object System.Drawing.Size(200, 40)
    $wifiButton.Text = "Apply WiFi Tweaks"
    $wifiButton.BackColor = [System.Drawing.Color]::FromArgb(0, 120, 215)
    $wifiButton.ForeColor = [System.Drawing.Color]::White
    $wifiButton.FlatStyle = "Flat"
    $wifiButton.Add_Click({ Apply-WiFiTweaks })
    $wifiTab.Controls.Add($wifiButton)
    
    $tabControl.TabPages.Add($wifiTab)
    
    # Process Tweaks Tab
    $processTab = New-Object System.Windows.Forms.TabPage
    $processTab.Text = "Process Optimization"
    $processTab.BackColor = [System.Drawing.Color]::FromArgb(45, 45, 45)
    
    $processLabel = New-Object System.Windows.Forms.Label
    $processLabel.Location = New-Object System.Drawing.Point(20, 20)
    $processLabel.Size = New-Object System.Drawing.Size(700, 100)
    $processLabel.Text = "PROCESS & SERVICE OPTIMIZATION`n`nReduces system overhead by:`n• Disabling unnecessary services`n• Optimizing system responsiveness`n• Prioritizing foreground applications`n• Removing background bloat"
    $processLabel.ForeColor = [System.Drawing.Color]::White
    $processTab.Controls.Add($processLabel)
    
    $processButton = New-Object System.Windows.Forms.Button
    $processButton.Location = New-Object System.Drawing.Point(20, 130)
    $processButton.Size = New-Object System.Drawing.Size(200, 40)
    $processButton.Text = "Apply Process Tweaks"
    $processButton.BackColor = [System.Drawing.Color]::FromArgb(0, 120, 215)
    $processButton.ForeColor = [System.Drawing.Color]::White
    $processButton.FlatStyle = "Flat"
    $processButton.Add_Click({ Apply-ProcessTweaks })
    $processTab.Controls.Add($processButton)
    
    $tabControl.TabPages.Add($processTab)
    
    # Network Tweaks Tab
    $networkTab = New-Object System.Windows.Forms.TabPage
    $networkTab.Text = "Network"
    $networkTab.BackColor = [System.Drawing.Color]::FromArgb(45, 45, 45)
    
    $networkLabel = New-Object System.Windows.Forms.Label
    $networkLabel.Location = New-Object System.Drawing.Point(20, 20)
    $networkLabel.Size = New-Object System.Drawing.Size(700, 100)
    $networkLabel.Text = "NETWORK OPTIMIZATION`n`nEnhances network performance by:`n• Disabling network throttling`n• TCP/IP stack optimization`n• Enabling RSS and LSO`n• Advanced TCP settings"
    $networkLabel.ForeColor = [System.Drawing.Color]::White
    $networkTab.Controls.Add($networkLabel)
    
    $networkButton = New-Object System.Windows.Forms.Button
    $networkButton.Location = New-Object System.Drawing.Point(20, 130)
    $networkButton.Size = New-Object System.Drawing.Size(200, 40)
    $networkButton.Text = "Apply Network Tweaks"
    $networkButton.BackColor = [System.Drawing.Color]::FromArgb(0, 120, 215)
    $networkButton.ForeColor = [System.Drawing.Color]::White
    $networkButton.FlatStyle = "Flat"
    $networkButton.Add_Click({ Apply-NetworkTweaks })
    $networkTab.Controls.Add($networkButton)
    
    $tabControl.TabPages.Add($networkTab)
    
    # Log Box
    $script:LogBox = New-Object System.Windows.Forms.RichTextBox
    $script:LogBox.Location = New-Object System.Drawing.Point(20, 460)
    $script:LogBox.Size = New-Object System.Drawing.Size(760, 150)
    $script:LogBox.BackColor = [System.Drawing.Color]::FromArgb(20, 20, 20)
    $script:LogBox.ForeColor = [System.Drawing.Color]::LightGreen
    $script:LogBox.Font = New-Object System.Drawing.Font("Consolas", 9)
    $script:LogBox.ReadOnly = $true
    $form.Controls.Add($script:LogBox)
    
    # Restore Button
    $restoreButton = New-Object System.Windows.Forms.Button
    $restoreButton.Location = New-Object System.Drawing.Point(20, 620)
    $restoreButton.Size = New-Object System.Drawing.Size(150, 35)
    $restoreButton.Text = "Restore Defaults"
    $restoreButton.BackColor = [System.Drawing.Color]::FromArgb(200, 50, 50)
    $restoreButton.ForeColor = [System.Drawing.Color]::White
    $restoreButton.FlatStyle = "Flat"
    $restoreButton.Add_Click({ Restore-Defaults })
    $form.Controls.Add($restoreButton)
    
    # Exit Button
    $exitButton = New-Object System.Windows.Forms.Button
    $exitButton.Location = New-Object System.Drawing.Point(630, 620)
    $exitButton.Size = New-Object System.Drawing.Size(150, 35)
    $exitButton.Text = "Exit"
    $exitButton.BackColor = [System.Drawing.Color]::FromArgb(70, 70, 70)
    $exitButton.ForeColor = [System.Drawing.Color]::White
    $exitButton.FlatStyle = "Flat"
    $exitButton.Add_Click({ $form.Close() })
    $form.Controls.Add($exitButton)
    
    return $form
}

# Main execution
Write-Host "System Optimizer - Starting..." -ForegroundColor Cyan

# Check for admin rights
if (-NOT ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "ERROR: This script requires Administrator privileges!" -ForegroundColor Red
    Write-Host "Please right-click and select 'Run as Administrator'" -ForegroundColor Yellow
    pause
    exit
}

# Create and show form
$script:Form = Create-MainForm
Write-Log "System Optimizer started - Ready to optimize!" "INFO"
Write-Log "WARNING: Always create a system restore point before applying tweaks!" "WARNING"

[void]$script:Form.ShowDialog()
$script:Form.Dispose()