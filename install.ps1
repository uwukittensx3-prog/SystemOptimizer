#Requires -RunAsAdministrator

<#
.SYNOPSIS
    System Optimizer Installer
.DESCRIPTION
    Downloads and launches the System Optimizer GUI tool
.NOTES
    One-liner: irm https://raw.githubusercontent.com/uwukittensx3-prog/SystemOptimizer/main/install.ps1 | iex
#>

$ErrorActionPreference = "Stop"

# ASCII Art Banner
$banner = @"
╔═══════════════════════════════════════════════════════════╗
║                                                           ║
║         ███████╗██╗   ██╗███████╗████████╗███████╗███╗   ███╗        ║
║         ██╔════╝╚██╗ ██╔╝██╔════╝╚══██╔══╝██╔════╝████╗ ████║        ║
║         ███████╗ ╚████╔╝ ███████╗   ██║   █████╗  ██╔████╔██║        ║
║         ╚════██║  ╚██╔╝  ╚════██║   ██║   ██╔══╝  ██║╚██╔╝██║        ║
║         ███████║   ██║   ███████║   ██║   ███████╗██║ ╚═╝ ██║        ║
║         ╚══════╝   ╚═╝   ╚══════╝   ╚═╝   ╚══════╝╚═╝     ╚═╝        ║
║                                                           ║
║              OPTIMIZER - Installation Script              ║
║                       Version 1.0.0                       ║
║                                                           ║
╚═══════════════════════════════════════════════════════════╝
"@

Write-Host $banner -ForegroundColor Cyan
Write-Host ""

# Check for admin rights
Write-Host "[*] Checking administrator privileges..." -ForegroundColor Yellow
if (-NOT ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "[!] ERROR: This script requires Administrator privileges!" -ForegroundColor Red
    Write-Host "[!] Please run PowerShell as Administrator and try again." -ForegroundColor Red
    Write-Host ""
    Write-Host "Press any key to exit..." -ForegroundColor Gray
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit 1
}
Write-Host "[✓] Administrator privileges confirmed" -ForegroundColor Green
Write-Host ""

# Configuration
$repoUrl = "https://raw.githubusercontent.com/YOUR-USERNAME/SystemOptimizer/main"
$scriptUrl = "$repoUrl/SystemOptimizer.ps1"
$installPath = "$env:LOCALAPPDATA\SystemOptimizer"
$scriptPath = "$installPath\SystemOptimizer.ps1"

# Create installation directory
Write-Host "[*] Creating installation directory..." -ForegroundColor Yellow
if (!(Test-Path $installPath)) {
    New-Item -ItemType Directory -Path $installPath -Force | Out-Null
    Write-Host "[✓] Directory created: $installPath" -ForegroundColor Green
} else {
    Write-Host "[✓] Directory exists: $installPath" -ForegroundColor Green
}
Write-Host ""

# Download the main script
Write-Host "[*] Downloading System Optimizer..." -ForegroundColor Yellow
try {
    $webClient = New-Object System.Net.WebClient
    $webClient.DownloadFile($scriptUrl, $scriptPath)
    Write-Host "[✓] Download complete!" -ForegroundColor Green
} catch {
    Write-Host "[!] ERROR: Failed to download the script" -ForegroundColor Red
    Write-Host "[!] $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    Write-Host "[i] Please check:" -ForegroundColor Yellow
    Write-Host "    1. Your internet connection" -ForegroundColor Gray
    Write-Host "    2. The GitHub repository URL is correct" -ForegroundColor Gray
    Write-Host "    3. The repository is public" -ForegroundColor Gray
    Write-Host ""
    Write-Host "Press any key to exit..." -ForegroundColor Gray
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit 1
}
Write-Host ""

# Create desktop shortcut
Write-Host "[*] Creating desktop shortcut..." -ForegroundColor Yellow
$desktopPath = [Environment]::GetFolderPath("Desktop")
$shortcutPath = "$desktopPath\System Optimizer.lnk"

$WScriptShell = New-Object -ComObject WScript.Shell
$shortcut = $WScriptShell.CreateShortcut($shortcutPath)
$shortcut.TargetPath = "powershell.exe"
$shortcut.Arguments = "-ExecutionPolicy Bypass -NoProfile -WindowStyle Hidden -File `"$scriptPath`""
$shortcut.WorkingDirectory = $installPath
$shortcut.Description = "System Optimizer - Windows Performance Tool"
$shortcut.Save()

Write-Host "[✓] Desktop shortcut created!" -ForegroundColor Green
Write-Host ""

# Installation complete
Write-Host "╔═══════════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║                 INSTALLATION COMPLETE!                    ║" -ForegroundColor Green
Write-Host "╚═══════════════════════════════════════════════════════════╝" -ForegroundColor Green
Write-Host ""
Write-Host "[✓] System Optimizer has been installed successfully!" -ForegroundColor Green
Write-Host ""
Write-Host "Installation Details:" -ForegroundColor Cyan
Write-Host "  • Install Location: $installPath" -ForegroundColor Gray
Write-Host "  • Desktop Shortcut: Created" -ForegroundColor Gray
Write-Host ""
Write-Host "What's Next?" -ForegroundColor Cyan
Write-Host "  1. Double-click 'System Optimizer' on your desktop" -ForegroundColor Gray
Write-Host "  2. Or run: powershell -ep bypass -file '$scriptPath'" -ForegroundColor Gray
Write-Host ""
Write-Host "[!] IMPORTANT: Always create a System Restore Point before applying tweaks!" -ForegroundColor Yellow
Write-Host ""

# Ask if user wants to launch now
Write-Host "Would you like to launch System Optimizer now? (Y/N): " -ForegroundColor Cyan -NoNewline
$response = Read-Host

if ($response -eq 'Y' -or $response -eq 'y') {
    Write-Host ""
    Write-Host "[*] Launching System Optimizer..." -ForegroundColor Yellow
    Start-Sleep -Seconds 1
    
    # Launch the script
    & powershell.exe -ExecutionPolicy Bypass -NoProfile -File $scriptPath
} else {
    Write-Host ""
    Write-Host "[✓] You can launch System Optimizer anytime from your desktop!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Press any key to exit..." -ForegroundColor Gray
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")

}
