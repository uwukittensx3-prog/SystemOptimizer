# 🚀 System Optimizer

**A comprehensive Windows optimization tool with a modern GUI** - Inspired by Chris Titus Tech's Windows Utility

Optimize your Windows system for gaming, stability, and performance with just a few clicks!

![PowerShell](https://img.shields.io/badge/PowerShell-5.1+-blue.svg)
![Windows](https://img.shields.io/badge/Windows-10%20%7C%2011-blue.svg)
![License](https://img.shields.io/badge/license-MIT-green.svg)

---

## ⚡ Quick Install (One-Liner)

Open **PowerShell as Administrator** and run:

```powershell
irm https://raw.githubusercontent.com/uwukittensx3-prog/SystemOptimizer/main/install.ps1 | iex
```

*Replace `uwukittensx3-prog` with your GitHub username*

---

## 📋 Features

### 🔌 USB Stability Tweaks
- Prevents random USB disconnects
- Disables USB Selective Suspend
- Optimizes USB power management
- Configures USB hub settings

### 🎮 Gaming & FPS Optimization
- Disables Game DVR and Game Bar
- Enables High Performance power plan
- Hardware-accelerated GPU scheduling
- Reduces network latency (Nagle's Algorithm)
- Optimizes system for maximum FPS

### 📡 WiFi Optimization
- Disables WiFi power saving modes
- Optimizes wireless adapter settings
- TCP/IP performance tuning
- DNS cache optimization
- Reduces wireless latency

### ⚙️ Process & Service Optimization
- Disables unnecessary background services
- Optimizes system responsiveness
- Prioritizes foreground applications
- Removes Windows bloat
- Reduces CPU/RAM usage

### 🌐 Network Optimization
- Disables network throttling
- TCP/IP stack optimization
- Enables RSS and Large Send Offload
- Advanced TCP congestion control
- Reduces network latency

---

## 🖥️ Screenshots

![System Optimizer GUI](https://via.placeholder.com/800x600.png?text=System+Optimizer+GUI)

*Modern dark-themed interface with tabbed navigation*

---

## 📦 Installation Methods

### Method 1: One-Liner (Recommended)

```powershell
irm https://raw.githubusercontent.com/YOUR-USERNAME/SystemOptimizer/main/install.ps1 | iex
```

### Method 2: Manual Installation

1. Download `SystemOptimizer.ps1`
2. Right-click → **Run with PowerShell** (as Administrator)

### Method 3: Git Clone

```powershell
git clone https://github.com/YOUR-USERNAME/SystemOptimizer.git
cd SystemOptimizer
powershell -ExecutionPolicy Bypass -File .\SystemOptimizer.ps1
```

---

## 🎯 Usage

1. **Launch the tool** (must be run as Administrator)
2. **Navigate through tabs** to find the optimizations you need
3. **Click the apply button** for each category
4. **Monitor the log output** to see what's being changed
5. **Restart your PC** for changes to take full effect

### Navigation:
- **USB Stability** - Fix USB disconnect issues
- **Gaming/FPS** - Boost gaming performance
- **WiFi Optimization** - Improve wireless connectivity
- **Process Optimization** - Reduce background overhead
- **Network** - Optimize network stack

---

## ⚠️ Important Notes

### Before Using:
- ✅ **Create a System Restore Point**
- ✅ **Run as Administrator** (required)
- ✅ **Close important applications**
- ✅ **Read what each tweak does**

### After Applying Tweaks:
- 🔄 **Restart your PC** for full effect
- 📊 **Test your system** to ensure stability
- ↩️ **Use "Restore Defaults"** if you experience issues

---

## 🛡️ Safety Features

- **Administrator check** - Prevents accidental runs
- **Detailed logging** - See exactly what's being changed
- **Restore defaults button** - Revert changes easily
- **Error handling** - Graceful failure recovery
- **Registry backup suggestions**

---

## 🔧 Requirements

- **OS:** Windows 10 or Windows 11
- **PowerShell:** 5.1 or higher
- **Privileges:** Administrator rights
- **.NET Framework:** 4.5+ (usually pre-installed)

---

## 📝 What Gets Modified

### Registry Changes:
- USB power management settings
- Game DVR and Game Bar settings
- Network throttling settings
- System responsiveness values
- GPU scheduling settings

### Services Modified:
- SysMain (Superfetch)
- Windows Search
- Diagnostic Tracking
- Xbox Live services
- And more...

### Power Settings:
- USB Selective Suspend
- High Performance power plan
- PCI Express power management

---

## 🔙 How to Revert Changes

### Option 1: Built-in Restore
Click the **"Restore Defaults"** button in the GUI

### Option 2: System Restore
Use Windows System Restore to revert to a previous state

### Option 3: Manual Revert
Re-enable services manually:
```powershell
Set-Service -Name "SysMain" -StartupType Automatic
Start-Service -Name "SysMain"
```

---

## 🤝 Contributing

Contributions are welcome! Here's how you can help:

1. **Fork the repository**
2. **Create a feature branch** (`git checkout -b feature/AmazingFeature`)
3. **Commit your changes** (`git commit -m 'Add some AmazingFeature'`)
4. **Push to the branch** (`git push origin feature/AmazingFeature`)
5. **Open a Pull Request**

---

## 📜 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## ⭐ Credits

Inspired by:
- [Chris Titus Tech's Windows Utility](https://github.com/ChrisTitusTech/winutil)
- Various Windows optimization communities

---

## 📞 Support

- **Issues:** [GitHub Issues](https://github.com/YOUR-USERNAME/SystemOptimizer/issues)
- **Discussions:** [GitHub Discussions](https://github.com/YOUR-USERNAME/SystemOptimizer/discussions)

---

## ⚠️ Disclaimer

This tool modifies system settings. While all changes are reversible, use at your own risk. Always create a system restore point before applying tweaks. The authors are not responsible for any damage caused by using this tool.

---

## 🌟 Star This Repo!

If you found this tool helpful, please consider giving it a star ⭐

---


**Made with ❤️ for the Windows optimization community**
