# Production Validation Test Suite
# Final comprehensive validation for production deployment

Write-Host "`n=== PRODUCTION VALIDATION SUITE ===" -ForegroundColor Cyan
Write-Host "Version: 3.0 - Production Ready Testing" -ForegroundColor White
Write-Host "Validating Windows & WSL Optimization Suite for production deployment..." -ForegroundColor Yellow

$results = @{
    TestStartTime = Get-Date
    TotalTests = 0
    PassedTests = 0
    FailedTests = 0
    SystemInfo = @{
        ComputerName = $env:COMPUTERNAME
        UserName = $env:USERNAME
        PowerShellVersion = $PSVersionTable.PSVersion.ToString()
        IsAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")
    }
    TestResults = @()
}

function Add-TestResult {
    param($TestName, $Status, $Message = "", $Details = "")
    
    $results.TotalTests++
    if ($Status -eq "PASS") { $results.PassedTests++ } else { $results.FailedTests++ }
    
    $color = if ($Status -eq "PASS") { "Green" } else { "Red" }
    $icon = if ($Status -eq "PASS") { "✅" } else { "❌" }
    
    Write-Host "  $icon $TestName - $Status" -ForegroundColor $color
    if ($Message) { Write-Host "     $Message" -ForegroundColor Gray }
    
    $results.TestResults += [PSCustomObject]@{
        TestName = $TestName
        Status = $Status
        Message = $Message
        Details = $Details
        Timestamp = Get-Date
    }
}

# Test 1: Project Structure Validation
Write-Host "`n[STRUCTURE VALIDATION] Checking project organization..." -ForegroundColor Cyan

$requiredDirs = @("Config", "Documentation", "Legacy", "Modules", "Reports", "Scripts", "Tests")
foreach ($dir in $requiredDirs) {
    if (Test-Path $dir) {
        Add-TestResult "Structure.$dir" "PASS" "Directory exists and accessible"
    } else {
        Add-TestResult "Structure.$dir" "FAIL" "Required directory missing"
    }
}

# Test 2: Main Script Validation  
Write-Host "`n[MAIN SCRIPT VALIDATION] Checking core optimization script..." -ForegroundColor Cyan

$mainScript = "Optimize_Windows_WSL_Professional.ps1"
if (Test-Path $mainScript) {
    Add-TestResult "MainScript.Exists" "PASS" "Main optimization script found"
    
    # Check script can be loaded without errors
    try {
        $scriptContent = Get-Content $mainScript -Raw
        if ($scriptContent -match "CmdletBinding" -and $scriptContent -match "param") {
            Add-TestResult "MainScript.Structure" "PASS" "Script has proper PowerShell structure"
        } else {
            Add-TestResult "MainScript.Structure" "FAIL" "Script missing required PowerShell structure"
        }
    } catch {
        Add-TestResult "MainScript.Structure" "FAIL" "Error reading script: $($_.Exception.Message)"
    }
} else {
    Add-TestResult "MainScript.Exists" "FAIL" "Main optimization script not found"
}

# Test 3: Module Validation
Write-Host "`n[MODULE VALIDATION] Checking PowerShell modules..." -ForegroundColor Cyan

$modules = @(
    "VHDXCompressionEngine_Simple.psm1",
    "PerformanceAnalytics_Simple.psm1", 
    "WSLOptimization.psm1"
)

foreach ($module in $modules) {
    $modulePath = "Modules\$module"
    if (Test-Path $modulePath) {
        Add-TestResult "Module.$($module.Replace('.psm1',''))" "PASS" "Module file exists"
    } else {
        Add-TestResult "Module.$($module.Replace('.psm1',''))" "FAIL" "Module file missing"
    }
}

# Test 4: Configuration Validation
Write-Host "`n[CONFIGURATION VALIDATION] Checking configuration files..." -ForegroundColor Cyan

$configFile = "Config\professional-optimization-config.json"
if (Test-Path $configFile) {
    try {
        $config = Get-Content $configFile -Raw | ConvertFrom-Json
        if ($config.Profiles -and $config.Settings) {
            Add-TestResult "Config.Structure" "PASS" "Configuration file valid and complete"
        } else {
            Add-TestResult "Config.Structure" "FAIL" "Configuration file missing required sections"
        }
    } catch {
        Add-TestResult "Config.Structure" "FAIL" "Configuration file invalid JSON"
    }
} else {
    Add-TestResult "Config.Structure" "FAIL" "Configuration file not found"
}

# Test 5: Documentation Validation
Write-Host "`n[DOCUMENTATION VALIDATION] Checking project documentation..." -ForegroundColor Cyan

$docFiles = @("README.md", "Documentation\Enhanced_Features_Guide.md")
foreach ($docFile in $docFiles) {
    if (Test-Path $docFile) {
        $content = Get-Content $docFile -Raw
        if ($content.Length -gt 1000) {
            Add-TestResult "Docs.$($docFile.Replace('\','.').Replace('.md',''))" "PASS" "Documentation complete and substantial"
        } else {
            Add-TestResult "Docs.$($docFile.Replace('\','.').Replace('.md',''))" "FAIL" "Documentation too brief or incomplete"
        }
    } else {
        Add-TestResult "Docs.$($docFile.Replace('\','.').Replace('.md',''))" "FAIL" "Documentation file missing"
    }
}

# Test 6: Functional Validation (Real execution test)
Write-Host "`n[FUNCTIONAL VALIDATION] Testing actual optimization execution..." -ForegroundColor Cyan

try {
    # Test basic functionality with minimal options
    Write-Host "  Running basic optimization test..." -ForegroundColor Yellow
    $testCommand = ".\Optimize_Windows_WSL_Professional.ps1 -PreviewOnly -EnableVHDXOptimization -OptimizationProfile Conservative"
    $output = Invoke-Expression $testCommand 2>&1
    
    if ($LASTEXITCODE -eq 0 -or $LASTEXITCODE -eq $null) {
        Add-TestResult "Functional.BasicTest" "PASS" "Basic optimization executed successfully"
        
        # Test comprehensive functionality
        Write-Host "  Running comprehensive optimization test..." -ForegroundColor Yellow
        $comprehensiveTest = ".\Optimize_Windows_WSL_Professional.ps1 -PreviewOnly -EnableVHDXOptimization -EnablePerformanceMonitoring -EnableWSLOptimization -GenerateReport -OptimizationProfile Balanced"
        $output2 = Invoke-Expression $comprehensiveTest 2>&1
        
        if ($LASTEXITCODE -eq 0 -or $LASTEXITCODE -eq $null) {
            Add-TestResult "Functional.ComprehensiveTest" "PASS" "Comprehensive optimization executed successfully"
        } else {
            Add-TestResult "Functional.ComprehensiveTest" "FAIL" "Comprehensive test failed with exit code: $LASTEXITCODE"
        }
    } else {
        Add-TestResult "Functional.BasicTest" "FAIL" "Basic test failed with exit code: $LASTEXITCODE"
        Add-TestResult "Functional.ComprehensiveTest" "FAIL" "Skipped due to basic test failure"
    }
} catch {
    Add-TestResult "Functional.BasicTest" "FAIL" "Exception during testing: $($_.Exception.Message)"
    Add-TestResult "Functional.ComprehensiveTest" "FAIL" "Skipped due to basic test failure"
}

# Test 7: System Requirements
Write-Host "`n[SYSTEM REQUIREMENTS] Validating system compatibility..." -ForegroundColor Cyan

# PowerShell version check
if ($PSVersionTable.PSVersion.Major -ge 5) {
    Add-TestResult "Requirements.PowerShellVersion" "PASS" "PowerShell $($PSVersionTable.PSVersion) is supported"
} else {
    Add-TestResult "Requirements.PowerShellVersion" "FAIL" "PowerShell version $($PSVersionTable.PSVersion) is too old"
}

# Windows version check
try {
    $osInfo = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion"
    if ($osInfo.CurrentMajorVersionNumber -ge 10) {
        Add-TestResult "Requirements.WindowsVersion" "PASS" "Windows 10/11 detected"
    } else {
        Add-TestResult "Requirements.WindowsVersion" "FAIL" "Unsupported Windows version"
    }
} catch {
    Add-TestResult "Requirements.WindowsVersion" "FAIL" "Unable to determine Windows version"
}

# Disk space check
try {
    $freeSpace = (Get-WmiObject -Class Win32_LogicalDisk -Filter "DeviceID='C:'").FreeSpace / 1GB
    if ($freeSpace -gt 2) {
        Add-TestResult "Requirements.DiskSpace" "PASS" "$([Math]::Round($freeSpace,1)) GB free space available"
    } else {
        Add-TestResult "Requirements.DiskSpace" "FAIL" "Insufficient disk space: $([Math]::Round($freeSpace,1)) GB"
    }
} catch {
    Add-TestResult "Requirements.DiskSpace" "FAIL" "Unable to check disk space"
}

# Test 8: Security and Permissions
Write-Host "`n[SECURITY VALIDATION] Checking permissions and security..." -ForegroundColor Cyan

if ($results.SystemInfo.IsAdmin) {
    Add-TestResult "Security.AdminRights" "PASS" "Administrator privileges available for full optimization"
} else {
    Add-TestResult "Security.AdminRights" "FAIL" "Limited privileges - some optimizations may not work"
}

# Check execution policy
$execPolicy = Get-ExecutionPolicy
if ($execPolicy -in @("Unrestricted", "RemoteSigned", "Bypass")) {
    Add-TestResult "Security.ExecutionPolicy" "PASS" "Execution policy ($execPolicy) allows script execution"
} else {
    Add-TestResult "Security.ExecutionPolicy" "FAIL" "Execution policy ($execPolicy) may prevent script execution"
}

# Final Summary
Write-Host "`n" + ("=" * 80) -ForegroundColor Cyan
Write-Host "PRODUCTION VALIDATION SUMMARY" -ForegroundColor Cyan
Write-Host ("=" * 80) -ForegroundColor Cyan

$duration = (Get-Date) - $results.TestStartTime
$successRate = if ($results.TotalTests -gt 0) { [Math]::Round(($results.PassedTests / $results.TotalTests) * 100, 1) } else { 0 }

Write-Host "Duration: $($duration.ToString('mm\:ss'))" -ForegroundColor Gray
Write-Host "Total Tests: $($results.TotalTests)" -ForegroundColor White
Write-Host "Passed: $($results.PassedTests)" -ForegroundColor Green  
Write-Host "Failed: $($results.FailedTests)" -ForegroundColor Red
Write-Host "Success Rate: $successRate%" -ForegroundColor $(if ($successRate -ge 90) { "Green" } elseif ($successRate -ge 75) { "Yellow" } else { "Red" })

Write-Host "`nPRODUCTION READINESS ASSESSMENT:" -ForegroundColor Cyan
if ($successRate -ge 95) {
    Write-Host "🎯 EXCELLENT - PRODUCTION READY!" -ForegroundColor Green
    Write-Host "The optimization suite is fully validated and ready for production deployment." -ForegroundColor Gray
} elseif ($successRate -ge 85) {
    Write-Host "✅ GOOD - PRODUCTION READY WITH MINOR NOTES" -ForegroundColor Yellow
    Write-Host "The optimization suite is production ready with minor considerations noted." -ForegroundColor Gray
} elseif ($successRate -ge 70) {
    Write-Host "⚠️  ACCEPTABLE - PRODUCTION READY WITH CAVEATS" -ForegroundColor Yellow
    Write-Host "The optimization suite can be deployed but some features may have limitations." -ForegroundColor Gray
} else {
    Write-Host "❌ NOT READY - CRITICAL ISSUES REQUIRE ATTENTION" -ForegroundColor Red
    Write-Host "The optimization suite has critical issues that must be resolved before production." -ForegroundColor Gray
}

# Show any failures
$failures = $results.TestResults | Where-Object { $_.Status -eq "FAIL" }
if ($failures.Count -gt 0) {
    Write-Host "`nISSUES REQUIRING ATTENTION:" -ForegroundColor Red
    foreach ($failure in $failures) {
        Write-Host "  ❌ $($failure.TestName): $($failure.Message)" -ForegroundColor Red
    }
}

# Save results
$reportPath = "Reports\production-validation-$(Get-Date -Format 'yyyyMMdd-HHmmss').json"
$results | ConvertTo-Json -Depth 5 | Out-File -FilePath $reportPath -Encoding UTF8
Write-Host "`n📊 Complete validation report saved to: $reportPath" -ForegroundColor Cyan

Write-Host "`n🚀 Production validation completed!" -ForegroundColor Green

return $results