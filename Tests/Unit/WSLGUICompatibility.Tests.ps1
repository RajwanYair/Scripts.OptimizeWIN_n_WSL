# WSLGUICompatibility.Tests.ps1
# Unit tests for WSL GUI Compatibility module

BeforeAll {
    # Import the module to test
    $modulePath = Join-Path $PSScriptRoot "..\..\modules\WSLGUICompatibility.psm1"
    Import-Module $modulePath -Force
}

Describe "WSLGUICompatibility Module" {
    Context "Module Import" {
        It "Should import without errors" {
            { Import-Module (Join-Path $PSScriptRoot "..\..\modules\WSLGUICompatibility.psm1") -Force } | Should -Not -Throw
        }
        
        It "Should export Test-WSLGUICompatibility function" {
            Get-Command Test-WSLGUICompatibility -ErrorAction SilentlyContinue | Should -Not -BeNullOrEmpty
        }
        
        It "Should export Get-WSLGUIStatus function" {
            Get-Command Get-WSLGUIStatus -ErrorAction SilentlyContinue | Should -Not -BeNullOrEmpty
        }
        
        It "Should export Repair-WSLGUI function" {
            Get-Command Repair-WSLGUI -ErrorAction SilentlyContinue | Should -Not -BeNullOrEmpty
        }
    }
    
    Context "Environment Detection" {
        It "Should detect current environment" {
            $status = Get-WSLGUIStatus
            $status | Should -Not -BeNullOrEmpty
            $status.Environment | Should -BeIn @('Windows', 'WSL', 'Linux')
        }
        
        It "Should have valid IsWSL property" {
            $status = Get-WSLGUIStatus
            $status.IsWSL | Should -BeOfType [bool]
        }
        
        It "Should have valid IsLinux property" {
            $status = Get-WSLGUIStatus
            $status.IsLinux | Should -BeOfType [bool]
        }
        
        It "Should detect Windows correctly" {
            $status = Get-WSLGUIStatus
            if ($status.Environment -eq 'Windows') {
                $status.IsWSL | Should -Be $false
                $status.IsLinux | Should -Be $false
            }
        }
        
        It "Should detect WSL correctly" {
            $status = Get-WSLGUIStatus
            if ($status.Environment -eq 'WSL') {
                $status.IsWSL | Should -Be $true
                $status.IsLinux | Should -Be $true
            }
        }
    }
    
    Context "GUI Capabilities" {
        It "Should return GUICapabilities object" {
            $status = Get-WSLGUIStatus
            $status.Capabilities | Should -Not -BeNullOrEmpty
        }
        
        It "Should have HasDisplay property" {
            $status = Get-WSLGUIStatus
            $status.Capabilities.Keys | Should -Contain 'HasDisplay'
        }
        
        It "Should have HasX11 property" {
            $status = Get-WSLGUIStatus
            $status.Capabilities.Keys | Should -Contain 'HasX11'
        }
        
        It "Should have HasWayland property" {
            $status = Get-WSLGUIStatus
            $status.Capabilities.Keys | Should -Contain 'HasWayland'
        }
        
        It "Should have HasWSLg property" {
            $status = Get-WSLGUIStatus
            $status.Capabilities.Keys | Should -Contain 'HasWSLg'
        }
        
        It "Should have RecommendedGUI property" {
            $status = Get-WSLGUIStatus
            $status.Capabilities.Keys | Should -Contain 'RecommendedGUI'
        }
        
        It "Should recommend valid GUI type" {
            $status = Get-WSLGUIStatus
            $status.RecommendedGUI | Should -BeIn @('Desktop', 'Web', 'None')
        }
        
        It "Should always mark GUI ready on Windows" {
            $status = Get-WSLGUIStatus
            if ($status.Environment -eq 'Windows') {
                $status.GUIReady | Should -Be $true
                $status.RecommendedGUI | Should -Be 'Desktop'
            }
        }
    }
    
    Context "GUI Status" {
        It "Should return status object" {
            $status = Get-WSLGUIStatus
            $status | Should -Not -BeNullOrEmpty
        }
        
        It "Should have GUIReady property" {
            $status = Get-WSLGUIStatus
            $status.Keys | Should -Contain 'GUIReady'
            $status.GUIReady | Should -BeOfType [bool]
        }
        
        It "Should have Environment property" {
            $status = Get-WSLGUIStatus
            $status.Keys | Should -Contain 'Environment'
            $status.Environment | Should -Not -BeNullOrEmpty
        }
        
        It "Should have RecommendedGUI property" {
            $status = Get-WSLGUIStatus
            $status.Keys | Should -Contain 'RecommendedGUI'
            $status.RecommendedGUI | Should -Not -BeNullOrEmpty
        }
    }
    
    Context "Test-WSLGUICompatibility Function" {
        It "Should execute without errors" {
            { Test-WSLGUICompatibility -ErrorAction Stop } | Should -Not -Throw
        }
        
        It "Should return a checker object" {
            $checker = Test-WSLGUICompatibility
            $checker | Should -Not -BeNullOrEmpty
        }
        
        It "Should support -Detailed parameter" {
            { Test-WSLGUICompatibility -Detailed } | Should -Not -Throw
        }
        
        It "Should return object with Environment property" {
            $checker = Test-WSLGUICompatibility
            $checker.Environment | Should -Not -BeNullOrEmpty
        }
        
        It "Should return object with GUICapabilities property" {
            $checker = Test-WSLGUICompatibility
            $checker.GUICapabilities | Should -Not -BeNullOrEmpty
        }
        
        It "Should return object with Issues property" {
            $checker = Test-WSLGUICompatibility
            $checker.Issues | Should -Not -BeNullOrEmpty
        }
        
        It "Should diagnose issues on Linux/WSL" {
            $checker = Test-WSLGUICompatibility
            if ($checker.IsLinux) {
                $checker.Issues | Should -BeOfType [System.Collections.ArrayList]
            }
        }
    }
    
    Context "Auto-Fix Capability" {
        It "Should support -AutoFix parameter" {
            { Test-WSLGUICompatibility -AutoFix } | Should -Not -Throw
        }
        
        It "Should return fixes array when AutoFix used" {
            $checker = Test-WSLGUICompatibility -AutoFix
            if ($checker.IsLinux) {
                $checker.Fixes | Should -BeOfType [System.Collections.ArrayList]
            }
        }
        
        It "Should not fix on Windows" {
            $checker = Test-WSLGUICompatibility -AutoFix
            if (-not $checker.IsLinux) {
                $checker.Fixes.Count | Should -Be 0
            }
        }
    }
    
    Context "Repair-WSLGUI Function" {
        It "Should execute without errors" {
            { Repair-WSLGUI -ErrorAction Stop } | Should -Not -Throw
        }
        
        It "Should return a checker object" {
            $result = Repair-WSLGUI
            $result | Should -Not -BeNullOrEmpty
        }
    }
    
    Context "Display Detection" {
        It "Should detect DISPLAY variable if set" {
            $originalDisplay = $env:DISPLAY
            
            try {
                $env:DISPLAY = "localhost:0.0"
                $status = Get-WSLGUIStatus
                
                if ($status.IsLinux) {
                    $status.Capabilities.DisplayVariable | Should -Be "localhost:0.0"
                }
            }
            finally {
                if ($originalDisplay) {
                    $env:DISPLAY = $originalDisplay
                }
                else {
                    Remove-Item Env:\DISPLAY -ErrorAction SilentlyContinue
                }
            }
        }
        
        It "Should detect absence of DISPLAY variable" {
            $originalDisplay = $env:DISPLAY
            
            try {
                Remove-Item Env:\DISPLAY -ErrorAction SilentlyContinue
                $status = Get-WSLGUIStatus
                
                if ($status.IsLinux) {
                    $status.Capabilities.DisplayVariable | Should -BeNullOrEmpty
                }
            }
            finally {
                if ($originalDisplay) {
                    $env:DISPLAY = $originalDisplay
                }
            }
        }
    }
    
    Context "WSLg Detection" {
        It "Should check for WSLg socket" {
            $status = Get-WSLGUIStatus
            
            if ($status.IsWSL) {
                # WSLg socket should be at /mnt/wslg/.X11-unix
                $wslgExists = Test-Path "/mnt/wslg/.X11-unix" -ErrorAction SilentlyContinue
                $status.Capabilities.HasWSLg | Should -Be $wslgExists
            }
        }
    }
    
    Context "Report Generation" {
        It "Should generate report" {
            $checker = Test-WSLGUICompatibility
            $report = $checker.GetReport()
            
            $report | Should -Not -BeNullOrEmpty
            $report.Keys | Should -Contain 'Environment'
            $report.Keys | Should -Contain 'GUICapabilities'
            $report.Keys | Should -Contain 'Issues'
            $report.Keys | Should -Contain 'Timestamp'
        }
        
        It "Should include timestamp in report" {
            $checker = Test-WSLGUICompatibility
            $report = $checker.GetReport()
            
            $report.Timestamp | Should -Not -BeNullOrEmpty
            { [DateTime]::Parse($report.Timestamp) } | Should -Not -Throw
        }
        
        It "Should serialize report to JSON" {
            $checker = Test-WSLGUICompatibility
            $report = $checker.GetReport()
            
            { $report | ConvertTo-Json -Depth 5 } | Should -Not -Throw
        }
    }
    
    Context "Cross-Platform Behavior" {
        It "Should handle Windows gracefully" {
            $status = Get-WSLGUIStatus
            
            if ($status.Environment -eq 'Windows') {
                $status.GUIReady | Should -Be $true
                $status.Capabilities.HasDisplay | Should -Be $true
                $status.RecommendedGUI | Should -Be 'Desktop'
            }
        }
        
        It "Should recommend Web GUI when no X11 available" {
            $status = Get-WSLGUIStatus
            
            if ($status.IsLinux) {
                if (-not $status.Capabilities.HasX11 -and -not $status.Capabilities.HasWayland -and -not $status.Capabilities.HasWSLg) {
                    $status.RecommendedGUI | Should -Be 'Web'
                }
            }
        }
        
        It "Should recommend Desktop GUI when X11/WSLg available" {
            $status = Get-WSLGUIStatus
            
            if ($status.Capabilities.HasX11 -or $status.Capabilities.HasWSLg -or $status.Capabilities.HasWayland) {
                $status.RecommendedGUI | Should -Be 'Desktop'
            }
        }
    }
}

AfterAll {
    # Cleanup
    Remove-Module WSLGUICompatibility -ErrorAction SilentlyContinue
}
