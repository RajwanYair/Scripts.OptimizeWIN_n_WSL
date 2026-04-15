# Enhanced Windows & WSL Optimization Script - New Features Guide

## Overview
The script has been significantly enhanced with advanced Windows optimization features. All new features are thoroughly documented and designed with safety as the top priority.

## New Advanced Optimization Features

### 1. Hibernation Management (`-DisableHibernation`)
**What it does:** Disables Windows hibernation and removes the hibernation file (hiberfil.sys)
**Benefits:** 
- Frees up disk space equal to your RAM size (often 8-32GB)
- Slightly improves boot time
- Reduces disk wear from hibernation writes

**Safe to use:** Yes, unless you specifically use hibernation or fast startup
**Example:** `.\Optimize_Windows_and_WSL.ps1 -DisableHibernation -DryRun`

### 2. Page File Optimization (`-OptimizePageFile`)
**What it does:** Configures virtual memory for optimal performance
**Benefits:**
- Improves system stability
- Optimizes page file size and location
- Better memory management

**Safe to use:** Yes, uses Windows' recommended automatic management
**Example:** `.\Optimize_Windows_and_WSL.ps1 -OptimizePageFile -DryRun`

### 3. Service Optimization (`-OptimizeServices`)
**What it does:** Sets unnecessary services to Manual startup instead of Automatic
**Benefits:**
- Faster boot times
- Reduced background resource usage
- Improved system responsiveness

**Safe to use:** Yes, services are set to Manual (not disabled) so they start if needed
**Services optimized:** Fax, Windows Search (if indexing disabled), Print Spooler, BITS, and others
**Example:** `.\Optimize_Windows_and_WSL.ps1 -OptimizeServices -DryRun`

### 4. Power Optimization (`-OptimizePower`)
**What it does:** Applies high-performance power settings
**Benefits:**
- Maximum system responsiveness
- Disables USB selective suspend (prevents device issues)
- Optimizes processor power management

**Safe to use:** Yes, but may increase power consumption on laptops
**Example:** `.\Optimize_Windows_and_WSL.ps1 -OptimizePower -DryRun`

### 5. Event Log Cleanup (`-CleanEventLogs`)
**What it does:** Clears accumulated Windows Event Logs
**Benefits:**
- Reclaims disk space (can be several GB)
- Improves Event Viewer performance
- Removes old, unnecessary log entries

**Safe to use:** Yes, only clears logs that are safe to remove
**Example:** `.\Optimize_Windows_and_WSL.ps1 -CleanEventLogs -DryRun`

### 6. Search Indexing Control (`-DisableIndexing`)
**What it does:** Disables Windows Search indexing service
**Benefits:**
- Reduces background disk activity
- Improves SSD lifespan
- Decreases CPU usage

**Trade-off:** File searches become slower (real-time instead of indexed)
**Safe to use:** Yes, search still works but is slower
**Example:** `.\Optimize_Windows_and_WSL.ps1 -DisableIndexing -DryRun`

### 7. Network Optimization (`-OptimizeNetwork`)
**What it does:** Applies network performance optimizations
**Benefits:**
- Better network throughput
- Reduced latency
- Optimized TCP settings

**Safe to use:** Yes, uses Windows-supported optimizations

**Example:** `.\Optimize_Windows_and_WSL.ps1 -OptimizeNetwork -DryRun`

### 8. All Advanced Features (`-AdvancedOptimizations`)
**What it does:** Enables ALL advanced optimization features in one command
**Benefits:** Complete system optimization with single parameter
**Equivalent to:** Using all individual optimization flags together

**Example:** `.\Optimize_Windows_and_WSL.ps1 -AdvancedOptimizations -DryRun`

### 9. WSL Advanced Optimization (`-EnableWSLOptimization`)
**Available in:** `Optimize_Windows_WSL_Professional.ps1`

**What it does:** Runs the comprehensive WSL cleanup suite with Linux-side maintenance and VHDX compaction tailored to the selected optimization profile.
**Benefits:**
- Cleans package caches, logs, and temporary data across all WSL distributions
- Compacts VHDX files and enforces sparse file settings for better disk utilization
- Optional distribution performance benchmarking for Enterprise profile runs

**Safe to use:** Yes—respects Preview mode (`-PreviewOnly`) for dry runs and honours profile-specific aggressiveness.

**Example:** `.\Optimize_Windows_WSL_Professional.ps1 -OptimizationProfile Aggressive -EnableWSLOptimization -PreviewOnly`

### 10. Windows Component Cleanup (`-EnableComponentCleanup`)
**Available in:** `Optimize_Windows_WSL_Professional.ps1`

**What it does:** Performs a deep servicing of the Windows Component Store (WinSxS) using the Deployment Image Servicing and Management (DISM) tool.
**Benefits:**
- Reduces the on-disk size of the WinSxS folder by removing superseded and unused component versions.
- Can reclaim several gigabytes of disk space.
- Helps maintain system health and stability.

**Safe to use:** Yes—leverages standard Windows maintenance tools. Respects Preview mode (`-PreviewOnly`).

**Example:** `.\Optimize_Windows_WSL_Professional.ps1 -EnableComponentCleanup -PreviewOnly`

### 11. Advanced Network Optimization (`-EnableNetworkOptimization`)
**Available in:** `Optimize_Windows_WSL_Professional.ps1`

**What it does:** Applies advanced TCP/IP and network adapter settings to improve network performance, throughput, and latency.
**Benefits:**
- Enables ECN Capability for better congestion management.
- Sets the TCP Congestion Provider to CTCP for high-speed networks.
- Configures Receive Segment Coalescing (RSC) and Receive Side Scaling (RSS) on network adapters.

**Safe to use:** Yes—these are standard, albeit advanced, Windows networking settings. Respects Preview mode (`-PreviewOnly`).

**Example:** `.\Optimize_Windows_WSL_Professional.ps1 -EnableNetworkOptimization -PreviewOnly`

### 12. Service Optimization (`-EnableServiceOptimization`)
**Available in:** `Optimize_Windows_WSL_Professional.ps1`

**What it does:** Sets a curated list of non-essential Windows services to a `Manual` startup type.
**Benefits:**
- Reduces the system's baseline resource consumption (CPU and memory).
- Can improve boot times and overall system responsiveness.
- Enhances security by not running unnecessary services automatically.

**Safe to use:** Yes—services are not disabled, only set to `Manual`. They will still start if an application or another service requires them. Respects Preview mode (`-PreviewOnly`).

**Example:** `.\Optimize_Windows_WSL_Professional.ps1 -EnableServiceOptimization -PreviewOnly`

### 13. Power Management Optimization (`-EnablePowerOptimization`)
**Available in:** `Optimize_Windows_WSL_Professional.ps1`

**What it does:** Applies advanced power management settings and CPU frequency optimizations for maximum performance.
**Benefits:**
- Sets high-performance power plan for optimal CPU performance
- Optimizes CPU power management settings
- Enhances system responsiveness and processing speed

**Safe to use:** Yes—uses Windows' built-in power management features. Respects Preview mode (`-PreviewOnly`).

**Example:** `.\Optimize_Windows_WSL_Professional.ps1 -EnablePowerOptimization -PreviewOnly`

### 14. GPU Optimization (`-EnableGPUOptimization`)
**Available in:** `Optimize_Windows_WSL_Professional.ps1`

**What it does:** Optimizes graphics drivers and GPU performance settings for better visual performance and gaming.
**Benefits:**
- Enables GPU hardware scheduling for improved performance
- Optimizes DirectX settings for better graphics performance
- Enhances GPU-accelerated applications performance

**Safe to use:** Yes—uses standard Windows GPU optimization features. Respects Preview mode (`-PreviewOnly`).

**Example:** `.\Optimize_Windows_WSL_Professional.ps1 -EnableGPUOptimization -PreviewOnly`

### 15. Storage Optimization (`-EnableStorageOptimization`)
**Available in:** `Optimize_Windows_WSL_Professional.ps1`

**What it does:** Performs disk defragmentation, SSD TRIM optimization, and storage performance enhancements.
**Benefits:**
- Enables TRIM for SSDs to maintain performance over time
- Analyzes and optimizes disk performance
- Improves file system efficiency and read/write speeds

**Safe to use:** Yes—uses Windows' built-in storage optimization tools. Respects Preview mode (`-PreviewOnly`).

**Example:** `.\Optimize_Windows_WSL_Professional.ps1 -EnableStorageOptimization -PreviewOnly`

### 16. Memory Optimization (`-EnableMemoryOptimization`)
**Available in:** `Optimize_Windows_WSL_Professional.ps1`

**What it does:** Advanced memory management and page file optimization for better RAM utilization.
**Benefits:**
- Optimizes virtual memory settings based on available RAM
- Disables paging executive on systems with sufficient memory
- Optimizes system cache for better performance

**Safe to use:** Yes—applies safe memory optimizations based on system specifications. Respects Preview mode (`-PreviewOnly`).

**Example:** `.\Optimize_Windows_WSL_Professional.ps1 -EnableMemoryOptimization -PreviewOnly`

### 17. Security Hardening (`-EnableSecurityHardening`)
**Available in:** `Optimize_Windows_WSL_Professional.ps1`

**What it does:** Applies security optimizations and Windows Defender tuning for enhanced system protection.
**Benefits:**
- Enables controlled folder access and PUA protection
- Optimizes Windows Defender settings for better security
- Ensures Windows Firewall is properly configured

**Safe to use:** Yes—applies security best practices without breaking functionality. Respects Preview mode (`-PreviewOnly`).

**Example:** `.\Optimize_Windows_WSL_Professional.ps1 -EnableSecurityHardening -PreviewOnly`

### 18. Application Optimization (`-EnableApplicationOptimization`)
**Available in:** `Optimize_Windows_WSL_Professional.ps1`

**What it does:** Manages startup programs and removes unused applications to improve boot times and system performance.
**Benefits:**
- Disables unnecessary startup programs for faster boot times
- Reduces system resource consumption during startup
- Improves overall system responsiveness

**Safe to use:** Yes—only disables non-essential startup programs. Respects Preview mode (`-PreviewOnly`).

**Example:** `.\Optimize_Windows_WSL_Professional.ps1 -EnableApplicationOptimization -PreviewOnly`

### 19. Registry Deep Clean (`-EnableRegistryDeepClean`)
**Available in:** `Optimize_Windows_WSL_Professional.ps1`

**What it does:** Performs advanced registry cleanup and optimization to remove obsolete entries and improve system performance.
**Benefits:**
- Cleans up old Windows Update registry entries
- Removes obsolete MUI cache entries
- Improves registry performance and reduces size

**Safe to use:** Yes—only removes safe-to-delete registry entries. Respects Preview mode (`-PreviewOnly`).

**Example:** `.\Optimize_Windows_WSL_Professional.ps1 -EnableRegistryDeepClean -PreviewOnly`

### 20. Thermal Optimization (`-EnableThermalOptimization`)
**Available in:** `Optimize_Windows_WSL_Professional.ps1`

**What it does:** Optimizes CPU thermal management and cooling to maintain optimal performance under load.
**Benefits:**
- Sets aggressive CPU throttling on high temperatures
- Monitors system temperatures for thermal awareness
- Optimizes performance boost modes for thermal efficiency

**Safe to use:** Yes—uses Windows' built-in thermal management. Respects Preview mode (`-PreviewOnly`).

**Example:** `.\Optimize_Windows_WSL_Professional.ps1 -EnableThermalOptimization -PreviewOnly`

### 21. Network Security (`-EnableNetworkSecurity`)
**Available in:** `Optimize_Windows_WSL_Professional.ps1`

**What it does:** Applies DNS optimizations and network security enhancements for safer and faster internet connectivity.
**Benefits:**
- Sets secure DNS servers (Cloudflare) for better privacy and performance
- Enables DNS over HTTPS for enhanced security
- Optimizes network security settings

**Safe to use:** Yes—uses reputable DNS providers and standard security features. Respects Preview mode (`-PreviewOnly`).

**Example:** `.\Optimize_Windows_WSL_Professional.ps1 -EnableNetworkSecurity -PreviewOnly`

### 22. System Monitoring (`-EnableSystemMonitoring`)
**Available in:** `Optimize_Windows_WSL_Professional.ps1`

**What it does:** Enables real-time system monitoring and performance alerts to track system health and performance.
**Benefits:**
- Provides real-time CPU, memory, and disk usage monitoring
- Displays current system performance metrics
- Enables proactive system health monitoring

**Safe to use:** Yes—only reads system metrics without making changes. Respects Preview mode (`-PreviewOnly`).

**Example:** `.\Optimize_Windows_WSL_Professional.ps1 -EnableSystemMonitoring -PreviewOnly`

### 10. Component Store Servicing (`-EnableComponentCleanup`)
**Available in:** `Optimize_Windows_WSL_Professional.ps1`

**What it does:** Automates DISM component store maintenance, optionally including `/ResetBase` for deeper servicing cleanup on aggressive profiles.
**Benefits:**
- Reduces WinSxS footprint with pre/post size analytics
- Flags when cleanup is recommended by DISM
- Preserves reporting data for audit trails

**Safe to use:** Recommended to review warnings when `/ResetBase` is applied, as rollback of existing updates is disabled.

**Example:** `.\Optimize_Windows_WSL_Professional.ps1 -OptimizationProfile Enterprise -EnableComponentCleanup`

### Safe Testing (Recommended First)
```powershell
# Test all features without making changes
.\Optimize_Windows_and_WSL.ps1 -AdvancedOptimizations -DryRun

# Test specific features
.\Optimize_Windows_and_WSL.ps1 -DisableHibernation -OptimizeServices -DryRun
```

### Actual Optimization (Run as Administrator)
```powershell
# Apply all advanced optimizations
.\Optimize_Windows_and_WSL.ps1 -AdvancedOptimizations

# Apply only specific optimizations
.\Optimize_Windows_and_WSL.ps1 -DisableHibernation -OptimizePageFile -CleanEventLogs

# Combine with existing features
.\Optimize_Windows_and_WSL.ps1 -DeepWindowsClean -AdvancedOptimizations -Aggressive
```

## Safety Features

### Built-in Protections
- **Dry Run Mode:** Test everything safely before applying changes
- **Comprehensive Error Handling:** Script continues even if individual operations fail
- **Detailed Logging:** Every operation is logged with results
- **Safe Defaults:** Conservative settings that maintain system stability
- **Manual Service Setting:** Services set to Manual (not Disabled) for safety

### Validation Features
- **Current State Checking:** Verifies current settings before making changes
- **Operation Tracking:** Detailed success/failure reporting
- **Space Monitoring:** Tracks disk space changes
- **Rollback Information:** Clear documentation of what was changed

## Monitoring Results

### Summary Report
The script provides a comprehensive summary showing:
- Total operations performed
- Success/failure counts
- Disk space recovered
- Detailed operation results
- Recommendations for restart (if needed)

### Log Files
Complete logs are saved with timestamps for troubleshooting and audit purposes.

## Recommendations

### First-Time Users
1. **Always start with -DryRun** to see what would be changed
2. **Review the summary** to understand the impact
3. **Apply changes gradually** using individual parameters
4. **Monitor system behavior** after changes

### Power Users
- Use `-AdvancedOptimizations` for complete optimization
- Combine with existing parameters like `-Aggressive` for maximum cleanup
- Regular maintenance: Run monthly with `-CleanEventLogs` and basic cleanup

### Performance-Critical Systems
- Use `-OptimizePower -OptimizeNetwork -DisableIndexing` for maximum performance
- Consider hibernation impact on laptops before using `-DisableHibernation`
- Monitor power consumption changes with `-OptimizePower`

## Troubleshooting

### Common Issues
- **Admin Rights Required:** Script must run as Administrator for most optimizations
- **Restart Required:** Some changes (page file, power settings) require restart
- **Service Dependencies:** Some services may restart automatically if needed by other applications

### Reverting Changes
- Most changes can be reverted through Windows Settings
- Service changes: Set services back to Automatic in Services.msc
- Power settings: Change power plan in Power Options
- Hibernation: Run `powercfg /hibernate on` in elevated command prompt

## System Requirements
- Windows 10/11
- PowerShell 5.1 or later
- Administrator privileges
- Sufficient disk space for operations

The enhanced script maintains all original functionality while adding powerful new optimization capabilities, all with comprehensive safety measures and detailed documentation.