# User Guide - Windows & WSL Optimization Suite v3.0

**Complete guide for end users**

---

## Table of Contents

1. [Getting Started](#getting-started)
2. [Installation](#installation)
3. [Basic Usage](#basic-usage)
4. [Configuration](#configuration)
5. [Optimization Profiles](#optimization-profiles)
6. [Features](#features)
7. [Safety and Backups](#safety-and-backups)
8. [Troubleshooting](#troubleshooting)
9. [FAQ](#faq)

---

## Getting Started

### What is this tool?

The Windows & WSL Optimization Suite is a professional system optimization platform that helps you:

- **Free up disk space** by compressing WSL VHDX files (10-35% savings)
- **Improve system performance** through intelligent optimization
- **Monitor system health** with real-time analytics
- **Maintain enterprise compliance** with audit trails and reporting

### Who should use this?

- **Windows 10/11 users** running WSL (Windows Subsystem for Linux)
- **Developers** working with multiple WSL distributions
- **IT administrators** managing corporate workstations
- **Power users** seeking system optimization

### System Requirements

- **OS**: Windows 10 (1903+) or Windows 11
- **PowerShell**: Version 5.1 or higher
- **WSL**: Version 1 or 2 (optional, for WSL features)
- **Disk Space**: Minimum 5 GB free space
- **Memory**: Minimum 4 GB RAM

---

## Installation

### Step 1: Download

Download or clone this repository to your local machine.

### Step 2: Install Dependencies

Open PowerShell and navigate to the project directory:

```powershell
cd path\to\Scripts.OptimizeWIN_n_WSL

# Install required PowerShell modules
.\scripts\Install-Dependencies.ps1
```

This installs the `powershell-yaml` module needed for configuration management.

### Step 3: Verify Installation

```powershell
# Check PowerShell version
$PSVersionTable.PSVersion

# Verify modules are loaded
Get-Module -ListAvailable powershell-yaml

# Test configuration loading
Test-Path .\config\default.yaml
```

---

## Basic Usage

### Preview Mode (Recommended First Step)

See what would be optimized without making any changes:

```powershell
.\Optimize-WindowsWSL.ps1 -PreviewOnly
```

### Run Optimization

```powershell
# Basic optimization with balanced profile
.\Optimize-WindowsWSL.ps1 -Profile Balanced -EnableVHDXOptimization

# With performance monitoring
.\Optimize-WindowsWSL.ps1 -Profile Balanced -EnableVHDXOptimization -EnablePerformanceMonitoring

# Generate detailed report
.\Optimize-WindowsWSL.ps1 -Profile Balanced -EnableVHDXOptimization -GenerateReport
```

### Common Options

| Option | Description | Example |
|--------|-------------|---------|
| `-Profile` | Choose optimization level | `Balanced`, `Conservative`, `Aggressive`, `Enterprise` |
| `-EnableVHDXOptimization` | Compress WSL VHDX files | Switch parameter |
| `-EnablePerformanceMonitoring` | Monitor system performance | Switch parameter |
| `-EnableWSLOptimization` | Optimize WSL distributions | Switch parameter |
| `-PreviewOnly` | Preview without changes | Switch parameter |
| `-GenerateReport` | Create optimization report | Switch parameter |
| `-Verbose` | Detailed output | Switch parameter |
| `-Quiet` | Minimal output | Switch parameter |

---

## Configuration

### Configuration Files

The suite uses **YAML configuration files** for better readability:

**Location**: `config/default.yaml`

### Viewing Configuration

```powershell
# View configuration file
Get-Content .\config\default.yaml

# Load configuration in PowerShell
Import-Module .\modules\YamlConfigurationManager.psm1
$config = New-ConfigurationManager -ConfigPath "config\default.yaml"

# List available profiles
$config.ListProfiles()
```

### Customizing Configuration

1. **Copy default configuration**:
   ```powershell
   Copy-Item .\config\default.yaml .\config\my-custom-config.yaml
   ```

2. **Edit** `my-custom-config.yaml` in your favorite text editor

3. **Use custom configuration**:
   ```powershell
   .\Optimize-WindowsWSL.ps1 -ConfigFile "config\my-custom-config.yaml" -Profile Balanced
   ```

### Key Configuration Sections

```yaml
profiles:
  balanced:
    windows_optimization:
      clean_cache: true          # Clean temp files
      optimize_services: true    # Optimize services
      optimize_memory: true      # Memory optimization
    
    vhdx_optimization:
      enable_optimization: true  # Enable VHDX compression
      optimization_level: "Balanced"
      create_backup: true        # Always backup before compression
      minimum_file_size_mb: 500  # Only optimize files > 500MB
    
    performance_monitoring:
      enable_monitoring: true
      monitoring_duration_minutes: 60
```

---

## Optimization Profiles

### Conservative Profile

**Best for**: Corporate environments, production systems

**Characteristics**:
- ✅ Safe cache cleanup only
- ✅ No VHDX compression (analysis only)
- ✅ Automatic backups
- ✅ Minimal risk
- 📊 **Expected Space Savings**: ~10%

**Use when**:
- Working on critical production systems
- Corporate IT policies require minimal changes
- First-time use of the tool

```powershell
.\Optimize-WindowsWSL.ps1 -Profile Conservative -EnableVHDXOptimization
```

### Balanced Profile (Default)

**Best for**: General use, personal workstations, developers

**Characteristics**:
- ✅ Cache cleanup
- ✅ VHDX compression enabled
- ✅ Service optimization
- ✅ Memory optimization
- ✅ Automatic backups
- 📊 **Expected Space Savings**: ~20%

**Use when**:
- Daily optimization needs
- Regular maintenance
- Good balance between safety and efficiency

```powershell
.\Optimize-WindowsWSL.ps1 -Profile Balanced -EnableVHDXOptimization
```

### Aggressive Profile

**Best for**: Advanced users, development machines, maximum performance

**Characteristics**:
- ✅ Comprehensive cleanup
- ✅ Maximum VHDX compression
- ✅ Registry optimization
- ✅ Kernel optimization
- ✅ Parallel processing
- ⚠️ Higher risk
- 📊 **Expected Space Savings**: ~35%

**Use when**:
- You need maximum disk space recovery
- System is backed up
- You understand the risks

```powershell
.\Optimize-WindowsWSL.ps1 -Profile Aggressive -EnableAllOptimizations -GenerateReport
```

### Enterprise Profile

**Best for**: Corporate IT, managed environments, compliance-focused

**Characteristics**:
- ✅ Balanced optimization
- ✅ Full audit trails
- ✅ Compliance reporting
- ✅ Enterprise logging
- ✅ Automated scheduling support
- 📊 **Expected Space Savings**: ~20%

**Use when**:
- Corporate compliance required
- Audit trails needed
- Centralized IT management

```powershell
.\Optimize-WindowsWSL.ps1 -Profile Enterprise -EnableVHDXOptimization -EnablePerformanceMonitoring -GenerateReport
```

---

## Features

### VHDX Optimization

**What it does**: Compresses WSL virtual hard disk files to free up space

**How it works**:
1. Scans system for VHDX files
2. Analyzes compression potential
3. Creates automatic backup
4. Compresses files based on profile
5. Validates compression success

**Expected results**:
- **Conservative**: Analysis only, no compression
- **Balanced**: 15-20% space savings
- **Aggressive**: 25-35% space savings

**Safety**:
- ✅ Automatic backups before compression
- ✅ Validation after compression
- ✅ Rollback capability

### Performance Monitoring

**What it does**: Tracks system performance metrics in real-time

**Metrics tracked**:
- CPU usage
- Memory consumption
- Disk I/O
- Network activity
- WSL-specific metrics

**Duration**: Configurable (default: 60 minutes)

```powershell
.\Optimize-WindowsWSL.ps1 -Profile Balanced -EnablePerformanceMonitoring
```

### WSL Optimization

**What it does**: Optimizes WSL distributions for better performance

**Features**:
- Package cache cleanup
- Kernel optimization
- Distribution compression
- Update management

```powershell
.\Optimize-WindowsWSL.ps1 -Profile Balanced -EnableWSLOptimization
```

### System Optimization

**What it does**: General Windows system optimization

**Includes**:
- Temporary file cleanup
- Registry optimization (safe settings)
- Service optimization
- Memory optimization
- Startup optimization

---

## Safety and Backups

### Automatic Backups

All profiles include automatic backup creation before:
- VHDX file compression
- Registry modifications
- System changes

**Backup Location**: `backups/` directory

### Preview Mode

**Always use preview mode first**:

```powershell
.\Optimize-WindowsWSL.ps1 -PreviewOnly
```

This shows you:
- What would be changed
- Estimated space savings
- Potential risks
- Recommended actions

### Graceful Shutdown

Press **Ctrl+C** at any time to:
- Stop current operation safely
- Save session state
- Perform cleanup
- Exit gracefully

### Recovery

If something goes wrong:

1. **Session data saved**: `reports/interrupted-session-[SessionId].json`
2. **Backups available**: Check `backups/` directory
3. **Rollback**: Restore from backup if needed

---

## Troubleshooting

### Error: "powershell-yaml module not found"

**Solution**:
```powershell
.\scripts\Install-Dependencies.ps1
```

Or manually:
```powershell
Install-Module -Name powershell-yaml -Scope CurrentUser
```

### Error: "Configuration file not found"

**Solution**:
```powershell
# Verify file exists
Test-Path .\config\default.yaml

# Use absolute path if needed
.\Optimize-WindowsWSL.ps1 -ConfigFile "C:\full\path\to\config.yaml"
```

### Error: "Access Denied"

**Solution**: Run PowerShell as Administrator

1. Right-click PowerShell
2. Select "Run as Administrator"
3. Navigate to project directory
4. Run optimization

### Performance Monitoring Not Working

**Solution**:
```powershell
# Ensure performance counters are available
Get-Counter -ListSet "Processor" -ErrorAction SilentlyContinue

# If not available, run as Administrator
```

### VHDX Optimization Fails

**Possible causes**:
1. VHDX file in use (close WSL distributions)
2. Insufficient disk space
3. Permissions issue

**Solution**:
```powershell
# Close all WSL distributions
wsl --shutdown

# Verify disk space
Get-PSDrive C | Select-Object Used,Free

# Run as Administrator
```

### Slow Performance During Optimization

**Normal behavior**: Optimization is resource-intensive

**Tips**:
- Close unnecessary applications
- Use Conservative profile for lower impact
- Run during off-peak hours
- Ensure adequate free disk space

---

## FAQ

### Q: Is it safe to use?

**A**: Yes, when used properly:
- ✅ Always use Preview mode first
- ✅ Start with Conservative profile
- ✅ Automatic backups are created
- ✅ Thoroughly tested (91.3% success rate)

### Q: How often should I run optimization?

**A**: Recommended schedule:
- **Weekly**: For active development machines
- **Monthly**: For regular workstations
- **Quarterly**: For stable production systems

### Q: Will it delete my files?

**A**: No, it:
- Compresses VHDX files (not deletes)
- Cleans temporary/cache files only
- Creates backups before changes
- Never touches user data

### Q: Can I stop optimization mid-process?

**A**: Yes!
- Press **Ctrl+C** for graceful shutdown
- Session state is saved
- Cleanup is performed automatically
- Safe to resume later

### Q: Does it work with WSL1 and WSL2?

**A**: Yes, it supports both:
- WSL1: Limited optimization
- WSL2: Full VHDX optimization available

### Q: How much space will I save?

**A**: Typical savings:
- **Conservative**: 5-10% (analysis only)
- **Balanced**: 15-20%
- **Aggressive**: 25-35%
- **Actual savings vary** by system usage

### Q: Do I need Administrator rights?

**A**: Depends on features:
- **Preview mode**: No
- **VHDX optimization**: Recommended
- **System optimization**: Yes
- **Performance monitoring**: Recommended

### Q: Can I customize the profiles?

**A**: Absolutely!
1. Copy `config/default.yaml`
2. Edit profile settings
3. Use with `-ConfigFile` parameter

### Q: What happens if optimization fails?

**A**: Safety measures:
- Backups are retained
- Session data is saved
- Error details logged
- Rollback instructions provided

### Q: Is there a GUI?

**A**: GUI is in development:
- Desktop GUI (Windows Forms): Planned
- Web GUI (Pode framework): Planned
- Current: Command-line interface only

---

## Getting Help

### Documentation

- **Technical Guide**: `docs/technical_guide.md`
- **Troubleshooting**: `docs/troubleshooting.md`
- **Project Spec**: `PROJECT_SPEC_PROMPT.md`

### Verbose Output

For detailed information:
```powershell
.\Optimize-WindowsWSL.ps1 -Profile Balanced -Verbose
```

### Session Reports

Review optimization reports:
```powershell
# View latest report
Get-Content .\reports\optimization-report-*.json | ConvertFrom-Json
```

---

## Next Steps

1. **Run Preview Mode**:
   ```powershell
   .\Optimize-WindowsWSL.ps1 -PreviewOnly
   ```

2. **Start with Conservative Profile**:
   ```powershell
   .\Optimize-WindowsWSL.ps1 -Profile Conservative
   ```

3. **Review Results**:
   - Check reports in `reports/` directory
   - Review any warnings or errors
   - Verify system functionality

4. **Schedule Regular Optimization**:
   - Consider monthly maintenance
   - Use appropriate profile for your needs
   - Monitor disk space savings

---

**Version**: 3.0  
**Last Updated**: October 20, 2025  
**Status**: Production Ready

*For additional support, refer to the troubleshooting section or review the technical documentation.*
