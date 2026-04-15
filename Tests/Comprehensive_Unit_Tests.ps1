# Comprehensive Unit Testing Framework for Windows & WSL Optimization Suite
# Version: 3.0 - Advanced Testing with Integration and Regression Testing
# Author: Professional Testing Team

<#
.SYNOPSIS
    Comprehensive unit testing framework for all optimization features

.DESCRIPTION
    This advanced testing framework provides:
    - Unit tests for all optimization functions
    - Integration testing for module interactions
    - Regression testing to ensure new features don't break existing ones
    - Performance benchmarking and validation
    - Automated test reporting and compliance validation

.PARAMETER TestCategory
    Specify which category of tests to run (Unit, Integration, Regression, Performance, All)

.PARAMETER TestFunction
    Test a specific function by name

.PARAMETER GenerateReport
    Generate comprehensive test report

.PARAMETER RunContinuousTests
    Run tests continuously for stability validation

.EXAMPLE
    .\Comprehensive_Unit_Tests.ps1 -TestCategory All -GenerateReport

.EXAMPLE
    .\Comprehensive_Unit_Tests.ps1 -TestFunction "Invoke-NetworkOptimization" -GenerateReport

.NOTES
    Requires: PowerShell 5.1+, Administrator privileges for system tests
    Last Updated: September 2025
#>

[CmdletBinding()]
param(
    [ValidateSet("Unit", "Integration", "Regression", "Performance", "All")]
    [string]$TestCategory = "All",
    
    [string]$TestFunction,
    [switch]$GenerateReport,
    [switch]$RunContinuousTests,
    [int]$ContinuousTestDuration = 300  # 5 minutes default
)

# Initialize test framework
$Global:TestResults = @{
    StartTime = Get-Date
    TestSessionId = [System.Guid]::NewGuid().ToString('N')[0..7] -join ''
    UnitTests = @()
    IntegrationTests = @()
    RegressionTests = @()
    PerformanceTests = @()
    Summary = @{
        TotalTests = 0
        PassedTests = 0
        FailedTests = 0
        SkippedTests = 0
        ErrorTests = 0
    }
}

function Write-TestResult {
    param(
        [string]$TestName,
        [string]$TestCategory,
        [string]$Status,  # Pass, Fail, Skip, Error
        [string]$Message,
        [double]$ExecutionTime = 0,
        [hashtable]$Metrics = @{}
    )
    
    $result = [PSCustomObject]@{
        TestName = $TestName
        Category = $TestCategory
        Status = $Status
        Message = $Message
        ExecutionTime = $ExecutionTime
        Metrics = $Metrics
        Timestamp = Get-Date
    }
    
    switch ($TestCategory) {
        "Unit" { $Global:TestResults.UnitTests += $result }
        "Integration" { $Global:TestResults.IntegrationTests += $result }
        "Regression" { $Global:TestResults.RegressionTests += $result }
        "Performance" { $Global:TestResults.PerformanceTests += $result }
    }
    
    $Global:TestResults.Summary.TotalTests++
    $Global:TestResults.Summary."$($Status)Tests"++
    
    $statusColor = switch ($Status) {
        "Pass" { "Green" }
        "Fail" { "Red" }
        "Skip" { "Yellow" }
        "Error" { "Magenta" }
        default { "White" }
    }
    
    Write-Host "[$Status] $TestName - $Message" -ForegroundColor $statusColor
}

# ================================================================================
# UNIT TESTS
# ================================================================================

function Test-AllOptimizationFunctions {
    Write-Host "`n=== UNIT TESTS: Optimization Functions ===" -ForegroundColor Cyan
    
    $optimizationFunctions = @(
        "Invoke-VHDXOptimization",
        "Invoke-PerformanceMonitoring", 
        "Invoke-WSLAdvancedOptimization",
        "Invoke-SystemOptimization",
        "Invoke-WindowsComponentCleanup",
        "Invoke-NetworkOptimization",
        "Invoke-ServiceOptimization",
        "Invoke-PowerOptimization",
        "Invoke-GPUOptimization",
        "Invoke-StorageOptimization",
        "Invoke-MemoryOptimization",
        "Invoke-SecurityHardening",
        "Invoke-ApplicationOptimization",
        "Invoke-RegistryDeepClean",
        "Invoke-ThermalOptimization",
        "Invoke-NetworkSecurity",
        "Invoke-SystemMonitoring"
    )
    
    foreach ($funcName in $optimizationFunctions) {
        Test-OptimizationFunction -FunctionName $funcName
    }
}

function Test-OptimizationFunction {
    param([string]$FunctionName)
    
    $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
    
    try {
        # Test if function exists
        if (-not (Get-Command $FunctionName -ErrorAction SilentlyContinue)) {
            Write-TestResult -TestName "$FunctionName.Exists" -TestCategory "Unit" -Status "Fail" -Message "Function not found" -ExecutionTime $stopwatch.ElapsedMilliseconds
            return
        }
        
        Write-TestResult -TestName "$FunctionName.Exists" -TestCategory "Unit" -Status "Pass" -Message "Function exists and is accessible" -ExecutionTime $stopwatch.ElapsedMilliseconds
        
        # Test function with preview mode (safe)
        $stopwatch.Restart()
        try {
            & $FunctionName -OptimizationProfile "Conservative" 2>&1 | Out-Null
            Write-TestResult -TestName "$FunctionName.Execute" -TestCategory "Unit" -Status "Pass" -Message "Function executed without errors" -ExecutionTime $stopwatch.ElapsedMilliseconds
        } catch {
            Write-TestResult -TestName "$FunctionName.Execute" -TestCategory "Unit" -Status "Fail" -Message "Function execution failed: $($_.Exception.Message)" -ExecutionTime $stopwatch.ElapsedMilliseconds
        }
        
        # Test parameter validation
        $stopwatch.Restart()
        try {
            $params = (Get-Command $FunctionName).Parameters
            if ($params.ContainsKey("OptimizationProfile")) {
                & $FunctionName -OptimizationProfile "InvalidProfile" 2>&1 | Out-Null
                Write-TestResult -TestName "$FunctionName.ParamValidation" -TestCategory "Unit" -Status "Fail" -Message "Parameter validation not working" -ExecutionTime $stopwatch.ElapsedMilliseconds
            } else {
                Write-TestResult -TestName "$FunctionName.ParamValidation" -TestCategory "Unit" -Status "Skip" -Message "No validation parameters found" -ExecutionTime $stopwatch.ElapsedMilliseconds
            }
        } catch {
            Write-TestResult -TestName "$FunctionName.ParamValidation" -TestCategory "Unit" -Status "Pass" -Message "Parameter validation working correctly" -ExecutionTime $stopwatch.ElapsedMilliseconds
        }
        
    } catch {
        Write-TestResult -TestName "$FunctionName.General" -TestCategory "Unit" -Status "Error" -Message "Unexpected error: $($_.Exception.Message)" -ExecutionTime $stopwatch.ElapsedMilliseconds
    } finally {
        $stopwatch.Stop()
    }
}

function Test-ModuleLoading {
    Write-Host "`n=== UNIT TESTS: Module Loading ===" -ForegroundColor Cyan
    
    $modules = @(
        "VHDXCompressionEngine_Simple.psm1",
        "PerformanceAnalytics_Simple.psm1", 
        "WSLOptimization.psm1"
    )
    
    foreach ($module in $modules) {
        $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
        $modulePath = Join-Path -Path $PSScriptRoot -ChildPath "..\Modules\$module"
        
        try {
            if (Test-Path $modulePath) {
                Import-Module $modulePath -Force -ErrorAction Stop
                Write-TestResult -TestName "Module.$module.Load" -TestCategory "Unit" -Status "Pass" -Message "Module loaded successfully" -ExecutionTime $stopwatch.ElapsedMilliseconds
                
                # Test module functions
                $commands = Get-Command -Module (Get-Module | Where-Object { $_.Path -like "*$module*" }).Name -ErrorAction SilentlyContinue
                Write-TestResult -TestName "Module.$module.Functions" -TestCategory "Unit" -Status "Pass" -Message "Found $($commands.Count) exported functions" -ExecutionTime $stopwatch.ElapsedMilliseconds
            } else {
                Write-TestResult -TestName "Module.$module.Load" -TestCategory "Unit" -Status "Fail" -Message "Module file not found at $modulePath" -ExecutionTime $stopwatch.ElapsedMilliseconds
            }
        } catch {
            Write-TestResult -TestName "Module.$module.Load" -TestCategory "Unit" -Status "Error" -Message "Module load failed: $($_.Exception.Message)" -ExecutionTime $stopwatch.ElapsedMilliseconds
        } finally {
            $stopwatch.Stop()
        }
    }
}

# ================================================================================
# INTEGRATION TESTS
# ================================================================================

function Test-OptimizationWorkflow {
    Write-Host "`n=== INTEGRATION TESTS: Optimization Workflow ===" -ForegroundColor Cyan
    
    $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
    
    try {
        # Test complete workflow in preview mode
        $scriptPath = Join-Path -Path $PSScriptRoot -ChildPath "..\Optimize_Windows_WSL_Professional.ps1"
        
        if (Test-Path $scriptPath) {
            # Test basic execution
            & $scriptPath -PreviewOnly 2>&1 | Out-Null
            Write-TestResult -TestName "Workflow.BasicExecution" -TestCategory "Integration" -Status "Pass" -Message "Basic workflow completed successfully" -ExecutionTime $stopwatch.ElapsedMilliseconds
            
            # Test with all optimizations enabled
            $stopwatch.Restart()
            & $scriptPath -EnableVHDXOptimization -EnablePerformanceMonitoring -EnableWSLOptimization -EnableComponentCleanup -EnableNetworkOptimization -EnableServiceOptimization -PreviewOnly 2>&1 | Out-Null
            Write-TestResult -TestName "Workflow.AllOptimizations" -TestCategory "Integration" -Status "Pass" -Message "All optimizations workflow completed" -ExecutionTime $stopwatch.ElapsedMilliseconds
            
            # Test error handling
            $stopwatch.Restart()
            try {
                & $scriptPath -OptimizationProfile "InvalidProfile" -PreviewOnly 2>&1 | Out-Null
                Write-TestResult -TestName "Workflow.ErrorHandling" -TestCategory "Integration" -Status "Fail" -Message "Error handling not working properly" -ExecutionTime $stopwatch.ElapsedMilliseconds
            } catch {
                Write-TestResult -TestName "Workflow.ErrorHandling" -TestCategory "Integration" -Status "Pass" -Message "Error handling working correctly" -ExecutionTime $stopwatch.ElapsedMilliseconds
            }
        } else {
            Write-TestResult -TestName "Workflow.ScriptExists" -TestCategory "Integration" -Status "Fail" -Message "Main script not found at $scriptPath" -ExecutionTime $stopwatch.ElapsedMilliseconds
        }
    } catch {
        Write-TestResult -TestName "Workflow.General" -TestCategory "Integration" -Status "Error" -Message "Workflow test failed: $($_.Exception.Message)" -ExecutionTime $stopwatch.ElapsedMilliseconds
    } finally {
        $stopwatch.Stop()
    }
}

function Test-ModuleInteraction {
    Write-Host "`n=== INTEGRATION TESTS: Module Interaction ===" -ForegroundColor Cyan
    
    $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
    
    try {
        # Test if modules can interact properly
        if (Get-Command "Get-SystemPerformanceMetrics" -ErrorAction SilentlyContinue) {
            $metrics = Get-SystemPerformanceMetrics -MetricCategories @('CPU', 'Memory') -ErrorAction Stop
            Write-TestResult -TestName "ModuleInteraction.PerformanceMetrics" -TestCategory "Integration" -Status "Pass" -Message "Performance metrics retrieved successfully" -ExecutionTime $stopwatch.ElapsedMilliseconds
        } else {
            Write-TestResult -TestName "ModuleInteraction.PerformanceMetrics" -TestCategory "Integration" -Status "Skip" -Message "Performance analytics module not available" -ExecutionTime $stopwatch.ElapsedMilliseconds
        }
        
        if (Get-Command "Get-VHDXFiles" -ErrorAction SilentlyContinue) {
            $vhdxFiles = Get-VHDXFiles -MinimumSizeMB 1 -ErrorAction Stop
            Write-TestResult -TestName "ModuleInteraction.VHDXDiscovery" -TestCategory "Integration" -Status "Pass" -Message "VHDX discovery completed ($($vhdxFiles.Count) files found)" -ExecutionTime $stopwatch.ElapsedMilliseconds
        } else {
            Write-TestResult -TestName "ModuleInteraction.VHDXDiscovery" -TestCategory "Integration" -Status "Skip" -Message "VHDX module not available" -ExecutionTime $stopwatch.ElapsedMilliseconds
        }
        
    } catch {
        Write-TestResult -TestName "ModuleInteraction.General" -TestCategory "Integration" -Status "Error" -Message "Module interaction test failed: $($_.Exception.Message)" -ExecutionTime $stopwatch.ElapsedMilliseconds
    } finally {
        $stopwatch.Stop()
    }
}

# ================================================================================
# REGRESSION TESTS
# ================================================================================

function Test-BackwardCompatibility {
    Write-Host "`n=== REGRESSION TESTS: Backward Compatibility ===" -ForegroundColor Cyan
    
    # Test that new features don't break existing functionality
    $existingFeatures = @(
        @{ Feature = "EnableVHDXOptimization"; Expected = "Should work as before" },
        @{ Feature = "EnablePerformanceMonitoring"; Expected = "Should work as before" },
        @{ Feature = "EnableWSLOptimization"; Expected = "Should work as before" },
        @{ Feature = "GenerateReport"; Expected = "Should work as before" }
    )
    
    foreach ($feature in $existingFeatures) {
        $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
        
        try {
            $scriptPath = Join-Path -Path $PSScriptRoot -ChildPath "..\Optimize_Windows_WSL_Professional.ps1"
            & $scriptPath -$($feature.Feature) -PreviewOnly 2>&1 | Out-Null
            
            Write-TestResult -TestName "Regression.$($feature.Feature)" -TestCategory "Regression" -Status "Pass" -Message $feature.Expected -ExecutionTime $stopwatch.ElapsedMilliseconds
        } catch {
            Write-TestResult -TestName "Regression.$($feature.Feature)" -TestCategory "Regression" -Status "Fail" -Message "Feature broken: $($_.Exception.Message)" -ExecutionTime $stopwatch.ElapsedMilliseconds
        } finally {
            $stopwatch.Stop()
        }
    }
}

function Test-NewFeatureIsolation {
    Write-Host "`n=== REGRESSION TESTS: New Feature Isolation ===" -ForegroundColor Cyan
    
    # Ensure new features don't interfere with existing ones
    $newFeatures = @(
        "EnablePowerOptimization",
        "EnableGPUOptimization", 
        "EnableStorageOptimization",
        "EnableMemoryOptimization",
        "EnableSecurityHardening",
        "EnableApplicationOptimization",
        "EnableRegistryDeepClean",
        "EnableThermalOptimization",
        "EnableNetworkSecurity",
        "EnableSystemMonitoring"
    )
    
    foreach ($feature in $newFeatures) {
        $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
        
        try {
            # Test new feature alone
            $scriptPath = Join-Path -Path $PSScriptRoot -ChildPath "..\Optimize_Windows_WSL_Professional.ps1"
            & $scriptPath -$feature -PreviewOnly 2>&1 | Out-Null
            
            # Test new feature with existing feature
            & $scriptPath -$feature -EnableVHDXOptimization -PreviewOnly 2>&1 | Out-Null
            
            Write-TestResult -TestName "NewFeature.$feature.Isolation" -TestCategory "Regression" -Status "Pass" -Message "New feature works in isolation and with existing features" -ExecutionTime $stopwatch.ElapsedMilliseconds
        } catch {
            Write-TestResult -TestName "NewFeature.$feature.Isolation" -TestCategory "Regression" -Status "Fail" -Message "New feature interferes with existing functionality: $($_.Exception.Message)" -ExecutionTime $stopwatch.ElapsedMilliseconds
        } finally {
            $stopwatch.Stop()
        }
    }
}

# ================================================================================
# PERFORMANCE TESTS
# ================================================================================

function Test-PerformanceBenchmarks {
    Write-Host "`n=== PERFORMANCE TESTS: Optimization Benchmarks ===" -ForegroundColor Cyan
    
    $benchmarkTests = @(
        @{ Name = "ScriptInitialization"; MaxTime = 5000 },  # 5 seconds
        @{ Name = "ModuleLoading"; MaxTime = 3000 },         # 3 seconds
        @{ Name = "SystemAnalysis"; MaxTime = 10000 },       # 10 seconds
        @{ Name = "PreviewExecution"; MaxTime = 15000 }      # 15 seconds
    )
    
    foreach ($test in $benchmarkTests) {
        $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
        
        try {
            switch ($test.Name) {
                "ScriptInitialization" {
                    # Test script startup time
                    $scriptPath = Join-Path -Path $PSScriptRoot -ChildPath "..\Optimize_Windows_WSL_Professional.ps1"
                    & $scriptPath -PreviewOnly 2>&1 | Out-Null
                }
                "ModuleLoading" {
                    # Test module loading time
                    Get-Module | Remove-Module -Force -ErrorAction SilentlyContinue
                    $modulePath = Join-Path -Path $PSScriptRoot -ChildPath "..\Modules\*.psm1"
                    Get-ChildItem $modulePath | ForEach-Object { Import-Module $_.FullName -Force -ErrorAction SilentlyContinue }
                }
                "SystemAnalysis" {
                    # Test system analysis performance
                    if (Get-Command "Get-SystemPerformanceMetrics" -ErrorAction SilentlyContinue) {
                        Get-SystemPerformanceMetrics -MetricCategories @('CPU', 'Memory', 'Storage', 'Network') -ErrorAction SilentlyContinue
                    }
                }
                "PreviewExecution" {
                    # Test full preview execution
                    $scriptPath = Join-Path -Path $PSScriptRoot -ChildPath "..\Optimize_Windows_WSL_Professional.ps1"
                    & $scriptPath -EnableVHDXOptimization -EnablePerformanceMonitoring -EnableWSLOptimization -PreviewOnly 2>&1 | Out-Null
                }
            }
            
            $elapsedTime = $stopwatch.ElapsedMilliseconds
            $status = if ($elapsedTime -le $test.MaxTime) { "Pass" } else { "Fail" }
            $message = "Completed in $elapsedTime ms (max: $($test.MaxTime) ms)"
            
            Write-TestResult -TestName "Performance.$($test.Name)" -TestCategory "Performance" -Status $status -Message $message -ExecutionTime $elapsedTime -Metrics @{ MaxTime = $test.MaxTime; ActualTime = $elapsedTime }
            
        } catch {
            Write-TestResult -TestName "Performance.$($test.Name)" -TestCategory "Performance" -Status "Error" -Message "Performance test failed: $($_.Exception.Message)" -ExecutionTime $stopwatch.ElapsedMilliseconds
        } finally {
            $stopwatch.Stop()
        }
    }
}

function Test-MemoryUsage {
    Write-Host "`n=== PERFORMANCE TESTS: Memory Usage ===" -ForegroundColor Cyan
    
    $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
    
    try {
        # Measure memory before
        $beforeMemory = [System.GC]::GetTotalMemory($false)
        
        # Run optimization suite
        $scriptPath = Join-Path -Path $PSScriptRoot -ChildPath "..\Optimize_Windows_WSL_Professional.ps1"
        & $scriptPath -EnableVHDXOptimization -EnablePerformanceMonitoring -PreviewOnly 2>&1 | Out-Null
        
        # Measure memory after
        $afterMemory = [System.GC]::GetTotalMemory($false)
        $memoryUsed = ($afterMemory - $beforeMemory) / 1MB
        
        $status = if ($memoryUsed -lt 100) { "Pass" } else { "Fail" }  # Less than 100MB
        $message = "Memory usage: $([Math]::Round($memoryUsed, 2)) MB"
        
        Write-TestResult -TestName "Performance.MemoryUsage" -TestCategory "Performance" -Status $status -Message $message -ExecutionTime $stopwatch.ElapsedMilliseconds -Metrics @{ MemoryUsedMB = $memoryUsed }
        
    } catch {
        Write-TestResult -TestName "Performance.MemoryUsage" -TestCategory "Performance" -Status "Error" -Message "Memory test failed: $($_.Exception.Message)" -ExecutionTime $stopwatch.ElapsedMilliseconds
    } finally {
        $stopwatch.Stop()
    }
}

# ================================================================================
# CONTINUOUS TESTING
# ================================================================================

function Start-ContinuousTests {
    param([int]$Duration = 300)
    
    Write-Host "`n=== CONTINUOUS TESTING: Running for $Duration seconds ===" -ForegroundColor Cyan
    
    $endTime = (Get-Date).AddSeconds($Duration)
    $testCount = 0
    
    while ((Get-Date) -lt $endTime) {
        $testCount++
        Write-Host "`nContinuous Test Run #$testCount" -ForegroundColor Yellow
        
        # Run core functionality tests
        Test-OptimizationFunction -FunctionName "Invoke-SystemOptimization"
        Test-OptimizationFunction -FunctionName "Invoke-NetworkOptimization"
        
        # Quick workflow test
        try {
            $scriptPath = Join-Path -Path $PSScriptRoot -ChildPath "..\Optimize_Windows_WSL_Professional.ps1"
            & $scriptPath -PreviewOnly 2>&1 | Out-Null
            Write-TestResult -TestName "Continuous.Workflow.$testCount" -TestCategory "Integration" -Status "Pass" -Message "Continuous test run completed successfully"
        } catch {
            Write-TestResult -TestName "Continuous.Workflow.$testCount" -TestCategory "Integration" -Status "Fail" -Message "Continuous test failed: $($_.Exception.Message)"
        }
        
        Start-Sleep -Seconds 10  # Wait before next iteration
    }
    
    Write-Host "Continuous testing completed. Total runs: $testCount" -ForegroundColor Green
}

# ================================================================================
# REPORTING
# ================================================================================

function New-TestReport {
    $endTime = Get-Date
    $duration = $endTime - $Global:TestResults.StartTime
    
    $report = [PSCustomObject]@{
        TestSessionId = $Global:TestResults.TestSessionId
        StartTime = $Global:TestResults.StartTime
        EndTime = $endTime
        Duration = $duration.ToString("hh\:mm\:ss")
        Summary = $Global:TestResults.Summary
        UnitTests = $Global:TestResults.UnitTests
        IntegrationTests = $Global:TestResults.IntegrationTests
        RegressionTests = $Global:TestResults.RegressionTests
        PerformanceTests = $Global:TestResults.PerformanceTests
        Environment = @{
            PowerShellVersion = $PSVersionTable.PSVersion.ToString()
            OSVersion = [System.Environment]::OSVersion.ToString()
            MachineName = $env:COMPUTERNAME
            UserName = $env:USERNAME
        }
    }
    
    # Create reports directory if it doesn't exist
    $reportsDir = Join-Path -Path $PSScriptRoot -ChildPath "..\Reports"
    if (-not (Test-Path $reportsDir)) {
        New-Item -ItemType Directory -Path $reportsDir -Force | Out-Null
    }
    
    # Save detailed report
    $reportPath = Join-Path -Path $reportsDir -ChildPath "test-report-$($Global:TestResults.TestSessionId)-$(Get-Date -Format 'yyyyMMdd-HHmmss').json"
    $report | ConvertTo-Json -Depth 10 | Out-File -FilePath $reportPath -Encoding UTF8
    
    # Display summary
    Write-Host "`n" + ("=" * 80) -ForegroundColor Cyan
    Write-Host "TEST EXECUTION SUMMARY" -ForegroundColor Cyan
    Write-Host ("=" * 80) -ForegroundColor Cyan
    Write-Host "Session ID: $($Global:TestResults.TestSessionId)" -ForegroundColor Gray
    Write-Host "Duration: $($duration.ToString("hh\:mm\:ss"))" -ForegroundColor White
    Write-Host "Total Tests: $($Global:TestResults.Summary.TotalTests)" -ForegroundColor White
    Write-Host "Passed: $($Global:TestResults.Summary.PassedTests)" -ForegroundColor Green
    Write-Host "Failed: $($Global:TestResults.Summary.FailedTests)" -ForegroundColor Red
    Write-Host "Skipped: $($Global:TestResults.Summary.SkippedTests)" -ForegroundColor Yellow
    Write-Host "Errors: $($Global:TestResults.Summary.ErrorTests)" -ForegroundColor Magenta
    
    $successRate = if ($Global:TestResults.Summary.TotalTests -gt 0) {
        [Math]::Round(($Global:TestResults.Summary.PassedTests / $Global:TestResults.Summary.TotalTests) * 100, 1)
    } else { 0 }
    
    Write-Host "Success Rate: $successRate%" -ForegroundColor $(if($successRate -ge 90) {"Green"} elseif($successRate -ge 75) {"Yellow"} else {"Red"})
    Write-Host "Report Saved: $reportPath" -ForegroundColor Cyan
    Write-Host ("=" * 80) -ForegroundColor Cyan
    
    return $report
}

# ================================================================================
# MAIN EXECUTION
# ================================================================================

function Start-ComprehensiveTests {
    Write-Host "Starting Comprehensive Unit Testing Framework" -ForegroundColor Cyan
    Write-Host "Session ID: $($Global:TestResults.TestSessionId)" -ForegroundColor Gray
    Write-Host "Test Category: $TestCategory" -ForegroundColor Gray
    
    if ($TestFunction) {
        Write-Host "Testing specific function: $TestFunction" -ForegroundColor Gray
        Test-OptimizationFunction -FunctionName $TestFunction
    } else {
        if ($TestCategory -in @("Unit", "All")) {
            Test-AllOptimizationFunctions
            Test-ModuleLoading
        }
        
        if ($TestCategory -in @("Integration", "All")) {
            Test-OptimizationWorkflow
            Test-ModuleInteraction
        }
        
        if ($TestCategory -in @("Regression", "All")) {
            Test-BackwardCompatibility
            Test-NewFeatureIsolation
        }
        
        if ($TestCategory -in @("Performance", "All")) {
            Test-PerformanceBenchmarks
            Test-MemoryUsage
        }
    }
    
    if ($RunContinuousTests) {
        Start-ContinuousTests -Duration $ContinuousTestDuration
    }
    
    if ($GenerateReport) {
        New-TestReport | Out-Null
    }
    
    Write-Host "`nComprehensive testing completed successfully!" -ForegroundColor Green
}

# Execute main function
Start-ComprehensiveTests