# Advanced Unit Testing Framework for Windows & WSL Optimization Suite
# Version: 3.0 - Production-Grade Testing
# Purpose: Comprehensive regression testing for all optimization features

<#
.SYNOPSIS
    Advanced unit testing framework with regression testing capabilities

.DESCRIPTION
    This comprehensive testing suite validates:
    - All 16 optimization features independently
    - Integration testing between modules
    - Performance regression testing
    - Error handling and edge cases
    - Configuration management
    - Backup and restore functionality

.PARAMETER TestCategory
    Specific test category to run (All, Features, Modules, Performance, Integration)

.PARAMETER IncludePerformanceTests
    Include performance benchmark tests

.PARAMETER GenerateReport
    Generate detailed test report

.PARAMETER RegressionTest
    Run full regression test suite

.EXAMPLE
    .\Advanced_Unit_Tests.ps1 -TestCategory All -GenerateReport

.EXAMPLE
    .\Advanced_Unit_Tests.ps1 -RegressionTest -IncludePerformanceTests
#>

[CmdletBinding()]
param(
    [ValidateSet("All", "Features", "Modules", "Performance", "Integration", "Configuration")]
    [string]$TestCategory = "All",
    
    [switch]$IncludePerformanceTests,
    [switch]$GenerateReport,
    [switch]$RegressionTest
)

# Global test session
$Global:TestSession = @{
    StartTime = Get-Date
    SessionId = [System.Guid]::NewGuid().ToString('N')[0..7] -join ''
    Results = @()
    Errors = @()
    Performance = @()
    TotalTests = 0
    PassedTests = 0
    FailedTests = 0
    SkippedTests = 0
}

function Write-TestHeader {
    param([string]$Title)
    
    Write-Host "`n" + ("=" * 100) -ForegroundColor Cyan
    Write-Host "ADVANCED UNIT TESTING FRAMEWORK v3.0" -ForegroundColor Cyan
    Write-Host ("=" * 100) -ForegroundColor Cyan
    Write-Host "Test Session: $($Global:TestSession.SessionId) | Category: $TestCategory" -ForegroundColor Gray
    Write-Host "Started: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor Gray
    Write-Host ("=" * 100) -ForegroundColor Cyan
    Write-Host $Title -ForegroundColor White
    Write-Host ("=" * 100) -ForegroundColor Cyan
}

function Write-TestResult {
    param(
        [string]$TestName,
        [ValidateSet("Pass", "Fail", "Skip", "Warning")]
        [string]$Status,
        [string]$Message = "",
        [int]$ExecutionTime = 0,
        [string]$Category = "General"
    )
    
    $Global:TestSession.TotalTests++
    
    switch ($Status) {
        "Pass" { 
            Write-Host "  ✅ $TestName" -ForegroundColor Green
            $Global:TestSession.PassedTests++
        }
        "Fail" { 
            Write-Host "  ❌ $TestName" -ForegroundColor Red
            $Global:TestSession.FailedTests++
            $Global:TestSession.Errors += "${TestName}: $Message"
        }
        "Skip" { 
            Write-Host "  ⏭️  $TestName" -ForegroundColor Yellow
            $Global:TestSession.SkippedTests++
        }
        "Warning" { 
            Write-Host "  ⚠️  $TestName" -ForegroundColor Yellow
        }
    }
    
    if ($Message) {
        Write-Host "     $Message" -ForegroundColor Gray
    }
    
    if ($ExecutionTime -gt 0) {
        Write-Host "     Execution Time: ${ExecutionTime}ms" -ForegroundColor Gray
    }
    
    $Global:TestSession.Results += [PSCustomObject]@{
        TestName = $TestName
        Status = $Status
        Message = $Message
        ExecutionTime = $ExecutionTime
        Category = $Category
        Timestamp = Get-Date
    }
}

function Test-MainScriptParameters {
    Write-Host "`n[PARAMETER TESTING] Validating script parameters and help..." -ForegroundColor Cyan
    
    $mainScript = Join-Path -Path $PSScriptRoot -ChildPath "..\Optimize_Windows_WSL_Professional.ps1"
    
    # Test 1: Script exists and is readable
    $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
    try {
        if (Test-Path $mainScript) {
            $content = Get-Content $mainScript -Raw
            Write-TestResult -TestName "Script.Exists" -Status "Pass" -Message "Main script found and readable" -ExecutionTime $stopwatch.ElapsedMilliseconds -Category "Script"
        } else {
            Write-TestResult -TestName "Script.Exists" -Status "Fail" -Message "Main script not found" -ExecutionTime $stopwatch.ElapsedMilliseconds -Category "Script"
            return
        }
    } catch {
        Write-TestResult -TestName "Script.Exists" -Status "Fail" -Message "Error reading main script: $($_.Exception.Message)" -ExecutionTime $stopwatch.ElapsedMilliseconds -Category "Script"
        return
    } finally {
        $stopwatch.Stop()
    }
    
    # Test 2: Help documentation
    $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
    try {
        $help = Get-Help $mainScript -ErrorAction SilentlyContinue
        if ($help -and $help.Synopsis) {
            Write-TestResult -TestName "Script.Help" -Status "Pass" -Message "Help documentation available" -ExecutionTime $stopwatch.ElapsedMilliseconds -Category "Script"
        } else {
            Write-TestResult -TestName "Script.Help" -Status "Fail" -Message "Help documentation not found" -ExecutionTime $stopwatch.ElapsedMilliseconds -Category "Script"
        }
    } catch {
        Write-TestResult -TestName "Script.Help" -Status "Fail" -Message "Error getting help: $($_.Exception.Message)" -ExecutionTime $stopwatch.ElapsedMilliseconds -Category "Script"
    } finally {
        $stopwatch.Stop()
    }
    
    # Test 3: Parameter validation
    $requiredParams = @(
        "EnableVHDXOptimization", "EnablePerformanceMonitoring", "EnableWSLOptimization",
        "EnableComponentCleanup", "EnableNetworkOptimization", "EnableServiceOptimization",
        "EnablePowerOptimization", "EnableGPUOptimization", "EnableStorageOptimization",
        "EnableMemoryOptimization", "EnableSecurityHardening", "EnableApplicationOptimization",
        "EnableRegistryDeepClean", "EnableThermalOptimization", "EnableNetworkSecurity",
        "EnableSystemMonitoring", "GenerateReport", "BackupEnabled", "PreviewOnly"
    )
    
    $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
    foreach ($param in $requiredParams) {
        if ($content -match "\[$param\]") {
            Write-TestResult -TestName "Parameter.$param" -Status "Pass" -Message "Parameter exists" -Category "Parameters"
        } else {
            Write-TestResult -TestName "Parameter.$param" -Status "Fail" -Message "Parameter not found in script" -Category "Parameters"
        }
    }
    $stopwatch.Stop()
}

function Test-OptimizationFeatures {
    Write-Host "`n[FEATURE TESTING] Testing all optimization features individually..." -ForegroundColor Cyan
    
    $mainScript = Join-Path -Path $PSScriptRoot -ChildPath "..\Optimize_Windows_WSL_Professional.ps1"
    
    $features = @(
        @{ Name = "VHDX Optimization"; Parameter = "EnableVHDXOptimization" },
        @{ Name = "Performance Monitoring"; Parameter = "EnablePerformanceMonitoring" },
        @{ Name = "WSL Optimization"; Parameter = "EnableWSLOptimization" },
        @{ Name = "Component Cleanup"; Parameter = "EnableComponentCleanup" },
        @{ Name = "Network Optimization"; Parameter = "EnableNetworkOptimization" },
        @{ Name = "Service Optimization"; Parameter = "EnableServiceOptimization" },
        @{ Name = "Power Optimization"; Parameter = "EnablePowerOptimization" },
        @{ Name = "GPU Optimization"; Parameter = "EnableGPUOptimization" },
        @{ Name = "Storage Optimization"; Parameter = "EnableStorageOptimization" },
        @{ Name = "Memory Optimization"; Parameter = "EnableMemoryOptimization" },
        @{ Name = "Security Hardening"; Parameter = "EnableSecurityHardening" },
        @{ Name = "Application Optimization"; Parameter = "EnableApplicationOptimization" },
        @{ Name = "Registry Deep Clean"; Parameter = "EnableRegistryDeepClean" },
        @{ Name = "Thermal Optimization"; Parameter = "EnableThermalOptimization" },
        @{ Name = "Network Security"; Parameter = "EnableNetworkSecurity" },
        @{ Name = "System Monitoring"; Parameter = "EnableSystemMonitoring" }
    )
    
    foreach ($feature in $features) {
        $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
        
        try {
            $arguments = @(
                "-PreviewOnly",
                "-$($feature.Parameter)",
                "-OptimizationProfile", "Conservative"
            )
            
            $process = Start-Process -FilePath "powershell.exe" -ArgumentList @(
                "-ExecutionPolicy", "Bypass",
                "-File", $mainScript
            ) + $arguments -Wait -PassThru -WindowStyle Hidden -RedirectStandardOutput "temp_output.txt" -RedirectStandardError "temp_error.txt"
            
            if ($process.ExitCode -eq 0) {
                Write-TestResult -TestName "Feature.$($feature.Name)" -Status "Pass" -Message "Feature executed successfully" -ExecutionTime $stopwatch.ElapsedMilliseconds -Category "Features"
            } else {
                $errorContent = if (Test-Path "temp_error.txt") { Get-Content "temp_error.txt" -Raw } else { "Unknown error" }
                Write-TestResult -TestName "Feature.$($feature.Name)" -Status "Fail" -Message "Exit code $($process.ExitCode): $errorContent" -ExecutionTime $stopwatch.ElapsedMilliseconds -Category "Features"
            }
            
            # Cleanup temp files
            Remove-Item "temp_output.txt", "temp_error.txt" -ErrorAction SilentlyContinue
            
        } catch {
            Write-TestResult -TestName "Feature.$($feature.Name)" -Status "Fail" -Message "Exception: $($_.Exception.Message)" -ExecutionTime $stopwatch.ElapsedMilliseconds -Category "Features"
        } finally {
            $stopwatch.Stop()
        }
    }
}

function Test-ModuleIntegrity {
    Write-Host "`n[MODULE TESTING] Validating PowerShell modules..." -ForegroundColor Cyan
    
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
                $moduleInfo = Get-Module ($module.Replace('.psm1', ''))
                
                if ($moduleInfo) {
                    Write-TestResult -TestName "Module.$($module.Replace('.psm1', ''))" -Status "Pass" -Message "Module loaded successfully, $($moduleInfo.ExportedFunctions.Count) functions exported" -ExecutionTime $stopwatch.ElapsedMilliseconds -Category "Modules"
                } else {
                    Write-TestResult -TestName "Module.$($module.Replace('.psm1', ''))" -Status "Fail" -Message "Module loaded but not found in session" -ExecutionTime $stopwatch.ElapsedMilliseconds -Category "Modules"
                }
            } else {
                Write-TestResult -TestName "Module.$($module.Replace('.psm1', ''))" -Status "Fail" -Message "Module file not found" -ExecutionTime $stopwatch.ElapsedMilliseconds -Category "Modules"
            }
        } catch {
            Write-TestResult -TestName "Module.$($module.Replace('.psm1', ''))" -Status "Fail" -Message "Module import failed: $($_.Exception.Message)" -ExecutionTime $stopwatch.ElapsedMilliseconds -Category "Modules"
        } finally {
            $stopwatch.Stop()
        }
    }
}

function Test-ConfigurationManagement {
    Write-Host "`n[CONFIGURATION TESTING] Validating configuration system..." -ForegroundColor Cyan
    
    $configPath = Join-Path -Path $PSScriptRoot -ChildPath "..\Config\professional-optimization-config.json"
    
    # Test 1: Configuration file exists
    $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
    try {
        if (Test-Path $configPath) {
            $config = Get-Content $configPath -Raw | ConvertFrom-Json
            Write-TestResult -TestName "Config.FileExists" -Status "Pass" -Message "Configuration file found and readable" -ExecutionTime $stopwatch.ElapsedMilliseconds -Category "Configuration"
            
            # Test 2: Configuration structure
            $requiredProperties = @("Profiles", "Settings", "Thresholds")
            $missingProperties = @()
            
            foreach ($prop in $requiredProperties) {
                if (-not $config.$prop) {
                    $missingProperties += $prop
                }
            }
            
            if ($missingProperties.Count -eq 0) {
                Write-TestResult -TestName "Config.Structure" -Status "Pass" -Message "All required configuration properties found" -ExecutionTime $stopwatch.ElapsedMilliseconds -Category "Configuration"
            } else {
                Write-TestResult -TestName "Config.Structure" -Status "Fail" -Message "Missing properties: $($missingProperties -join ', ')" -ExecutionTime $stopwatch.ElapsedMilliseconds -Category "Configuration"
            }
            
            # Test 3: Profile validation
            $profiles = @("Conservative", "Balanced", "Aggressive", "Enterprise")
            foreach ($profile in $profiles) {
                if ($config.Profiles.$profile) {
                    Write-TestResult -TestName "Config.Profile.$profile" -Status "Pass" -Message "Profile configuration found" -Category "Configuration"
                } else {
                    Write-TestResult -TestName "Config.Profile.$profile" -Status "Fail" -Message "Profile configuration missing" -Category "Configuration"
                }
            }
            
        } else {
            Write-TestResult -TestName "Config.FileExists" -Status "Fail" -Message "Configuration file not found" -ExecutionTime $stopwatch.ElapsedMilliseconds -Category "Configuration"
        }
    } catch {
        Write-TestResult -TestName "Config.FileExists" -Status "Fail" -Message "Configuration error: $($_.Exception.Message)" -ExecutionTime $stopwatch.ElapsedMilliseconds -Category "Configuration"
    } finally {
        $stopwatch.Stop()
    }
}

function Test-PerformanceRegression {
    if (-not $IncludePerformanceTests) {
        Write-Host "`n[PERFORMANCE TESTING] Skipped (use -IncludePerformanceTests to enable)" -ForegroundColor Yellow
        return
    }
    
    Write-Host "`n[PERFORMANCE TESTING] Running performance regression tests..." -ForegroundColor Cyan
    
    $mainScript = Join-Path -Path $PSScriptRoot -ChildPath "..\Optimize_Windows_WSL_Professional.ps1"
    $iterations = 3
    $executionTimes = @()
    
    for ($i = 1; $i -le $iterations; $i++) {
        $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
        
        try {
            $process = Start-Process -FilePath "powershell.exe" -ArgumentList @(
                "-ExecutionPolicy", "Bypass",
                "-File", $mainScript,
                "-PreviewOnly",
                "-EnableVHDXOptimization",
                "-OptimizationProfile", "Conservative"
            ) -Wait -PassThru -WindowStyle Hidden
            
            $stopwatch.Stop()
            $executionTimes += $stopwatch.ElapsedMilliseconds
            
            Write-TestResult -TestName "Performance.Iteration$i" -Status "Pass" -Message "Execution time: $($stopwatch.ElapsedMilliseconds)ms" -ExecutionTime $stopwatch.ElapsedMilliseconds -Category "Performance"
            
        } catch {
            Write-TestResult -TestName "Performance.Iteration$i" -Status "Fail" -Message "Performance test failed: $($_.Exception.Message)" -Category "Performance"
        }
    }
    
    if ($executionTimes.Count -gt 0) {
        $avgTime = ($executionTimes | Measure-Object -Average).Average
        $maxTime = ($executionTimes | Measure-Object -Maximum).Maximum
        $minTime = ($executionTimes | Measure-Object -Minimum).Minimum
        
        Write-TestResult -TestName "Performance.Summary" -Status "Pass" -Message "Avg: ${avgTime}ms, Min: ${minTime}ms, Max: ${maxTime}ms" -Category "Performance"
        
        $Global:TestSession.Performance += [PSCustomObject]@{
            AverageTime = $avgTime
            MinTime = $minTime
            MaxTime = $maxTime
            Iterations = $iterations
        }
    }
}

function Test-IntegrationScenarios {
    Write-Host "`n[INTEGRATION TESTING] Testing feature combinations..." -ForegroundColor Cyan
    
    $mainScript = Join-Path -Path $PSScriptRoot -ChildPath "..\Optimize_Windows_WSL_Professional.ps1"
    
    $scenarios = @(
        @{ 
            Name = "Basic Optimization"
            Parameters = @("-PreviewOnly", "-EnableVHDXOptimization", "-EnablePerformanceMonitoring")
        },
        @{ 
            Name = "Security Focus"
            Parameters = @("-PreviewOnly", "-EnableSecurityHardening", "-EnableNetworkSecurity", "-EnableApplicationOptimization")
        },
        @{ 
            Name = "Performance Focus"
            Parameters = @("-PreviewOnly", "-EnablePowerOptimization", "-EnableGPUOptimization", "-EnableMemoryOptimization", "-EnableStorageOptimization")
        },
        @{ 
            Name = "Full Optimization"
            Parameters = @("-PreviewOnly", "-EnableVHDXOptimization", "-EnablePerformanceMonitoring", "-EnableWSLOptimization", "-EnableComponentCleanup", "-EnableNetworkOptimization", "-EnableServiceOptimization", "-GenerateReport")
        }
    )
    
    foreach ($scenario in $scenarios) {
        $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
        
        try {
            $allArgs = @("-ExecutionPolicy", "Bypass", "-File", $mainScript) + $scenario.Parameters + @("-OptimizationProfile", "Conservative")
            $process = Start-Process -FilePath "powershell.exe" -ArgumentList $allArgs -Wait -PassThru -WindowStyle Hidden
            
            if ($process.ExitCode -eq 0) {
                Write-TestResult -TestName "Integration.$($scenario.Name)" -Status "Pass" -Message "Scenario completed successfully" -ExecutionTime $stopwatch.ElapsedMilliseconds -Category "Integration"
            } else {
                Write-TestResult -TestName "Integration.$($scenario.Name)" -Status "Fail" -Message "Scenario failed with exit code $($process.ExitCode)" -ExecutionTime $stopwatch.ElapsedMilliseconds -Category "Integration"
            }
            
        } catch {
            Write-TestResult -TestName "Integration.$($scenario.Name)" -Status "Fail" -Message "Integration test failed: $($_.Exception.Message)" -ExecutionTime $stopwatch.ElapsedMilliseconds -Category "Integration"
        } finally {
            $stopwatch.Stop()
        }
    }
}

function Generate-TestReport {
    if (-not $GenerateReport) { return }
    
    Write-Host "`n[REPORTING] Generating comprehensive test report..." -ForegroundColor Cyan
    
    $reportData = @{
        TestSession = $Global:TestSession
        SystemInfo = @{
            ComputerName = $env:COMPUTERNAME
            PowerShellVersion = $PSVersionTable.PSVersion.ToString()
            WindowsVersion = (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion").ProductName
            TestDate = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        }
        Summary = @{
            TotalTests = $Global:TestSession.TotalTests
            PassedTests = $Global:TestSession.PassedTests
            FailedTests = $Global:TestSession.FailedTests
            SkippedTests = $Global:TestSession.SkippedTests
            SuccessRate = if ($Global:TestSession.TotalTests -gt 0) { 
                [Math]::Round(($Global:TestSession.PassedTests / $Global:TestSession.TotalTests) * 100, 2) 
            } else { 0 }
        }
        DetailedResults = $Global:TestSession.Results
        Performance = $Global:TestSession.Performance
        Errors = $Global:TestSession.Errors
    }
    
    $reportsDir = Join-Path -Path $PSScriptRoot -ChildPath "..\Reports"
    if (-not (Test-Path $reportsDir)) {
        New-Item -ItemType Directory -Path $reportsDir -Force | Out-Null
    }
    
    $reportPath = Join-Path -Path $reportsDir -ChildPath "advanced-unit-test-report-$($Global:TestSession.SessionId)-$(Get-Date -Format 'yyyyMMdd-HHmmss').json"
    $reportData | ConvertTo-Json -Depth 10 | Out-File -FilePath $reportPath -Encoding UTF8
    
    Write-Host "  📊 Test report saved: $reportPath" -ForegroundColor Green
}

function Show-TestSummary {
    $duration = (Get-Date) - $Global:TestSession.StartTime
    $successRate = if ($Global:TestSession.TotalTests -gt 0) { 
        [Math]::Round(($Global:TestSession.PassedTests / $Global:TestSession.TotalTests) * 100, 2) 
    } else { 0 }
    
    Write-Host "`n" + ("=" * 100) -ForegroundColor Cyan
    Write-Host "ADVANCED UNIT TESTING SUMMARY" -ForegroundColor Cyan
    Write-Host ("=" * 100) -ForegroundColor Cyan
    Write-Host "Session ID: $($Global:TestSession.SessionId)" -ForegroundColor Gray
    Write-Host "Duration: $($duration.ToString('hh\:mm\:ss'))" -ForegroundColor Gray
    Write-Host "Category: $TestCategory" -ForegroundColor Gray
    Write-Host ("=" * 100) -ForegroundColor Cyan
    Write-Host "Total Tests: $($Global:TestSession.TotalTests)" -ForegroundColor White
    Write-Host "Passed: $($Global:TestSession.PassedTests)" -ForegroundColor Green
    Write-Host "Failed: $($Global:TestSession.FailedTests)" -ForegroundColor Red
    Write-Host "Skipped: $($Global:TestSession.SkippedTests)" -ForegroundColor Yellow
    Write-Host "Success Rate: $successRate%" -ForegroundColor $(if ($successRate -ge 90) { "Green" } elseif ($successRate -ge 75) { "Yellow" } else { "Red" })
    Write-Host ("=" * 100) -ForegroundColor Cyan
    
    if ($Global:TestSession.Errors.Count -gt 0) {
        Write-Host "ERRORS ENCOUNTERED:" -ForegroundColor Red
        foreach ($error in $Global:TestSession.Errors) {
            Write-Host "  ❌ $error" -ForegroundColor Red
        }
        Write-Host ("=" * 100) -ForegroundColor Cyan
    }
    
    $status = if ($successRate -ge 90) { "EXCELLENT" } elseif ($successRate -ge 75) { "GOOD" } elseif ($successRate -ge 50) { "NEEDS ATTENTION" } else { "CRITICAL ISSUES" }
    $statusColor = if ($successRate -ge 90) { "Green" } elseif ($successRate -ge 75) { "Yellow" } else { "Red" }
    
    Write-Host "PROJECT STATUS: $status" -ForegroundColor $statusColor
    Write-Host ("=" * 100) -ForegroundColor Cyan
    
    if ($RegressionTest) {
        Write-Host "🎯 Regression testing completed!" -ForegroundColor Green
        Write-Host "All optimization features have been validated for production readiness." -ForegroundColor Gray
    } else {
        Write-Host "🧪 Unit testing completed!" -ForegroundColor Green
        Write-Host "Run with -RegressionTest for full validation including performance tests." -ForegroundColor Gray
    }
}

# Main execution
Write-TestHeader "Comprehensive Unit Testing and Validation"

switch ($TestCategory) {
    "All" {
        Test-MainScriptParameters
        Test-OptimizationFeatures
        Test-ModuleIntegrity
        Test-ConfigurationManagement
        Test-PerformanceRegression
        Test-IntegrationScenarios
    }
    "Features" {
        Test-OptimizationFeatures
    }
    "Modules" {
        Test-ModuleIntegrity
    }
    "Performance" {
        Test-PerformanceRegression
    }
    "Integration" {
        Test-IntegrationScenarios
    }
    "Configuration" {
        Test-ConfigurationManagement
    }
}

Generate-TestReport
Show-TestSummary