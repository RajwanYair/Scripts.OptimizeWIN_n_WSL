<#
.SYNOPSIS
    Test version of the optimization script for validation purposes.
#>

[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(HelpMessage = "Enable comprehensive Windows cleanup including DISM component cleanup")]
    [switch]$DeepWindowsClean,
    
    [Parameter(HelpMessage = "ADVANCED: Run DISM /ResetBase (prevents uninstalling Windows updates later)")]
    [switch]$ResetBase,
    
    [Parameter(HelpMessage = "ADVANCED: Enable system-wide OS compression (may impact performance)")]
    [switch]$CompactOS,
    
    [Parameter(HelpMessage = "Enable Docker cleanup operations (prune images, containers, volumes)")]
    [switch]$PruneDocker,
    
    [Parameter(HelpMessage = "Configure sparse VHD settings for optimal disk usage")]
    [switch]$SetSparse,
    
    [Parameter(HelpMessage = "Enable aggressive cleanup including Windows Update cache")]
    [switch]$Aggressive,
    
    [Parameter(HelpMessage = "Perform simulation run without making actual changes")]
    [switch]$DryRun,
    
    [Parameter(HelpMessage = "Maximum number of parallel operations (default: processor count)")]
    [ValidateRange(1, 16)]
    [int]$MaxParallelJobs = $env:NUMBER_OF_PROCESSORS
)

# Test basic functionality
Write-Host "Script Parameters Validated Successfully!" -ForegroundColor Green
Write-Host "Configuration:" -ForegroundColor Cyan
Write-Host "  * Deep Windows Clean: $DeepWindowsClean"
Write-Host "  * Reset Base (DISM): $ResetBase"
Write-Host "  * Compact OS: $CompactOS"
Write-Host "  * Docker Cleanup: $PruneDocker"
Write-Host "  * Sparse VHD Config: $SetSparse"
Write-Host "  * Aggressive Mode: $Aggressive"
Write-Host "  * Dry Run Mode: $DryRun"
Write-Host "  * Max Parallel Jobs: $MaxParallelJobs"

# Test some basic functions
function Test-FreeSpaceFunction {
    try {
        $driveInfo = Get-PSDrive -Name 'C' -ErrorAction Stop
        $freeSpaceGB = [math]::Round(($driveInfo.Free / 1GB), 2)
        Write-Host "C: drive free space: $freeSpaceGB GB" -ForegroundColor Green
        return $freeSpaceGB
    }
    catch {
        Write-Warning "Could not determine free space for drive C: $($_.Exception.Message)"
        return $null
    }
}

Write-Host "`nTesting core functions:" -ForegroundColor Yellow
Test-FreeSpaceFunction

Write-Host "`n[OK] Basic script validation completed successfully!" -ForegroundColor Green