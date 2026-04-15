# Troubleshooting Guide - Windows & WSL Optimization Suite v3.0

**Common issues and solutions**

---

## Table of Contents

1. [Installation Issues](#installation-issues)
2. [Configuration Issues](#configuration-issues)
3. [Module Loading Issues](#module-loading-issues)
4. [VHDX Optimization Issues](#vhdx-optimization-issues)
5. [Performance Issues](#performance-issues)
6. [Permission Issues](#permission-issues)
7. [WSL-Specific Issues](#wsl-specific-issues)
8. [Reporting Issues](#reporting-issues)
9. [General Troubleshooting](#general-troubleshooting)

---

## Installation Issues

### Issue: "powershell-yaml module not found"

**Symptoms**:
```
WARNING: powershell-yaml module not found. Install with: Install-Module -Name powershell-yaml
WARNING: Falling back to JSON configuration support only
```

**Solution 1 - Use Install Script**:
```powershell
.\scripts\Install-Dependencies.ps1
```

**Solution 2 - Manual Installation**:
```powershell
# For current user
Install-Module -Name powershell-yaml -Scope CurrentUser

# For all users (requires admin)
Install-Module -Name powershell-yaml -Scope AllUsers
```

**Solution 3 - If Install Fails**:
```powershell
# Update PowerShellGet first
Install-Module -Name PowerShellGet -Force -AllowClobber

# Then retry
Install-Module -Name powershell-yaml -Scope CurrentUser
```

**Alternative**: Use JSON configuration instead:
```powershell
.\Optimize-WindowsWSL.ps1 -ConfigFile "Config\professional-optimization-config.json"
```

### Issue: "Execution Policy Restriction"

**Symptoms**:
```
.\Optimize-WindowsWSL.ps1 : File cannot be loaded because running scripts is disabled on this system.
```

**Solution**:
```powershell
# Check current policy
Get-ExecutionPolicy

# Set policy (run as Administrator)
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# Or bypass for single session
PowerShell -ExecutionPolicy Bypass -File .\Optimize-WindowsWSL.ps1
```

### Issue: PowerShell Version Too Old

**Symptoms**:
```
#Requires -Version 5.1
```

**Solution**:
```powershell
# Check version
$PSVersionTable.PSVersion

# If less than 5.1, upgrade:
# Download from: https://github.com/PowerShell/PowerShell/releases
```

---

## Configuration Issues

### Issue: "Configuration file not found"

**Symptoms**:
```
Configuration file not found: config\default.yaml
```

**Solution 1 - Check File Exists**:
```powershell
Test-Path .\config\default.yaml
Test-Path .\Config\default.yaml  # Check case-sensitive
```

**Solution 2 - Use Full Path**:
```powershell
.\Optimize-WindowsWSL.ps1 -ConfigFile "C:\full\path\to\config\default.yaml"
```

**Solution 3 - Use Legacy JSON**:
```powershell
.\Optimize-WindowsWSL.ps1 -ConfigFile "Config\professional-optimization-config.json"
```

**Solution 4 - Create Default Config**:
If config is missing, copy from Legacy:
```powershell
Copy-Item .\Legacy\professional-optimization-config_v2.0.json .\Config\
```

### Issue: "Configuration validation failed"

**Symptoms**:
```
ERROR: Configuration validation failed
WARNING: Missing required field: profiles
```

**Solution**:
```powershell
# Verify YAML syntax
Get-Content .\config\default.yaml

# Check for common YAML errors:
# - Incorrect indentation (use spaces, not tabs)
# - Missing colons
# - Unquoted special characters

# Validate YAML online: https://www.yamllint.com/

# Or use JSON config (more forgiving)
.\Optimize-WindowsWSL.ps1 -ConfigFile "Config\professional-optimization-config.json"
```

### Issue: Profile Not Found

**Symptoms**:
```
Profile not found: Balenced
```

**Solution**:
```powershell
# List available profiles
$config = New-ConfigurationManager -ConfigPath "config\default.yaml"
$config.ListProfiles()

# Use exact profile name (case-sensitive)
.\Optimize-WindowsWSL.ps1 -Profile Balanced

# Available profiles:
# - Conservative
# - Balanced
# - Aggressive
# - Enterprise
```

---

## Module Loading Issues

### Issue: "Module not found"

**Symptoms**:
```
WARNING: Module not found: VHDXCompressionEngine_Simple.psm1
```

**Solution**:
```powershell
# Check modules directory exists
Test-Path .\modules\
Test-Path .\Modules\  # Check case

# List available modules
Get-ChildItem .\modules\*.psm1

# If modules missing, verify installation integrity
# Re-clone repository or restore from backup
```

### Issue: "Failed to load module"

**Symptoms**:
```
ERROR: Failed to load module: VHDXCompressionEngine_Simple.psm1 - Syntax error
```

**Solution**:
```powershell
# Test module independently
Import-Module .\modules\VHDXCompressionEngine_Simple.psm1 -Force -Verbose

# Check for syntax errors
Get-Command -Module VHDXCompressionEngine_Simple

# If module is corrupted, restore from Legacy or repository
```

### Issue: Module Version Conflicts

**Symptoms**:
```
WARNING: Multiple versions of module found
```

**Solution**:
```powershell
# Remove old versions
Get-Module VHDXCompressionEngine_Simple -ListAvailable | Where-Object {$_.Version -lt "3.0"} | Remove-Module

# Or force specific version
Import-Module .\modules\VHDXCompressionEngine_Simple.psm1 -Force
```

---

## VHDX Optimization Issues

### Issue: "No VHDX files found"

**Symptoms**:
```
No VHDX files found on system
```

**Solution**:
```powershell
# Check if WSL is installed
wsl --list --verbose

# Check for VHDX files manually
Get-ChildItem -Path $env:LOCALAPPDATA\Packages\*\LocalState\*.vhdx -Recurse

# If WSL not installed, VHDX optimization not applicable
.\Optimize-WindowsWSL.ps1 -Profile Balanced  # Skip VHDX features
```

### Issue: "VHDX file in use"

**Symptoms**:
```
ERROR: Cannot access VHDX file: The file is being used by another process
```

**Solution**:
```powershell
# Shutdown all WSL distributions
wsl --shutdown

# Verify all WSL instances are stopped
wsl --list --verbose
# All should show "Stopped"

# Close Docker Desktop if installed

# Retry optimization
.\Optimize-WindowsWSL.ps1 -Profile Balanced -EnableVHDXOptimization
```

### Issue: "Insufficient disk space"

**Symptoms**:
```
ERROR: Insufficient disk space for VHDX optimization
```

**Solution**:
```powershell
# Check available space
Get-PSDrive C | Select-Object Used,Free

# Free up space:
# 1. Empty Recycle Bin
# 2. Run Disk Cleanup
# 3. Delete temporary files

# Or use lower optimization level
.\Optimize-WindowsWSL.ps1 -Profile Conservative
```

### Issue: "VHDX optimization failed"

**Symptoms**:
```
ERROR: VHDX Optimization failed: Diskpart command failed
```

**Solution**:
```powershell
# Ensure running as Administrator
# Right-click PowerShell → "Run as Administrator"

# Check diskpart is available
diskpart /?

# Verify VHDX file integrity
# Backup VHDX before retry

# Try manual optimization:
wsl --shutdown
optimize-vhd -Path "C:\path\to\ext4.vhdx" -Mode Full
```

---

## Performance Issues

### Issue: Optimization is Very Slow

**Symptoms**: Optimization takes hours

**Causes**:
- Large VHDX files
- Low disk I/O
- Insufficient memory
- Background processes

**Solutions**:
```powershell
# 1. Use lower profile
.\Optimize-WindowsWSL.ps1 -Profile Conservative

# 2. Close unnecessary applications

# 3. Optimize during off-hours

# 4. Check system resources
Get-Counter '\Processor(_Total)\% Processor Time'
Get-Counter '\Memory\Available MBytes'

# 5. Disable parallel processing
# Edit config: parallel_processing: false
```

### Issue: High CPU Usage

**Symptoms**: 100% CPU usage during optimization

**Solution**:
```powershell
# This is normal for:
# - VHDX compression
# - Performance monitoring
# - Aggressive optimization

# Reduce impact:
# 1. Use Conservative profile
# 2. Lower process priority:
$process = Get-Process powershell | Where-Object {$_.MainWindowTitle -like "*Optimize*"}
$process.PriorityClass = 'BelowNormal'

# 3. Reduce concurrent operations
# Edit config: max_concurrent_optimizations: 1
```

### Issue: Out of Memory

**Symptoms**:
```
ERROR: OutOfMemoryException
```

**Solution**:
```powershell
# 1. Close other applications
# 2. Use Conservative profile
# 3. Increase page file size
# 4. Add more RAM

# Temporary fix - disable memory-intensive features:
.\Optimize-WindowsWSL.ps1 -Profile Balanced -EnableVHDXOptimization
# (Skip performance monitoring)
```

---

## Permission Issues

### Issue: "Access Denied"

**Symptoms**:
```
ERROR: Access to the path '...' is denied
```

**Solution**:
```powershell
# Run PowerShell as Administrator
# Right-click PowerShell → "Run as Administrator"

# Verify admin status:
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
Write-Host "Running as Administrator: $isAdmin"

# If false, restart as admin
```

### Issue: "Hyper-V Not Available"

**Symptoms**:
```
WARNING: Hyper-V module not available
```

**Solution**:
```powershell
# Check if Hyper-V is installed
Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V

# If not installed and needed:
# Control Panel → Programs → Turn Windows features on or off
# Enable: Hyper-V

# Or via PowerShell (requires admin):
Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V -All

# Note: VHDX optimization works without Hyper-V module
```

### Issue: "Registry Access Denied"

**Symptoms**:
```
ERROR: Access denied to registry key
```

**Solution**:
```powershell
# Must run as Administrator for registry changes

# Or skip registry optimization:
# Edit config → optimize_registry: false
```

---

## WSL-Specific Issues

### Issue: "WSL not installed"

**Symptoms**:
```
WARNING: WSL not detected on system
```

**Solution**:
```powershell
# Check WSL status
wsl --status

# Install WSL if needed:
wsl --install

# Or use optimization without WSL features:
.\Optimize-WindowsWSL.ps1 -Profile Balanced
# (Skip EnableWSLOptimization flag)
```

### Issue: "Unable to access WSL distributions"

**Symptoms**:
```
ERROR: Cannot enumerate WSL distributions
```

**Solution**:
```powershell
# Check WSL service
Get-Service LxssManager

# If not running:
Start-Service LxssManager

# Verify WSL works:
wsl --list --verbose

# If WSL broken, reinstall:
wsl --unregister <DistroName>
wsl --install -d <DistroName>
```

### Issue: "WSL version mismatch"

**Symptoms**:
```
WARNING: WSL version 1 detected, limited optimization available
```

**Solution**:
```powershell
# Check WSL version
wsl --list --verbose

# Upgrade to WSL 2 (recommended):
wsl --set-version <DistroName> 2

# Or continue with WSL 1 (limited features)
```

---

## Reporting Issues

### Issue: "Report generation failed"

**Symptoms**:
```
ERROR: Failed to generate report
```

**Solution**:
```powershell
# Check reports directory exists
Test-Path .\reports\

# Create if missing
New-Item -ItemType Directory -Path .\reports\ -Force

# Check disk space
Get-PSDrive C | Select-Object Free

# Verify write permissions
$acl = Get-Acl .\reports\
$acl.Access

# Try without report generation:
.\Optimize-WindowsWSL.ps1 -Profile Balanced  # Skip -GenerateReport
```

### Issue: "Cannot open report file"

**Symptoms**: Report JSON file is corrupt or unreadable

**Solution**:
```powershell
# Verify file exists
Test-Path .\reports\optimization-report-*.json

# Try to parse
Get-Content .\reports\optimization-report-*.json | ConvertFrom-Json

# If corrupt, check:
# - Session was interrupted
# - Disk full during write
# - Antivirus interference

# Review interrupted session:
Get-Content .\reports\interrupted-session-*.json | ConvertFrom-Json
```

---

## General Troubleshooting

### Enable Verbose Logging

```powershell
# Run with verbose output
.\Optimize-WindowsWSL.ps1 -Profile Balanced -Verbose

# Redirect output to file
.\Optimize-WindowsWSL.ps1 -Profile Balanced -Verbose *> .\logs\optimization-log.txt
```

### Check System Requirements

```powershell
# PowerShell version
$PSVersionTable

# Operating System
[System.Environment]::OSVersion

# Free disk space
Get-PSDrive C | Select-Object Used,Free

# Memory
Get-CimInstance Win32_PhysicalMemory | Measure-Object -Property capacity -Sum
```

### Reset to Defaults

```powershell
# Use default configuration
.\Optimize-WindowsWSL.ps1 -Profile Conservative -PreviewOnly

# Restore default config
Copy-Item .\Legacy\professional-optimization-config_v2.0.json .\Config\default-config.json

# Reinstall dependencies
.\scripts\Install-Dependencies.ps1 -Force
```

### Clean Reinstall

```powershell
# 1. Backup custom configurations
Copy-Item .\config\*.yaml .\backup\

# 2. Remove modules
Remove-Module * -Force

# 3. Reinstall dependencies
.\scripts\Install-Dependencies.ps1 -Force

# 4. Test with preview mode
.\Optimize-WindowsWSL.ps1 -PreviewOnly
```

---

## Getting Additional Help

### Check Documentation

- **User Guide**: `docs\user_guide.md`
- **Technical Guide**: `docs\technical_guide.md`
- **README**: `README.md`

### Review Logs

```powershell
# Check session reports
Get-ChildItem .\reports\*.json | Sort-Object LastWriteTime -Descending | Select-Object -First 5

# Review latest report
Get-Content .\reports\optimization-report-*.json | ConvertFrom-Json | Format-List
```

### System Information Export

For support requests, export system info:

```powershell
# Export system information
$systemInfo = @{
    PSVersion = $PSVersionTable.PSVersion.ToString()
    OS = [System.Environment]::OSVersion.VersionString
    WSLVersion = (wsl --version 2>&1)
    Modules = (Get-Module -ListAvailable | Where-Object {$_.Name -like "*yaml*" -or $_.Name -like "*VHDX*"})
    DiskSpace = (Get-PSDrive C | Select-Object Used,Free)
}

$systemInfo | ConvertTo-Json -Depth 5 | Out-File .\system-info.json
```

---

## Common Error Messages Reference

| Error | Likely Cause | Quick Fix |
|-------|--------------|-----------|
| "powershell-yaml module not found" | Module not installed | Run `Install-Dependencies.ps1` |
| "Configuration file not found" | Wrong path | Use full path or check case |
| "Access Denied" | Not running as admin | Run PowerShell as Administrator |
| "VHDX file in use" | WSL running | Run `wsl --shutdown` |
| "OutOfMemoryException" | Insufficient RAM | Close apps, use Conservative profile |
| "Execution policy restriction" | Scripts disabled | Run `Set-ExecutionPolicy RemoteSigned` |
| "Module failed to load" | Syntax error | Check module file, restore from backup |

---

**Version**: 3.0  
**Last Updated**: October 20, 2025  
**For**: Troubleshooting and support

*If your issue is not listed here, check the technical documentation or create a detailed issue report.*
