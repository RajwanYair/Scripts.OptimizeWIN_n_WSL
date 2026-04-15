# Quick Start Guide - Version 4.1.0

**Professional Windows & WSL Optimization Suite**  
**Last Updated**: October 29, 2025

---

## Installation

```bash
# Install package with GUI support
cd "path\to\Scripts.OptimizeWIN_n_WSL"
python -m pip install -e ".[gui]"
```

---

## Command Reference

### CLI Commands

```bash
# Get help
optimize-windows-wsl --help

# List available profiles
optimize-windows-wsl list-profiles

# Discover WSL distributions and VHDX files
optimize-windows-wsl discover

# Run optimization with default (balanced) profile
optimize-windows-wsl optimize

# Run optimization with specific profile
optimize-windows-wsl optimize --profile aggressive

# Monitor system performance
optimize-windows-wsl monitor --duration 60

# Check version
optimize-windows-wsl version
```

### Desktop GUI

```bash
# Launch desktop GUI
optimize-gui

# Or directly
python -m optimize_windows_wsl.gui_desktop
```

**Features**:
- Configuration editor (all 4 profiles)
- Light/dark theme (auto-detect or manual toggle)
- Real-time operations (Discover, Optimize, Monitor)
- Progress tracking
- Log output

**Menu Bar**:
- **File**: Load/Save configuration
- **Profile**: Create, copy, switch profiles
- **View**: Toggle theme, clear log
- **Help**: Documentation, about

### Web GUI

```bash
# Launch web GUI (opens browser automatically)
optimize-web

# Or directly
python -m optimize_windows_wsl.gui_web

# Custom host/port
python -m optimize_windows_wsl.gui_web --host 0.0.0.0 --port 8888
```

**Access**: http://localhost:8080

**API Endpoints**:
```
GET  /                      - Main page
GET  /api/status            - Application status
GET  /api/profiles          - List profiles
GET  /api/config/{profile}  - Get profile config
POST /api/config/{profile}  - Update profile
POST /api/optimize          - Start optimization
GET  /api/discover          - Discover WSL/VHDX
WS   /ws                    - WebSocket updates
```

---

## Configuration Profiles

### Conservative
- Safe for corporate environments
- Minimal risk
- Basic cache cleanup only

### Balanced (Default)
- Recommended for general use
- Moderate optimization
- Cache + service optimization

### Aggressive
- Maximum performance
- Advanced users only
- All optimizations enabled

### Enterprise
- Enterprise-grade features
- Full auditing
- Compliance reporting

---

## Testing

```bash
# Run all tests
python -m pytest tests/unit -v

# Run with coverage
python -m pytest tests/unit -v --cov

# Run specific test file
python -m pytest tests/unit/test_ui_utils.py -v
```

**Test Results**:
- Total: 71 tests
- Pass Rate: 100%
- Duration: ~4 minutes

---

## Configuration File

**Location**: `config/default.yaml`

**Key Sections**:
```yaml
ui_display:
  ascii_only_mode: true    # Use ASCII characters only
  symbols: {...}            # Status symbols
  
gui:
  enable_desktop_gui: true
  enable_web_gui: true
  theme:
    mode: "system"          # system, light, dark
    
profiles:
  conservative: {...}
  balanced: {...}
  aggressive: {...}
  enterprise: {...}
```

**Edit Configuration**:
1. Using Desktop GUI: File → Load Configuration
2. Using Text Editor: Edit `config/default.yaml`
3. Using Web GUI: http://localhost:8080

---

## Common Tasks

### Create New Profile

**Desktop GUI**:
1. Profile menu → Create New Profile
2. Enter profile name
3. Configure settings in tabs
4. File → Save Configuration

**Manually**:
1. Edit `config/default.yaml`
2. Copy existing profile section
3. Rename and modify settings
4. Save file

### Copy Profile

**Desktop GUI**:
1. Select source profile
2. Profile menu → Copy Profile
3. Enter new profile name

### Switch Theme

**Desktop GUI**:
- View → Toggle Theme
- Or let it auto-detect system theme

**Web GUI**:
- Click "Toggle Theme" button (top right)

### Export Configuration

```bash
# Save current config
optimize-windows-wsl --config config/my-config.yaml optimize --dry-run
```

---

## Troubleshooting

### GUI Won't Launch

```bash
# Check dependencies
python -m pip install fastapi uvicorn darkdetect

# Reinstall package
python -m pip install -e ".[gui]" --force-reinstall
```

### Tests Failing

```bash
# Update pytest
python -m pip install pytest pytest-cov --upgrade

# Run with verbose output
python -m pytest tests/unit -v -s
```

### Configuration Errors

```bash
# Validate configuration
python -c "from optimize_windows_wsl.modules.configuration_manager import ConfigurationManager; cm = ConfigurationManager('config/default.yaml'); print('Valid' if cm.load_configuration('balanced') else 'Invalid')"
```

### Web GUI Connection Issues

```bash
# Check if port is available
netstat -ano | findstr :8080

# Use different port
optimize-web --port 8888
```

---

## File Locations

```
Scripts.OptimizeWIN_n_WSL/
├── config/
│   └── default.yaml              # Main configuration
├── src/optimize_windows_wsl/
│   ├── main.py                   # CLI entry point
│   ├── gui_desktop.py            # Desktop GUI
│   ├── gui_web.py                # Web GUI
│   └── modules/
│       ├── configuration_manager.py
│       ├── windows_optimization.py
│       ├── wsl_optimization.py
│       ├── vhdx_compression.py
│       ├── performance_analytics.py
│       └── ui_utils.py           # UI utilities
├── tests/unit/                   # Unit tests
├── Reports/                      # Generated reports
└── Legacy/                       # Old PowerShell code
    └── PowerShellModules/
```

---

## Quick Links

- **Full Documentation**: README_PYTHON.md
- **Migration Guide**: MIGRATION_GUIDE.md
- **Enhancement Summary**: V4.1_ENHANCEMENT_SUMMARY.md
- **Project Spec**: PROJECT_SPEC_PROMPT.md
- **Configuration**: config/default.yaml

---

## Support

### Get Help
```bash
optimize-windows-wsl --help
optimize-windows-wsl <command> --help
```

### Report Issues
- Check existing issues in project repository
- Include: Version, OS, Python version, error message
- Attach: config/default.yaml (if relevant)

### Feature Requests
- Desktop GUI: Help → About (includes version info)
- Web GUI: Footer (includes version info)

---

## Version Info

```bash
# Check version
optimize-windows-wsl version

# Python version
python --version

# Dependencies
python -m pip list | grep -E "fastapi|uvicorn|pydantic"
```

---

**Version**: 4.1.0  
**Status**: Production Ready  
**Date**: October 29, 2025  
**Support**: Full GUI + CLI support
