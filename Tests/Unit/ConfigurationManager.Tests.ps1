# ConfigurationManager.Tests.ps1
# Unit tests for YAML Configuration Manager
# Requires Pester module: Install-Module -Name Pester -Force

BeforeAll {
    # Import module
    $modulePath = Join-Path $PSScriptRoot ".." ".." "modules" "YamlConfigurationManager.psm1"
    if (Test-Path $modulePath) {
        Import-Module $modulePath -Force
    } else {
        throw "Module not found: $modulePath"
    }
    
    # Setup test configuration path
    $script:testConfigPath = Join-Path $PSScriptRoot ".." ".." "config" "default.yaml"
    $script:testConfigDir = Join-Path $PSScriptRoot "TestConfigs"
    
    # Create test directory
    if (-not (Test-Path $script:testConfigDir)) {
        New-Item -ItemType Directory -Path $script:testConfigDir -Force | Out-Null
    }
}

AfterAll {
    # Cleanup test directory
    if (Test-Path $script:testConfigDir) {
        Remove-Item -Path $script:testConfigDir -Recurse -Force
    }
}

Describe "ConfigurationManager - Initialization" {
    Context "Module Import" {
        It "Should import module successfully" {
            Get-Command New-ConfigurationManager -ErrorAction SilentlyContinue | Should -Not -BeNullOrEmpty
        }
        
        It "Should have all exported functions" {
            $commands = Get-Command -Module YamlConfigurationManager
            $commands.Name | Should -Contain "New-ConfigurationManager"
            $commands.Name | Should -Contain "Load-Configuration"
            $commands.Name | Should -Contain "Save-Configuration"
            $commands.Name | Should -Contain "Get-ConfigurationValue"
            $commands.Name | Should -Contain "Set-ConfigurationValue"
        }
    }
    
    Context "Constructor" {
        It "Should create configuration manager without parameters" {
            $config = New-ConfigurationManager
            $config | Should -Not -BeNullOrEmpty
            $config.GetType().Name | Should -Be "ConfigurationManager"
        }
        
        It "Should create configuration manager with path" {
            if (Test-Path $script:testConfigPath) {
                $config = New-ConfigurationManager -ConfigPath $script:testConfigPath
                $config | Should -Not -BeNullOrEmpty
                $config.ConfigPath | Should -Be $script:testConfigPath
            } else {
                Set-ItResult -Skipped -Because "Test configuration not available"
            }
        }
    }
}

Describe "ConfigurationManager - Loading Configuration" {
    Context "YAML Configuration" {
        It "Should load YAML configuration file" {
            if (Test-Path $script:testConfigPath) {
                $config = New-ConfigurationManager -ConfigPath $script:testConfigPath
                $config.Config | Should -Not -BeNullOrEmpty
            } else {
                Set-ItResult -Skipped -Because "Test configuration not available"
            }
        }
        
        It "Should throw error for missing file" {
            { New-ConfigurationManager -ConfigPath "nonexistent.yaml" } | Should -Throw
        }
    }
    
    Context "Configuration Validation" {
        It "Should validate valid configuration" {
            if (Test-Path $script:testConfigPath) {
                $config = New-ConfigurationManager -ConfigPath $script:testConfigPath
                $config.Validate() | Should -Be $true
            } else {
                Set-ItResult -Skipped -Because "Test configuration not available"
            }
        }
        
        It "Should have required fields" {
            if (Test-Path $script:testConfigPath) {
                $config = New-ConfigurationManager -ConfigPath $script:testConfigPath
                $config.Config.ContainsKey('version') | Should -Be $true
                $config.Config.ContainsKey('profiles') | Should -Be $true
            } else {
                Set-ItResult -Skipped -Because "Test configuration not available"
            }
        }
    }
}

Describe "ConfigurationManager - Profile Management" {
    Context "Listing Profiles" {
        It "Should list available profiles" {
            if (Test-Path $script:testConfigPath) {
                $config = New-ConfigurationManager -ConfigPath $script:testConfigPath
                $profiles = $config.ListProfiles()
                $profiles | Should -Not -BeNullOrEmpty
                $profiles.Count | Should -BeGreaterThan 0
            } else {
                Set-ItResult -Skipped -Because "Test configuration not available"
            }
        }
        
        It "Should contain expected profiles" {
            if (Test-Path $script:testConfigPath) {
                $config = New-ConfigurationManager -ConfigPath $script:testConfigPath
                $profiles = $config.ListProfiles()
                $profiles | Should -Contain "conservative"
                $profiles | Should -Contain "balanced"
                $profiles | Should -Contain "aggressive"
                $profiles | Should -Contain "enterprise"
            } else {
                Set-ItResult -Skipped -Because "Test configuration not available"
            }
        }
    }
    
    Context "Loading Profiles" {
        It "Should load specific profile" {
            if (Test-Path $script:testConfigPath) {
                $config = New-ConfigurationManager -ConfigPath $script:testConfigPath
                { $config.LoadProfile("balanced") } | Should -Not -Throw
                $config.CurrentProfile | Should -Be "balanced"
            } else {
                Set-ItResult -Skipped -Because "Test configuration not available"
            }
        }
        
        It "Should throw error for invalid profile" {
            if (Test-Path $script:testConfigPath) {
                $config = New-ConfigurationManager -ConfigPath $script:testConfigPath
                { $config.LoadProfile("nonexistent") } | Should -Throw
            } else {
                Set-ItResult -Skipped -Because "Test configuration not available"
            }
        }
        
        It "Should get profile configuration" {
            if (Test-Path $script:testConfigPath) {
                $config = New-ConfigurationManager -ConfigPath $script:testConfigPath
                $profileConfig = $config.GetProfile("balanced")
                $profileConfig | Should -Not -BeNullOrEmpty
                $profileConfig.ContainsKey('name') | Should -Be $true
                $profileConfig.ContainsKey('description') | Should -Be $true
            } else {
                Set-ItResult -Skipped -Because "Test configuration not available"
            }
        }
    }
}

Describe "ConfigurationManager - Get/Set Values" {
    Context "Getting Values" {
        It "Should get configuration value" {
            if (Test-Path $script:testConfigPath) {
                $config = New-ConfigurationManager -ConfigPath $script:testConfigPath
                $version = $config.Get("version")
                $version | Should -Not -BeNullOrEmpty
            } else {
                Set-ItResult -Skipped -Because "Test configuration not available"
            }
        }
        
        It "Should get nested value with dot notation" {
            if (Test-Path $script:testConfigPath) {
                $config = New-ConfigurationManager -ConfigPath $script:testConfigPath
                $value = $config.Get("profiles.balanced.name")
                $value | Should -Not -BeNullOrEmpty
            } else {
                Set-ItResult -Skipped -Because "Test configuration not available"
            }
        }
        
        It "Should return default for missing key" {
            if (Test-Path $script:testConfigPath) {
                $config = New-ConfigurationManager -ConfigPath $script:testConfigPath
                $value = $config.Get("nonexistent.key", "default_value")
                $value | Should -Be "default_value"
            } else {
                Set-ItResult -Skipped -Because "Test configuration not available"
            }
        }
    }
    
    Context "Setting Values" {
        It "Should set configuration value" {
            if (Test-Path $script:testConfigPath) {
                $config = New-ConfigurationManager -ConfigPath $script:testConfigPath
                $config.Set("test_key", "test_value")
                $value = $config.Get("test_key")
                $value | Should -Be "test_value"
            } else {
                Set-ItResult -Skipped -Because "Test configuration not available"
            }
        }
        
        It "Should set nested value with dot notation" {
            if (Test-Path $script:testConfigPath) {
                $config = New-ConfigurationManager -ConfigPath $script:testConfigPath
                $config.Set("logging.level", "Debug")
                $value = $config.Get("logging.level")
                $value | Should -Be "Debug"
            } else {
                Set-ItResult -Skipped -Because "Test configuration not available"
            }
        }
    }
}

Describe "ConfigurationManager - Save/Backup" {
    Context "Saving Configuration" {
        It "Should save configuration to file" {
            if (Test-Path $script:testConfigPath) {
                $config = New-ConfigurationManager -ConfigPath $script:testConfigPath
                $testSavePath = Join-Path $script:testConfigDir "test-save.yaml"
                
                { $config.Save($testSavePath) } | Should -Not -Throw
                Test-Path $testSavePath | Should -Be $true
            } else {
                Set-ItResult -Skipped -Because "Test configuration not available"
            }
        }
    }
    
    Context "Backup Configuration" {
        It "Should create configuration backup" {
            if (Test-Path $script:testConfigPath) {
                $config = New-ConfigurationManager -ConfigPath $script:testConfigPath
                $backupPath = $config.Backup()
                
                $backupPath | Should -Not -BeNullOrEmpty
                # Note: Backup goes to config/backups, might not exist in test env
                # Test validates backup path is returned
            } else {
                Set-ItResult -Skipped -Because "Test configuration not available"
            }
        }
    }
}

Describe "ConfigurationManager - Public Functions" {
    Context "Public Function Wrappers" {
        It "Should work with Get-ConfigurationValue function" {
            if (Test-Path $script:testConfigPath) {
                $config = New-ConfigurationManager -ConfigPath $script:testConfigPath
                $value = Get-ConfigurationValue -ConfigManager $config -Key "version"
                $value | Should -Not -BeNullOrEmpty
            } else {
                Set-ItResult -Skipped -Because "Test configuration not available"
            }
        }
        
        It "Should work with Set-ConfigurationValue function" {
            if (Test-Path $script:testConfigPath) {
                $config = New-ConfigurationManager -ConfigPath $script:testConfigPath
                Set-ConfigurationValue -ConfigManager $config -Key "test" -Value "value"
                $value = Get-ConfigurationValue -ConfigManager $config -Key "test"
                $value | Should -Be "value"
            } else {
                Set-ItResult -Skipped -Because "Test configuration not available"
            }
        }
        
        It "Should work with Test-Configuration function" {
            if (Test-Path $script:testConfigPath) {
                $config = New-ConfigurationManager -ConfigPath $script:testConfigPath
                $isValid = Test-Configuration -ConfigManager $config
                $isValid | Should -Be $true
            } else {
                Set-ItResult -Skipped -Because "Test configuration not available"
            }
        }
        
        It "Should work with Get-ConfigurationProfiles function" {
            if (Test-Path $script:testConfigPath) {
                $config = New-ConfigurationManager -ConfigPath $script:testConfigPath
                $profiles = Get-ConfigurationProfiles -ConfigManager $config
                $profiles | Should -Not -BeNullOrEmpty
            } else {
                Set-ItResult -Skipped -Because "Test configuration not available"
            }
        }
    }
}
