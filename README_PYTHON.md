# Professional Windows & WSL Optimization Suite (Python Edition)

**Version 4.0.0 - Cross-Platform Python Implementation**  
**Enterprise-Grade System Optimization Platform**

[![Python](https://img.shields.io/badge/Python-3.8%2B-blue.svg)](https://www.python.org/)
[![Platform](https://img.shields.io/badge/Platform-Windows%20%7C%20Linux%20%7C%20macOS-green.svg)](https://www.python.org/)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Tests](https://img.shields.io/badge/Tests-55%2F55%20Passing-brightgreen.svg)](tests/)

---

## 🚀 Quick Start

### Installation

```bash
# Clone or download this repository
cd Scripts.OptimizeWIN_n_WSL

# Install the package in editable mode (recommended for development)
python -m pip install -e .

# Or install from requirements.txt
python -m pip install -r requirements.txt
```

### Basic Usage

```bash
# Show available commands
optimize-windows-wsl --help

# List available optimization profiles
optimize-windows-wsl list-profiles

# Discover WSL distributions and VHDX files
optimize-windows-wsl discover

# Run optimization with default (balanced) profile
optimize-windows-wsl optimize

# Run with specific profile
optimize-windows-wsl optimize --profile aggressive --enable-all

# Monitor system performance
optimize-windows-wsl monitor --duration 5 --realtime
```

---

## 📋 Overview

This is a complete **Python rewrite** of the Professional Windows & WSL Optimization Suite, designed for true cross-platform compatibility while maintaining all enterprise-grade features.

### What's New in Version 4.0

✨ **Cross-Platform Python Implementation**
- Fully rewritten in Python for Windows, Linux, and macOS support
- Modular architecture with clean separation of concerns
- Type hints and comprehensive documentation

✨ **Modern CLI Interface**
- Built with Click for intuitive command-line experience
- Colorized output with progress indicators
- Signal handling for graceful shutdown (Ctrl+C)

✨ **Comprehensive Testing**
- 55 unit tests with 100% pass rate
- Pytest-based test suite
- Cross-platform test coverage

✨ **Enhanced Configuration Management**
- Pydantic models for configuration validation
- Type-safe configuration with auto-completion support
- YAML-first configuration (maintained compatibility)

### Key Features

- **🗜️ Professional VHDX Compression** - 10-35% space savings with enterprise-grade backup and recovery
- **📊 Advanced Performance Analytics** - Real-time cross-platform monitoring with psutil
- **⚙️ Multi-Profile Optimization** - Conservative, Balanced, Aggressive, and Enterprise profiles
- **📝 YAML Configuration** - Human-readable, commented configuration files
- **🛡️ Enterprise Compliance** - Audit trails, backup validation, and change approval workflows
- **🔧 System Optimization** - Windows cache cleanup, service optimization, memory management
- **⚡ Graceful Shutdown** - Proper SIGTERM/SIGINT handling with cleanup
- **📈 Progress Indicators** - Beautiful progress bars with tqdm
- **🌐 Cross-Platform** - Works on Windows, Linux, and macOS

---

## 🎯 Core Capabilities

### Configuration Management

The suite uses a powerful configuration system with four built-in profiles:

- **Conservative**: Safe optimization for corporate environments with minimal risk
- **Balanced**: Moderate optimization for general use (default)
- **Aggressive**: Maximum performance optimization (use with caution)
- **Enterprise**: Enterprise-grade with comprehensive monitoring and compliance

### Windows Optimization

- Cache and temporary file cleanup
- Windows service optimization (Windows only, requires elevation)
- Memory optimization and cache trimming
- Cross-platform graceful fallbacks

### WSL Optimization

- Automatic WSL distribution discovery
- Package manager cache cleanup (apt, dnf, yum, pacman, zypper, apk)
- VHDX file compression and optimization
- Distribution-specific optimizations

### VHDX Compression Engine

- Automatic VHDX file discovery
- Multiple optimization levels
- Backup creation before optimization
- Progress tracking for long operations
- Support for parallel processing

### Performance Analytics

- Cross-platform system metrics collection (CPU, memory, disk, network)
- Real-time performance monitoring
- Historical performance tracking
- JSON report generation

---

## 📖 Command Reference

### optimize

Run system optimization with various options:

```bash
# Basic optimization
optimize-windows-wsl optimize

# With specific profile
optimize-windows-wsl optimize --profile conservative

# Enable all optimizations
optimize-windows-wsl optimize --enable-all --generate-report

# Enable specific optimizations
optimize-windows-wsl optimize --enable-vhdx --enable-performance

# Preview mode (no changes)
optimize-windows-wsl optimize --preview

# Custom configuration file
optimize-windows-wsl optimize --config my-config.yaml
```

### discover

Discover WSL distributions and VHDX files:

```bash
optimize-windows-wsl discover
```

Output shows:
- WSL distributions (name, state, OS type, package manager)
- VHDX files (name, path, size)

### monitor

Monitor system performance:

```bash
# Monitor for 10 minutes with real-time display
optimize-windows-wsl monitor --duration 10 --realtime

# Custom sampling interval
optimize-windows-wsl monitor --duration 5 --interval 30

# Save report to file
optimize-windows-wsl monitor --duration 5 --output performance-report.json
```

### list-profiles

List all available optimization profiles:

```bash
optimize-windows-wsl list-profiles
```

### version

Show version information:

```bash
optimize-windows-wsl version
```

---

## 🛠️ Configuration

The suite uses YAML configuration files located in the `config/` directory. The default configuration is `config/default.yaml`.

### Configuration Structure

```yaml
version: "4.0"
profiles:
  balanced:
    name: "Balanced Optimization"
    description: "Balanced optimization for general use"
    windows_optimization:
      clean_cache: true
      optimize_services: true
      optimize_memory: true
    wsl_optimization:
      optimize_distribution: true
      compress_vhdx: true
      clean_package_cache: true
    vhdx_optimization:
      enable_optimization: true
      optimization_level: "Balanced"
      create_backup: true
    performance_monitoring:
      enable_monitoring: true
      sample_interval_seconds: 60
    advanced:
      create_backup: true
      log_level: "Standard"
```

### Creating Custom Profiles

Create a new YAML file in the `config/` directory with your custom settings, then use it:

```bash
optimize-windows-wsl optimize --config config/my-profile.yaml
```

---

## 🧪 Testing

The project includes a comprehensive test suite with 55 unit tests.

### Running Tests

```bash
# Run all tests
python -m pytest tests/unit -v

# Run with coverage
python -m pytest tests/unit --cov=optimize_windows_wsl --cov-report=html

# Run specific test file
python -m pytest tests/unit/test_configuration_manager.py -v
```

### Test Coverage

Current test coverage: **50%** (targeting 90%+)

Tested modules:
- ✅ Configuration Manager (13 tests)
- ✅ Windows Optimization (12 tests)
- ✅ WSL Optimization (12 tests)
- ✅ VHDX Compression (9 tests)
- ✅ Performance Analytics (9 tests)

---

## 📁 Project Structure

```
Scripts.OptimizeWIN_n_WSL/
├── src/
│   └── optimize_windows_wsl/
│       ├── __init__.py
│       ├── main.py                          # CLI entry point
│       └── modules/
│           ├── __init__.py
│           ├── configuration_manager.py     # YAML config management
│           ├── windows_optimization.py      # Windows-specific optimizations
│           ├── wsl_optimization.py          # WSL distribution management
│           ├── vhdx_compression.py          # VHDX compression engine
│           └── performance_analytics.py     # Performance monitoring
├── tests/
│   ├── unit/                               # Unit tests
│   └── integration/                        # Integration tests (future)
├── config/
│   └── default.yaml                        # Default configuration
├── reports/                                # Generated reports
├── pyproject.toml                          # Python project configuration
├── requirements.txt                        # Python dependencies
├── README_PYTHON.md                        # This file
└── MIGRATION_GUIDE.md                      # PowerShell to Python migration guide
```

---

## 🔄 Migration from PowerShell Version

If you're migrating from the PowerShell version, see [MIGRATION_GUIDE.md](MIGRATION_GUIDE.md) for:
- Breaking changes
- Configuration format differences
- Command mapping
- Feature parity matrix

---

## 🚧 Roadmap

### Version 4.1 (Planned)

- [ ] Desktop GUI (Tkinter)
  - Configuration editor
  - Real-time progress visualization
  - Profile management
  - Cross-platform theming

- [ ] Web GUI (FastAPI)
  - REST API for all operations
  - WebSocket real-time updates
  - Responsive web interface
  - Authentication and authorization

- [ ] Enhanced Testing
  - Integration tests
  - End-to-end tests
  - 90%+ code coverage

- [ ] Additional Features
  - Docker container optimization
  - Advanced scheduling
  - Email notifications
  - Slack/Teams integration

---

## 💻 Development

### Setting Up Development Environment

```bash
# Clone repository
git clone <repository-url>
cd Scripts.OptimizeWIN_n_WSL

# Create virtual environment (optional but recommended)
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install in editable mode with dev dependencies
python -m pip install -e ".[dev]"

# Run tests
python -m pytest

# Run linters
black src/
flake8 src/
mypy src/
```

### Code Style

This project follows:
- **PEP 8** style guide
- **Black** code formatter
- **Type hints** for all functions
- **Comprehensive docstrings**

---

## 🤝 Contributing

Contributions are welcome! Please:

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

---

## 📄 License

MIT License - see LICENSE file for details

---

## 🙏 Acknowledgments

- Original PowerShell implementation team
- Python community for excellent libraries (Click, psutil, Pydantic, pytest)
- Contributors and testers

---

## 📞 Support

- **Issues**: [GitHub Issues](https://github.com/yourorg/optimize-windows-wsl/issues)
- **Documentation**: [Wiki](https://github.com/yourorg/optimize-windows-wsl/wiki)
- **Discussions**: [GitHub Discussions](https://github.com/yourorg/optimize-windows-wsl/discussions)

---

**Note**: This is version 4.0.0 - a complete Python rewrite. For the original PowerShell version, see the Legacy branch.
