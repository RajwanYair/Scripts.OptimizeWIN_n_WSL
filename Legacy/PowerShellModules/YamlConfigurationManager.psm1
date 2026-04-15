# ConfigurationManager.psm1
# YAML-based Configuration Management Module
# Handles loading, saving, and validating configurations

#Requires -Version 5.1

# Import required assemblies for YAML support
# Note: Requires powershell-yaml module - install with: Install-Module -Name powershell-yaml
try {
    Import-Module powershell-yaml -ErrorAction Stop
} catch {
    Write-Warning "powershell-yaml module not found. Install with: Install-Module -Name powershell-yaml"
    Write-Warning "Falling back to JSON configuration support only"
}

class ConfigurationManager {
    [string]$ConfigPath
    [hashtable]$Config
    [string]$CurrentProfile
    [bool]$IsYamlSupported
    
    ConfigurationManager() {
        $this.IsYamlSupported = $null -ne (Get-Module -Name powershell-yaml -ListAvailable)
    }
    
    ConfigurationManager([string]$configPath) {
        $this.ConfigPath = $configPath
        $this.IsYamlSupported = $null -ne (Get-Module -Name powershell-yaml -ListAvailable)
        $this.Load()
    }
    
    # Load configuration from file
    [void]Load() {
        $this.Load($this.ConfigPath)
    }
    
    [void]Load([string]$path) {
        if (-not (Test-Path $path)) {
            throw "Configuration file not found: $path"
        }
        
        $extension = [System.IO.Path]::GetExtension($path).ToLower()
        
        try {
            switch ($extension) {
                '.yaml' {
                    if ($this.IsYamlSupported) {
                        $content = Get-Content -Path $path -Raw
                        $this.Config = ConvertFrom-Yaml -Yaml $content
                        Write-Verbose "✅ Loaded YAML configuration from: $path"
                    } else {
                        throw "YAML support not available. Install powershell-yaml module."
                    }
                }
                '.yml' {
                    if ($this.IsYamlSupported) {
                        $content = Get-Content -Path $path -Raw
                        $this.Config = ConvertFrom-Yaml -Yaml $content
                        Write-Verbose "✅ Loaded YAML configuration from: $path"
                    } else {
                        throw "YAML support not available. Install powershell-yaml module."
                    }
                }
                '.json' {
                    $this.Config = Get-Content -Path $path -Raw | ConvertFrom-Json -AsHashtable
                    Write-Verbose "✅ Loaded JSON configuration from: $path"
                }
                default {
                    throw "Unsupported configuration file format: $extension. Use .yaml, .yml, or .json"
                }
            }
            
            $this.ConfigPath = $path
        } catch {
            throw "Failed to load configuration from ${path}: $_"
        }
    }
    
    # Save configuration to file
    [void]Save() {
        $this.Save($this.ConfigPath)
    }
    
    [void]Save([string]$path) {
        $extension = [System.IO.Path]::GetExtension($path).ToLower()
        
        try {
            # Ensure directory exists
            $directory = Split-Path -Path $path -Parent
            if (-not (Test-Path $directory)) {
                New-Item -ItemType Directory -Path $directory -Force | Out-Null
            }
            
            switch ($extension) {
                '.yaml' {
                    if ($this.IsYamlSupported) {
                        $yaml = ConvertTo-Yaml -Data $this.Config -OutFile $path -Force
                        Write-Verbose "✅ Saved YAML configuration to: $path"
                    } else {
                        throw "YAML support not available. Install powershell-yaml module."
                    }
                }
                '.yml' {
                    if ($this.IsYamlSupported) {
                        $yaml = ConvertTo-Yaml -Data $this.Config -OutFile $path -Force
                        Write-Verbose "✅ Saved YAML configuration to: $path"
                    } else {
                        throw "YAML support not available. Install powershell-yaml module."
                    }
                }
                '.json' {
                    $this.Config | ConvertTo-Json -Depth 10 | Set-Content -Path $path
                    Write-Verbose "✅ Saved JSON configuration to: $path"
                }
                default {
                    throw "Unsupported configuration file format: $extension"
                }
            }
        } catch {
            throw "Failed to save configuration to ${path}: $_"
        }
    }
    
    # Get configuration value using dot notation
    [object]Get([string]$key) {
        return $this.Get($key, $null)
    }
    
    [object]Get([string]$key, [object]$default) {
        $keys = $key -split '\.'
        $value = $this.Config
        
        foreach ($k in $keys) {
            if ($value -is [hashtable] -and $value.ContainsKey($k)) {
                $value = $value[$k]
            } else {
                return $default
            }
        }
        
        return $value
    }
    
    # Set configuration value using dot notation
    [void]Set([string]$key, [object]$value) {
        $keys = $key -split '\.'
        $config = $this.Config
        
        for ($i = 0; $i -lt $keys.Count - 1; $i++) {
            $k = $keys[$i]
            if (-not $config.ContainsKey($k)) {
                $config[$k] = @{}
            }
            $config = $config[$k]
        }
        
        $config[$keys[-1]] = $value
    }
    
    # Load specific profile
    [void]LoadProfile([string]$profileName) {
        $profiles = $this.Get('profiles')
        
        if ($null -eq $profiles -or -not $profiles.ContainsKey($profileName)) {
            throw "Profile not found: $profileName"
        }
        
        $this.CurrentProfile = $profileName
        Write-Verbose "✅ Loaded profile: $profileName"
    }
    
    # Get profile configuration
    [hashtable]GetProfile([string]$profileName) {
        $profiles = $this.Get('profiles')
        
        if ($null -eq $profiles -or -not $profiles.ContainsKey($profileName)) {
            throw "Profile not found: $profileName"
        }
        
        return $profiles[$profileName]
    }
    
    # List available profiles
    [string[]]ListProfiles() {
        $profiles = $this.Get('profiles')
        
        if ($null -eq $profiles) {
            return @()
        }
        
        return $profiles.Keys
    }
    
    # Validate configuration
    [bool]Validate() {
        try {
            # Check required fields
            $requiredFields = @('version', 'profiles')
            
            foreach ($field in $requiredFields) {
                if (-not $this.Config.ContainsKey($field)) {
                    Write-Warning "Missing required field: $field"
                    return $false
                }
            }
            
            # Validate profiles
            $profiles = $this.Get('profiles')
            if ($profiles.Count -eq 0) {
                Write-Warning "No profiles defined in configuration"
                return $false
            }
            
            # Validate each profile has required sections
            foreach ($profileName in $profiles.Keys) {
                $profile = $profiles[$profileName]
                $requiredSections = @('name', 'description')
                
                foreach ($section in $requiredSections) {
                    if (-not $profile.ContainsKey($section)) {
                        Write-Warning "Profile '$profileName' missing required field: $section"
                        return $false
                    }
                }
            }
            
            Write-Verbose "✅ Configuration validation passed"
            return $true
            
        } catch {
            Write-Warning "Configuration validation failed: $_"
            return $false
        }
    }
    
    # Merge with another configuration
    [void]Merge([hashtable]$otherConfig) {
        $this.Config = $this.MergeHashtables($this.Config, $otherConfig)
    }
    
    # Helper method to merge hashtables recursively
    hidden [hashtable]MergeHashtables([hashtable]$base, [hashtable]$override) {
        $result = $base.Clone()
        
        foreach ($key in $override.Keys) {
            if ($result.ContainsKey($key) -and 
                $result[$key] -is [hashtable] -and 
                $override[$key] -is [hashtable]) {
                $result[$key] = $this.MergeHashtables($result[$key], $override[$key])
            } else {
                $result[$key] = $override[$key]
            }
        }
        
        return $result
    }
    
    # Create a backup of current configuration
    [string]Backup() {
        $timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
        $backupDir = Join-Path -Path (Split-Path $this.ConfigPath -Parent) -ChildPath 'backups'
        
        if (-not (Test-Path $backupDir)) {
            New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
        }
        
        $backupPath = Join-Path -Path $backupDir -ChildPath "config-backup-$timestamp.yaml"
        $this.Save($backupPath)
        
        Write-Verbose "✅ Configuration backup created: $backupPath"
        return $backupPath
    }
}

# Public functions for module export

function New-ConfigurationManager {
    <#
    .SYNOPSIS
        Create a new configuration manager instance
    
    .PARAMETER ConfigPath
        Path to configuration file (YAML or JSON)
    
    .EXAMPLE
        $config = New-ConfigurationManager -ConfigPath "config/default.yaml"
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $false)]
        [string]$ConfigPath
    )
    
    if ($ConfigPath) {
        return [ConfigurationManager]::new($ConfigPath)
    } else {
        return [ConfigurationManager]::new()
    }
}

function Load-Configuration {
    <#
    .SYNOPSIS
        Load configuration from file
    
    .PARAMETER ConfigPath
        Path to configuration file
    
    .PARAMETER ConfigManager
        Existing configuration manager instance
    
    .EXAMPLE
        Load-Configuration -ConfigPath "config/default.yaml"
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$ConfigPath,
        
        [Parameter(Mandatory = $false)]
        [ConfigurationManager]$ConfigManager
    )
    
    if ($null -eq $ConfigManager) {
        $ConfigManager = [ConfigurationManager]::new()
    }
    
    $ConfigManager.Load($ConfigPath)
    return $ConfigManager
}

function Save-Configuration {
    <#
    .SYNOPSIS
        Save configuration to file
    
    .PARAMETER ConfigManager
        Configuration manager instance
    
    .PARAMETER OutputPath
        Output file path
    
    .EXAMPLE
        Save-Configuration -ConfigManager $config -OutputPath "config/updated.yaml"
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [ConfigurationManager]$ConfigManager,
        
        [Parameter(Mandatory = $false)]
        [string]$OutputPath
    )
    
    if ($OutputPath) {
        $ConfigManager.Save($OutputPath)
    } else {
        $ConfigManager.Save()
    }
}

function Get-ConfigurationValue {
    <#
    .SYNOPSIS
        Get configuration value using dot notation
    
    .PARAMETER ConfigManager
        Configuration manager instance
    
    .PARAMETER Key
        Configuration key in dot notation (e.g., "profiles.balanced.vhdx_optimization.enable_optimization")
    
    .PARAMETER Default
        Default value if key not found
    
    .EXAMPLE
        Get-ConfigurationValue -ConfigManager $config -Key "profiles.balanced.name"
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [ConfigurationManager]$ConfigManager,
        
        [Parameter(Mandatory = $true)]
        [string]$Key,
        
        [Parameter(Mandatory = $false)]
        [object]$Default = $null
    )
    
    return $ConfigManager.Get($Key, $Default)
}

function Set-ConfigurationValue {
    <#
    .SYNOPSIS
        Set configuration value using dot notation
    
    .PARAMETER ConfigManager
        Configuration manager instance
    
    .PARAMETER Key
        Configuration key in dot notation
    
    .PARAMETER Value
        Value to set
    
    .EXAMPLE
        Set-ConfigurationValue -ConfigManager $config -Key "logging.default_log_level" -Value "Detailed"
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [ConfigurationManager]$ConfigManager,
        
        [Parameter(Mandatory = $true)]
        [string]$Key,
        
        [Parameter(Mandatory = $true)]
        [object]$Value
    )
    
    $ConfigManager.Set($Key, $Value)
}

function Test-Configuration {
    <#
    .SYNOPSIS
        Validate configuration
    
    .PARAMETER ConfigManager
        Configuration manager instance
    
    .EXAMPLE
        Test-Configuration -ConfigManager $config
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [ConfigurationManager]$ConfigManager
    )
    
    return $ConfigManager.Validate()
}

function Get-ConfigurationProfiles {
    <#
    .SYNOPSIS
        List available configuration profiles
    
    .PARAMETER ConfigManager
        Configuration manager instance
    
    .EXAMPLE
        Get-ConfigurationProfiles -ConfigManager $config
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [ConfigurationManager]$ConfigManager
    )
    
    return $ConfigManager.ListProfiles()
}

# Export module members
Export-ModuleMember -Function @(
    'New-ConfigurationManager',
    'Load-Configuration',
    'Save-Configuration',
    'Get-ConfigurationValue',
    'Set-ConfigurationValue',
    'Test-Configuration',
    'Get-ConfigurationProfiles'
)
