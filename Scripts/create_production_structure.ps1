# Production Structure Creation Script
# Organizes the Professional Windows & WSL Optimization Suite for production deployment

Write-Host "Creating production-ready directory structure..." -ForegroundColor Green

# Create subdirectories
$directories = @(
    'Documentation',
    'Legacy',
    'Tests',
    'Reports',
    'Config',
    'Scripts'
)

foreach ($dir in $directories) {
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        Write-Host "Created directory: $dir" -ForegroundColor Cyan
    }
}

Write-Host "Production structure ready!" -ForegroundColor Green