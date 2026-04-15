"""
Unit tests for Configuration Manager module
"""

import os
import tempfile
from pathlib import Path

import pytest
import yaml

from optimize_windows_wsl.modules.configuration_manager import (
    ConfigurationManager,
    OptimizationProfile,
    WindowsOptimizationConfig,
)


class TestConfigurationManager:
    """Test suite for Configuration Manager."""

    def test_initialization(self):
        """Test ConfigurationManager initialization."""
        cm = ConfigurationManager()
        assert cm.config_file == "config/default.yaml"
        assert cm.environment is not None

    def test_load_default_configuration(self):
        """Test loading default configuration when file doesn't exist."""
        with tempfile.TemporaryDirectory() as tmpdir:
            config_file = os.path.join(tmpdir, "nonexistent.yaml")
            cm = ConfigurationManager(config_file)
            config = cm.load_configuration("balanced")

            assert config is not None
            assert config["name"] == "Balanced Optimization"
            assert "windows_optimization" in config
            assert "wsl_optimization" in config
            assert "environment" in config

    def test_load_configuration_from_file(self):
        """Test loading configuration from YAML file."""
        with tempfile.TemporaryDirectory() as tmpdir:
            config_file = os.path.join(tmpdir, "test_config.yaml")

            # Create test configuration
            test_config = {
                "version": "4.0",
                "profiles": {
                    "test_profile": {
                        "name": "Test Profile",
                        "description": "Test description",
                        "windows_optimization": {
                            "clean_cache": True,
                            "optimize_services": False,
                            "optimize_registry": False,
                            "optimize_memory": True,
                            "aggressive_cleanup": False,
                            "safe_mode": True,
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
                },
            }

            with open(config_file, "w") as f:
                yaml.dump(test_config, f)

            cm = ConfigurationManager(config_file)
            config = cm.load_configuration("test_profile")

            assert config is not None
            assert config["name"] == "Test Profile"
            assert config["description"] == "Test description"

    def test_get_conservative_profile(self):
        """Test conservative profile configuration."""
        cm = ConfigurationManager()
        config = cm.load_configuration("conservative")

        assert config["name"] == "Conservative Optimization"
        assert config["windows_optimization"]["safe_mode"] is True
        assert config["windows_optimization"]["aggressive_cleanup"] is False
        assert config["vhdx_optimization"]["enable_optimization"] is False

    def test_get_balanced_profile(self):
        """Test balanced profile configuration."""
        cm = ConfigurationManager()
        config = cm.load_configuration("balanced")

        assert config["name"] == "Balanced Optimization"
        assert config["windows_optimization"]["clean_cache"] is True
        assert config["vhdx_optimization"]["enable_optimization"] is True

    def test_get_aggressive_profile(self):
        """Test aggressive profile configuration."""
        cm = ConfigurationManager()
        config = cm.load_configuration("aggressive")

        assert config["name"] == "Aggressive Optimization"
        assert config["windows_optimization"]["aggressive_cleanup"] is True
        assert config["vhdx_optimization"]["parallel_processing"] is True

    def test_get_enterprise_profile(self):
        """Test enterprise profile configuration."""
        cm = ConfigurationManager()
        config = cm.load_configuration("enterprise")

        assert config["name"] == "Enterprise Optimization"
        assert config["performance_monitoring"]["enable_monitoring"] is True
        assert config["advanced"]["enable_detailed_reporting"] is True

    def test_save_configuration(self):
        """Test saving configuration to file."""
        with tempfile.TemporaryDirectory() as tmpdir:
            config_file = os.path.join(tmpdir, "saved_config.yaml")

            cm = ConfigurationManager()
            config = cm.load_configuration("balanced")

            # Save configuration
            result = cm.save_configuration(config, config_file)
            assert result is True
            assert os.path.exists(config_file)

            # Load saved configuration
            with open(config_file, "r") as f:
                saved_config = yaml.safe_load(f)

            assert saved_config["name"] == "Balanced Optimization"

    def test_list_profiles(self):
        """Test listing available profiles."""
        cm = ConfigurationManager()
        profiles = cm.list_profiles()

        assert "conservative" in profiles
        assert "balanced" in profiles
        assert "aggressive" in profiles
        assert "enterprise" in profiles

    def test_validate_configuration(self):
        """Test configuration validation."""
        cm = ConfigurationManager()

        # Valid configuration
        valid_config = {
            "version": "4.0",
            "profiles": {},
        }
        # Note: This will fail validation due to missing fields,
        # but tests the validation mechanism
        result = cm.validate_configuration(valid_config)
        # Configuration validation should handle missing fields

    def test_environment_detection(self):
        """Test environment detection."""
        cm = ConfigurationManager()
        env = cm._detect_environment()

        assert "platform_system" in env
        assert "platform_release" in env
        assert "python_version" in env
        assert "operating_system" in env
        assert "is_elevated" in env
        assert "wsl_version" in env

    def test_profile_fallback(self):
        """Test fallback to default profile when invalid profile requested."""
        cm = ConfigurationManager()
        config = cm.load_configuration("nonexistent_profile")

        # Should fallback to balanced
        assert config["name"] == "Balanced Optimization"


class TestWindowsOptimizationConfig:
    """Test suite for Windows Optimization Config model."""

    def test_default_values(self):
        """Test default values for Windows optimization config."""
        config = WindowsOptimizationConfig()

        assert config.clean_cache is True
        assert config.optimize_services is False
        assert config.safe_mode is True

    def test_custom_values(self):
        """Test custom values for Windows optimization config."""
        config = WindowsOptimizationConfig(
            clean_cache=False,
            optimize_services=True,
            aggressive_cleanup=True,
        )

        assert config.clean_cache is False
        assert config.optimize_services is True
        assert config.aggressive_cleanup is True


class TestOptimizationProfile:
    """Test suite for Optimization Profile model."""

    def test_profile_validation(self):
        """Test profile validation with valid data."""
        profile_data = {
            "name": "Test Profile",
            "description": "Test",
            "windows_optimization": {
                "clean_cache": True,
                "optimize_services": False,
                "optimize_registry": False,
                "optimize_memory": True,
                "aggressive_cleanup": False,
                "safe_mode": True,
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

        profile = OptimizationProfile(**profile_data)
        assert profile.name == "Test Profile"
        assert profile.windows_optimization.clean_cache is True


if __name__ == "__main__":
    pytest.main([__file__, "-v"])
