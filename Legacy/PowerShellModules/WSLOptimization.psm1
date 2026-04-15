# Advanced WSL Disk Optimization Module
# Implements comprehensive disk space optimization for WSL environments
# Version: 2.0 - Enhanced with Linux-side optimization

<#
.SYNOPSIS
    Advanced WSL disk optimization with Linux-side cleanup and VHDX management

.DESCRIPTION
    This module provides comprehensive WSL disk optimization including:
    - Linux package manager cleanup (apt, dnf, yum, pacman, zypper)
    - System cache and temporary file cleanup
    - Log file management and rotation
    - Container and Docker cleanup within WSL
    - VHDX compression and sparse file optimization
    - Automatic distro detection and optimization

.NOTES
    Author: WSL Optimization Team
    Version: 2.0
    Requires: WSL 2, PowerShell 5.1+
    Last Updated: September 2025
#>

#Requires -Version 5.1

# ================================================================================
# WSL ADVANCED OPTIMIZATION FUNCTIONS
# ================================================================================

function Get-WSLDistributionInfo {
    <#
    .SYNOPSIS
        Gets comprehensive information about WSL distributions
    .DESCRIPTION
        Retrieves detailed information about installed WSL distributions including
        size, version, state, and file system details
    #>
    [CmdletBinding()]
    param()
    
    try {
        Write-Host "🔍 Discovering WSL distributions..." -ForegroundColor Cyan
        
        $distributions = @()
        $wslList = & wsl.exe --list --verbose 2>$null
        
        if ($LASTEXITCODE -eq 0 -and $wslList) {
            foreach ($line in $wslList) {
                if ($line -match '^\s*[\*\s]\s*(\S+)\s+(Running|Stopped)\s+(\d+)') {
                    $distroName = $matches[1].Trim()
                    $state = $matches[2]
                    $version = $matches[3]
                    
                    # Skip the header line
                    if ($distroName -eq "NAME") { continue }
                    
                    # Get VHDX path
                    $registryPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Lxss"
                    $vhdxPath = $null
                    $distroSize = 0
                    
                    try {
                        $lxssKeys = Get-ChildItem -Path $registryPath -ErrorAction SilentlyContinue
                        foreach ($key in $lxssKeys) {
                            $keyDistroName = $key.GetValue("DistributionName")
                            if ($keyDistroName -eq $distroName) {
                                $basePath = $key.GetValue("BasePath")
                                $vhdxPath = Join-Path $basePath "ext4.vhdx"
                                if (Test-Path $vhdxPath) {
                                    $distroSize = [math]::Round((Get-Item $vhdxPath).Length / 1GB, 2)
                                }
                                break
                            }
                        }
                    } catch {
                        Write-Warning "Could not retrieve VHDX info for $distroName"
                    }
                    
                    $distroInfo = [PSCustomObject]@{
                        Name = $distroName
                        State = $state
                        Version = $version
                        VHDXPath = $vhdxPath
                        VHDXSizeGB = $distroSize
                        OSType = 'Unknown'
                        PackageManager = 'Unknown'
                    }
                    
                    # Detect OS type and package manager
                    if ($state -eq "Running" -or $state -eq "Stopped") {
                        try {
                            $osInfo = & wsl.exe -d $distroName cat /etc/os-release 2>$null
                            if ($LASTEXITCODE -eq 0) {
                                $osInfo = $osInfo -join "`n"
                                if ($osInfo -match 'ID=([^`r`n\s]+)') {
                                    $osId = $matches[1].Trim('"')
                                    $distroInfo.OSType = $osId
                                    
                                    # Determine package manager
                                    switch -Regex ($osId) {
                                        'ubuntu|debian' { $distroInfo.PackageManager = 'apt' }
                                        'fedora|rhel|centos' { $distroInfo.PackageManager = 'dnf' }
                                        'opensuse|sles' { $distroInfo.PackageManager = 'zypper' }
                                        'arch|manjaro' { $distroInfo.PackageManager = 'pacman' }
                                        'alpine' { $distroInfo.PackageManager = 'apk' }
                                        default { $distroInfo.PackageManager = 'unknown' }
                                    }
                                }
                            }
                        } catch {
                            # Could not detect OS info
                        }
                    }
                    
                    $distributions += $distroInfo
                }
            }
        }
        
        return $distributions
    }
    catch {
        Write-Error "Failed to get WSL distribution information: $($_.Exception.Message)"
        return @()
    }
}

function Optimize-LinuxDistribution {
    <#
    .SYNOPSIS
        Performs comprehensive Linux distribution optimization from within WSL
    .DESCRIPTION
        Executes Linux-side cleanup operations including package cache cleanup,
        log rotation, temporary file removal, and system optimization
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)]
        [string]$DistributionName,
        
        [Parameter(Mandatory)]
        [string]$PackageManager,
        
        [switch]$AggressiveCleanup,
        [switch]$CleanLogs,
        [switch]$CleanCache,
        [switch]$UpdatePackageDB
    )
    
    if (-not (Get-Command wsl.exe -ErrorAction SilentlyContinue)) {
        Write-Error "WSL not found on this system"
        return
    }
    
    Write-Host "🚀 Optimizing Linux distribution: $DistributionName ($PackageManager)" -ForegroundColor Green
    
    # Start the distribution if it's stopped
    $null = & wsl.exe -d $DistributionName echo "test" 2>$null
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "Could not access distribution $DistributionName"
        return
    }
    
    $cleanupCommands = @()
    $spaceBeforeCheck = "df -BG / | tail -1 | awk '{print `$4}' | sed 's/G//'"
    
    try {
        # Get initial space
        $initialSpace = & wsl.exe -d $DistributionName bash -c $spaceBeforeCheck 2>$null
        if ($LASTEXITCODE -eq 0) {
            Write-Host "📊 Initial available space: ${initialSpace}GB" -ForegroundColor Cyan
        }
        
        # Package manager specific cleanup
        switch ($PackageManager) {
            'apt' {
                $cleanupCommands = @(
                    @{
                        Name = "Update package database"
                        Command = "apt update"
                        Condition = $UpdatePackageDB
                        RequiresSudo = $true
                    },
                    @{
                        Name = "Remove orphaned packages"
                        Command = "apt autoremove -y"
                        Condition = $true
                        RequiresSudo = $true
                    },
                    @{
                        Name = "Clean package cache"
                        Command = "apt clean"
                        Condition = $CleanCache
                        RequiresSudo = $true
                    },
                    @{
                        Name = "Auto-clean package cache"
                        Command = "apt autoclean"
                        Condition = $CleanCache
                        RequiresSudo = $true
                    },
                    @{
                        Name = "Remove unnecessary packages"
                        Command = "apt autoremove --purge -y"
                        Condition = $AggressiveCleanup
                        RequiresSudo = $true
                    }
                )
            }
            'dnf' {
                $cleanupCommands = @(
                    @{
                        Name = "Clean DNF cache"
                        Command = "dnf clean all"
                        Condition = $CleanCache
                        RequiresSudo = $true
                    },
                    @{
                        Name = "Remove orphaned packages"
                        Command = "dnf autoremove -y"
                        Condition = $true
                        RequiresSudo = $true
                    },
                    @{
                        Name = "Remove old kernels"
                        Command = "dnf remove -y `$(dnf repoquery --installonly --latest-limit=-2 -q)"
                        Condition = $AggressiveCleanup
                        RequiresSudo = $true
                    }
                )
            }
            'zypper' {
                $cleanupCommands = @(
                    @{
                        Name = "Clean zypper cache"
                        Command = "zypper clean -a"
                        Condition = $CleanCache
                        RequiresSudo = $true
                    },
                    @{
                        Name = "Remove orphaned packages"
                        Command = "zypper packages --orphaned | awk 'NR>2 {print `$5}' | xargs -r zypper remove -y"
                        Condition = $AggressiveCleanup
                        RequiresSudo = $true
                    }
                )
            }
            'pacman' {
                $cleanupCommands = @(
                    @{
                        Name = "Clean pacman cache"
                        Command = "pacman -Scc --noconfirm"
                        Condition = $CleanCache
                        RequiresSudo = $true
                    },
                    @{
                        Name = "Remove orphaned packages"
                        Command = "pacman -Rns `$(pacman -Qtdq) --noconfirm"
                        Condition = $true
                        RequiresSudo = $true
                    }
                )
            }
            'apk' {
                $cleanupCommands = @(
                    @{
                        Name = "Clean apk cache"
                        Command = "apk cache clean"
                        Condition = $CleanCache
                        RequiresSudo = $true
                    }
                )
            }
        }
        
        # Universal cleanup commands (work across all distributions)
        $universalCommands = @(
            @{
                Name = "Clean temporary files"
                Command = "find /tmp -type f -atime +7 -delete 2>/dev/null || true"
                Condition = $true
                RequiresSudo = $false
            },
            @{
                Name = "Clean user cache"
                Command = "rm -rf ~/.cache/* 2>/dev/null || true"
                Condition = $CleanCache
                RequiresSudo = $false
            },
            @{
                Name = "Clean system logs"
                Command = "truncate -s 0 /var/log/*.log 2>/dev/null || true"
                Condition = $CleanLogs
                RequiresSudo = $true
            },
            @{
                Name = "Rotate and compress logs"
                Command = "logrotate -f /etc/logrotate.conf 2>/dev/null || true"
                Condition = $CleanLogs -and $AggressiveCleanup
                RequiresSudo = $true
            },
            @{
                Name = "Clean old kernels and modules"
                Command = "find /lib/modules -name '*.ko' -atime +30 -delete 2>/dev/null || true"
                Condition = $AggressiveCleanup
                RequiresSudo = $true
            },
            @{
                Name = "Clean man page cache"
                Command = "rm -rf /var/cache/man/* 2>/dev/null || true"
                Condition = $AggressiveCleanup
                RequiresSudo = $true
            },
            @{
                Name = "Clean fontconfig cache"
                Command = "rm -rf ~/.cache/fontconfig/* /var/cache/fontconfig/* 2>/dev/null || true"
                Condition = $CleanCache
                RequiresSudo = $false
            },
            @{
                Name = "Clean thumbnail cache"
                Command = "rm -rf ~/.cache/thumbnails/* ~/.thumbnails/* 2>/dev/null || true"
                Condition = $CleanCache
                RequiresSudo = $false
            }
        )
        
        # Combine all cleanup commands
        $allCommands = $cleanupCommands + $universalCommands
        
        # Execute cleanup commands
        foreach ($cmd in $allCommands) {
            if (-not $cmd.Condition) { continue }
            
            Write-Host "  ⚡ $($cmd.Name)..." -ForegroundColor Yellow
            
            if ($PSCmdlet.ShouldProcess($DistributionName, $cmd.Name)) {
                try {
                    $fullCommand = if ($cmd.RequiresSudo) {
                        "sudo " + $cmd.Command
                    } else {
                        $cmd.Command
                    }
                    
                    $null = & wsl.exe -d $DistributionName bash -c $fullCommand 2>$null
                    
                    if ($LASTEXITCODE -eq 0) {
                        Write-Host "    ✅ Success" -ForegroundColor Green
                    } else {
                        Write-Host "    ⚠️  Command completed with warnings" -ForegroundColor Yellow
                    }
                } catch {
                    Write-Host "    ❌ Failed: $($_.Exception.Message)" -ForegroundColor Red
                }
            }
        }
        
        # Check final space
        $finalSpace = & wsl.exe -d $DistributionName bash -c $spaceBeforeCheck 2>$null
        if ($LASTEXITCODE -eq 0) {
            $spaceReclaimed = [int]$finalSpace - [int]$initialSpace
            Write-Host "📊 Final available space: ${finalSpace}GB (Reclaimed: ${spaceReclaimed}GB)" -ForegroundColor Cyan
            
            if ($spaceReclaimed -gt 0) {
                Write-Host "🎉 Successfully reclaimed ${spaceReclaimed}GB of disk space!" -ForegroundColor Green
            }
        }
        
    } catch {
        Write-Error "Failed to optimize distribution $DistributionName`: $($_.Exception.Message)"
    }
}

function Optimize-WSLVHDXFiles {
    <#
    .SYNOPSIS
        Optimizes WSL VHDX files using advanced compression techniques
    .DESCRIPTION
        Performs VHDX optimization including compaction, sparse file configuration,
        and disk defragmentation for improved performance and space efficiency
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)]
        [PSCustomObject[]]$Distributions,
        
        [switch]$CompactVHDX,
        [switch]$EnableSparseFiles,
        [switch]$OptimizeVHD
    )
    
    if (-not $CompactVHDX -and -not $EnableSparseFiles -and -not $OptimizeVHD) {
        Write-Warning "No optimization operations specified"
        return
    }
    
    Write-Host "🔧 Optimizing WSL VHDX files..." -ForegroundColor Cyan
    
    # Shutdown all WSL instances
    Write-Host "  🛑 Shutting down WSL instances..." -ForegroundColor Yellow
    & wsl.exe --shutdown
    Start-Sleep -Seconds 3
    
    foreach ($distro in $Distributions) {
        if (-not $distro.VHDXPath -or -not (Test-Path $distro.VHDXPath)) {
            Write-Warning "VHDX file not found for $($distro.Name)"
            continue
        }
        
        Write-Host "  📦 Processing $($distro.Name) - $($distro.VHDXSizeGB)GB" -ForegroundColor Green
        
        $initialSize = (Get-Item $distro.VHDXPath).Length
        
        try {
            # Enable sparse files
            if ($EnableSparseFiles) {
                Write-Host "    🔀 Enabling sparse file support..." -ForegroundColor Yellow
                if ($PSCmdlet.ShouldProcess($distro.Name, "Enable Sparse Files")) {
                    try {
                        & wsl.exe --manage $distro.Name --set-sparse true 2>$null
                        if ($LASTEXITCODE -eq 0) {
                            Write-Host "    ✅ Sparse files enabled" -ForegroundColor Green
                        } else {
                            Write-Host "    ⚠️  Sparse files may already be enabled" -ForegroundColor Yellow
                        }
                    } catch {
                        Write-Warning "Could not enable sparse files for $($distro.Name)"
                    }
                }
            }
            
            # Compact VHDX using Optimize-VHD (requires Hyper-V module)
            if ($CompactVHDX -or $OptimizeVHD) {
                Write-Host "    🗜️  Compacting VHDX file..." -ForegroundColor Yellow
                if ($PSCmdlet.ShouldProcess($distro.Name, "Compact VHDX")) {
                    try {
                        # Try using Optimize-VHD if available
                        if (Get-Module -ListAvailable -Name Hyper-V -ErrorAction SilentlyContinue) {
                            Import-Module Hyper-V -ErrorAction SilentlyContinue
                            if (Get-Command Optimize-VHD -ErrorAction SilentlyContinue) {
                                Optimize-VHD -Path $distro.VHDXPath -Mode Full
                                Write-Host "    ✅ VHDX optimized using Optimize-VHD" -ForegroundColor Green
                            }
                        } else {
                            # Fallback to diskpart method
                            $diskpartScript = @"
select vdisk file="$($distro.VHDXPath)"
compact vdisk
exit
"@
                            $diskpartScript | diskpart.exe > $null 2>&1
                            if ($LASTEXITCODE -eq 0) {
                                Write-Host "    ✅ VHDX compacted using diskpart" -ForegroundColor Green
                            } else {
                                Write-Host "    ⚠️  VHDX compaction completed with warnings" -ForegroundColor Yellow
                            }
                        }
                    } catch {
                        Write-Warning "Could not compact VHDX for $($distro.Name): $($_.Exception.Message)"
                    }
                }
            }
            
            # Calculate space savings
            $finalSize = (Get-Item $distro.VHDXPath).Length
            $spaceSaved = [math]::Round(($initialSize - $finalSize) / 1GB, 2)
            
            if ($spaceSaved -gt 0) {
                Write-Host "    💾 Space saved: ${spaceSaved}GB" -ForegroundColor Green
            } else {
                Write-Host "    📊 VHDX size unchanged (already optimized)" -ForegroundColor Cyan
            }
            
        } catch {
            Write-Error "Failed to optimize VHDX for $($distro.Name): $($_.Exception.Message)"
        }
    }
    
    Write-Host "🎉 VHDX optimization completed!" -ForegroundColor Green
}

function Test-WSLPerformance {
    <#
    .SYNOPSIS
        Performs comprehensive WSL performance testing and benchmarking
    .DESCRIPTION
        Tests various WSL performance metrics including disk I/O, memory usage,
        and file system performance to identify optimization opportunities
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$DistributionName
    )
    
    Write-Host "🏁 Testing WSL performance for $DistributionName..." -ForegroundColor Cyan
    
    $performanceResults = @{
        DistributionName = $DistributionName
        DiskIOTest = @{}
        MemoryTest = @{}
        FileSystemTest = @{}
        Timestamp = Get-Date
    }
    
    try {
        # Disk I/O Test
        Write-Host "  📊 Running disk I/O test..." -ForegroundColor Yellow
        $diskIOCommand = @'
echo "=== Disk I/O Test ==="
# Write test
time sh -c "dd if=/dev/zero of=/tmp/test_file bs=1M count=100 2>/dev/null && sync"
# Read test  
time sh -c "dd if=/tmp/test_file of=/dev/null bs=1M 2>/dev/null"
# Cleanup
rm -f /tmp/test_file
'@
        
        $diskIOResult = & wsl.exe -d $DistributionName bash -c $diskIOCommand 2>&1
        if ($LASTEXITCODE -eq 0) {
            $performanceResults.DiskIOTest.Result = $diskIOResult -join "`n"
            Write-Host "    ✅ Disk I/O test completed" -ForegroundColor Green
        }
        
        # Memory Test
        Write-Host "  🧠 Checking memory usage..." -ForegroundColor Yellow
        $memoryCommand = "free -h && echo '---' && ps aux --sort=-%mem | head -10"
        $memoryResult = & wsl.exe -d $DistributionName bash -c $memoryCommand
        if ($LASTEXITCODE -eq 0) {
            $performanceResults.MemoryTest.Result = $memoryResult -join "`n"
            Write-Host "    ✅ Memory test completed" -ForegroundColor Green
        }
        
        # File System Test
        Write-Host "  📁 Testing file system performance..." -ForegroundColor Yellow
        $fsCommand = @'
echo "=== File System Performance ==="
# Create test directory
mkdir -p /tmp/fs_test
cd /tmp/fs_test
# Small file creation test
time sh -c "for i in {1..1000}; do touch file_$i; done"
# File deletion test
time sh -c "rm -f file_*"
# Cleanup
cd /
rm -rf /tmp/fs_test
'@
        
        $fsResult = & wsl.exe -d $DistributionName bash -c $fsCommand 2>&1
        if ($LASTEXITCODE -eq 0) {
            $performanceResults.FileSystemTest.Result = $fsResult -join "`n"
            Write-Host "    ✅ File system test completed" -ForegroundColor Green
        }
        
        return $performanceResults
        
    } catch {
        Write-Error "Performance test failed for $DistributionName`: $($_.Exception.Message)"
        return $null
    }
}

function Invoke-ComprehensiveWSLOptimization {
    <#
    .SYNOPSIS
        Main function that orchestrates comprehensive WSL optimization
    .DESCRIPTION
        Performs end-to-end WSL optimization including Linux-side cleanup,
        VHDX optimization, and performance testing
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [string[]]$DistributionNames = @(),
        [switch]$AggressiveCleanup,
        [switch]$CleanLogs,
        [switch]$CleanCache,
        [switch]$CompactVHDX,
        [switch]$EnableSparseFiles,
        [switch]$RunPerformanceTest,
        [switch]$UpdatePackageDB
    )
    
    Write-Host "`n" + ("=" * 80) -ForegroundColor Cyan
    Write-Host "🚀 COMPREHENSIVE WSL DISK OPTIMIZATION" -ForegroundColor Cyan
    Write-Host ("=" * 80) -ForegroundColor Cyan
    
    try {
        # Get WSL distribution information
        $distributions = Get-WSLDistributionInfo
        
        if ($distributions.Count -eq 0) {
            Write-Warning "No WSL distributions found!"
            return
        }
        
        # Filter distributions if specified
        if ($DistributionNames.Count -gt 0) {
            $distributions = $distributions | Where-Object { $_.Name -in $DistributionNames }
        }
        
        Write-Host "`nFound $($distributions.Count) WSL distribution(s):" -ForegroundColor Green
        foreach ($distro in $distributions) {
            Write-Host "  📦 $($distro.Name) ($($distro.OSType)) - $($distro.VHDXSizeGB)GB - $($distro.PackageManager)" -ForegroundColor White
        }
        
        $totalInitialSize = ($distributions | Measure-Object -Property VHDXSizeGB -Sum).Sum
        Write-Host "`n📊 Total VHDX size before optimization: ${totalInitialSize}GB" -ForegroundColor Cyan
        
        # Phase 1: Linux-side optimization
        Write-Host "`n🐧 Phase 1: Linux Distribution Optimization" -ForegroundColor Yellow
        foreach ($distro in $distributions) {
            if ($distro.PackageManager -ne 'unknown') {
                Optimize-LinuxDistribution -DistributionName $distro.Name -PackageManager $distro.PackageManager -AggressiveCleanup:$AggressiveCleanup -CleanLogs:$CleanLogs -CleanCache:$CleanCache -UpdatePackageDB:$UpdatePackageDB
            } else {
                Write-Warning "Unknown package manager for $($distro.Name), skipping Linux optimization"
            }
        }
        
        # Phase 2: VHDX optimization
        Write-Host "`n💽 Phase 2: VHDX File Optimization" -ForegroundColor Yellow
        Optimize-WSLVHDXFiles -Distributions $distributions -CompactVHDX:$CompactVHDX -EnableSparseFiles:$EnableSparseFiles -OptimizeVHD
        
        # Phase 3: Performance testing (optional)
        if ($RunPerformanceTest) {
            Write-Host "`n🏁 Phase 3: Performance Testing" -ForegroundColor Yellow
            foreach ($distro in $distributions) {
                $perfResults = Test-WSLPerformance -DistributionName $distro.Name
                if ($perfResults) {
                    Write-Host "  Performance results for $($distro.Name) saved" -ForegroundColor Green
                }
            }
        }
        
        # Final summary
        Write-Host "`n" + ("=" * 80) -ForegroundColor Cyan
        Write-Host "🎉 OPTIMIZATION COMPLETED!" -ForegroundColor Cyan
        Write-Host ("=" * 80) -ForegroundColor Cyan
        
        # Re-check distribution sizes
        Start-Sleep -Seconds 2
        $updatedDistributions = Get-WSLDistributionInfo
        $totalFinalSize = ($updatedDistributions | Where-Object { $_.Name -in $distributions.Name } | Measure-Object -Property VHDXSizeGB -Sum).Sum
        $totalSpaceSaved = [math]::Round($totalInitialSize - $totalFinalSize, 2)
        
        Write-Host "📊 Results Summary:" -ForegroundColor Yellow
        Write-Host "  Initial total size: ${totalInitialSize}GB" -ForegroundColor White
        Write-Host "  Final total size: ${totalFinalSize}GB" -ForegroundColor White
        if ($totalSpaceSaved -gt 0) {
            Write-Host "  💾 Total space saved: ${totalSpaceSaved}GB" -ForegroundColor Green
        } else {
            Write-Host "  📊 No significant space savings (distributions already optimized)" -ForegroundColor Cyan
        }
        
        Write-Host "`n✨ WSL optimization completed successfully!" -ForegroundColor Green
        
    } catch {
        Write-Error "Comprehensive WSL optimization failed: $($_.Exception.Message)"
    }
}

# Export module functions
Export-ModuleMember -Function @(
    'Get-WSLDistributionInfo',
    'Optimize-LinuxDistribution', 
    'Optimize-WSLVHDXFiles',
    'Test-WSLPerformance',
    'Invoke-ComprehensiveWSLOptimization'
)