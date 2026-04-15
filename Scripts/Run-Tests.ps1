# Run-Tests.ps1
# Test runner for Windows & WSL Optimization Suite
# Requires Pester module

#Requires -Version 5.1

[CmdletBinding()]
param(
    [string]$TestPath = ".\tests\",
    [switch]$Coverage,
    [switch]$Detailed,
    [string]$OutputFormat = "NUnitXml",
    [string]$OutputFile = ".\reports\test-results.xml"
)

# Check for Pester module
if (-not (Get-Module -ListAvailable -Name Pester)) {
    Write-Host "❌ Pester module not found" -ForegroundColor Red
    Write-Host "Installing Pester..." -ForegroundColor Yellow
    Install-Module -Name Pester -Force -SkipPublisherCheck -Scope CurrentUser
}

# Import Pester
Import-Module Pester -MinimumVersion 5.0 -ErrorAction Stop

Write-Host "`n" + ("=" * 80) -ForegroundColor Cyan
Write-Host "Windows & WSL Optimization Suite - Test Runner" -ForegroundColor Cyan
Write-Host ("=" * 80) -ForegroundColor Cyan
Write-Host "Test Path: $TestPath" -ForegroundColor Gray
Write-Host "Coverage: $($Coverage.IsPresent)" -ForegroundColor Gray
Write-Host ("=" * 80) -ForegroundColor Cyan

# Ensure reports directory exists
$reportsDir = Split-Path -Parent $OutputFile
if (-not (Test-Path $reportsDir)) {
    New-Item -ItemType Directory -Path $reportsDir -Force | Out-Null
}

# Configure Pester
$pesterConfig = New-PesterConfiguration

# Paths
$pesterConfig.Run.Path = $TestPath
$pesterConfig.Run.PassThru = $true

# Output
$pesterConfig.Output.Verbosity = if ($Detailed) { 'Detailed' } else { 'Normal' }

# Test Results
$pesterConfig.TestResult.Enabled = $true
$pesterConfig.TestResult.OutputFormat = $OutputFormat
$pesterConfig.TestResult.OutputPath = $OutputFile

# Code Coverage
if ($Coverage) {
    $pesterConfig.CodeCoverage.Enabled = $true
    $pesterConfig.CodeCoverage.Path = @(
        ".\modules\*.psm1",
        ".\Optimize-WindowsWSL.ps1"
    )
    $pesterConfig.CodeCoverage.OutputFormat = "JaCoCo"
    $pesterConfig.CodeCoverage.OutputPath = ".\reports\coverage.xml"
}

# Run tests
Write-Host "`n🧪 Running tests..." -ForegroundColor Cyan
$results = Invoke-Pester -Configuration $pesterConfig

# Display summary
Write-Host "`n" + ("=" * 80) -ForegroundColor Cyan
Write-Host "TEST SUMMARY" -ForegroundColor Cyan
Write-Host ("=" * 80) -ForegroundColor Cyan

$passedColor = if ($results.FailedCount -eq 0) { "Green" } else { "Yellow" }
Write-Host "Total Tests: $($results.TotalCount)" -ForegroundColor White
Write-Host "Passed: $($results.PassedCount)" -ForegroundColor Green
Write-Host "Failed: $($results.FailedCount)" -ForegroundColor $(if ($results.FailedCount -gt 0) { "Red" } else { "Green" })
Write-Host "Skipped: $($results.SkippedCount)" -ForegroundColor Yellow
Write-Host "Duration: $($results.Duration.ToString('mm\:ss\.fff'))" -ForegroundColor Gray

if ($Coverage -and $results.CodeCoverage) {
    $coveragePercent = [math]::Round(($results.CodeCoverage.CoveragePercent), 2)
    $coverageColor = switch ($coveragePercent) {
        {$_ -ge 80} { "Green"; break }
        {$_ -ge 60} { "Yellow"; break }
        default { "Red" }
    }
    Write-Host "Code Coverage: $coveragePercent%" -ForegroundColor $coverageColor
}

Write-Host ("=" * 80) -ForegroundColor Cyan

if ($results.FailedCount -gt 0) {
    Write-Host "`n❌ Some tests failed. See details above." -ForegroundColor Red
    Write-Host "Test results saved to: $OutputFile" -ForegroundColor Gray
    exit 1
} else {
    Write-Host "`n✅ All tests passed!" -ForegroundColor Green
    Write-Host "Test results saved to: $OutputFile" -ForegroundColor Gray
    exit 0
}
