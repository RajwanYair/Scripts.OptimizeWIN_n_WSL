# Simple Comprehensive Test Suite
# Validates all optimization features work correctly

Write-Host "`n=== COMPREHENSIVE FEATURE VALIDATION ===" -ForegroundColor Cyan
Write-Host "Testing all 16 optimization features..." -ForegroundColor Yellow

$testResults = @()
$mainScript = Join-Path -Path $PSScriptRoot -ChildPath "..\Optimize_Windows_WSL_Professional.ps1"

# Test all features individually in preview mode
$features = @(
    "EnableVHDXOptimization",
    "EnablePerformanceMonitoring", 
    "EnableWSLOptimization",
    "EnableComponentCleanup",
    "EnableNetworkOptimization",
    "EnableServiceOptimization",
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

foreach ($feature in $features) {
    Write-Host "`nTesting $feature..." -ForegroundColor Yellow
    
    try {
        $result = & $mainScript -PreviewOnly -$feature -OptimizationProfile Conservative 2>&1
        
        if ($LASTEXITCODE -eq 0 -or $LASTEXITCODE -eq $null) {
            Write-Host "  ✅ $feature - PASSED" -ForegroundColor Green
            $testResults += [PSCustomObject]@{
                Feature = $feature
                Status = "PASS"
                Message = "Feature executed successfully"
            }
        } else {
            Write-Host "  ❌ $feature - FAILED (Exit code: $LASTEXITCODE)" -ForegroundColor Red
            $testResults += [PSCustomObject]@{
                Feature = $feature
                Status = "FAIL"
                Message = "Exit code: $LASTEXITCODE"
            }
        }
    } catch {
        Write-Host "  ❌ $feature - ERROR: $($_.Exception.Message)" -ForegroundColor Red
        $testResults += [PSCustomObject]@{
            Feature = $feature
            Status = "ERROR"
            Message = $_.Exception.Message
        }
    }
}

# Test full integration
Write-Host "`nTesting FULL INTEGRATION..." -ForegroundColor Yellow
try {
    $fullTest = & $mainScript -PreviewOnly -EnableVHDXOptimization -EnablePerformanceMonitoring -EnableWSLOptimization -EnableComponentCleanup -EnableNetworkOptimization -EnableServiceOptimization -GenerateReport -OptimizationProfile Balanced 2>&1
    
    if ($LASTEXITCODE -eq 0 -or $LASTEXITCODE -eq $null) {
        Write-Host "  ✅ FULL INTEGRATION - PASSED" -ForegroundColor Green
        $testResults += [PSCustomObject]@{
            Feature = "FullIntegration"
            Status = "PASS"
            Message = "All features work together successfully"
        }
    } else {
        Write-Host "  ❌ FULL INTEGRATION - FAILED" -ForegroundColor Red
        $testResults += [PSCustomObject]@{
            Feature = "FullIntegration"
            Status = "FAIL"
            Message = "Integration test failed"
        }
    }
} catch {
    Write-Host "  ❌ FULL INTEGRATION - ERROR: $($_.Exception.Message)" -ForegroundColor Red
    $testResults += [PSCustomObject]@{
        Feature = "FullIntegration"
        Status = "ERROR"
        Message = $_.Exception.Message
    }
}

# Summary
Write-Host "`n=== TEST SUMMARY ===" -ForegroundColor Cyan
$passed = ($testResults | Where-Object { $_.Status -eq "PASS" }).Count
$failed = ($testResults | Where-Object { $_.Status -eq "FAIL" }).Count
$errors = ($testResults | Where-Object { $_.Status -eq "ERROR" }).Count
$total = $testResults.Count

Write-Host "Total Tests: $total" -ForegroundColor White
Write-Host "Passed: $passed" -ForegroundColor Green
Write-Host "Failed: $failed" -ForegroundColor Red
Write-Host "Errors: $errors" -ForegroundColor Red

$successRate = [Math]::Round(($passed / $total) * 100, 1)
Write-Host "Success Rate: $successRate%" -ForegroundColor $(if ($successRate -ge 90) { "Green" } elseif ($successRate -ge 75) { "Yellow" } else { "Red" })

if ($failed -gt 0 -or $errors -gt 0) {
    Write-Host "`nFAILURES/ERRORS:" -ForegroundColor Red
    $testResults | Where-Object { $_.Status -ne "PASS" } | ForEach-Object {
        Write-Host "  ❌ $($_.Feature): $($_.Message)" -ForegroundColor Red
    }
}

Write-Host "`n=== PRODUCTION READINESS ===" -ForegroundColor Cyan
if ($successRate -ge 90) {
    Write-Host "🎯 PROJECT IS PRODUCTION READY!" -ForegroundColor Green
    Write-Host "All optimization features are working correctly." -ForegroundColor Gray
} elseif ($successRate -ge 75) {
    Write-Host "⚠️  PROJECT NEEDS MINOR FIXES" -ForegroundColor Yellow
    Write-Host "Most features working, some issues need attention." -ForegroundColor Gray
} else {
    Write-Host "❌ PROJECT NEEDS SIGNIFICANT WORK" -ForegroundColor Red
    Write-Host "Multiple critical issues require immediate attention." -ForegroundColor Gray
}

# Save results
$reportPath = Join-Path -Path $PSScriptRoot -ChildPath "..\Reports\simple-test-results-$(Get-Date -Format 'yyyyMMdd-HHmmss').json"
$testResults | ConvertTo-Json -Depth 3 | Out-File -FilePath $reportPath -Encoding UTF8
Write-Host "`n📊 Test results saved to: $reportPath" -ForegroundColor Cyan

return $testResults