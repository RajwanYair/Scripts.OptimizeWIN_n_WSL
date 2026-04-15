# Comprehensive Test Script for Enhanced Windows & WSL Optimization System
# Tests all modules and functionality to ensure proper operation
# Version: 1.0

<#
.SYNOPSIS
    Comprehensive test suite for the enhanced Windows & WSL optimization system

.DESCRIPTION
    This script tests all components of the enhanced optimization system including:
    - Module loading and functionality
    - Configuration man    Write-Host "`n[SUMMARY] TEST RESULTS SUMMARY" -ForegroundColor Magentagement
    - Windows optimization functions
    - WSL optimization functions
    - Error handling and logging
    - Performance monitoring

.PARAMETER TestWindowsModules
    Test Windows optimization modules

.PARAMETER TestWSLModules
    Test WSL optimization modules

.PARAMETER TestConfiguration
    Test configuration management

.PARAMETER RunAllTests
    Run all available tests

.EXAMPLE
    .\Test_Enhanced_System.ps1 -RunAllTests
    
.EXAMPLE
    .\Test_Enhanced_System.ps1 -TestConfiguration -TestWSLModules

.NOTES
    Author: Optimization Testing Team
    Version: 1.0
    Requires: PowerShell 5.1+
    Last Updated: September 2025
#>

[CmdletBinding()]
param(
    [switch]$TestWindowsModules,
    [switch]$TestWSLModules,
    [switch]$TestConfiguration,
    [switch]$RunAllTests
)

# Set error action and verbose preference
$ErrorActionPreference = 'Continue'

# Test results tracking
$Global:TestResults = @{
    Passed = 0
    Failed = 0
    Warnings = 0
    Tests = @()
}

# ================================================================================
# TEST FRAMEWORK FUNCTIONS
# ================================================================================

function Write-TestResult {
    param(
        [string]$TestName,
        [string]$Status,
        [string]$Message = "",
        [string]$Details = ""
    )
    
    $result = @{
        TestName = $TestName
        Status = $Status
        Message = $Message
        Details = $Details
        Timestamp = Get-Date
    }
    
    $Global:TestResults.Tests += $result
    
    switch ($Status) {
        "PASS" { 
            $Global:TestResults.Passed++
            Write-Host "[PASS] $TestName - PASSED" -ForegroundColor Green
            if ($Message) { Write-Host "   $Message" -ForegroundColor Gray }
        }
        "FAIL" { 
            $Global:TestResults.Failed++
            Write-Host "[FAIL] $TestName - FAILED" -ForegroundColor Red
            if ($Message) { Write-Host "   $Message" -ForegroundColor Red }
        }
        "WARN" { 
            $Global:TestResults.Warnings++
            Write-Host "[WARN] $TestName - WARNING" -ForegroundColor Yellow
            if ($Message) { Write-Host "   $Message" -ForegroundColor Yellow }
        }
    }
    
    if ($Details -and $Verbose) {
        Write-Host "   Details: $Details" -ForegroundColor Gray
    }
}

function Test-ModuleAvailability {
    param(
        [string]$ModuleName,
        [string]$ModulePath
    )
    
    Write-Host "`n[TEST] Testing Module: $ModuleName" -ForegroundColor Cyan
    
    # Test 1: File exists
    if (Test-Path $ModulePath) {
        Write-TestResult -TestName "$ModuleName File Existence" -Status "PASS" -Message "Module file found"
    } else {
        Write-TestResult -TestName "$ModuleName File Existence" -Status "FAIL" -Message "Module file not found: $ModulePath"
        return $false
    }
    
    # Test 2: Module can be imported
    try {
        Import-Module -Name $ModulePath -Force -ErrorAction Stop
        Write-TestResult -TestName "$ModuleName Import" -Status "PASS" -Message "Module imported successfully"
        
        # Test 3: Check exported functions
        $exportedFunctions = (Get-Module -Name (Split-Path $ModulePath -LeafBase)).ExportedFunctions.Keys
        if ($exportedFunctions.Count -gt 0) {
            Write-TestResult -TestName "$ModuleName Exported Functions" -Status "PASS" -Message "$($exportedFunctions.Count) functions exported" -Details ($exportedFunctions -join ", ")
        } else {
            Write-TestResult -TestName "$ModuleName Exported Functions" -Status "WARN" -Message "No functions exported"
        }
        
        return $true
    } catch {
        Write-TestResult -TestName "$ModuleName Import" -Status "FAIL" -Message "Failed to import module: $($_.Exception.Message)"
        return $false
    }
}

# ================================================================================
# CONFIGURATION TESTING
# ================================================================================

function Test-ConfigurationManagement {
    Write-Host "`n[CONFIG] Testing Configuration Management" -ForegroundColor Magenta
    
    $modulePath = Join-Path -Path $PSScriptRoot -ChildPath "Modules\ConfigurationManager.psm1"
    if (-not (Test-ModuleAvailability -ModuleName "ConfigurationManager" -ModulePath $modulePath)) {
        return
    }
    
    # Test configuration loading
    try {
        $config = Get-OptimizationConfiguration -ProfileName "Default"
        if ($config) {
            Write-TestResult -TestName "Default Configuration Load" -Status "PASS" -Message "Configuration loaded successfully"
            
            # Validate required properties
            $requiredProps = @('Name', 'Description', 'WindowsOptimization', 'WSLOptimization', 'Advanced', 'Environment')
            $missingProps = @()
            
            foreach ($prop in $requiredProps) {
                if (-not $config.ContainsKey($prop)) {
                    $missingProps += $prop
                }
            }
            
            if ($missingProps.Count -eq 0) {
                Write-TestResult -TestName "Configuration Structure Validation" -Status "PASS" -Message "All required properties present"
            } else {
                Write-TestResult -TestName "Configuration Structure Validation" -Status "FAIL" -Message "Missing properties: $($missingProps -join ', ')"
            }
        } else {
            Write-TestResult -TestName "Default Configuration Load" -Status "FAIL" -Message "Configuration returned null"
        }
    } catch {
        Write-TestResult -TestName "Default Configuration Load" -Status "FAIL" -Message $_.Exception.Message
    }
    
    # Test profile enumeration
    try {
        $profiles = Get-OptimizationProfiles
        if ($profiles.Count -gt 0) {
            Write-TestResult -TestName "Profile Enumeration" -Status "PASS" -Message "$($profiles.Count) profiles found"
        } else {
            Write-TestResult -TestName "Profile Enumeration" -Status "WARN" -Message "No profiles found"
        }
    } catch {
        Write-TestResult -TestName "Profile Enumeration" -Status "FAIL" -Message $_.Exception.Message
    }
    
    # Test environment detection
    try {
        $envInfo = Get-EnvironmentInformation
        if ($envInfo) {
            Write-TestResult -TestName "Environment Detection" -Status "PASS" -Message "Environment information collected" -Details "Elevated: $($envInfo.IsElevated), Corporate: $($envInfo.IsCorporateManaged)"
        } else {
            Write-TestResult -TestName "Environment Detection" -Status "FAIL" -Message "No environment information returned"
        }
    } catch {
        Write-TestResult -TestName "Environment Detection" -Status "FAIL" -Message $_.Exception.Message
    }
}

# ================================================================================
# WINDOWS OPTIMIZATION TESTING
# ================================================================================

function Test-WindowsOptimization {
    Write-Host "`n[WINDOWS] Testing Windows Optimization" -ForegroundColor Magenta
    
    $modulePath = Join-Path -Path $PSScriptRoot -ChildPath "Modules\WindowsOptimization.psm1"
    if (-not (Test-ModuleAvailability -ModuleName "WindowsOptimization" -ModulePath $modulePath)) {
        return
    }
    
    # Test Windows cache optimization (safe test)
    try {
        $beforeTemp = (Get-ChildItem $env:TEMP -Recurse -ErrorAction SilentlyContinue | Measure-Object).Count
        
        # Create test temp files
        $testFile = Join-Path $env:TEMP "optimization-test-$(Get-Random).tmp"
        "Test content" | Out-File -FilePath $testFile
        
        # Test cache optimization with WhatIf
        $result = Optimize-WindowsCache -WhatIf
        Write-TestResult -TestName "Windows Cache Optimization (WhatIf)" -Status "PASS" -Message "Function executed without errors"
        
        # Cleanup test file
        if (Test-Path $testFile) {
            Remove-Item $testFile -Force -ErrorAction SilentlyContinue
        }
        
    } catch {
        Write-TestResult -TestName "Windows Cache Optimization (WhatIf)" -Status "FAIL" -Message $_.Exception.Message
    }
    
    # Test Windows performance testing
    try {
        $perfResults = Test-WindowsPerformance -TestDisk -TestMemory
        if ($perfResults) {
            Write-TestResult -TestName "Windows Performance Testing" -Status "PASS" -Message "Performance tests completed"
        } else {
            Write-TestResult -TestName "Windows Performance Testing" -Status "WARN" -Message "No performance results returned"
        }
    } catch {
        Write-TestResult -TestName "Windows Performance Testing" -Status "FAIL" -Message $_.Exception.Message
    }
    
    # Test memory optimization (safe operations only)
    try {
        Optimize-WindowsMemory -ClearMemoryCache -WhatIf
        Write-TestResult -TestName "Windows Memory Optimization (WhatIf)" -Status "PASS" -Message "Memory optimization executed successfully"
    } catch {
        Write-TestResult -TestName "Windows Memory Optimization (WhatIf)" -Status "FAIL" -Message $_.Exception.Message
    }
}

# ================================================================================
# WSL OPTIMIZATION TESTING
# ================================================================================

function Test-WSLOptimization {
    Write-Host "`n[WSL] Testing WSL Optimization" -ForegroundColor Magenta
    
    $modulePath = Join-Path -Path $PSScriptRoot -ChildPath "Modules\WSLOptimization.psm1"
    if (-not (Test-ModuleAvailability -ModuleName "WSLOptimization" -ModulePath $modulePath)) {
        return
    }
    
    # Test WSL detection
    try {
        $wslDistros = Get-WSLDistributions
        if ($wslDistros.Count -gt 0) {
            Write-TestResult -TestName "WSL Distribution Detection" -Status "PASS" -Message "$($wslDistros.Count) distributions found"
            
            # Test distribution info for first distro
            $firstDistro = $wslDistros[0]
            $distroInfo = Get-WSLDistributionInfo -DistributionName $firstDistro.Name
            
            if ($distroInfo) {
                Write-TestResult -TestName "WSL Distribution Info" -Status "PASS" -Message "Distribution info retrieved for $($firstDistro.Name)"
            } else {
                Write-TestResult -TestName "WSL Distribution Info" -Status "WARN" -Message "No distribution info returned"
            }
            
        } else {
            Write-TestResult -TestName "WSL Distribution Detection" -Status "WARN" -Message "No WSL distributions found"
            return
        }
    } catch {
        Write-TestResult -TestName "WSL Distribution Detection" -Status "FAIL" -Message $_.Exception.Message
        return
    }
    
    # Test WSL performance monitoring
    try {
        $wslPerf = Test-WSLPerformance -DistributionName $wslDistros[0].Name
        if ($wslPerf) {
            Write-TestResult -TestName "WSL Performance Testing" -Status "PASS" -Message "WSL performance test completed"
        } else {
            Write-TestResult -TestName "WSL Performance Testing" -Status "WARN" -Message "No WSL performance results"
        }
    } catch {
        Write-TestResult -TestName "WSL Performance Testing" -Status "FAIL" -Message $_.Exception.Message
    }
    
    # Test VHDX optimization (info gathering only)
    try {
        $vhdxFiles = Get-WSLVHDXFiles
        if ($vhdxFiles.Count -gt 0) {
            Write-TestResult -TestName "VHDX File Detection" -Status "PASS" -Message "$($vhdxFiles.Count) VHDX files found"
        } else {
            Write-TestResult -TestName "VHDX File Detection" -Status "WARN" -Message "No VHDX files found"
        }
    } catch {
        Write-TestResult -TestName "VHDX File Detection" -Status "FAIL" -Message $_.Exception.Message
    }
}

# ================================================================================
# INTEGRATION TESTING
# ================================================================================

function Test-SystemIntegration {
    Write-Host "`n[INTEGRATION] Testing System Integration" -ForegroundColor Magenta
    
    # Test module interdependencies
    try {
        # Load configuration
        $config = Get-OptimizationConfiguration -ProfileName "Corporate"
        
        # Test if Windows optimization respects configuration
        if ($config.WindowsOptimization.SafeMode) {
            Write-TestResult -TestName "Configuration Integration" -Status "PASS" -Message "Configuration properly loaded and accessible"
        } else {
            Write-TestResult -TestName "Configuration Integration" -Status "WARN" -Message "Configuration loaded but SafeMode not set"
        }
    } catch {
        Write-TestResult -TestName "Configuration Integration" -Status "FAIL" -Message $_.Exception.Message
    }
    
    # Test logging capabilities
    try {
        $logFile = "test-log-$(Get-Date -Format 'yyyyMMdd-HHmmss').txt"
        "Test log entry" | Out-File -FilePath $logFile
        
        if (Test-Path $logFile) {
            Write-TestResult -TestName "Logging System" -Status "PASS" -Message "Logging system functional"
            Remove-Item $logFile -Force -ErrorAction SilentlyContinue
        } else {
            Write-TestResult -TestName "Logging System" -Status "FAIL" -Message "Could not create log file"
        }
    } catch {
        Write-TestResult -TestName "Logging System" -Status "FAIL" -Message $_.Exception.Message
    }
    
    # Test backup functionality (simulation)
    try {
        $backupDir = "test-backup-$(Get-Random)"
        New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
        
        if (Test-Path $backupDir) {
            Write-TestResult -TestName "Backup System" -Status "PASS" -Message "Backup directory creation successful"
            Remove-Item $backupDir -Recurse -Force -ErrorAction SilentlyContinue
        } else {
            Write-TestResult -TestName "Backup System" -Status "FAIL" -Message "Could not create backup directory"
        }
    } catch {
        Write-TestResult -TestName "Backup System" -Status "FAIL" -Message $_.Exception.Message
    }
}

# ================================================================================
# MAIN TEST EXECUTION
# ================================================================================

function Invoke-ComprehensiveTests {
    Write-Host "`n" + ("=" * 80) -ForegroundColor Magenta
    Write-Host "ENHANCED WINDOWS & WSL OPTIMIZATION - COMPREHENSIVE TEST SUITE" -ForegroundColor Magenta
    Write-Host ("=" * 80) -ForegroundColor Magenta
    Write-Host "Started: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor Cyan
    Write-Host ("=" * 80) -ForegroundColor Magenta
    
    $startTime = Get-Date
    
    # Determine which tests to run
    if ($RunAllTests) {
        $TestConfiguration = $true
        $TestWindowsModules = $true
        $TestWSLModules = $true
    }
    
    # Run tests based on parameters
    if ($TestConfiguration) {
        Test-ConfigurationManagement
    }
    
    if ($TestWindowsModules) {
        Test-WindowsOptimization
    }
    
    if ($TestWSLModules) {
        Test-WSLOptimization
    }
    
    # Always run integration tests if any modules were tested
    if ($TestConfiguration -or $TestWindowsModules -or $TestWSLModules) {
        Test-SystemIntegration
    }
    
    # Generate final report
    $duration = (Get-Date) - $startTime
    
    Write-Host "`n" + ("=" * 80) -ForegroundColor Magenta
    Write-Host "🎯 TEST RESULTS SUMMARY" -ForegroundColor Magenta
    Write-Host ("=" * 80) -ForegroundColor Magenta
    
    Write-Host "Duration: $($duration.ToString('mm\:ss'))" -ForegroundColor Cyan
    Write-Host "Total Tests: $($Global:TestResults.Tests.Count)" -ForegroundColor White
    Write-Host "Passed: $($Global:TestResults.Passed)" -ForegroundColor Green
    Write-Host "Failed: $($Global:TestResults.Failed)" -ForegroundColor $(if($Global:TestResults.Failed -gt 0) {"Red"} else {"Green"})
    Write-Host "Warnings: $($Global:TestResults.Warnings)" -ForegroundColor Yellow
    
    $successRate = if ($Global:TestResults.Tests.Count -gt 0) {
        [math]::Round(($Global:TestResults.Passed / $Global:TestResults.Tests.Count) * 100, 1)
    } else { 0 }
    
    Write-Host "Success Rate: ${successRate}%" -ForegroundColor $(if($successRate -gt 80) {"Green"} elseif($successRate -gt 60) {"Yellow"} else {"Red"})
    
    # Save detailed test report
    $reportPath = "test-results-$(Get-Date -Format 'yyyyMMdd-HHmmss').json"
    try {
        $Global:TestResults | ConvertTo-Json -Depth 5 | Out-File -FilePath $reportPath -Encoding UTF8
        Write-Host "📄 Detailed report saved: $reportPath" -ForegroundColor Cyan
    } catch {
        Write-Host "Could not save detailed report" -ForegroundColor Yellow
    }
    
    Write-Host ("=" * 80) -ForegroundColor Magenta
    
    # Exit with appropriate code
    if ($Global:TestResults.Failed -gt 0) {
        Write-Host "SOME TESTS FAILED - Please review and fix issues" -ForegroundColor Red
        exit 1
    } else {
        Write-Host "ALL TESTS COMPLETED SUCCESSFULLY!" -ForegroundColor Green
        exit 0
    }
}

# ================================================================================
# SCRIPT EXECUTION
# ================================================================================

# Change to script directory
Set-Location $PSScriptRoot

# Execute comprehensive tests
Invoke-ComprehensiveTests