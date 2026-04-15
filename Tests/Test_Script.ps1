# Test script to validate the enhanced Windows optimization script
# This can be run as Administrator to test all the new features

Write-Host "Testing Enhanced Windows Optimization Script" -ForegroundColor Cyan
Write-Host "=============================================" -ForegroundColor Cyan

# Test 1: Basic syntax and dry run
Write-Host "`n1. Testing basic syntax and dry run..." -ForegroundColor Yellow
try {
    & "c:\Users\ryair\OneDrive - Intel Corporation\Documents\Optimize_Windows_and_WSL.ps1" -DryRun
    Write-Host "✓ Basic dry run test passed" -ForegroundColor Green
} catch {
    Write-Host "✗ Basic dry run test failed: $($_.Exception.Message)" -ForegroundColor Red
}

# Test 2: Advanced optimizations dry run
Write-Host "`n2. Testing advanced optimizations in dry run..." -ForegroundColor Yellow
try {
    & "c:\Users\ryair\OneDrive - Intel Corporation\Documents\Optimize_Windows_and_WSL.ps1" -DryRun -AdvancedOptimizations
    Write-Host "✓ Advanced optimizations dry run test passed" -ForegroundColor Green
} catch {
    Write-Host "✗ Advanced optimizations dry run test failed: $($_.Exception.Message)" -ForegroundColor Red
}

# Test 3: Individual advanced features
Write-Host "`n3. Testing individual advanced features in dry run..." -ForegroundColor Yellow
try {
    & "c:\Users\ryair\OneDrive - Intel Corporation\Documents\Optimize_Windows_and_WSL.ps1" -DryRun -DisableHibernation -OptimizePageFile -OptimizeServices
    Write-Host "✓ Individual features dry run test passed" -ForegroundColor Green
} catch {
    Write-Host "✗ Individual features dry run test failed: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`nTest completed. If all tests passed, the script is ready for use!" -ForegroundColor Cyan
Write-Host "To run the actual optimizations, remove the -DryRun parameter." -ForegroundColor Yellow