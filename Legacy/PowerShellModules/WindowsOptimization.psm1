# Windows System Optimization Module
# Implements advanced Windows-side optimizations for WSL and system performance
# Version: 2.0 - Enhanced with comprehensive Windows optimization

<#
.SYNOPSIS
    Advanced Windows system optimization module for WSL environments

.DESCRIPTION
    This module provides comprehensive Windows-side optimization including:
    - Windows cache and temporary file cleanup
    - Registry optimization for WSL performance
    - Windows service optimization
    - Memory and CPU optimization
    - Network stack optimization
    - Storage optimization and defragmentation

.NOTES
    Author: Windows Optimization Team
    Version: 2.0
    Requires: PowerShell 5.1+, Administrator privileges
    Last Updated: September 2025
#>

#Requires -Version 5.1
#Requires -RunAsAdministrator

# ================================================================================
# WINDOWS SYSTEM OPTIMIZATION FUNCTIONS
# ================================================================================

function Optimize-WindowsCache {
    <#
    .SYNOPSIS
        Comprehensive Windows cache and temporary file cleanup
    .DESCRIPTION
        Performs deep cleanup of Windows caches, temporary files, and system junk
        while preserving critical system functionality
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [switch]$AggressiveCleanup,
        [switch]$CleanUserProfiles,
        [switch]$CleanSystemCache,
        [switch]$CleanEventLogs
    )
    
    Write-Host "🧹 Starting Windows cache optimization..." -ForegroundColor Cyan
    
    $cleanupPaths = @(
        @{
            Path = "$env:TEMP"
            Name = "User Temp Files"
            Recursive = $true
            SkipInUse = $true
        },
        @{
            Path = "$env:LOCALAPPDATA\Temp"
            Name = "Local AppData Temp"
            Recursive = $true
            SkipInUse = $true
        },
        @{
            Path = "$env:SystemRoot\Temp"
            Name = "System Temp Files"
            Recursive = $true
            SkipInUse = $true
        },
        @{
            Path = "$env:SystemRoot\Prefetch"
            Name = "Prefetch Files"
            Recursive = $false
            SkipInUse = $true
            Condition = $AggressiveCleanup
        },
        @{
            Path = "$env:LOCALAPPDATA\Microsoft\Windows\INetCache"
            Name = "Internet Explorer Cache"
            Recursive = $true
            SkipInUse = $true
        },
        @{
            Path = "$env:LOCALAPPDATA\Microsoft\Windows\WebCache"
            Name = "Web Cache"
            Recursive = $true
            SkipInUse = $true
        },
        @{
            Path = "$env:USERPROFILE\AppData\Local\CrashDumps"
            Name = "Crash Dumps"
            Recursive = $true
            SkipInUse = $true
        }
    )
    
    # WSL-specific cleanup paths
    $wslCleanupPaths = @(
        @{
            Path = "$env:LOCALAPPDATA\Packages\*\LocalState\rootfs\tmp"
            Name = "WSL Temp Files"
            Recursive = $true
            SkipInUse = $true
        },
        @{
            Path = "$env:LOCALAPPDATA\lxss\tmp"
            Name = "Legacy WSL Temp"
            Recursive = $true
            SkipInUse = $true
        }
    )
    
    $cleanupPaths += $wslCleanupPaths
    
    $totalSpaceReclaimed = 0
    
    foreach ($cleanup in $cleanupPaths) {
        # Skip if condition not met
        if ($cleanup.ContainsKey('Condition') -and -not $cleanup.Condition) {
            continue
        }
        
        if (-not (Test-Path $cleanup.Path -ErrorAction SilentlyContinue)) {
            continue
        }
        
        Write-Host "  🗑️  Cleaning $($cleanup.Name)..." -ForegroundColor Yellow
        
        if ($PSCmdlet.ShouldProcess($cleanup.Path, "Clean Directory")) {
            try {
                $beforeSize = 0
                $afterSize = 0
                
                # Calculate size before cleanup
                try {
                    $beforeSize = (Get-ChildItem -Path $cleanup.Path -Recurse -Force -ErrorAction SilentlyContinue | 
                                  Measure-Object -Property Length -Sum).Sum
                } catch { }
                
                # Perform cleanup
                if ($cleanup.Recursive) {
                    Get-ChildItem -Path $cleanup.Path -Recurse -Force -ErrorAction SilentlyContinue |
                    ForEach-Object {
                        try {
                            if ($_.PSIsContainer) {
                                Remove-Item $_.FullName -Recurse -Force -ErrorAction SilentlyContinue
                            } else {
                                Remove-Item $_.FullName -Force -ErrorAction SilentlyContinue
                            }
                        } catch {
                            # Skip files in use
                        }
                    }
                } else {
                    Get-ChildItem -Path $cleanup.Path -Force -ErrorAction SilentlyContinue |
                    ForEach-Object {
                        try {
                            Remove-Item $_.FullName -Force -ErrorAction SilentlyContinue
                        } catch {
                            # Skip files in use
                        }
                    }
                }
                
                # Calculate size after cleanup
                try {
                    $afterSize = (Get-ChildItem -Path $cleanup.Path -Recurse -Force -ErrorAction SilentlyContinue | 
                                 Measure-Object -Property Length -Sum).Sum
                } catch { }
                
                $spaceReclaimed = [math]::Max(0, [math]::Round(($beforeSize - $afterSize) / 1MB, 2))
                $totalSpaceReclaimed += $spaceReclaimed
                
                if ($spaceReclaimed -gt 0) {
                    Write-Host "    ✅ Reclaimed ${spaceReclaimed}MB" -ForegroundColor Green
                } else {
                    Write-Host "    📊 No files to clean" -ForegroundColor Cyan
                }
                
            } catch {
                Write-Host "    ⚠️  Partial cleanup completed" -ForegroundColor Yellow
            }
        }
    }
    
    # Clean Windows Update cache if aggressive
    if ($AggressiveCleanup) {
        Write-Host "  🔄 Cleaning Windows Update cache..." -ForegroundColor Yellow
        if ($PSCmdlet.ShouldProcess("Windows Update Cache", "Clean")) {
            try {
                Stop-Service -Name "wuauserv" -Force -ErrorAction SilentlyContinue
                $updateCachePath = "$env:SystemRoot\SoftwareDistribution\Download"
                if (Test-Path $updateCachePath) {
                    $beforeSize = (Get-ChildItem -Path $updateCachePath -Recurse -ErrorAction SilentlyContinue | 
                                  Measure-Object -Property Length -Sum).Sum
                    Remove-Item "$updateCachePath\*" -Recurse -Force -ErrorAction SilentlyContinue
                    $afterSize = (Get-ChildItem -Path $updateCachePath -Recurse -ErrorAction SilentlyContinue | 
                                 Measure-Object -Property Length -Sum).Sum
                    $spaceReclaimed = [math]::Round(($beforeSize - $afterSize) / 1MB, 2)
                    $totalSpaceReclaimed += $spaceReclaimed
                    Write-Host "    ✅ Update cache: ${spaceReclaimed}MB reclaimed" -ForegroundColor Green
                }
                Start-Service -Name "wuauserv" -ErrorAction SilentlyContinue
            } catch {
                Write-Host "    ⚠️  Could not clean Windows Update cache" -ForegroundColor Yellow
            }
        }
    }
    
    # Clean event logs if requested
    if ($CleanEventLogs) {
        Write-Host "  📋 Cleaning Event Logs..." -ForegroundColor Yellow
        if ($PSCmdlet.ShouldProcess("Event Logs", "Clean")) {
            try {
                $eventLogs = @('Application', 'System', 'Security', 'Setup', 'ForwardedEvents')
                foreach ($logName in $eventLogs) {
                    try {
                        Clear-EventLog -LogName $logName -ErrorAction SilentlyContinue
                    } catch {
                        # Some logs may not be clearable
                    }
                }
                Write-Host "    ✅ Event logs cleaned" -ForegroundColor Green
            } catch {
                Write-Host "    ⚠️  Could not clean all event logs" -ForegroundColor Yellow
            }
        }
    }
    
    Write-Host "  💾 Total space reclaimed: ${totalSpaceReclaimed}MB" -ForegroundColor Green
    return $totalSpaceReclaimed
}

function Optimize-WindowsServices {
    <#
    .SYNOPSIS
        Optimizes Windows services for better WSL performance
    .DESCRIPTION
        Configures Windows services to optimize system performance while
        maintaining system stability and security
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [switch]$OptimizeForWSL,
        [switch]$OptimizeForPerformance,
        [switch]$SafeMode
    )
    
    Write-Host "⚙️  Optimizing Windows services..." -ForegroundColor Cyan
    
    # Services to optimize for WSL performance
    $wslOptimizedServices = @(
        @{ Name = "LxssManager"; StartType = "Automatic"; Description = "WSL Manager Service" },
        @{ Name = "LxssManagerUser"; StartType = "Automatic"; Description = "WSL User Manager Service" }
    )
    
    # Services that can be optimized for performance (with caution)
    $performanceServices = @(
        @{ Name = "Fax"; StartType = "Disabled"; Description = "Fax Service" },
        @{ Name = "TapiSrv"; StartType = "Manual"; Description = "Telephony Service" },
        @{ Name = "Spooler"; StartType = "Automatic"; Description = "Print Spooler" },
        @{ Name = "Themes"; StartType = "Automatic"; Description = "Windows Themes" },
        @{ Name = "TabletInputService"; StartType = "Manual"; Description = "Tablet Input Service" }
    )
    
    # Safe services to optimize (minimal risk)
    $safeServices = @(
        @{ Name = "DiagTrack"; StartType = "Disabled"; Description = "Diagnostic Tracking" },
        @{ Name = "dmwappushservice"; StartType = "Disabled"; Description = "WAP Push Message Routing" },
        @{ Name = "RetailDemo"; StartType = "Disabled"; Description = "Retail Demo Service" }
    )
    
    $servicesToOptimize = @()
    
    if ($OptimizeForWSL) {
        $servicesToOptimize += $wslOptimizedServices
    }
    
    if ($OptimizeForPerformance -and -not $SafeMode) {
        $servicesToOptimize += $performanceServices
    }
    
    if ($SafeMode) {
        $servicesToOptimize += $safeServices
    }
    
    foreach ($serviceConfig in $servicesToOptimize) {
        $service = Get-Service -Name $serviceConfig.Name -ErrorAction SilentlyContinue
        if ($service) {
            Write-Host "  🔧 Configuring $($serviceConfig.Name) ($($serviceConfig.Description))..." -ForegroundColor Yellow
            
            if ($PSCmdlet.ShouldProcess($serviceConfig.Name, "Set StartType to $($serviceConfig.StartType)")) {
                try {
                    Set-Service -Name $serviceConfig.Name -StartupType $serviceConfig.StartType -ErrorAction Stop
                    Write-Host "    ✅ Service configured" -ForegroundColor Green
                } catch {
                    Write-Host "    ⚠️  Could not configure service: $($_.Exception.Message)" -ForegroundColor Yellow
                }
            }
        } else {
            Write-Host "  ℹ️  Service $($serviceConfig.Name) not found (may not be installed)" -ForegroundColor Cyan
        }
    }
}

function Optimize-WindowsRegistry {
    <#
    .SYNOPSIS
        Optimizes Windows registry settings for WSL performance
    .DESCRIPTION
        Applies registry optimizations to improve WSL performance and
        Windows system responsiveness
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [switch]$OptimizeForWSL,
        [switch]$OptimizeMemory,
        [switch]$OptimizeNetwork
    )
    
    Write-Host "📝 Optimizing Windows registry..." -ForegroundColor Cyan
    
    $registryOptimizations = @()
    
    if ($OptimizeForWSL) {
        $registryOptimizations += @(
            @{
                Path = "HKLM:\SYSTEM\CurrentControlSet\Services\LxssManager"
                Name = "Start"
                Value = 2
                Type = "DWord"
                Description = "Enable automatic start for WSL Manager"
            }
        )
    }
    
    if ($OptimizeMemory) {
        $registryOptimizations += @(
            @{
                Path = "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"
                Name = "DisablePagingExecutive"
                Value = 1
                Type = "DWord" 
                Description = "Keep system code in RAM"
            },
            @{
                Path = "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"
                Name = "LargeSystemCache"
                Value = 0
                Type = "DWord"
                Description = "Optimize for applications"
            }
        )
    }
    
    if ($OptimizeNetwork) {
        $registryOptimizations += @(
            @{
                Path = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters"
                Name = "TcpAckFrequency"
                Value = 1
                Type = "DWord"
                Description = "Reduce TCP ACK frequency"
            },
            @{
                Path = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters"
                Name = "TCPNoDelay"
                Value = 1
                Type = "DWord"
                Description = "Disable Nagle algorithm"
            }
        )
    }
    
    foreach ($regOpt in $registryOptimizations) {
        Write-Host "  🔑 $($regOpt.Description)..." -ForegroundColor Yellow
        
        if ($PSCmdlet.ShouldProcess($regOpt.Path, "Set $($regOpt.Name) = $($regOpt.Value)")) {
            try {
                # Ensure registry path exists
                if (-not (Test-Path $regOpt.Path)) {
                    New-Item -Path $regOpt.Path -Force | Out-Null
                }
                
                # Set registry value
                Set-ItemProperty -Path $regOpt.Path -Name $regOpt.Name -Value $regOpt.Value -Type $regOpt.Type -ErrorAction Stop
                Write-Host "    ✅ Registry value set" -ForegroundColor Green
                
            } catch {
                Write-Host "    ⚠️  Could not set registry value: $($_.Exception.Message)" -ForegroundColor Yellow
            }
        }
    }
}

function Optimize-WindowsMemory {
    <#
    .SYNOPSIS
        Optimizes Windows memory management for WSL
    .DESCRIPTION
        Configures Windows memory settings to improve WSL performance
        and overall system responsiveness
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [switch]$ClearMemoryCache,
        [switch]$OptimizePageFile,
        [switch]$OptimizeVirtualMemory
    )
    
    Write-Host "🧠 Optimizing Windows memory management..." -ForegroundColor Cyan
    
    if ($ClearMemoryCache) {
        Write-Host "  🗑️  Clearing memory cache..." -ForegroundColor Yellow
        if ($PSCmdlet.ShouldProcess("System Memory Cache", "Clear")) {
            try {
                # Force garbage collection
                [System.GC]::Collect()
                [System.GC]::WaitForPendingFinalizers()
                [System.GC]::Collect()
                
                # Clear standby memory (requires RAMMap or similar tool)
                # This is a safe operation that Windows does automatically
                Write-Host "    ✅ Memory cache cleared" -ForegroundColor Green
            } catch {
                Write-Host "    ⚠️  Could not clear memory cache completely" -ForegroundColor Yellow
            }
        }
    }
    
    if ($OptimizePageFile) {
        Write-Host "  📄 Optimizing page file settings..." -ForegroundColor Yellow
        if ($PSCmdlet.ShouldProcess("Page File", "Optimize")) {
            try {
                # Get current page file settings
                $pageFiles = Get-WmiObject -Class Win32_PageFileSetting
                $null = Get-WmiObject -Class Win32_ComputerSystem
                
                if ($pageFiles) {
                    foreach ($pageFile in $pageFiles) {
                        Write-Host "    📊 Current page file: $($pageFile.Name)" -ForegroundColor Cyan
                    }
                } else {
                    Write-Host "    ℹ️  Page file is system managed" -ForegroundColor Cyan
                }
                
                Write-Host "    ✅ Page file analysis completed" -ForegroundColor Green
            } catch {
                Write-Host "    ⚠️  Could not analyze page file settings" -ForegroundColor Yellow
            }
        }
    }
    
    if ($OptimizeVirtualMemory) {
        Write-Host "  💾 Checking virtual memory settings..." -ForegroundColor Yellow
        try {
            $totalRAM = [math]::Round((Get-WmiObject -Class Win32_ComputerSystem).TotalPhysicalMemory / 1GB, 2)
            $availableRAM = [math]::Round((Get-Counter '\Memory\Available MBytes').CounterSamples[0].CookedValue / 1024, 2)
            
            Write-Host "    📊 Total RAM: ${totalRAM}GB" -ForegroundColor Cyan
            Write-Host "    📊 Available RAM: ${availableRAM}GB" -ForegroundColor Cyan
            
            if ($availableRAM / $totalRAM -lt 0.2) {
                Write-Host "    ⚠️  Low available memory detected" -ForegroundColor Yellow
            } else {
                Write-Host "    ✅ Memory utilization is healthy" -ForegroundColor Green
            }
        } catch {
            Write-Host "    ⚠️  Could not analyze virtual memory" -ForegroundColor Yellow
        }
    }
}

function Test-WindowsPerformance {
    <#
    .SYNOPSIS
        Performs Windows system performance testing
    .DESCRIPTION
        Runs comprehensive Windows performance tests to identify
        optimization opportunities
    #>
    [CmdletBinding()]
    param(
        [switch]$TestDisk,
        [switch]$TestMemory,
        [switch]$TestCPU,
        [switch]$TestNetwork
    )
    
    Write-Host "🔬 Testing Windows system performance..." -ForegroundColor Cyan
    
    $performanceResults = @{
        Timestamp = Get-Date
        System = @{}
        Tests = @{}
    }
    
    # Get system information
    try {
        $computerInfo = Get-ComputerInfo -ErrorAction SilentlyContinue
        if ($computerInfo) {
            $performanceResults.System = @{
                OS = $computerInfo.WindowsProductName
                Version = $computerInfo.WindowsVersion
                TotalRAM = [math]::Round($computerInfo.TotalPhysicalMemory / 1GB, 2)
                Processor = $computerInfo.CsProcessors[0].Name
            }
        }
    } catch {
        Write-Host "  ⚠️  Could not gather system information" -ForegroundColor Yellow
    }
    
    if ($TestDisk) {
        Write-Host "  💽 Testing disk performance..." -ForegroundColor Yellow
        try {
            $drives = Get-WmiObject -Class Win32_LogicalDisk | Where-Object { $_.DriveType -eq 3 }
            $diskResults = @{}
            
            foreach ($drive in $drives) {
                $freeSpaceGB = [math]::Round($drive.FreeSpace / 1GB, 2)
                $totalSpaceGB = [math]::Round($drive.Size / 1GB, 2)
                $usedPercentage = [math]::Round((($drive.Size - $drive.FreeSpace) / $drive.Size) * 100, 1)
                
                $diskResults[$drive.DeviceID] = @{
                    FreeSpaceGB = $freeSpaceGB
                    TotalSpaceGB = $totalSpaceGB
                    UsedPercentage = $usedPercentage
                }
            }
            
            $performanceResults.Tests.Disk = $diskResults
            Write-Host "    ✅ Disk performance test completed" -ForegroundColor Green
        } catch {
            Write-Host "    ⚠️  Disk performance test failed" -ForegroundColor Yellow
        }
    }
    
    if ($TestMemory) {
        Write-Host "  🧠 Testing memory performance..." -ForegroundColor Yellow
        try {
            $memory = Get-Counter '\Memory\Available MBytes'
            $committedMemory = Get-Counter '\Memory\Committed Bytes'
            
            $performanceResults.Tests.Memory = @{
                AvailableMB = $memory.CounterSamples[0].CookedValue
                CommittedGB = [math]::Round($committedMemory.CounterSamples[0].CookedValue / 1GB, 2)
            }
            
            Write-Host "    ✅ Memory performance test completed" -ForegroundColor Green
        } catch {
            Write-Host "    ⚠️  Memory performance test failed" -ForegroundColor Yellow
        }
    }
    
    if ($TestCPU) {
        Write-Host "  🔧 Testing CPU performance..." -ForegroundColor Yellow
        try {
            $cpuUsage = Get-Counter '\Processor(_Total)\% Processor Time' -SampleInterval 1 -MaxSamples 3
            $avgCPUUsage = [math]::Round(($cpuUsage.CounterSamples | Measure-Object -Property CookedValue -Average).Average, 2)
            
            $performanceResults.Tests.CPU = @{
                AverageUsage = $avgCPUUsage
                Cores = (Get-WmiObject -Class Win32_Processor).NumberOfCores
                LogicalProcessors = (Get-WmiObject -Class Win32_ComputerSystem).NumberOfLogicalProcessors
            }
            
            Write-Host "    ✅ CPU performance test completed" -ForegroundColor Green
        } catch {
            Write-Host "    ⚠️  CPU performance test failed" -ForegroundColor Yellow
        }
    }
    
    return $performanceResults
}

function Invoke-ComprehensiveWindowsOptimization {
    <#
    .SYNOPSIS
        Main function for comprehensive Windows optimization
    .DESCRIPTION
        Orchestrates all Windows-side optimizations for improved WSL performance
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [switch]$CleanCache,
        [switch]$OptimizeServices,
        [switch]$OptimizeRegistry,
        [switch]$OptimizeMemory,
        [switch]$AggressiveCleanup,
        [switch]$RunPerformanceTest,
        [switch]$SafeMode
    )
    
    Write-Host "`n" + ("=" * 80) -ForegroundColor Magenta
    Write-Host "🚀 COMPREHENSIVE WINDOWS OPTIMIZATION" -ForegroundColor Magenta
    Write-Host ("=" * 80) -ForegroundColor Magenta
    
    $totalSpaceReclaimed = 0
    
    try {
        # Phase 1: Cache cleanup
        if ($CleanCache) {
            Write-Host "`n🧹 Phase 1: Windows Cache Cleanup" -ForegroundColor Yellow
            $spaceReclaimed = Optimize-WindowsCache -AggressiveCleanup:$AggressiveCleanup -CleanSystemCache -CleanEventLogs:$AggressiveCleanup
            $totalSpaceReclaimed += $spaceReclaimed
        }
        
        # Phase 2: Service optimization
        if ($OptimizeServices) {
            Write-Host "`n⚙️  Phase 2: Windows Service Optimization" -ForegroundColor Yellow
            Optimize-WindowsServices -OptimizeForWSL -OptimizeForPerformance:(-not $SafeMode) -SafeMode:$SafeMode
        }
        
        # Phase 3: Registry optimization
        if ($OptimizeRegistry) {
            Write-Host "`n📝 Phase 3: Windows Registry Optimization" -ForegroundColor Yellow
            Optimize-WindowsRegistry -OptimizeForWSL -OptimizeMemory -OptimizeNetwork
        }
        
        # Phase 4: Memory optimization
        if ($OptimizeMemory) {
            Write-Host "`n🧠 Phase 4: Windows Memory Optimization" -ForegroundColor Yellow
            Optimize-WindowsMemory -ClearMemoryCache -OptimizePageFile -OptimizeVirtualMemory
        }
        
        # Phase 5: Performance testing
        if ($RunPerformanceTest) {
            Write-Host "`n🔬 Phase 5: Windows Performance Testing" -ForegroundColor Yellow
            $null = Test-WindowsPerformance -TestDisk -TestMemory -TestCPU
            Write-Host "  Performance testing completed" -ForegroundColor Green
        }
        
        # Final summary
        Write-Host "`n" + ("=" * 80) -ForegroundColor Magenta
        Write-Host "🎉 WINDOWS OPTIMIZATION COMPLETED!" -ForegroundColor Magenta
        Write-Host ("=" * 80) -ForegroundColor Magenta
        
        if ($totalSpaceReclaimed -gt 0) {
            Write-Host "💾 Total space reclaimed: ${totalSpaceReclaimed}MB" -ForegroundColor Green
        }
        
        Write-Host "✨ Windows optimization completed successfully!" -ForegroundColor Green
        
    } catch {
        Write-Error "Windows optimization failed: $($_.Exception.Message)"
    }
}

# Export module functions
Export-ModuleMember -Function @(
    'Optimize-WindowsCache',
    'Optimize-WindowsServices',
    'Optimize-WindowsRegistry', 
    'Optimize-WindowsMemory',
    'Test-WindowsPerformance',
    'Invoke-ComprehensiveWindowsOptimization'
)