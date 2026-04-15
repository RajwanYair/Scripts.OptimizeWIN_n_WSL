# 🚀 QUICK START GUIDE

## Windows & WSL Optimization Suite v3.0

Get started in 3 simple steps!

---

## Step 1: Install Dependencies

```powershell
cd path\to\Scripts.OptimizeWIN_n_WSL
.\scripts\Install-Dependencies.ps1
```

**Expected Output**:
```
✅ powershell-yaml is already installed
✅ All required dependencies installed successfully!
```

**If Installation Fails**:
```powershell
# Manual installation
Install-Module -Name powershell-yaml -Scope CurrentUser
```

---

## Step 2: Preview Mode (Recommended First Time)

```powershell
.\Optimize-WindowsWSL.ps1 -PreviewOnly
```

**What This Does**:
- Shows what would be optimized
- NO CHANGES are made
- Safe to run anytime
- Provides recommendations

---

## Step 3: Run Optimization

```powershell
# Basic optimization
.\Optimize-WindowsWSL.ps1 -Profile Balanced -EnableVHDXOptimization

# With report generation
.\Optimize-WindowsWSL.ps1 -Profile Balanced -EnableVHDXOptimization -GenerateReport

# Full optimization (careful!)
.\Optimize-WindowsWSL.ps1 -Profile Aggressive -EnableAllOptimizations -GenerateReport
```

---

## 🎯 Common Usage Patterns

### For Daily Use
```powershell
.\Optimize-WindowsWSL.ps1 -Profile Balanced -EnableVHDXOptimization
```

### For Corporate Environments
```powershell
.\Optimize-WindowsWSL.ps1 -Profile Conservative -PreviewOnly
```

### For Maximum Performance
```powershell
.\Optimize-WindowsWSL.ps1 -Profile Aggressive -EnableAllOptimizations -GenerateReport -Verbose
```

### For Enterprise Compliance
```powershell
.\Optimize-WindowsWSL.ps1 -Profile Enterprise -EnableVHDXOptimization -EnablePerformanceMonitoring -GenerateReport
```

---

## 💡 Pro Tips

### 1. Always Start with Preview
```powershell
.\Optimize-WindowsWSL.ps1 -PreviewOnly
```

### 2. Use Verbose for Details
```powershell
.\Optimize-WindowsWSL.ps1 -Profile Balanced -Verbose
```

### 3. Generate Reports for Tracking
```powershell
.\Optimize-WindowsWSL.ps1 -Profile Balanced -GenerateReport
# Reports saved to: reports\optimization-report-*.json
```

### 4. Graceful Stop Anytime
- Press **Ctrl+C** to stop safely
- Cleanup happens automatically
- Session state is saved

---

## 🔍 Checking Results

### View Latest Report
```powershell
Get-Content .\reports\optimization-report-*.json | ConvertFrom-Json | Format-List
```

### Check VHDX Space Savings
Look in the report for:
- `SpaceSavedMB`
- `CompressionRatio`
- `OptimizationResults`

### Review System Impact
Check in report:
- `Duration` (how long it took)
- `Warnings` (any issues)
- `Errors` (problems encountered)

---

## ❓ Quick Troubleshooting

### "powershell-yaml module not found"
```powershell
.\scripts\Install-Dependencies.ps1
```

### "Access Denied"
```powershell
# Run PowerShell as Administrator
# Right-click PowerShell → "Run as Administrator"
```

### "VHDX file in use"
```powershell
wsl --shutdown
# Then retry optimization
```

### "Configuration file not found"
```powershell
# Check file exists
Test-Path .\config\default.yaml

# Or use full path
.\Optimize-WindowsWSL.ps1 -ConfigFile "C:\full\path\to\config\default.yaml"
```

---

## 📚 Next Steps

1. **Read the User Guide**: `docs\user_guide.md`
2. **Understand Profiles**: See README.md for profile comparison
3. **Run Tests**: `.\scripts\Run-Tests.ps1` (optional)
4. **Schedule Regular Optimization**: Weekly or monthly

---

## 🎯 Optimization Profiles Quick Reference

| Profile | Risk | Space Savings | Use Case |
|---------|------|---------------|----------|
| **Conservative** | Low | ~10% | Corporate, first-time users |
| **Balanced** | Medium | ~20% | General use (DEFAULT) |
| **Aggressive** | Higher | ~35% | Advanced users, max performance |
| **Enterprise** | Medium | ~20% | Corporate IT, compliance needed |

---

## 🆘 Getting Help

- **User Guide**: `docs\user_guide.md` (comprehensive)
- **Troubleshooting**: `docs\troubleshooting.md` (solutions)
- **Technical Details**: `docs\technical_guide.md` (advanced)
- **README**: `README.md` (overview)

---

## ✅ Quick Checklist

Before running optimization:

- [ ] PowerShell 5.1 or higher
- [ ] Installed dependencies (`.\scripts\Install-Dependencies.ps1`)
- [ ] Tried preview mode (`-PreviewOnly`)
- [ ] WSL is shutdown if optimizing VHDX (`wsl --shutdown`)
- [ ] Have free disk space (at least 5 GB)
- [ ] Running as Administrator (for system changes)

---

**Ready to optimize? Start here:**

```powershell
# 1. Install
.\scripts\Install-Dependencies.ps1

# 2. Preview
.\Optimize-WindowsWSL.ps1 -PreviewOnly

# 3. Optimize
.\Optimize-WindowsWSL.ps1 -Profile Balanced -EnableVHDXOptimization -GenerateReport
```

**That's it! You're all set!** 🎉

---

**Version**: 3.0  
**Last Updated**: October 20, 2025  
**Status**: Production Ready
