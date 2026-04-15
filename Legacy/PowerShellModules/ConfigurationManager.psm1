# Project Configuration Management Module
# Centralized configuration management for the Windows & WSL Optimization Project
# Version: 2.0 - Enhanced with validation and environment detection

<#
.SYNOPSIS
    Configuration management module for Windows & WSL optimization

.DESCRIPTION
    Provides centralized configuration management including:
    - Configuration file loading and validation
    - Environment detection and adaptation
    - Settings validation and sanitization
    - Profile management for different optimization scenarios
    - Corporate environment detection and compliance

.NOTES
    Author: Configuration Management Team
    Version: 2.0
    Requires: PowerShell 5.1+
    Last Updated: September 2025
#>

#Requires -Version 5.1

# ================================================================================
# CONFIGURATION MANAGEMENT FUNCTIONS  
# ================================================================================

function Get-OptimizationConfiguration {
    <#
    .SYNOPSIS
        Loads optimization configuration from JSON files
    .DESCRIPTION
        Loads and validates configuration settings from JSON configuration files
        with fallback to default values
    #>
    [CmdletBinding()]
    param(
        [string]$ConfigPath = "optimization-config.json",
        [string]$ProfileName = "Default",
        [switch]$ValidateOnly
    )
    
    Write-Host "📋 Loading optimization configuration..." -ForegroundColor Cyan
    
    $defaultConfig = @{
        Version = "2.0"
        LastUpdated = (Get-Date).ToString("yyyy-MM-dd")
        Profiles = @{
            Default = @{
                Name = "Default Optimization"
                Description = "Balanced optimization for general use"
                WindowsOptimization = @{
                    CleanCache = $true
                    OptimizeServices = $false
                    OptimizeRegistry = $false
                    OptimizeMemory = $true
                    AggressiveCleanup = $false
                    SafeMode = $true
                }
                WSLOptimization = @{
                    OptimizeDistribution = $true
                    CompressVHDX = $true
                    CleanPackageCache = $true
                    OptimizeKernel = $false
                    UpdatePackages = $false
                }
                Advanced = @{
                    CreateBackup = $true
                    RunPerformanceTest = $false
                    LogLevel = "Information"
                    MaxLogSizeMB = 10
                    RetryAttempts = 3
                }
            }
            Corporate = @{
                Name = "Corporate Environment"
                Description = "Safe optimization for corporate/managed environments"
                WindowsOptimization = @{
                    CleanCache = $true
                    OptimizeServices = $false
                    OptimizeRegistry = $false
                    OptimizeMemory = $false
                    AggressiveCleanup = $false
                    SafeMode = $true
                }
                WSLOptimization = @{
                    OptimizeDistribution = $true
                    CompressVHDX = $false
                    CleanPackageCache = $true
                    OptimizeKernel = $false
                    UpdatePackages = $false
                }
                Advanced = @{
                    CreateBackup = $true
                    RunPerformanceTest = $false
                    LogLevel = "Warning"
                    MaxLogSizeMB = 5
                    RetryAttempts = 1
                }
            }
            Performance = @{
                Name = "Maximum Performance"
                Description = "Aggressive optimization for maximum performance"
                WindowsOptimization = @{
                    CleanCache = $true
                    OptimizeServices = $true
                    OptimizeRegistry = $true
                    OptimizeMemory = $true
                    AggressiveCleanup = $true
                    SafeMode = $false
                }
                WSLOptimization = @{
                    OptimizeDistribution = $true
                    CompressVHDX = $true
                    CleanPackageCache = $true
                    OptimizeKernel = $true
                    UpdatePackages = $true
                }
                Advanced = @{
                    CreateBackup = $true
                    RunPerformanceTest = $true
                    LogLevel = "Verbose"
                    MaxLogSizeMB = 20
                    RetryAttempts = 5
                }
            }
        }
        Environment = @{
            DetectedEnvironment = ""
            IsCorporateManaged = $false
            IsElevated = $false
            PowerShellVersion = ""
            OperatingSystem = ""
            WSLVersion = ""
        }
    }
    
    $config = $defaultConfig
    
    # Try to load configuration file
    if (Test-Path $ConfigPath) {
        try {
            Write-Host "  📂 Loading configuration from: $ConfigPath" -ForegroundColor Yellow
            $fileConfig = Get-Content -Path $ConfigPath -Raw | ConvertFrom-Json -AsHashtable
            
            # Merge configurations (file overrides defaults)
            $config = Merge-Configuration -BaseConfig $defaultConfig -OverrideConfig $fileConfig
            
            Write-Host "  ✅ Configuration loaded successfully" -ForegroundColor Green
        } catch {
            Write-Warning "Could not load configuration file: $($_.Exception.Message)"
            Write-Host "  ⚠️  Using default configuration" -ForegroundColor Yellow
        }
    } else {
        Write-Host "  ℹ️  Configuration file not found, using defaults" -ForegroundColor Cyan
        
        # Create default configuration file
        try {
            $config | ConvertTo-Json -Depth 10 | Out-File -FilePath $ConfigPath -Encoding UTF8
            Write-Host "  💾 Created default configuration file: $ConfigPath" -ForegroundColor Green
        } catch {
            Write-Warning "Could not create configuration file: $($_.Exception.Message)"
        }
    }
    
    # Validate configuration
    $validationResults = Test-ConfigurationValidity -Configuration $config
    if (-not $validationResults.IsValid) {
        Write-Warning "Configuration validation failed:"
        $validationResults.Errors | ForEach-Object { Write-Warning "  - $_" }
        
        if ($ValidateOnly) {
            return $validationResults
        }
    }
    
    # Update environment information
    $config.Environment = Get-EnvironmentInformation
    
    # Return specified profile or default
    if ($config.Profiles.ContainsKey($ProfileName)) {
        $selectedProfile = $config.Profiles[$ProfileName]
        $selectedProfile.Environment = $config.Environment
        $selectedProfile.Version = $config.Version
        
        Write-Host "  🎯 Using profile: $($selectedProfile.Name)" -ForegroundColor Green
        return $selectedProfile
    } else {
        Write-Warning "Profile '$ProfileName' not found, using Default profile"
        $defaultProfile = $config.Profiles.Default
        $defaultProfile.Environment = $config.Environment
        $defaultProfile.Version = $config.Version
        return $defaultProfile
    }
}

function Merge-Configuration {
    <#
    .SYNOPSIS
        Merges two configuration hashtables
    .DESCRIPTION
        Recursively merges configuration hashtables with override precedence
    #>
    [CmdletBinding()]
    param(
        [hashtable]$BaseConfig,
        [hashtable]$OverrideConfig
    )
    
    $merged = $BaseConfig.Clone()
    
    foreach ($key in $OverrideConfig.Keys) {
        if ($merged.ContainsKey($key)) {
            if ($merged[$key] -is [hashtable] -and $OverrideConfig[$key] -is [hashtable]) {
                # Recursively merge hashtables
                $merged[$key] = Merge-Configuration -BaseConfig $merged[$key] -OverrideConfig $OverrideConfig[$key]
            } else {
                # Override value
                $merged[$key] = $OverrideConfig[$key]
            }
        } else {
            # Add new key
            $merged[$key] = $OverrideConfig[$key]
        }
    }
    
    return $merged
}

function Test-ConfigurationValidity {
    <#
    .SYNOPSIS
        Validates optimization configuration
    .DESCRIPTION
        Validates configuration structure and values for correctness
    #>
    [CmdletBinding()]
    param(
        [hashtable]$Configuration
    )
    
    $errors = @()
    $isValid = $true
    
    # Check required top-level properties
    $requiredProps = @('Version', 'Profiles')
    foreach ($prop in $requiredProps) {
        if (-not $Configuration.ContainsKey($prop)) {
            $errors += "Missing required property: $prop"
            $isValid = $false
        }
    }
    
    # Validate profiles
    if ($Configuration.ContainsKey('Profiles')) {
        foreach ($profileName in $Configuration.Profiles.Keys) {
            $profile = $Configuration.Profiles[$profileName]
            
            # Check required profile properties
            $requiredProfileProps = @('Name', 'Description', 'WindowsOptimization', 'WSLOptimization', 'Advanced')
            foreach ($prop in $requiredProfileProps) {
                if (-not $profile.ContainsKey($prop)) {
                    $errors += "Profile '$profileName' missing required property: $prop"
                    $isValid = $false
                }
            }
            
            # Validate Advanced settings
            if ($profile.ContainsKey('Advanced')) {
                $advanced = $profile.Advanced
                
                if ($advanced.ContainsKey('LogLevel')) {
                    $validLogLevels = @('Verbose', 'Information', 'Warning', 'Error')
                    if ($advanced.LogLevel -notin $validLogLevels) {
                        $errors += "Profile '$profileName' has invalid LogLevel: $($advanced.LogLevel)"
                        $isValid = $false
                    }
                }
                
                if ($advanced.ContainsKey('MaxLogSizeMB')) {
                    if ($advanced.MaxLogSizeMB -lt 1 -or $advanced.MaxLogSizeMB -gt 100) {
                        $errors += "Profile '$profileName' has invalid MaxLogSizeMB: $($advanced.MaxLogSizeMB) (must be 1-100)"
                        $isValid = $false
                    }
                }
                
                if ($advanced.ContainsKey('RetryAttempts')) {
                    if ($advanced.RetryAttempts -lt 0 -or $advanced.RetryAttempts -gt 10) {
                        $errors += "Profile '$profileName' has invalid RetryAttempts: $($advanced.RetryAttempts) (must be 0-10)"
                        $isValid = $false
                    }
                }
            }
        }
    }
    
    return @{
        IsValid = $isValid
        Errors = $errors
        ProfileCount = $Configuration.Profiles.Keys.Count
    }
}

function Get-EnvironmentInformation {
    <#
    .SYNOPSIS
        Detects current environment information
    .DESCRIPTION
        Gathers information about the current execution environment
        for configuration adaptation
    #>
    [CmdletBinding()]
    param()
    
    $envInfo = @{
        DetectedEnvironment = "Unknown"
        IsCorporateManaged = $false
        IsElevated = $false
        PowerShellVersion = $PSVersionTable.PSVersion.ToString()
        OperatingSystem = ""
        WSLVersion = ""
        UserDomain = $env:USERDOMAIN
        UserName = $env:USERNAME
        ComputerName = $env:COMPUTERNAME
    }
    
    # Detect if running as administrator
    try {
        $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
        $envInfo.IsElevated = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    } catch {
        $envInfo.IsElevated = $false
    }
    
    # Detect operating system
    try {
        $osInfo = Get-WmiObject -Class Win32_OperatingSystem -ErrorAction SilentlyContinue
        if ($osInfo) {
            $envInfo.OperatingSystem = "$($osInfo.Caption) ($($osInfo.Version))"
        }
    } catch {
        $envInfo.OperatingSystem = "Windows (Unknown Version)"
    }
    
    # Detect WSL version
    try {
        $wslOutput = wsl --version 2>$null
        if ($LASTEXITCODE -eq 0 -and $wslOutput) {
            $envInfo.WSLVersion = ($wslOutput | Select-Object -First 1).Trim()
        } else {
            # Try legacy WSL detection
            $wslListOutput = wsl --list 2>$null
            if ($LASTEXITCODE -eq 0) {
                $envInfo.WSLVersion = "WSL 1 or 2 (Legacy)"
            } else {
                $envInfo.WSLVersion = "Not Installed"
            }
        }
    } catch {
        $envInfo.WSLVersion = "Detection Failed"
    }
    
    # Detect corporate environment
    try {
        # Check for domain membership
        if ($env:USERDOMAIN -and $env:USERDOMAIN -ne $env:COMPUTERNAME) {
            $envInfo.IsCorporateManaged = $true
            $envInfo.DetectedEnvironment = "Corporate Domain"
        }
        
        # Check for common corporate software/policies
        $corporateIndicators = @(
            "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate",
            "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System",
            "C:\Program Files\Microsoft\Microsoft Monitoring Agent",
            "C:\Program Files (x86)\Microsoft\Microsoft Monitoring Agent"
        )
        
        foreach ($indicator in $corporateIndicators) {
            if (Test-Path $indicator -ErrorAction SilentlyContinue) {
                $envInfo.IsCorporateManaged = $true
                $envInfo.DetectedEnvironment = "Corporate Managed"
                break
            }
        }
        
        if (-not $envInfo.IsCorporateManaged) {
            $envInfo.DetectedEnvironment = "Personal/Unmanaged"
        }
        
    } catch {
        $envInfo.DetectedEnvironment = "Detection Failed"
    }
    
    return $envInfo
}

function Get-OptimizationProfiles {
    <#
    .SYNOPSIS
        Lists available optimization profiles
    .DESCRIPTION
        Returns information about all available optimization profiles
    #>
    [CmdletBinding()]
    param(
        [string]$ConfigPath = "optimization-config.json"
    )
    
    $config = Get-OptimizationConfiguration -ConfigPath $ConfigPath -ValidateOnly
    
    $profiles = @()
    
    if ($config -and $config.ContainsKey('Profiles')) {
        foreach ($profileName in $config.Profiles.Keys) {
            $profile = $config.Profiles[$profileName]
            
            $profiles += [PSCustomObject]@{
                Name = $profileName
                DisplayName = $profile.Name
                Description = $profile.Description
                SafeMode = $profile.WindowsOptimization.SafeMode
                AggressiveCleanup = $profile.WindowsOptimization.AggressiveCleanup
                Recommended = switch ($profileName) {
                    'Corporate' { "Corporate/Managed environments" }
                    'Performance' { "Personal systems with advanced users" }
                    'Default' { "Most users and general purpose" }
                    default { "Specialized use cases" }
                }
            }
        }
    }
    
    return $profiles
}

function Save-OptimizationConfiguration {
    <#
    .SYNOPSIS
        Saves optimization configuration to JSON file
    .DESCRIPTION
        Saves configuration settings to a JSON configuration file
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)]
        [hashtable]$Configuration,
        [string]$ConfigPath = "optimization-config.json",
        [switch]$CreateBackup
    )
    
    if ($CreateBackup -and (Test-Path $ConfigPath)) {
        $backupPath = "$ConfigPath.backup.$(Get-Date -Format 'yyyyMMdd-HHmmss')"
        try {
            Copy-Item -Path $ConfigPath -Destination $backupPath
            Write-Host "  💾 Configuration backup created: $backupPath" -ForegroundColor Cyan
        } catch {
            Write-Warning "Could not create configuration backup: $($_.Exception.Message)"
        }
    }
    
    if ($PSCmdlet.ShouldProcess($ConfigPath, "Save Configuration")) {
        try {
            # Update timestamp
            $Configuration.LastUpdated = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
            
            # Save configuration
            $Configuration | ConvertTo-Json -Depth 10 | Out-File -FilePath $ConfigPath -Encoding UTF8
            
            Write-Host "  ✅ Configuration saved to: $ConfigPath" -ForegroundColor Green
            return $true
        } catch {
            Write-Error "Could not save configuration: $($_.Exception.Message)"
            return $false
        }
    }
    
    return $false
}

# Export module functions
Export-ModuleMember -Function @(
    'Get-OptimizationConfiguration',
    'Merge-Configuration',
    'Test-ConfigurationValidity',
    'Get-EnvironmentInformation', 
    'Get-OptimizationProfiles',
    'Save-OptimizationConfiguration'
)