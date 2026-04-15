# Technical Guide - Windows & WSL Optimization Suite v3.0

**Architecture, development, and integration guide**

---

## Table of Contents

1. [Architecture Overview](#architecture-overview)
2. [Module System](#module-system)
3. [Configuration Management](#configuration-management)
4. [Signal Handling](#signal-handling)
5. [Development Setup](#development-setup)
6. [Testing](#testing)
7. [Contributing](#contributing)
8. [API Reference](#api-reference)

---

## Architecture Overview

### Design Principles

1. **Modularity**: Separate concerns into reusable modules
2. **Configuration-Driven**: YAML-based configuration for flexibility
3. **Safety First**: Automatic backups, preview mode, graceful shutdown
4. **Enterprise Ready**: Audit trails, compliance reporting, validation
5. **PowerShell Best Practices**: Following community standards

### Project Structure

```
Scripts.OptimizeWIN_n_WSL/
├── Optimize-WindowsWSL.ps1          # Main entry point
├── config/                          # Configuration files (YAML)
├── modules/                         # PowerShell modules
├── scripts/                         # Utility scripts
├── tests/                           # Test suites
├── reports/                         # Generated reports
├── docs/                            # Documentation
└── legacy/                          # Previous versions
```

### Execution Flow

```
Main Script (Optimize-WindowsWSL.ps1)
    ↓
Initialize Signal Handlers
    ↓
Load Configuration (YAML)
    ↓
Load Required Modules
    ↓
Execute Optimizations
    ├── VHDX Optimization
    ├── Performance Monitoring
    ├── WSL Optimization
    └── System Optimization
    ↓
Generate Reports
    ↓
Cleanup & Exit
```

---

## Module System

### Available Modules

#### 1. YamlConfigurationManager.psm1

**Purpose**: YAML configuration management

**Key Functions**:
```powershell
# Create configuration manager
$config = New-ConfigurationManager -ConfigPath "config/default.yaml"

# Load configuration
$config.Load("path/to/config.yaml")

# Get value with dot notation
$value = $config.Get("profiles.balanced.vhdx_optimization.enable_optimization")

# Set value
$config.Set("logging.default_log_level", "Detailed")

# Save configuration
$config.Save("path/to/output.yaml")

# Validate configuration
$config.Validate()

# List profiles
$profiles = $config.ListProfiles()

# Get specific profile
$profileConfig = $config.GetProfile("Balanced")

# Backup configuration
$backupPath = $config.Backup()
```

**Dependencies**:
- `powershell-yaml` module (auto-detected, falls back to JSON if not available)

#### 2. VHDXCompressionEngine_Simple.psm1

**Purpose**: VHDX file optimization and compression

**Key Functions**:
```powershell
# Discover VHDX files
$vhdxFiles = Find-VHDXFiles

# Analyze optimization potential
$analysis = Analyze-VHDXOptimization -Path "path/to/file.vhdx"

# Optimize VHDX file
$result = Optimize-VHDX -Path "path/to/file.vhdx" -Level "Balanced" -CreateBackup

# Full optimization suite
$results = Invoke-VHDXOptimizationSuite -OptimizationLevel "Balanced"
```

#### 3. PerformanceAnalytics_Simple.psm1

**Purpose**: System performance monitoring and analytics

**Key Functions**:
```powershell
# Start performance monitoring
$results = Start-PerformanceMonitoring -DurationMinutes 60 -SampleInterval 30

# Get current system metrics
$metrics = Get-SystemMetrics

# Generate performance report
$report = New-PerformanceReport -Results $results
```

#### 4. WSLOptimization.psm1

**Purpose**: WSL distribution optimization

**Key Functions**:
```powershell
# List WSL distributions
$distributions = Get-WSLDistributions

# Optimize specific distribution
Optimize-WSLDistribution -Name "Ubuntu" -CleanCache -CompressVHDX

# Optimize all distributions
Optimize-WSLDistributions
```

#### 5. WindowsOptimization.psm1

**Purpose**: Windows system optimization

**Key Functions**:
```powershell
# Clean temporary files
Clear-WindowsTemporaryFiles

# Optimize services
Optimize-WindowsServices

# Registry optimization
Optimize-WindowsRegistry

# Memory optimization
Optimize-SystemMemory
```

### Creating New Modules

```powershell
# Module template
# MyModule.psm1

#Requires -Version 5.1

function Get-Something {
    <#
    .SYNOPSIS
        Brief description
    
    .DESCRIPTION
        Detailed description
    
    .PARAMETER ParameterName
        Parameter description
    
    .EXAMPLE
        Get-Something -ParameterName "value"
    
    .NOTES
        Additional notes
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$ParameterName
    )
    
    begin {
        Write-Verbose "Starting Get-Something"
    }
    
    process {
        try {
            # Implementation
        } catch {
            Write-Error "Failed: $_"
        }
    }
    
    end {
        Write-Verbose "Completed Get-Something"
    }
}

# Export public functions
Export-ModuleMember -Function Get-Something
```

---

## Configuration Management

### YAML Configuration Structure

```yaml
# config/default.yaml

# Metadata
version: "4.0"
last_updated: "2025-10-20"

# Profiles (multiple configurations)
profiles:
  profile_name:
    name: "Display Name"
    description: "Description"
    
    # Feature settings
    windows_optimization:
      clean_cache: true
      optimize_services: true
      # ...
    
    vhdx_optimization:
      enable_optimization: true
      optimization_level: "Balanced"
      # ...
    
    performance_monitoring:
      enable_monitoring: true
      # ...

# Global settings
logging:
  default_log_level: "Standard"
  log_directory: "logs"
  
feature_flags:
  enable_vhdx_optimization: true
  enable_performance_analytics: true
```

### Configuration Class Structure

```powershell
class ConfigurationManager {
    [string]$ConfigPath
    [hashtable]$Config
    [string]$CurrentProfile
    [bool]$IsYamlSupported
    
    # Constructor
    ConfigurationManager([string]$configPath) {
        $this.ConfigPath = $configPath
        $this.Load()
    }
    
    # Load configuration from file
    [void]Load() { }
    [void]Load([string]$path) { }
    
    # Save configuration
    [void]Save() { }
    [void]Save([string]$path) { }
    
    # Get/Set values
    [object]Get([string]$key) { }
    [object]Get([string]$key, [object]$default) { }
    [void]Set([string]$key, [object]$value) { }
    
    # Profile management
    [void]LoadProfile([string]$profileName) { }
    [hashtable]GetProfile([string]$profileName) { }
    [string[]]ListProfiles() { }
    
    # Validation
    [bool]Validate() { }
    
    # Backup
    [string]Backup() { }
}
```

### Using Configuration in Scripts

```powershell
# Load configuration
$configPath = Join-Path $PSScriptRoot "config\default.yaml"
$config = New-ConfigurationManager -ConfigPath $configPath

# Validate
if (-not $config.Validate()) {
    throw "Invalid configuration"
}

# Load specific profile
$config.LoadProfile("Balanced")

# Get profile settings
$profileConfig = $config.GetProfile("Balanced")

# Access nested values
$enableOptimization = $config.Get("profiles.balanced.vhdx_optimization.enable_optimization")

# Modify configuration
$config.Set("logging.default_log_level", "Detailed")
$config.Save()
```

---

## Signal Handling

### Graceful Shutdown Implementation

```powershell
# Global interrupt flag
$Script:InterruptRequested = $false

function Initialize-SignalHandlers {
    # Register Ctrl+C handler
    [Console]::TreatControlCAsInput = $false
    
    # Create event handler for PowerShell exit
    $null = Register-EngineEvent -SourceIdentifier PowerShell.Exiting -Action {
        Write-Host "`n⚠️  Shutdown requested. Cleaning up..." -ForegroundColor Yellow
        $Script:InterruptRequested = $true
        Invoke-Cleanup
    }
    
    # Set up trap for termination
    trap {
        Write-Host "`n⚠️  Unexpected termination. Cleaning up..." -ForegroundColor Yellow
        Invoke-Cleanup
        break
    }
}

function Test-InterruptRequested {
    return $Script:InterruptRequested
}

function Invoke-Cleanup {
    # Save session state
    # Close file handles
    # Unregister event handlers
    # Exit gracefully
}
```

### Usage in Operations

```powershell
function Invoke-LongRunningOperation {
    $items = 1..100
    
    foreach ($item in $items) {
        # Check for interrupt
        if (Test-InterruptRequested) {
            Write-Warning "Operation interrupted by user"
            break
        }
        
        # Process item
        Process-Item $item
        
        # Update progress
        Write-Progress -Activity "Processing" -Status "$item of 100" -PercentComplete ($item)
    }
}
```

---

## Development Setup

### Prerequisites

```powershell
# PowerShell 5.1 or higher
$PSVersionTable.PSVersion

# Install development tools
Install-Module -Name Pester -Scope CurrentUser          # Testing
Install-Module -Name PSScriptAnalyzer -Scope CurrentUser # Code analysis
Install-Module -Name powershell-yaml -Scope CurrentUser  # YAML support
```

### Development Environment

```powershell
# Clone repository
git clone https://github.com/your-repo/Scripts.OptimizeWIN_n_WSL.git
cd Scripts.OptimizeWIN_n_WSL

# Install dependencies
.\scripts\Install-Dependencies.ps1

# Verify modules load
Import-Module .\modules\YamlConfigurationManager.psm1 -Force
Import-Module .\modules\VHDXCompressionEngine_Simple.psm1 -Force
```

### Code Style Guidelines

1. **Naming Conventions**:
   - Functions: `Verb-Noun` (e.g., `Get-Configuration`)
   - Variables: `$PascalCase` for script/module scope, `$camelCase` for local
   - Constants: `$ALL_CAPS`

2. **Comment-Based Help**:
   ```powershell
   function Get-Something {
       <#
       .SYNOPSIS
           Brief description
       
       .DESCRIPTION
           Detailed description
       
       .PARAMETER Name
           Parameter description
       
       .EXAMPLE
           Get-Something -Name "value"
       #>
       [CmdletBinding()]
       param([string]$Name)
       # Implementation
   }
   ```

3. **Error Handling**:
   ```powershell
   try {
       # Operation
   } catch {
       Write-Error "Failed: $_"
       throw
   } finally {
       # Cleanup
   }
   ```

4. **Progress Reporting**:
   ```powershell
   Write-Progress -Activity "Operation" -Status "Processing..." -PercentComplete 50
   ```

### Code Analysis

```powershell
# Run PSScriptAnalyzer
Invoke-ScriptAnalyzer -Path .\Optimize-WindowsWSL.ps1
Invoke-ScriptAnalyzer -Path .\modules\ -Recurse
```

---

## Testing

### Test Framework: Pester

```powershell
# Install Pester
Install-Module -Name Pester -Force -SkipPublisherCheck

# Run all tests
Invoke-Pester .\tests\

# Run specific test file
Invoke-Pester .\tests\Unit\ConfigurationManager.Tests.ps1

# With coverage
Invoke-Pester .\tests\ -CodeCoverage .\modules\*.psm1
```

### Test Structure

```
tests/
├── Unit/
│   ├── ConfigurationManager.Tests.ps1
│   ├── VHDXOptimization.Tests.ps1
│   └── ...
├── Integration/
│   ├── FullWorkflow.Tests.ps1
│   └── ...
└── E2E/
    └── ProductionValidation.Tests.ps1
```

### Writing Tests

```powershell
# ConfigurationManager.Tests.ps1

Describe "ConfigurationManager" {
    BeforeAll {
        Import-Module "$PSScriptRoot\..\..\modules\YamlConfigurationManager.psm1" -Force
    }
    
    Context "Loading Configuration" {
        It "Should load YAML configuration" {
            $configPath = "$PSScriptRoot\..\..\config\default.yaml"
            $config = New-ConfigurationManager -ConfigPath $configPath
            $config.Config | Should -Not -BeNullOrEmpty
        }
        
        It "Should validate configuration" {
            $config = New-ConfigurationManager -ConfigPath "$PSScriptRoot\..\..\config\default.yaml"
            $config.Validate() | Should -Be $true
        }
    }
    
    Context "Profile Management" {
        It "Should list available profiles" {
            $config = New-ConfigurationManager -ConfigPath "$PSScriptRoot\..\..\config\default.yaml"
            $profiles = $config.ListProfiles()
            $profiles | Should -Contain "Balanced"
        }
        
        It "Should load specific profile" {
            $config = New-ConfigurationManager -ConfigPath "$PSScriptRoot\..\..\config\default.yaml"
            { $config.LoadProfile("Balanced") } | Should -Not -Throw
        }
    }
}
```

---

## Contributing

### Workflow

1. **Fork repository**
2. **Create feature branch**: `git checkout -b feature/my-feature`
3. **Make changes**
4. **Write tests**
5. **Run tests**: `Invoke-Pester`
6. **Run code analysis**: `Invoke-ScriptAnalyzer`
7. **Commit**: `git commit -m "Add feature"`
8. **Push**: `git push origin feature/my-feature`
9. **Create Pull Request**

### Pull Request Guidelines

- **Clear description** of changes
- **Tests included** for new features
- **Documentation updated**
- **Code analysis passing**
- **No breaking changes** (or clearly documented)

---

## API Reference

### Main Script Parameters

```powershell
.\Optimize-WindowsWSL.ps1
    [-Profile <String>]                    # Conservative, Balanced, Aggressive, Enterprise
    [-ConfigFile <String>]                 # Path to YAML config file
    [-EnableVHDXOptimization]              # Switch
    [-EnablePerformanceMonitoring]         # Switch
    [-EnableWSLOptimization]               # Switch
    [-EnableAllOptimizations]              # Switch
    [-GenerateReport]                      # Switch
    [-PreviewOnly]                         # Switch
    [-GUI <String>]                        # None, Desktop, Web
    [-Verbose]                             # Switch
    [-Quiet]                               # Switch
    [-WhatIf]                              # Switch (SupportsShouldProcess)
    [-Confirm]                             # Switch (SupportsShouldProcess)
```

### Configuration Manager API

```powershell
# Constructor
[ConfigurationManager]::new()
[ConfigurationManager]::new([string]$configPath)

# Methods
[void] Load()
[void] Load([string]$path)
[void] Save()
[void] Save([string]$path)
[object] Get([string]$key)
[object] Get([string]$key, [object]$default)
[void] Set([string]$key, [object]$value)
[void] LoadProfile([string]$profileName)
[hashtable] GetProfile([string]$profileName)
[string[]] ListProfiles()
[bool] Validate()
[void] Merge([hashtable]$otherConfig)
[string] Backup()

# Public Functions
New-ConfigurationManager -ConfigPath <String>
Load-Configuration -ConfigPath <String> [-ConfigManager <ConfigurationManager>]
Save-Configuration -ConfigManager <ConfigurationManager> [-OutputPath <String>]
Get-ConfigurationValue -ConfigManager <ConfigurationManager> -Key <String> [-Default <Object>]
Set-ConfigurationValue -ConfigManager <ConfigurationManager> -Key <String> -Value <Object>
Test-Configuration -ConfigManager <ConfigurationManager>
Get-ConfigurationProfiles -ConfigManager <ConfigurationManager>
```

---

## Advanced Topics

### Custom Optimization Modules

Create custom optimization modules by following the template:

1. Create new `.psm1` file in `modules/`
2. Implement required functions
3. Export functions with `Export-ModuleMember`
4. Import in main script
5. Add configuration section in YAML

### Integration with CI/CD

```yaml
# Azure Pipelines example
steps:
  - task: PowerShell@2
    inputs:
      filePath: '.\scripts\Install-Dependencies.ps1'
  
  - task: Pester@10
    inputs:
      scriptFolder: '.\tests\'
      resultsFile: 'Test-Results.xml'
      
  - task: PowerShell@2
    inputs:
      filePath: '.\Optimize-WindowsWSL.ps1'
      arguments: '-Profile Conservative -PreviewOnly'
```

### Performance Optimization

- Use `[System.Collections.ArrayList]` for large collections
- Implement parallel processing with `ForEach-Object -Parallel` (PS 7+)
- Cache expensive operations
- Use appropriate data structures

---

**Version**: 3.0  
**Last Updated**: October 20, 2025  
**For**: Developers and system integrators
