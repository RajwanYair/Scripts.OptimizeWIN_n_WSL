"""
Configuration Management Module
================================

Centralized YAML-based configuration management for the Windows & WSL Optimization Suite.

Features:
- YAML configuration file loading and validation
- Profile management (Conservative, Balanced, Aggressive, Enterprise)
- Environment detection and adaptation
- Settings validation and sanitization
- Corporate environment detection

Version: 4.0.0
"""

import os
import platform
import sys
from datetime import datetime
from pathlib import Path
from typing import Any, Dict, Optional

import yaml
from pydantic import BaseModel, Field, ValidationError, field_validator

# Import UI utilities for ASCII-only formatting
try:
    from . import ui_utils
except ImportError:
    # Fallback if running standalone
    import sys
    from pathlib import Path
    sys.path.insert(0, str(Path(__file__).parent))
    import ui_utils


class WindowsOptimizationConfig(BaseModel):
    """Windows optimization settings."""

    clean_cache: bool = True
    optimize_services: bool = False
    optimize_registry: bool = False
    optimize_memory: bool = True
    aggressive_cleanup: bool = False
    safe_mode: bool = True


class WSLOptimizationConfig(BaseModel):
    """WSL optimization settings."""

    optimize_distribution: bool = True
    compress_vhdx: bool = True
    clean_package_cache: bool = True
    optimize_kernel: bool = False
    update_packages: bool = False


class VHDXOptimizationConfig(BaseModel):
    """VHDX optimization settings."""

    enable_optimization: bool = True
    optimization_level: str = "Balanced"
    create_backup: bool = True
    parallel_processing: bool = False
    minimum_file_size_mb: int = 500
    max_concurrent_optimizations: int = 2

    @field_validator("optimization_level")
    @classmethod
    def validate_optimization_level(cls, v):
        """Validate optimization level."""
        valid_levels = ["Conservative", "Balanced", "Aggressive", "Enterprise"]
        if v not in valid_levels:
            raise ValueError(f"optimization_level must be one of {valid_levels}")
        return v


class PerformanceMonitoringConfig(BaseModel):
    """Performance monitoring settings."""

    enable_monitoring: bool = True
    sample_interval_seconds: int = 60
    enable_realtime_display: bool = True
    enable_predictive_analysis: bool = False
    monitoring_duration_minutes: int = 60


class AdvancedConfig(BaseModel):
    """Advanced settings."""

    create_backup: bool = True
    run_performance_test: bool = True
    log_level: str = "Standard"
    max_log_size_mb: int = 15
    retry_attempts: int = 3
    enable_detailed_reporting: bool = True
    parallel_processing: bool = False


class OptimizationProfile(BaseModel):
    """Optimization profile configuration."""

    name: str
    description: str
    windows_optimization: WindowsOptimizationConfig
    wsl_optimization: WSLOptimizationConfig
    vhdx_optimization: VHDXOptimizationConfig
    performance_monitoring: PerformanceMonitoringConfig
    advanced: AdvancedConfig


class EnvironmentInfo(BaseModel):
    """System environment information."""

    detected_environment: str = ""
    is_corporate_managed: bool = False
    is_elevated: bool = False
    python_version: str = ""
    operating_system: str = ""
    wsl_version: str = ""
    platform_system: str = ""
    platform_release: str = ""


class Configuration(BaseModel):
    """Main configuration model."""

    version: str = "4.0"
    last_updated: str = Field(default_factory=lambda: datetime.now().strftime("%Y-%m-%d"))
    profiles: Dict[str, OptimizationProfile] = {}
    environment: EnvironmentInfo = Field(default_factory=EnvironmentInfo)


class ConfigurationManager:
    """
    Configuration management class for loading, validating, and managing
    optimization configurations.
    """

    DEFAULT_CONFIG_FILE = "config/default.yaml"

    def __init__(self, config_file: Optional[str] = None):
        """
        Initialize configuration manager.

        Args:
            config_file: Path to configuration file (default: config/default.yaml)
        """
        self.config_file = config_file or self.DEFAULT_CONFIG_FILE
        self.config: Optional[Configuration] = None
        self.environment = self._detect_environment()

    def load_configuration(self, profile_name: str = "balanced") -> Dict[str, Any]:
        """
        Load configuration from YAML file.

        Args:
            profile_name: Name of the profile to load (default: balanced)

        Returns:
            Configuration dictionary for the specified profile

        Raises:
            FileNotFoundError: If configuration file doesn't exist
            ValidationError: If configuration is invalid
        """
        print(ui_utils.format_info(f"Loading optimization configuration from: {self.config_file}", colored=True))

        # Check if file exists
        config_path = Path(self.config_file)
        if not config_path.exists():
            print(ui_utils.format_warning(f"Configuration file not found: {self.config_file}", colored=True))
            print("   Using default configuration...")
            return self._get_default_configuration(profile_name)

        # Load YAML file
        try:
            with open(config_path, "r", encoding="utf-8") as f:
                config_data = yaml.safe_load(f)

            # Parse and validate configuration
            self.config = Configuration(**config_data)

            # Get requested profile
            profile_key = profile_name.lower()
            if profile_key not in self.config.profiles:
                print(ui_utils.format_warning(f"Profile '{profile_name}' not found. Available profiles:", colored=True))
                for key in self.config.profiles.keys():
                    print(f"      - {key}")
                print(f"   Using 'balanced' profile instead...")
                profile_key = "balanced"

            profile = self.config.profiles[profile_key]

            print(ui_utils.format_success("Configuration loaded successfully", colored=True))
            print(f"   Profile: {profile.name}")
            print(f"   Description: {profile.description}")

            return self._profile_to_dict(profile)

        except yaml.YAMLError as e:
            print(ui_utils.format_error(f"Error parsing YAML file: {e}", colored=True))
            print("   Using default configuration...")
            return self._get_default_configuration(profile_name)

        except ValidationError as e:
            print(f"[ERROR] Configuration validation error: {e}")
            print("   Using default configuration...")
            return self._get_default_configuration(profile_name)

        except Exception as e:
            print(f"[ERROR] Unexpected error loading configuration: {e}")
            print("   Using default configuration...")
            return self._get_default_configuration(profile_name)

    def _profile_to_dict(self, profile: OptimizationProfile) -> Dict[str, Any]:
        """Convert profile to dictionary."""
        return {
            "name": profile.name,
            "description": profile.description,
            "windows_optimization": profile.windows_optimization.model_dump(),
            "wsl_optimization": profile.wsl_optimization.model_dump(),
            "vhdx_optimization": profile.vhdx_optimization.model_dump(),
            "performance_monitoring": profile.performance_monitoring.model_dump(),
            "advanced": profile.advanced.model_dump(),
            "environment": self.environment,
        }

    def _get_default_configuration(self, profile_name: str) -> Dict[str, Any]:
        """Get default configuration if file loading fails."""
        defaults = {
            "conservative": self._get_conservative_profile(),
            "balanced": self._get_balanced_profile(),
            "aggressive": self._get_aggressive_profile(),
            "enterprise": self._get_enterprise_profile(),
        }

        profile_key = profile_name.lower()
        if profile_key not in defaults:
            profile_key = "balanced"

        config = defaults[profile_key]
        config["environment"] = self.environment
        return config

    def _get_conservative_profile(self) -> Dict[str, Any]:
        """Get conservative profile configuration."""
        return {
            "name": "Conservative Optimization",
            "description": "Safe optimization with minimal risk for corporate environments",
            "windows_optimization": {
                "clean_cache": True,
                "optimize_services": False,
                "optimize_registry": False,
                "optimize_memory": False,
                "aggressive_cleanup": False,
                "safe_mode": True,
            },
            "wsl_optimization": {
                "optimize_distribution": True,
                "compress_vhdx": False,
                "clean_package_cache": True,
                "optimize_kernel": False,
                "update_packages": False,
            },
            "vhdx_optimization": {
                "enable_optimization": False,
                "optimization_level": "Conservative",
                "create_backup": True,
                "parallel_processing": False,
                "minimum_file_size_mb": 1000,
                "max_concurrent_optimizations": 1,
            },
            "performance_monitoring": {
                "enable_monitoring": False,
                "sample_interval_seconds": 60,
                "enable_realtime_display": False,
                "enable_predictive_analysis": False,
                "monitoring_duration_minutes": 30,
            },
            "advanced": {
                "create_backup": True,
                "run_performance_test": False,
                "log_level": "Standard",
                "max_log_size_mb": 10,
                "retry_attempts": 1,
                "enable_detailed_reporting": False,
                "parallel_processing": False,
            },
        }

    def _get_balanced_profile(self) -> Dict[str, Any]:
        """Get balanced profile configuration."""
        return {
            "name": "Balanced Optimization",
            "description": "Balanced optimization for general use with moderate performance gains",
            "windows_optimization": {
                "clean_cache": True,
                "optimize_services": True,
                "optimize_registry": False,
                "optimize_memory": True,
                "aggressive_cleanup": False,
                "safe_mode": False,
            },
            "wsl_optimization": {
                "optimize_distribution": True,
                "compress_vhdx": True,
                "clean_package_cache": True,
                "optimize_kernel": False,
                "update_packages": False,
            },
            "vhdx_optimization": {
                "enable_optimization": True,
                "optimization_level": "Balanced",
                "create_backup": True,
                "parallel_processing": False,
                "minimum_file_size_mb": 500,
                "max_concurrent_optimizations": 2,
            },
            "performance_monitoring": {
                "enable_monitoring": True,
                "sample_interval_seconds": 60,
                "enable_realtime_display": True,
                "enable_predictive_analysis": False,
                "monitoring_duration_minutes": 60,
            },
            "advanced": {
                "create_backup": True,
                "run_performance_test": True,
                "log_level": "Standard",
                "max_log_size_mb": 15,
                "retry_attempts": 3,
                "enable_detailed_reporting": True,
                "parallel_processing": False,
            },
        }

    def _get_aggressive_profile(self) -> Dict[str, Any]:
        """Get aggressive profile configuration."""
        return {
            "name": "Aggressive Optimization",
            "description": "Maximum optimization for performance (use with caution)",
            "windows_optimization": {
                "clean_cache": True,
                "optimize_services": True,
                "optimize_registry": True,
                "optimize_memory": True,
                "aggressive_cleanup": True,
                "safe_mode": False,
            },
            "wsl_optimization": {
                "optimize_distribution": True,
                "compress_vhdx": True,
                "clean_package_cache": True,
                "optimize_kernel": True,
                "update_packages": True,
            },
            "vhdx_optimization": {
                "enable_optimization": True,
                "optimization_level": "Aggressive",
                "create_backup": True,
                "parallel_processing": True,
                "minimum_file_size_mb": 250,
                "max_concurrent_optimizations": 4,
            },
            "performance_monitoring": {
                "enable_monitoring": True,
                "sample_interval_seconds": 30,
                "enable_realtime_display": True,
                "enable_predictive_analysis": True,
                "monitoring_duration_minutes": 120,
            },
            "advanced": {
                "create_backup": True,
                "run_performance_test": True,
                "log_level": "Verbose",
                "max_log_size_mb": 25,
                "retry_attempts": 5,
                "enable_detailed_reporting": True,
                "parallel_processing": True,
            },
        }

    def _get_enterprise_profile(self) -> Dict[str, Any]:
        """Get enterprise profile configuration."""
        balanced = self._get_balanced_profile()
        balanced["name"] = "Enterprise Optimization"
        balanced[
            "description"
        ] = "Enterprise-grade optimization with comprehensive monitoring and compliance"
        balanced["performance_monitoring"]["enable_monitoring"] = True
        balanced["performance_monitoring"]["enable_predictive_analysis"] = True
        balanced["advanced"]["enable_detailed_reporting"] = True
        return balanced

    def _detect_environment(self) -> Dict[str, Any]:
        """Detect system environment information."""
        return {
            "platform_system": platform.system(),
            "platform_release": platform.release(),
            "platform_version": platform.version(),
            "python_version": sys.version.split()[0],
            "operating_system": f"{platform.system()} {platform.release()}",
            "is_elevated": self._is_elevated(),
            "is_corporate_managed": self._detect_corporate_environment(),
            "wsl_version": self._detect_wsl_version(),
        }

    def _is_elevated(self) -> bool:
        """Check if running with elevated privileges."""
        try:
            if platform.system() == "Windows":
                import ctypes

                return ctypes.windll.shell32.IsUserAnAdmin() != 0
            else:
                return os.geteuid() == 0
        except Exception:
            return False

    def _detect_corporate_environment(self) -> bool:
        """Detect if running in a corporate/managed environment."""
        try:
            if platform.system() == "Windows":
                # Check for domain membership
                import subprocess

                result = subprocess.run(
                    ["systeminfo"],
                    capture_output=True,
                    text=True,
                    timeout=10,
                )
                output = result.stdout.lower()
                return "domain:" in output and "workgroup" not in output
            return False
        except Exception:
            return False

    def _detect_wsl_version(self) -> str:
        """Detect WSL version if available."""
        try:
            if platform.system() == "Windows":
                import subprocess

                result = subprocess.run(
                    ["wsl", "--status"],
                    capture_output=True,
                    text=True,
                    timeout=5,
                )
                if result.returncode == 0:
                    output = result.stdout
                    if "WSL 2" in output or "version 2" in output.lower():
                        return "WSL2"
                    elif "WSL 1" in output or "version 1" in output.lower():
                        return "WSL1"
            return "Not Available"
        except Exception:
            return "Not Available"

    def save_configuration(
        self, config_data: Dict[str, Any], output_file: Optional[str] = None
    ) -> bool:
        """
        Save configuration to YAML file.

        Args:
            config_data: Configuration dictionary to save
            output_file: Output file path (default: same as loaded config)

        Returns:
            True if successful, False otherwise
        """
        try:
            output_path = Path(output_file or self.config_file)
            output_path.parent.mkdir(parents=True, exist_ok=True)

            with open(output_path, "w", encoding="utf-8") as f:
                yaml.dump(config_data, f, default_flow_style=False, sort_keys=False)

            print(ui_utils.format_success(f"Configuration saved to: {output_path}", colored=True))
            return True

        except Exception as e:
            print(ui_utils.format_error(f"Error saving configuration: {e}", colored=True))
            return False

    def list_profiles(self) -> list:
        """List all available profiles."""
        if self.config and self.config.profiles:
            return list(self.config.profiles.keys())
        return ["conservative", "balanced", "aggressive", "enterprise"]

    def validate_configuration(self, config_data: Dict[str, Any]) -> bool:
        """
        Validate configuration data.

        Args:
            config_data: Configuration dictionary to validate

        Returns:
            True if valid, False otherwise
        """
        try:
            Configuration(**config_data)
            return True
        except ValidationError as e:
            print(f"[ERROR] Configuration validation failed: {e}")
            return False
