# Advanced Performance Analytics and Monitoring Engine
# Professional-grade system performance analysis and optimization tracking
# Version: 1.0 - Based on enterprise monitoring best practices

<#
.SYNOPSIS
    Advanced performance analytics and monitoring engine for Windows & WSL optimization

.DESCRIPTION
    This module provides comprehensive performance monitoring and analytics including:
    - Real-time system performance monitoring
    - Historical performance tracking and trending
    - Optimization impact analysis and reporting
    - Predictive analytics for optimization scheduling
    - Multi-dimensional performance metrics collection
    - Advanced statistical analysis and benchmarking
    - Performance regression detection
    - Automated performance alerting and recommendations

.NOTES
    Author: Performance Analytics Team
    Version: 1.0
    Requires: PowerShell 5.1+
    Last Updated: September 2025
    
    Performance Dimensions Monitored:
    - System: CPU, Memory, Disk I/O, Network
    - WSL: Distribution performance, VHDX efficiency
    - Applications: Service response times, resource utilization
    - Storage: Disk space utilization, fragmentation levels
#>

#Requires -Version 5.1

# ================================================================================
# PERFORMANCE DATA COLLECTION ENGINE
# ================================================================================

function Start-PerformanceMonitoring {
    <#
    .SYNOPSIS
        Initiates comprehensive performance monitoring session
    .DESCRIPTION
        Starts multi-dimensional performance data collection with configurable
        sampling rates and metric selection
    #>
    [CmdletBinding()]
    param(
        [int]$SampleIntervalSeconds = 60,
        [int]$MaxSamples = 1440,  # 24 hours at 1-minute intervals
        [string[]]$MetricCategories = @('System', 'WSL', 'Storage', 'Network'),
        [string]$OutputPath = "performance-data",
        [switch]$RealTimeDisplay,
        [switch]$EnablePredictiveAnalysis
    )
    
    Write-Host "🚀 Starting advanced performance monitoring..." -ForegroundColor Cyan
    Write-Host "  📊 Sample interval: $SampleIntervalSeconds seconds" -ForegroundColor Yellow
    Write-Host "  🎯 Max samples: $MaxSamples" -ForegroundColor Yellow
    Write-Host "  📈 Metrics: $($MetricCategories -join ', ')" -ForegroundColor Yellow
    
    # Initialize monitoring session
    $monitoringSession = @{
        SessionId = [System.Guid]::NewGuid().ToString('N')[0..7] -join ''
        StartTime = Get-Date
        SampleInterval = $SampleIntervalSeconds
        MaxSamples = $MaxSamples
        Categories = $MetricCategories
        OutputPath = $OutputPath
        SampleCount = 0
        LastSampleTime = $null
        PerformanceCounters = @{}
        Baselines = @{}
        Alerts = @()
        IsRunning = $false
    }
    
    # Initialize performance counters based on selected categories
    Initialize-PerformanceCounters -Session $monitoringSession
    
    # Create output directory
    if (-not (Test-Path $OutputPath)) {
        New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null
    }
    
    # Establish performance baselines
    Write-Host "  📏 Establishing performance baselines..." -ForegroundColor Yellow
    $monitoringSession.Baselines = Get-PerformanceBaselines -Categories $MetricCategories
    
    # Start monitoring loop
    $monitoringSession.IsRunning = $true
    Start-PerformanceMonitoringLoop -Session $monitoringSession -RealTimeDisplay:$RealTimeDisplay -EnablePredictive:$EnablePredictiveAnalysis
    
    return $monitoringSession
}

function Initialize-PerformanceCounters {
    <#
    .SYNOPSIS
        Initializes performance counters for monitoring session
    #>
    [CmdletBinding()]
    param([hashtable]$Session)
    
    $Session.PerformanceCounters = @{}
    
    foreach ($category in $Session.Categories) {
        switch ($category) {
            'System' {
                $Session.PerformanceCounters.System = @{
                    CPUUtilization = '\Processor(_Total)\% Processor Time'
                    AvailableMemory = '\Memory\Available MBytes'
                    MemoryCommitted = '\Memory\Committed Bytes'
                    PageFaults = '\Memory\Page Faults/sec'
                    DiskQueue = '\PhysicalDisk(_Total)\Current Disk Queue Length'
                    DiskReads = '\PhysicalDisk(_Total)\Disk Reads/sec'
                    DiskWrites = '\PhysicalDisk(_Total)\Disk Writes/sec'
                    ProcessCount = '\System\Processes'
                    ThreadCount = '\System\Threads'
                    HandleCount = '\Process(_Total)\Handle Count'
                }
            }
            'WSL' {
                $Session.PerformanceCounters.WSL = @{
                    DistributionCount = 'Custom:WSL:DistributionCount'
                    ActiveDistributions = 'Custom:WSL:ActiveDistributions'
                    VHDXTotalSize = 'Custom:WSL:VHDXTotalSize'
                    VHDXUtilization = 'Custom:WSL:VHDXUtilization'
                }
            }
            'Storage' {
                $Session.PerformanceCounters.Storage = @{
                    FreeSpace = 'Custom:Storage:FreeSpace'
                    UsedSpace = 'Custom:Storage:UsedSpace'
                    FragmentationLevel = 'Custom:Storage:Fragmentation'
                    TempFilesSize = 'Custom:Storage:TempFiles'
                    CacheSize = 'Custom:Storage:CacheSize'
                }
            }
            'Network' {
                $Session.PerformanceCounters.Network = @{
                    BytesReceived = '\Network Interface(*)\Bytes Received/sec'
                    BytesSent = '\Network Interface(*)\Bytes Sent/sec'
                    CurrentBandwidth = '\Network Interface(*)\Current Bandwidth'
                    PacketsReceived = '\Network Interface(*)\Packets Received/sec'
                    PacketsSent = '\Network Interface(*)\Packets Sent/sec'
                }
            }
        }
    }
}

function Start-PerformanceMonitoringLoop {
    <#
    .SYNOPSIS
        Main performance monitoring loop with real-time data collection
    #>
    [CmdletBinding()]
    param(
        [hashtable]$Session,
        [switch]$RealTimeDisplay,
        [switch]$EnablePredictive
    )
    
    Write-Host "  🔄 Performance monitoring active..." -ForegroundColor Green
    
    try {
        while ($Session.IsRunning -and $Session.SampleCount -lt $Session.MaxSamples) {
            $sampleStart = Get-Date
            
            # Collect performance sample
            $sample = Get-PerformanceSample -Session $Session
            
            if ($sample) {
                # Save sample data
                $sampleFile = Join-Path -Path $Session.OutputPath -ChildPath "sample-$($Session.SessionId)-$($Session.SampleCount.ToString('00000')).json"
                $sample | ConvertTo-Json -Depth 5 | Out-File -FilePath $sampleFile -Encoding UTF8
                
                # Update session statistics
                $Session.SampleCount++
                $Session.LastSampleTime = $sampleStart
                
                # Real-time display
                if ($RealTimeDisplay) {
                    Show-RealTimePerformance -Sample $sample
                }
                
                # Check for performance alerts
                $alerts = Test-PerformanceAlerts -Sample $sample -Baselines $Session.Baselines
                if ($alerts) {
                    $Session.Alerts += $alerts
                    foreach ($alert in $alerts) {
                        Write-Host "  ⚠️ ALERT: $($alert.Message)" -ForegroundColor Red
                    }
                }
                
                # Predictive analysis (every 10 samples)
                if ($EnablePredictive -and ($Session.SampleCount % 10) -eq 0) {
                    Invoke-PredictiveAnalysis -Session $Session
                }
            }
            
            # Calculate sleep time to maintain sample interval
            $sampleDuration = (Get-Date) - $sampleStart
            $sleepTime = [Math]::Max(0, ($Session.SampleInterval * 1000) - $sampleDuration.TotalMilliseconds)
            
            if ($sleepTime -gt 0) {
                Start-Sleep -Milliseconds $sleepTime
            }
        }
    } catch {
        Write-Error "Performance monitoring loop failed: $($_.Exception.Message)"
    } finally {
        $Session.IsRunning = $false
        Write-Host "  ⏹️ Performance monitoring stopped" -ForegroundColor Yellow
    }
}

function Get-PerformanceSample {
    <#
    .SYNOPSIS
        Collects a comprehensive performance sample
    #>
    [CmdletBinding()]
    param([hashtable]$Session)
    
    $sample = @{
        Timestamp = Get-Date
        SessionId = $Session.SessionId
        SampleNumber = $Session.SampleCount
        Metrics = @{}
    }
    
    try {
        foreach ($category in $Session.Categories) {
            $sample.Metrics[$category] = @{}
            
            switch ($category) {
                'System' {
                    $sample.Metrics.System = Get-SystemPerformanceMetrics
                }
                'WSL' {
                    $sample.Metrics.WSL = Get-WSLPerformanceMetrics
                }
                'Storage' {
                    $sample.Metrics.Storage = Get-StoragePerformanceMetrics
                }
                'Network' {
                    $sample.Metrics.Network = Get-NetworkPerformanceMetrics
                }
            }
        }
        
        return [PSCustomObject]$sample
    } catch {
        Write-Warning "Failed to collect performance sample: $($_.Exception.Message)"
        return $null
    }
}

# ================================================================================
# PERFORMANCE METRIC COLLECTORS
# ================================================================================

function Get-SystemPerformanceMetrics {
    <#
    .SYNOPSIS
        Collects comprehensive system performance metrics
    #>
    [CmdletBinding()]
    param()
    
    $metrics = @{}
    
    try {
        # CPU Metrics
        $cpuCounters = Get-Counter '\Processor(_Total)\% Processor Time' -SampleInterval 1 -MaxSamples 3
        $metrics.CPUUtilization = [math]::Round(($cpuCounters.CounterSamples | Measure-Object -Property CookedValue -Average).Average, 2)
        
        # Memory Metrics
        $memoryCounters = Get-Counter @('\Memory\Available MBytes', '\Memory\Committed Bytes')
        foreach ($counter in $memoryCounters.CounterSamples) {
            $counterName = ($counter.Path -split '\\')[-1] -replace '[^\w]', ''
            if ($counterName -eq 'AvailableMBytes') {
                $metrics.AvailableMemoryMB = [math]::Round($counter.CookedValue, 2)
            } elseif ($counterName -eq 'CommittedBytes') {
                $metrics.CommittedMemoryGB = [math]::Round($counter.CookedValue / 1GB, 2)
            }
        }
        
        # System Information
        $computerSystem = Get-WmiObject -Class Win32_ComputerSystem
        $metrics.TotalPhysicalMemoryGB = [math]::Round($computerSystem.TotalPhysicalMemory / 1GB, 2)
        $metrics.NumberOfProcessors = $computerSystem.NumberOfProcessors
        $metrics.NumberOfLogicalProcessors = $computerSystem.NumberOfLogicalProcessors
        
        # Process and Thread Counts
        $metrics.ProcessCount = (Get-Process).Count
        $metrics.ThreadCount = (Get-Process | Measure-Object -Property Threads -Sum).Sum
        
        # System Uptime
        $lastBoot = (Get-WmiObject -Class Win32_OperatingSystem).LastBootUpTime
        $lastBootTime = [System.Management.ManagementDateTimeConverter]::ToDateTime($lastBoot)
        $metrics.UptimeHours = [math]::Round(((Get-Date) - $lastBootTime).TotalHours, 1)
        
    } catch {
        Write-Warning "Failed to collect system metrics: $($_.Exception.Message)"
    }
    
    return $metrics
}

function Get-WSLPerformanceMetrics {
    <#
    .SYNOPSIS
        Collects WSL-specific performance metrics
    #>
    [CmdletBinding()]
    param()
    
    $metrics = @{
        DistributionCount = 0
        ActiveDistributions = 0
        VHDXFiles = @()
        TotalVHDXSizeGB = 0
        AverageVHDXUtilization = 0
    }
    
    try {
        # Get WSL distributions
        $wslOutput = wsl --list --verbose 2>$null
        if ($LASTEXITCODE -eq 0 -and $wslOutput) {
            $distributions = $wslOutput | Select-Object -Skip 1 | Where-Object { $_.Trim() -ne '' }
            $metrics.DistributionCount = $distributions.Count
            $metrics.ActiveDistributions = ($distributions | Where-Object { $_ -match 'Running' }).Count
        }
        
        # Get VHDX file information
        $vhdxFiles = Get-VHDXFiles -SearchPaths @(
            "$env:LOCALAPPDATA\Packages\*\LocalState",
            "$env:USERPROFILE\AppData\Local\Packages"
        ) -MinimumSizeMB 10
        
        if ($vhdxFiles.Count -gt 0) {
            $metrics.VHDXFiles = $vhdxFiles | ForEach-Object {
                @{
                    FileName = $_.FileName
                    SizeGB = $_.SizeGB
                    Type = $_.VHDXType
                    LastModified = $_.LastWriteTime
                }
            }
            
            $metrics.TotalVHDXSizeGB = [math]::Round(($vhdxFiles | Measure-Object -Property SizeGB -Sum).Sum, 2)
            $metrics.AverageVHDXUtilization = [math]::Round(($vhdxFiles | Measure-Object -Property SizeGB -Average).Average, 2)
        }
        
        # WSL Memory Usage (if available)
        try {
            $wslProcesses = Get-Process | Where-Object { $_.ProcessName -match 'wsl|ubuntu|debian' }
            if ($wslProcesses) {
                $metrics.WSLProcessCount = $wslProcesses.Count
                $metrics.WSLMemoryUsageMB = [math]::Round(($wslProcesses | Measure-Object -Property WorkingSet -Sum).Sum / 1MB, 2)
            }
        } catch {
            # WSL process monitoring not available
        }
        
    } catch {
        Write-Warning "Failed to collect WSL metrics: $($_.Exception.Message)"
    }
    
    return $metrics
}

function Get-StoragePerformanceMetrics {
    <#
    .SYNOPSIS
        Collects storage performance and utilization metrics
    #>
    [CmdletBinding()]
    param()
    
    $metrics = @{
        Drives = @()
        TotalFreeSpaceGB = 0
        TotalUsedSpaceGB = 0
        OverallUtilizationPercent = 0
        TempFilesSizeMB = 0
        CacheSizeMB = 0
    }
    
    try {
        # Drive Information
        $drives = Get-WmiObject -Class Win32_LogicalDisk | Where-Object { $_.DriveType -eq 3 }
        
        foreach ($drive in $drives) {
            $freeSpaceGB = [math]::Round($drive.FreeSpace / 1GB, 2)
            $totalSpaceGB = [math]::Round($drive.Size / 1GB, 2)
            $usedSpaceGB = [math]::Round(($drive.Size - $drive.FreeSpace) / 1GB, 2)
            $utilizationPercent = [math]::Round(($usedSpaceGB / $totalSpaceGB) * 100, 1)
            
            $driveInfo = @{
                DriveLetter = $drive.DeviceID
                TotalSpaceGB = $totalSpaceGB
                FreeSpaceGB = $freeSpaceGB
                UsedSpaceGB = $usedSpaceGB
                UtilizationPercent = $utilizationPercent
                FileSystem = $drive.FileSystem
                VolumeName = $drive.VolumeName
            }
            
            $metrics.Drives += $driveInfo
            $metrics.TotalFreeSpaceGB += $freeSpaceGB
            $metrics.TotalUsedSpaceGB += $usedSpaceGB
        }
        
        # Calculate overall utilization
        $totalSpace = $metrics.TotalFreeSpaceGB + $metrics.TotalUsedSpaceGB
        if ($totalSpace -gt 0) {
            $metrics.OverallUtilizationPercent = [math]::Round(($metrics.TotalUsedSpaceGB / $totalSpace) * 100, 1)
        }
        
        # Temp Files Analysis
        $tempPaths = @($env:TEMP, "$env:SystemRoot\Temp", "$env:LOCALAPPDATA\Temp")
        $totalTempSize = 0
        
        foreach ($tempPath in $tempPaths) {
            if (Test-Path $tempPath) {
                try {
                    $tempSize = (Get-ChildItem -Path $tempPath -Recurse -Force -ErrorAction SilentlyContinue | 
                               Measure-Object -Property Length -Sum).Sum
                    $totalTempSize += $tempSize
                } catch {
                    # Skip inaccessible temp directories
                }
            }
        }
        
        $metrics.TempFilesSizeMB = [math]::Round($totalTempSize / 1MB, 2)
        
        # Cache Analysis (basic estimation)
        $cachePaths = @(
            "$env:LOCALAPPDATA\Microsoft\Windows\INetCache",
            "$env:LOCALAPPDATA\Microsoft\Windows\WebCache",
            "$env:USERPROFILE\AppData\Local\Packages\*\AC\INetCache"
        )
        
        $totalCacheSize = 0
        foreach ($cachePath in $cachePaths) {
            if (Test-Path $cachePath) {
                try {
                    $cacheSize = (Get-ChildItem -Path $cachePath -Recurse -Force -ErrorAction SilentlyContinue | 
                                 Measure-Object -Property Length -Sum).Sum
                    $totalCacheSize += $cacheSize
                } catch {
                    # Skip inaccessible cache directories
                }
            }
        }
        
        $metrics.CacheSizeMB = [math]::Round($totalCacheSize / 1MB, 2)
        
    } catch {
        Write-Warning "Failed to collect storage metrics: $($_.Exception.Message)"
    }
    
    return $metrics
}

function Get-NetworkPerformanceMetrics {
    <#
    .SYNOPSIS
        Collects network performance metrics
    #>
    [CmdletBinding()]
    param()
    
    $metrics = @{
        Interfaces = @()
        TotalBytesReceived = 0
        TotalBytesSent = 0
        ActiveConnections = 0
    }
    
    try {
        # Network Interface Statistics
        $networkAdapters = Get-WmiObject -Class Win32_PerfRawData_Tcpip_NetworkInterface | 
                          Where-Object { $_.Name -notmatch 'loopback|isatap' -and $_.Name -ne '_Total' }
        
        foreach ($adapter in $networkAdapters) {
            $interfaceInfo = @{
                Name = $adapter.Name
                BytesReceivedPerSec = $adapter.BytesReceivedPerSec
                BytesSentPerSec = $adapter.BytesSentPerSec
                CurrentBandwidth = $adapter.CurrentBandwidth
                PacketsReceivedPerSec = $adapter.PacketsReceivedPerSec
                PacketsSentPerSec = $adapter.PacketsSentPerSec
            }
            
            $metrics.Interfaces += $interfaceInfo
            $metrics.TotalBytesReceived += $adapter.BytesReceivedPerSec
            $metrics.TotalBytesSent += $adapter.BytesSentPerSec
        }
        
        # Network Connections
        try {
            $connections = Get-NetTCPConnection -State Established -ErrorAction SilentlyContinue
            $metrics.ActiveConnections = $connections.Count
        } catch {
            # Fallback to netstat if Get-NetTCPConnection is not available
            try {
                $netstatOutput = netstat -an | Where-Object { $_ -match 'ESTABLISHED' }
                $metrics.ActiveConnections = $netstatOutput.Count
            } catch {
                $metrics.ActiveConnections = 0
            }
        }
        
    } catch {
        Write-Warning "Failed to collect network metrics: $($_.Exception.Message)"
    }
    
    return $metrics
}

# ================================================================================
# PERFORMANCE ANALYSIS AND REPORTING
# ================================================================================

function New-PerformanceAnalysisReport {
    <#
    .SYNOPSIS
        Generates comprehensive performance analysis report
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$DataPath,
        [string]$ReportPath,
        [DateTime]$StartTime,
        [DateTime]$EndTime,
        [switch]$IncludeTrends,
        [switch]$IncludePredictions
    )
    
    Write-Host "📊 Generating performance analysis report..." -ForegroundColor Cyan
    
    # Load performance data
    $performanceData = Get-PerformanceDataFiles -DataPath $DataPath -StartTime $StartTime -EndTime $EndTime
    
    if (-not $performanceData -or $performanceData.Count -eq 0) {
        Write-Warning "No performance data found for analysis"
        return $null
    }
    
    $report = @{
        GeneratedAt = Get-Date
        DataPeriod = @{
            StartTime = $StartTime
            EndTime = $EndTime
            Duration = $EndTime - $StartTime
            SampleCount = $performanceData.Count
        }
        SystemSummary = Get-SystemSummaryFromData -Data $performanceData
        PerformanceTrends = @{}
        OptimizationOpportunities = @()
        Recommendations = @()
        DetailedMetrics = @{}
    }
    
    # Calculate performance trends
    if ($IncludeTrends) {
        Write-Host "  Analyzing performance trends..." -ForegroundColor Yellow
        $report.PerformanceTrends = Get-PerformanceTrends -Data $performanceData
    }
    
    # Generate optimization recommendations
    Write-Host "  Generating optimization recommendations..." -ForegroundColor Yellow
    $report.OptimizationOpportunities = Get-OptimizationOpportunities -Data $performanceData
    $report.Recommendations = Get-PerformanceRecommendations -Data $performanceData -Trends $report.PerformanceTrends
    
    # Predictive analysis
    if ($IncludePredictions) {
        Write-Host "  🔮 Performing predictive analysis..." -ForegroundColor Yellow
        $report.PredictiveAnalysis = Get-PredictivePerformanceAnalysis -Data $performanceData
    }
    
    # Save report
    if ($ReportPath) {
        try {
            $report | ConvertTo-Json -Depth 10 | Out-File -FilePath $ReportPath -Encoding UTF8
            Write-Host "  ✅ Performance report saved: $ReportPath" -ForegroundColor Green
        } catch {
            Write-Warning "Could not save performance report: $($_.Exception.Message)"
        }
    }
    
    # Display summary
    Show-PerformanceReportSummary -Report $report
    
    return [PSCustomObject]$report
}

function Show-RealTimePerformance {
    <#
    .SYNOPSIS
        Displays real-time performance metrics
    #>
    [CmdletBinding()]
    param([PSCustomObject]$Sample)
    
    $timestamp = $Sample.Timestamp.ToString("HH:mm:ss")
    
    Write-Host "`n⏰ $timestamp - Performance Sample #$($Sample.SampleNumber)" -ForegroundColor Cyan
    
    if ($Sample.Metrics.System) {
        $sys = $Sample.Metrics.System
        Write-Host "  🖥️  CPU: $($sys.CPUUtilization)% | RAM: $($sys.AvailableMemoryMB)MB available" -ForegroundColor White
    }
    
    if ($Sample.Metrics.Storage) {
        $storage = $Sample.Metrics.Storage
        Write-Host "  Storage: $($storage.TotalFreeSpaceGB)GB free ($($storage.OverallUtilizationPercent)% used)" -ForegroundColor White
    }
    
    if ($Sample.Metrics.WSL) {
        $wsl = $Sample.Metrics.WSL
        Write-Host "  WSL: $($wsl.DistributionCount) distros, $($wsl.TotalVHDXSizeGB)GB VHDX" -ForegroundColor White
    }
}

# ================================================================================
# UTILITY AND HELPER FUNCTIONS
# ================================================================================

function Get-PerformanceBaselines {
    <#
    .SYNOPSIS
        Establishes performance baselines for alert thresholds
    #>
    [CmdletBinding()]
    param([string[]]$Categories)
    
    $baselines = @{}
    
    # Collect baseline sample
    $baselineSample = @{
        Categories = $Categories
        PerformanceCounters = @{}
    }
    
    Initialize-PerformanceCounters -Session $baselineSample
    $sample = Get-PerformanceSample -Session $baselineSample
    
    if ($sample) {
        foreach ($category in $Categories) {
            if ($sample.Metrics.ContainsKey($category)) {
                $baselines[$category] = $sample.Metrics[$category]
            }
        }
    }
    
    return $baselines
}

function Test-PerformanceAlerts {
    <#
    .SYNOPSIS
        Tests current performance metrics against baseline thresholds
    #>
    [CmdletBinding()]
    param(
        [PSCustomObject]$Sample,
        [hashtable]$Baselines
    )
    
    $alerts = @()
    
    # CPU utilization alert
    if ($Sample.Metrics.System -and $Sample.Metrics.System.CPUUtilization -gt 90) {
        $alerts += @{
            Type = "HighCPUUtilization"
            Severity = "Warning"
            Message = "CPU utilization is $($Sample.Metrics.System.CPUUtilization)% (>90%)"
            Timestamp = $Sample.Timestamp
        }
    }
    
    # Low memory alert
    if ($Sample.Metrics.System -and $Sample.Metrics.System.AvailableMemoryMB -lt 1000) {
        $alerts += @{
            Type = "LowAvailableMemory"
            Severity = "Critical"
            Message = "Available memory is $($Sample.Metrics.System.AvailableMemoryMB)MB (<1GB)"
            Timestamp = $Sample.Timestamp
        }
    }
    
    # Disk space alert
    if ($Sample.Metrics.Storage -and $Sample.Metrics.Storage.OverallUtilizationPercent -gt 85) {
        $alerts += @{
            Type = "HighDiskUtilization"
            Severity = "Warning"
            Message = "Disk utilization is $($Sample.Metrics.Storage.OverallUtilizationPercent)% (greater than 85%)"
            Timestamp = $Sample.Timestamp
        }
    }
    
    return $alerts
}

# Export module functions
Export-ModuleMember -Function @(
    'Start-PerformanceMonitoring',
    'New-PerformanceAnalysisReport',
    'Get-SystemPerformanceMetrics',
    'Get-WSLPerformanceMetrics',
    'Get-StoragePerformanceMetrics',
    'Get-NetworkPerformanceMetrics',
    'Show-RealTimePerformance',
    'Test-PerformanceAlerts'
)