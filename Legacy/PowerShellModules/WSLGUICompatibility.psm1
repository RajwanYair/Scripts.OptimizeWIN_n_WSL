# WSLGUICompatibility.psm1
# WSL GUI Compatibility Detection and Auto-Fix Module
# Detects GUI capabilities and automatically fixes common issues

#Requires -Version 5.1

# Import required assemblies
Add-Type -AssemblyName System.Management

class WSLGUICompatibility {
    [string]$Environment
    [bool]$IsWSL
    [bool]$IsLinux
    [hashtable]$GUICapabilities
    [System.Collections.ArrayList]$Issues
    [System.Collections.ArrayList]$Fixes
    
    WSLGUICompatibility() {
        $this.Environment = ""
        $this.IsWSL = $false
        $this.IsLinux = $false
        $this.GUICapabilities = @{
            HasDisplay = $false
            HasX11 = $false
            HasWayland = $false
            HasWSLg = $false
            HasXServer = $false
            DisplayVariable = ""
            WaylandDisplay = ""
            RecommendedGUI = "None"
        }
        $this.Issues = [System.Collections.ArrayList]::new()
        $this.Fixes = [System.Collections.ArrayList]::new()
        
        $this.DetectEnvironment()
    }
    
    [void]DetectEnvironment() {
        # Detect if running in WSL
        if ($env:WSL_DISTRO_NAME) {
            $this.IsWSL = $true
            $this.Environment = "WSL"
            $this.IsLinux = $true
        }
        elseif (Test-Path "/proc/version") {
            $versionInfo = Get-Content "/proc/version" -ErrorAction SilentlyContinue
            if ($versionInfo -match "microsoft|WSL") {
                $this.IsWSL = $true
                $this.Environment = "WSL"
                $this.IsLinux = $true
            }
            elseif ($versionInfo) {
                $this.Environment = "Linux"
                $this.IsLinux = $true
            }
        }
        
        if (-not $this.IsLinux) {
            # Check for Unix platform using global PSVersionTable
            $platform = (Get-Variable -Name PSVersionTable -Scope Global -ValueOnly).Platform
            if ($platform -eq "Unix") {
                $this.Environment = "Linux"
                $this.IsLinux = $true
            }
        }
        
        if (-not $this.IsLinux) {
            $this.Environment = "Windows"
        }
    }
    
    [void]CheckGUICapabilities() {
        if (-not $this.IsLinux) {
            # Windows - GUI always available
            $this.GUICapabilities.HasDisplay = $true
            $this.GUICapabilities.RecommendedGUI = "Desktop"
            return
        }
        
        Write-Verbose "Checking GUI capabilities in $($this.Environment) environment..."
        
        # Check for DISPLAY variable
        if ($env:DISPLAY) {
            $this.GUICapabilities.DisplayVariable = $env:DISPLAY
            $this.GUICapabilities.HasDisplay = $true
            Write-Verbose "Found DISPLAY: $env:DISPLAY"
        }
        
        # Check for Wayland
        if ($env:WAYLAND_DISPLAY) {
            $this.GUICapabilities.WaylandDisplay = $env:WAYLAND_DISPLAY
            $this.GUICapabilities.HasWayland = $true
            Write-Verbose "Found Wayland: $env:WAYLAND_DISPLAY"
        }
        
        # Check for WSLg (Windows 11 WSL GUI support)
        if ($this.IsWSL) {
            $wslgSocket = "/mnt/wslg/.X11-unix"
            if (Test-Path $wslgSocket) {
                $this.GUICapabilities.HasWSLg = $true
                $this.GUICapabilities.HasX11 = $true
                Write-Verbose "WSLg detected"
            }
        }
        
        # Check for X11
        if ($this.GUICapabilities.HasDisplay) {
            # Try to verify X11 is actually working
            $xdpyinfoExists = Get-Command xdpyinfo -ErrorAction SilentlyContinue
            if ($xdpyinfoExists) {
                $xdpyinfoResult = & xdpyinfo 2>&1
                if ($LASTEXITCODE -eq 0) {
                    $this.GUICapabilities.HasX11 = $true
                    Write-Verbose "X11 is functional"
                }
                else {
                    Write-Verbose "X11 server not responding"
                }
            }
        }
        
        # Check for X server process
        $xServerProcesses = @("Xorg", "X", "VcXsrv", "XWin", "Xvfb")
        foreach ($proc in $xServerProcesses) {
            if (Get-Process -Name $proc -ErrorAction SilentlyContinue) {
                $this.GUICapabilities.HasXServer = $true
                Write-Verbose "X Server process found: $proc"
                break
            }
        }
        
        # Determine recommended GUI type
        if ($this.GUICapabilities.HasWSLg) {
            $this.GUICapabilities.RecommendedGUI = "Desktop"
        }
        elseif ($this.GUICapabilities.HasX11 -and $this.GUICapabilities.HasDisplay) {
            $this.GUICapabilities.RecommendedGUI = "Desktop"
        }
        elseif ($this.GUICapabilities.HasWayland) {
            $this.GUICapabilities.RecommendedGUI = "Desktop"
        }
        else {
            $this.GUICapabilities.RecommendedGUI = "Web"
        }
    }
    
    [void]DiagnoseIssues() {
        $this.Issues.Clear()
        
        if (-not $this.IsLinux) {
            return  # No issues on Windows
        }
        
        Write-Verbose "Diagnosing GUI issues..."
        
        # Issue: No DISPLAY variable set
        if (-not $this.GUICapabilities.HasDisplay -and -not $this.GUICapabilities.HasWayland) {
            $this.Issues.Add(@{
                Issue = "No DISPLAY or WAYLAND_DISPLAY environment variable set"
                Severity = "High"
                Impact = "GUI applications cannot start"
                AutoFixable = $true
            }) | Out-Null
        }
        
        # Issue: DISPLAY set but X11 not working
        if ($this.GUICapabilities.HasDisplay -and -not $this.GUICapabilities.HasX11) {
            $this.Issues.Add(@{
                Issue = "DISPLAY variable set but X11 server not responding"
                Severity = "High"
                Impact = "GUI applications will fail to start"
                AutoFixable = $true
            }) | Out-Null
        }
        
        # Issue: Required X11 packages missing
        $requiredPackages = @("x11-apps", "x11-utils")
        foreach ($pkg in $requiredPackages) {
            if (-not $this.IsPackageInstalled($pkg)) {
                $this.Issues.Add(@{
                    Issue = "Required package missing: $pkg"
                    Severity = "Medium"
                    Impact = "Some GUI functionality may not work"
                    AutoFixable = $true
                }) | Out-Null
            }
        }
        
        # Issue: No X server detected (WSL without WSLg)
        if ($this.IsWSL -and -not $this.GUICapabilities.HasWSLg -and -not $this.GUICapabilities.HasXServer) {
            $this.Issues.Add(@{
                Issue = "No X server detected (WSLg not available)"
                Severity = "High"
                Impact = "GUI applications cannot display"
                AutoFixable = $true
            }) | Out-Null
        }
    }
    
    [bool]IsPackageInstalled([string]$packageName) {
        # Check if package is installed (works for apt-based systems)
        $dpkgExists = Get-Command dpkg -ErrorAction SilentlyContinue
        if ($dpkgExists) {
            $result = & dpkg -l $packageName 2>&1
            return $LASTEXITCODE -eq 0
        }
        
        # Check for rpm-based systems
        $rpmExists = Get-Command rpm -ErrorAction SilentlyContinue
        if ($rpmExists) {
            $result = & rpm -q $packageName 2>&1
            return $LASTEXITCODE -eq 0
        }
        
        return $false
    }
    
    [System.Collections.ArrayList]AutoFix() {
        $this.Fixes.Clear()
        
        if (-not $this.IsLinux) {
            return $this.Fixes
        }
        
        Write-Host "`n🔧 Attempting to auto-fix GUI issues..." -ForegroundColor Cyan
        
        # Fix 1: Install X11 utilities if missing
        if (-not $this.IsPackageInstalled("x11-apps")) {
            Write-Host "  📦 Installing X11 utilities..." -ForegroundColor Yellow
            $result = $this.InstallPackage("x11-apps")
            if ($result) {
                $this.Fixes.Add(@{
                    Fix = "Installed x11-apps package"
                    Success = $true
                    Message = "X11 applications support installed"
                }) | Out-Null
                Write-Host "  ✅ X11 utilities installed" -ForegroundColor Green
            }
            else {
                $this.Fixes.Add(@{
                    Fix = "Install x11-apps package"
                    Success = $false
                    Message = "Failed to install - may require sudo access"
                }) | Out-Null
                Write-Host "  ⚠️  Failed to install X11 utilities" -ForegroundColor Yellow
            }
        }
        
        # Fix 2: Set DISPLAY variable if not set
        if (-not $this.GUICapabilities.HasDisplay -and -not $this.GUICapabilities.HasWSLg) {
            Write-Host "  🔧 Configuring DISPLAY variable..." -ForegroundColor Yellow
            
            # Try to detect Windows host IP for X server
            $displayValue = $this.DetectWindowsHostDisplay()
            
            if ($displayValue) {
                $env:DISPLAY = $displayValue
                $this.GUICapabilities.DisplayVariable = $displayValue
                $this.GUICapabilities.HasDisplay = $true
                
                # Add to profile for persistence
                $this.AddToProfile("export DISPLAY=$displayValue")
                
                $this.Fixes.Add(@{
                    Fix = "Set DISPLAY variable to $displayValue"
                    Success = $true
                    Message = "DISPLAY configured for X server on Windows host"
                }) | Out-Null
                Write-Host "  ✅ DISPLAY variable set to $displayValue" -ForegroundColor Green
            }
            else {
                $this.Fixes.Add(@{
                    Fix = "Set DISPLAY variable"
                    Success = $false
                    Message = "Could not auto-detect Windows host IP"
                }) | Out-Null
                Write-Host "  ⚠️  Could not auto-configure DISPLAY" -ForegroundColor Yellow
            }
        }
        
        # Fix 3: Provide instructions for X server on Windows
        if ($this.IsWSL -and -not $this.GUICapabilities.HasWSLg -and -not $this.GUICapabilities.HasXServer) {
            Write-Host "`n  📋 X Server not detected on Windows host" -ForegroundColor Yellow
            Write-Host "  " + ("─" * 70) -ForegroundColor Gray
            Write-Host "  Recommended solutions:" -ForegroundColor White
            Write-Host "  1. Update to Windows 11 for built-in WSLg support" -ForegroundColor Cyan
            Write-Host "  2. Install VcXsrv: https://sourceforge.net/projects/vcxsrv/" -ForegroundColor Cyan
            Write-Host "  3. Install Xming: https://sourceforge.net/projects/xming/" -ForegroundColor Cyan
            Write-Host "  4. Use X410 (paid): https://x410.dev/" -ForegroundColor Cyan
            Write-Host "  " + ("─" * 70) -ForegroundColor Gray
            
            $this.Fixes.Add(@{
                Fix = "X Server installation instructions provided"
                Success = $true
                Message = "User needs to install X server on Windows"
            }) | Out-Null
        }
        
        # Fix 4: Verify X11 connection
        if ($this.GUICapabilities.HasDisplay) {
            Write-Host "  🔍 Verifying X11 connection..." -ForegroundColor Yellow
            
            # Try to run a simple X11 test
            $xtestExists = Get-Command xset -ErrorAction SilentlyContinue
            if ($xtestExists) {
                $testResult = & xset q 2>&1
                if ($LASTEXITCODE -eq 0) {
                    $this.GUICapabilities.HasX11 = $true
                    $this.Fixes.Add(@{
                        Fix = "Verified X11 connection"
                        Success = $true
                        Message = "X11 is working correctly"
                    }) | Out-Null
                    Write-Host "  ✅ X11 connection verified" -ForegroundColor Green
                }
                else {
                    $this.Fixes.Add(@{
                        Fix = "Verify X11 connection"
                        Success = $false
                        Message = "X11 server not responding - check Windows X server is running"
                    }) | Out-Null
                    Write-Host "  ⚠️  X11 server not responding" -ForegroundColor Yellow
                }
            }
        }
        
        return $this.Fixes
    }
    
    [string]DetectWindowsHostDisplay() {
        if (-not $this.IsWSL) {
            return ""
        }
        
        # Method 1: Try /etc/resolv.conf (most reliable for WSL2)
        if (Test-Path "/etc/resolv.conf") {
            $nameserver = Get-Content "/etc/resolv.conf" | Where-Object { $_ -match "nameserver" } | Select-Object -First 1
            if ($nameserver -match "nameserver\s+(\d+\.\d+\.\d+\.\d+)") {
                $hostIP = $matches[1]
                return "${hostIP}:0.0"
            }
        }
        
        # Method 2: Try hostname resolution (for WSL1)
        $hostnameCmd = Get-Command hostname.exe -ErrorAction SilentlyContinue
        if ($hostnameCmd) {
            $hostname = & hostname.exe
            if ($hostname) {
                return "${hostname}:0.0"
            }
        }
        
        # Method 3: Try WSL_HOST environment variable
        if ($env:WSL_HOST) {
            return "${env:WSL_HOST}:0.0"
        }
        
        # Default fallback
        return "localhost:0.0"
    }
    
    [bool]InstallPackage([string]$packageName) {
        # Try apt-get (Debian/Ubuntu)
        $aptExists = Get-Command apt-get -ErrorAction SilentlyContinue
        if ($aptExists) {
            try {
                $result = & sudo apt-get install -y $packageName 2>&1
                return $LASTEXITCODE -eq 0
            }
            catch {
                return $false
            }
        }
        
        # Try yum (RedHat/CentOS)
        $yumExists = Get-Command yum -ErrorAction SilentlyContinue
        if ($yumExists) {
            try {
                $result = & sudo yum install -y $packageName 2>&1
                return $LASTEXITCODE -eq 0
            }
            catch {
                return $false
            }
        }
        
        return $false
    }
    
    [void]AddToProfile([string]$line) {
        $profileFiles = @("$env:HOME/.bashrc", "$env:HOME/.zshrc", "$env:HOME/.profile")
        
        foreach ($profileFile in $profileFiles) {
            if (Test-Path $profileFile) {
                $content = Get-Content $profileFile -Raw
                if ($content -notmatch [regex]::Escape($line)) {
                    Add-Content -Path $profileFile -Value "`n# Added by Windows & WSL Optimization Suite"
                    Add-Content -Path $profileFile -Value $line
                    Write-Verbose "Added to profile: $profileFile"
                }
            }
        }
    }
    
    [hashtable]GetReport() {
        return @{
            Environment = $this.Environment
            IsWSL = $this.IsWSL
            IsLinux = $this.IsLinux
            GUICapabilities = $this.GUICapabilities
            Issues = $this.Issues.ToArray()
            Fixes = $this.Fixes.ToArray()
            Timestamp = Get-Date -Format "o"
        }
    }
}

# Public Functions

function Test-WSLGUICompatibility {
    <#
    .SYNOPSIS
        Test GUI compatibility in current environment
    
    .DESCRIPTION
        Detects the current environment (Windows/WSL/Linux) and checks
        for GUI capabilities including X11, Wayland, and WSLg support
    
    .PARAMETER AutoFix
        Automatically attempt to fix detected issues
    
    .PARAMETER Detailed
        Show detailed diagnostic information
    
    .EXAMPLE
        Test-WSLGUICompatibility
    
    .EXAMPLE
        Test-WSLGUICompatibility -AutoFix -Detailed
    #>
    [CmdletBinding()]
    param(
        [switch]$AutoFix,
        [switch]$Detailed
    )
    
    Write-Host "`n" + ("=" * 80) -ForegroundColor Cyan
    Write-Host "WSL GUI COMPATIBILITY CHECK" -ForegroundColor Cyan
    Write-Host ("=" * 80) -ForegroundColor Cyan
    
    $checker = [WSLGUICompatibility]::new()
    
    Write-Host "Environment: $($checker.Environment)" -ForegroundColor White
    Write-Host "Is WSL: $($checker.IsWSL)" -ForegroundColor White
    Write-Host "Is Linux: $($checker.IsLinux)" -ForegroundColor White
    
    Write-Host "`n" + ("─" * 80) -ForegroundColor Gray
    Write-Host "GUI Capabilities:" -ForegroundColor Cyan
    
    $checker.CheckGUICapabilities()
    
    $capabilities = $checker.GUICapabilities
    
    Write-Host "  Display: $(if ($capabilities.HasDisplay) { '✅' } else { '❌' }) " -NoNewline
    if ($capabilities.DisplayVariable) {
        Write-Host "($($capabilities.DisplayVariable))" -ForegroundColor Gray
    }
    else {
        Write-Host ""
    }
    
    Write-Host "  X11: $(if ($capabilities.HasX11) { '✅' } else { '❌' })"
    Write-Host "  Wayland: $(if ($capabilities.HasWayland) { '✅' } else { '❌' })"
    Write-Host "  WSLg: $(if ($capabilities.HasWSLg) { '✅' } else { '❌' })"
    Write-Host "  X Server: $(if ($capabilities.HasXServer) { '✅' } else { '❌' })"
    
    Write-Host "`n  Recommended GUI: $($capabilities.RecommendedGUI)" -ForegroundColor $(
        if ($capabilities.RecommendedGUI -eq "Desktop") { "Green" } 
        elseif ($capabilities.RecommendedGUI -eq "Web") { "Yellow" }
        else { "Red" }
    )
    
    # Diagnose issues
    $checker.DiagnoseIssues()
    
    if ($checker.Issues.Count -gt 0) {
        Write-Host "`n" + ("─" * 80) -ForegroundColor Gray
        Write-Host "Issues Detected:" -ForegroundColor Yellow
        
        foreach ($issue in $checker.Issues) {
            $severityColor = switch ($issue.Severity) {
                "High" { "Red" }
                "Medium" { "Yellow" }
                "Low" { "White" }
                default { "Gray" }
            }
            
            Write-Host "  ⚠️  $($issue.Issue)" -ForegroundColor $severityColor
            Write-Host "      Impact: $($issue.Impact)" -ForegroundColor Gray
            Write-Host "      Auto-fixable: $(if ($issue.AutoFixable) { 'Yes' } else { 'No' })" -ForegroundColor Gray
        }
        
        # Auto-fix if requested
        if ($AutoFix) {
            $fixes = $checker.AutoFix()
            
            if ($fixes.Count -gt 0) {
                Write-Host "`n" + ("─" * 80) -ForegroundColor Gray
                Write-Host "Fixes Applied:" -ForegroundColor Green
                
                foreach ($fix in $fixes) {
                    $statusIcon = if ($fix.Success) { "✅" } else { "⚠️ " }
                    $statusColor = if ($fix.Success) { "Green" } else { "Yellow" }
                    
                    Write-Host "  $statusIcon $($fix.Fix)" -ForegroundColor $statusColor
                    Write-Host "      $($fix.Message)" -ForegroundColor Gray
                }
            }
        }
        else {
            Write-Host "`n  💡 Use -AutoFix parameter to automatically fix issues" -ForegroundColor Cyan
        }
    }
    else {
        Write-Host "`n✅ No issues detected - GUI is ready!" -ForegroundColor Green
    }
    
    if ($Detailed) {
        Write-Host "`n" + ("─" * 80) -ForegroundColor Gray
        Write-Host "Detailed Report:" -ForegroundColor Cyan
        $report = $checker.GetReport()
        $report | ConvertTo-Json -Depth 5 | Write-Host
    }
    
    Write-Host "`n" + ("=" * 80) -ForegroundColor Cyan
    
    return $checker
}

function Get-WSLGUIStatus {
    <#
    .SYNOPSIS
        Get quick status of GUI capabilities
    
    .DESCRIPTION
        Returns a simple status object indicating GUI readiness
    
    .EXAMPLE
        $status = Get-WSLGUIStatus
        if ($status.GUIReady) { Start-DesktopGUI } else { Start-WebGUI }
    #>
    [CmdletBinding()]
    param()
    
    $checker = [WSLGUICompatibility]::new()
    $checker.CheckGUICapabilities()
    
    $guiReady = $checker.GUICapabilities.HasX11 -or 
                $checker.GUICapabilities.HasWayland -or 
                $checker.GUICapabilities.HasWSLg -or
                (-not $checker.IsLinux)
    
    return @{
        GUIReady = $guiReady
        Environment = $checker.Environment
        RecommendedGUI = $checker.GUICapabilities.RecommendedGUI
        IsWSL = $checker.IsWSL
        IsLinux = $checker.IsLinux
        Capabilities = $checker.GUICapabilities
    }
}

function Repair-WSLGUI {
    <#
    .SYNOPSIS
        Attempt to repair GUI functionality
    
    .DESCRIPTION
        Runs comprehensive diagnostics and attempts to fix all detected issues
    
    .EXAMPLE
        Repair-WSLGUI
    #>
    [CmdletBinding()]
    param()
    
    Test-WSLGUICompatibility -AutoFix -Detailed
}

# Export module members
Export-ModuleMember -Function @(
    'Test-WSLGUICompatibility',
    'Get-WSLGUIStatus',
    'Repair-WSLGUI'
)
