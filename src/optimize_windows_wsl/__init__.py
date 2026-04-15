"""
Professional Windows & WSL Optimization Suite
==============================================

Cross-platform system optimization platform with enterprise-grade features.

Features:
---------
- Professional VHDX compression and optimization (10-35% space savings)
- Advanced performance monitoring and analytics  
- Multi-profile configuration management (Conservative, Balanced, Aggressive, Enterprise)
- YAML-based configuration
- Dual GUI support (Desktop Tkinter + Web FastAPI)
- Cross-platform compatibility (Windows, Linux, macOS)
- Enterprise compliance and audit features
- Professional backup and recovery mechanisms
- Graceful signal handling and cleanup

Version: 4.0.0
"""

__version__ = "4.0.0"
__author__ = "Professional Optimization Team"
__license__ = "MIT"

from optimize_windows_wsl.modules.configuration_manager import ConfigurationManager
from optimize_windows_wsl.modules.windows_optimization import WindowsOptimization
from optimize_windows_wsl.modules.wsl_optimization import WSLOptimization
from optimize_windows_wsl.modules.vhdx_compression import VHDXCompressionEngine
from optimize_windows_wsl.modules.performance_analytics import PerformanceAnalytics

__all__ = [
    "ConfigurationManager",
    "WindowsOptimization",
    "WSLOptimization",
    "VHDXCompressionEngine",
    "PerformanceAnalytics",
]
