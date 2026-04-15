# Install-Dependencies.ps1
# Dependency installer for Windows & WSL Optimization Suite
# Installs required PowerShell modules

#Requires -Version 5.1

[CmdletBinding()]
param(
    [switch]$Force,
    [switch]$AllUsers,
    [switch]$Quiet
)

$ErrorActionPreference = 'Stop'

# Required modules with minimum versions
$RequiredModules = @(
    @{
        Name = 'powershell-yaml'
        MinimumVersion = '0.4.2'
        Description = 'YAML configuration file support'
        Required = $true
    }
)

# Optional modules
$OptionalModules = @(
    @{
        Name = 'Hyper-V'
        Description = 'Hyper-V management (for advanced VHDX operations)'
        Required = $false
    }
)

function Write-Status {
    param([string]$Message, [string]$Type = 'Info')
    
    if ($Quiet) { return }
    
    switch ($Type) {
        'Success' { Write-Host "✅ $Message" -ForegroundColor Green }
        'Error' { Write-Host "❌ $Message" -ForegroundColor Red }
        'Warning' { Write-Host "⚠️  $Message" -ForegroundColor Yellow }
        'Info' { Write-Host "ℹ️  $Message" -ForegroundColor Cyan }
        default { Write-Host $Message }
    }
}

function Test-ModuleInstalled {
    param(
        [string]$ModuleName,
        [string]$MinimumVersion
    )
    
    $module = Get-Module -ListAvailable -Name $ModuleName | 
              Sort-Object Version -Descending | 
              Select-Object -First 1
    
    if ($null -eq $module) {
        return $false
    }
    
    if ($MinimumVersion -and $module.Version -lt [version]$MinimumVersion) {
        return $false
    }
    
    return $true
}

function Install-RequiredModule {
    param(
        [string]$ModuleName,
        [string]$MinimumVersion,
        [bool]$IsRequired,
        [string]$Description
    )
    
    Write-Status "Checking module: $ModuleName" -Type 'Info'
    
    if (Test-ModuleInstalled -ModuleName $ModuleName -MinimumVersion $MinimumVersion) {
        Write-Status "$ModuleName is already installed" -Type 'Success'
        return $true
    }
    
    if (-not $IsRequired) {
        Write-Status "$ModuleName is optional and not installed" -Type 'Warning'
        return $true
    }
    
    Write-Status "Installing $ModuleName..." -Type 'Info'
    
    try {
        $installParams = @{
            Name = $ModuleName
            Force = $Force
            AllowClobber = $true
            ErrorAction = 'Stop'
        }
        
        if ($MinimumVersion) {
            $installParams['MinimumVersion'] = $MinimumVersion
        }
        
        if ($AllUsers) {
            $installParams['Scope'] = 'AllUsers'
        } else {
            $installParams['Scope'] = 'CurrentUser'
        }
        
        Install-Module @installParams
        
        Write-Status "Successfully installed $ModuleName" -Type 'Success'
        return $true
        
    } catch {
        Write-Status "Failed to install ${ModuleName}: $_" -Type 'Error'
        return $false
    }
}

function Test-Administrator {
    $currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
    return $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

# Main installation logic
function Install-Dependencies {
    Write-Host "`n" + ("=" * 80) -ForegroundColor Cyan
    Write-Host "Windows & WSL Optimization Suite - Dependency Installer" -ForegroundColor Cyan
    Write-Host ("=" * 80) -ForegroundColor Cyan
    
    # Check PowerShell version
    if ($PSVersionTable.PSVersion.Major -lt 5) {
        Write-Status "PowerShell 5.1 or higher is required. Current version: $($PSVersionTable.PSVersion)" -Type 'Error'
        exit 1
    }
    
    Write-Status "PowerShell Version: $($PSVersionTable.PSVersion)" -Type 'Success'
    
    # Check if running as administrator (for AllUsers scope)
    if ($AllUsers -and -not (Test-Administrator)) {
        Write-Status "Administrator privileges required for AllUsers scope" -Type 'Error'
        Write-Status "Run without -AllUsers flag or restart as administrator" -Type 'Info'
        exit 1
    }
    
    if ($AllUsers) {
        Write-Status "Installing modules for all users" -Type 'Info'
    } else {
        Write-Status "Installing modules for current user only" -Type 'Info'
    }
    
    Write-Host "`n" + ("-" * 80) -ForegroundColor Gray
    Write-Host "Required Modules" -ForegroundColor Cyan
    Write-Host ("-" * 80) -ForegroundColor Gray
    
    $allSuccess = $true
    
    foreach ($module in $RequiredModules) {
        $success = Install-RequiredModule @module
        if (-not $success) {
            $allSuccess = $false
        }
    }
    
    Write-Host "`n" + ("-" * 80) -ForegroundColor Gray
    Write-Host "Optional Modules" -ForegroundColor Cyan
    Write-Host ("-" * 80) -ForegroundColor Gray
    
    foreach ($module in $OptionalModules) {
        Install-RequiredModule @module | Out-Null
    }
    
    Write-Host "`n" + ("=" * 80) -ForegroundColor Cyan
    
    if ($allSuccess) {
        Write-Status "All required dependencies installed successfully!" -Type 'Success'
        Write-Host ""
        Write-Host "You can now run the optimization suite:" -ForegroundColor White
        Write-Host "  .\Optimize-WindowsWSL.ps1 -Profile Balanced" -ForegroundColor Yellow
        Write-Host ""
        return 0
    } else {
        Write-Status "Some dependencies failed to install" -Type 'Error'
        Write-Host ""
        Write-Host "You may need to:" -ForegroundColor Yellow
        Write-Host "  1. Run PowerShell as Administrator" -ForegroundColor White
        Write-Host "  2. Enable script execution: Set-ExecutionPolicy RemoteSigned" -ForegroundColor White
        Write-Host "  3. Install PowerShellGet: Install-Module PowerShellGet -Force" -ForegroundColor White
        Write-Host ""
        return 1
    }
}

# Run installation
$exitCode = Install-Dependencies
exit $exitCode
