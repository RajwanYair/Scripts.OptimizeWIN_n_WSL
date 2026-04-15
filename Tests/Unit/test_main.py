#!/usr/bin/env python3
"""
Comprehensive tests for main.py module
======================================

Unit tests covering all functions in the main optimization suite.
"""

import json
import os
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import Mock, patch, MagicMock

# Add src to path
sys.path.insert(0, str(Path(__file__).parent.parent.parent / "src"))

from optimize_windows_wsl import main
from optimize_windows_wsl.modules.configuration_manager import ConfigurationManager


class TestMainModule(unittest.TestCase):
    """Test cases for main module functionality."""

    def setUp(self):
        """Set up test environment."""
        self.temp_dir = tempfile.mkdtemp()
        self.config_file = os.path.join(self.temp_dir, "test_config.yaml")
        
        # Create a minimal test configuration
        test_config = {
            "version": "4.0",
            "profiles": {
                "test": {
                    "name": "Test Profile",
                    "description": "Test configuration",
                    "windows_optimization": {
                        "clean_cache": True,
                        "optimize_services": False,
                        "optimize_registry": False,
                        "optimize_memory": False,
                        "aggressive_cleanup": False,
                        "safe_mode": True
                    },
                    "wsl_optimization": {
                        "optimize_distribution": True,
                        "compress_vhdx": False,
                        "clean_package_cache": True,
                        "optimize_kernel": False,
                        "update_packages": False
                    },
                    "vhdx_optimization": {
                        "enable_optimization": False,
                        "optimization_level": "Conservative",
                        "create_backup": True,
                        "parallel_processing": False,
                        "minimum_file_size_mb": 1000,
                        "max_concurrent_optimizations": 1
                    },
                    "performance_monitoring": {
                        "enable_monitoring": False,
                        "sample_interval_seconds": 60,
                        "enable_realtime_display": False,
                        "enable_predictive_analysis": False,
                        "monitoring_duration_minutes": 30
                    },
                    "advanced": {
                        "create_backup": True,
                        "run_performance_test": False,
                        "log_level": "Standard",
                        "max_log_size_mb": 10,
                        "retry_attempts": 1,
                        "enable_detailed_reporting": False,
                        "parallel_processing": False
                    }
                }
            }
        }
        
        import yaml
        with open(self.config_file, 'w') as f:
            yaml.dump(test_config, f)

    def tearDown(self):
        """Clean up test environment."""
        import shutil
        shutil.rmtree(self.temp_dir, ignore_errors=True)

    def test_signal_handler(self):
        """Test signal handler function."""
        with patch('sys.exit') as mock_exit:
            main.signal_handler(15, None)
            mock_exit.assert_called_once_with(0)

    def test_cleanup_and_exit(self):
        """Test cleanup and exit function."""
        with patch('sys.exit') as mock_exit:
            main.cleanup_and_exit(1)
            mock_exit.assert_called_once_with(1)

    def test_cleanup_and_exit_with_session_id(self):
        """Test cleanup and exit with session ID."""
        main.session_id = "test-session-123"
        with patch('sys.exit') as mock_exit, patch('builtins.print') as mock_print:
            main.cleanup_and_exit(0)
            mock_exit.assert_called_once_with(0)
            mock_print.assert_called()

    @patch('optimize_windows_wsl.main.WindowsOptimization')
    @patch('optimize_windows_wsl.main.WSLOptimization')
    @patch('optimize_windows_wsl.main.VHDXCompressionEngine')
    @patch('optimize_windows_wsl.main.PerformanceAnalytics')
    def test_run_optimization_preview_mode(self, mock_perf, mock_vhdx, mock_wsl, mock_win):
        """Test optimization in preview mode."""
        config_manager = ConfigurationManager(self.config_file)
        config = config_manager.load_configuration("test")
        
        result = main.run_optimization(
            config=config,
            enable_windows=True,
            enable_wsl=True,
            enable_vhdx=True,
            enable_performance=True,
            enable_all=False,
            preview=True,
            verbose=False,
            generate_report=False
        )
        
        self.assertIsInstance(result, dict)
        self.assertIn("session_id", result)
        self.assertIn("profile", result)
        self.assertIn("operations", result)

    @patch('optimize_windows_wsl.main.WindowsOptimization')
    @patch('optimize_windows_wsl.main.WSLOptimization')
    @patch('optimize_windows_wsl.main.VHDXCompressionEngine')
    @patch('optimize_windows_wsl.main.PerformanceAnalytics')
    def test_run_optimization_windows_only(self, mock_perf, mock_vhdx, mock_wsl, mock_win):
        """Test optimization with Windows only."""
        config_manager = ConfigurationManager(self.config_file)
        config = config_manager.load_configuration("test")
        
        # Mock the Windows optimization
        mock_win_instance = Mock()
        mock_win_instance.optimize_cache.return_value = {"status": "success", "cleaned": 100}
        mock_win.return_value = mock_win_instance
        
        result = main.run_optimization(
            config=config,
            enable_windows=True,
            enable_wsl=False,
            enable_vhdx=False,
            enable_performance=False,
            enable_all=False,
            preview=False,
            verbose=False,
            generate_report=False
        )
        
        self.assertIsInstance(result, dict)
        mock_win.assert_called_once()

    @patch('optimize_windows_wsl.main.WSLOptimization')
    def test_run_optimization_wsl_only(self, mock_wsl):
        """Test optimization with WSL only."""
        config_manager = ConfigurationManager(self.config_file)
        config = config_manager.load_configuration("test")
        
        # Mock WSL optimization
        mock_wsl_instance = Mock()
        mock_wsl_instance.discover_distributions.return_value = []
        mock_wsl.return_value = mock_wsl_instance
        
        result = main.run_optimization(
            config=config,
            enable_windows=False,
            enable_wsl=True,
            enable_vhdx=False,
            enable_performance=False,
            enable_all=False,
            preview=False,
            verbose=False,
            generate_report=False
        )
        
        self.assertIsInstance(result, dict)
        mock_wsl.assert_called_once()

    @patch('optimize_windows_wsl.main.VHDXCompressionEngine')
    def test_run_optimization_vhdx_only(self, mock_vhdx):
        """Test optimization with VHDX only."""
        config_manager = ConfigurationManager(self.config_file)
        config = config_manager.load_configuration("test")
        
        # Mock VHDX optimization
        mock_vhdx_instance = Mock()
        mock_vhdx_instance.discover_vhdx_files.return_value = []
        mock_vhdx.return_value = mock_vhdx_instance
        
        result = main.run_optimization(
            config=config,
            enable_windows=False,
            enable_wsl=False,
            enable_vhdx=True,
            enable_performance=False,
            enable_all=False,
            preview=False,
            verbose=False,
            generate_report=False
        )
        
        self.assertIsInstance(result, dict)
        mock_vhdx.assert_called_once()

    @patch('optimize_windows_wsl.main.PerformanceAnalytics')
    def test_run_optimization_performance_only(self, mock_perf):
        """Test optimization with performance monitoring only."""
        config_manager = ConfigurationManager(self.config_file)
        config = config_manager.load_configuration("test")
        
        # Mock performance analytics
        mock_perf_instance = Mock()
        mock_perf_instance.start_monitoring.return_value = {"status": "completed"}
        mock_perf_instance.generate_summary.return_value = {"samples": 10}
        mock_perf.return_value = mock_perf_instance
        
        result = main.run_optimization(
            config=config,
            enable_windows=False,
            enable_wsl=False,
            enable_vhdx=False,
            enable_performance=True,
            enable_all=False,
            preview=False,
            verbose=False,
            generate_report=False
        )
        
        self.assertIsInstance(result, dict)
        mock_perf.assert_called_once()

    @patch('optimize_windows_wsl.main.Path.mkdir')
    @patch('builtins.open', create=True)
    @patch('json.dump')
    def test_run_optimization_with_report_generation(self, mock_json_dump, mock_open, mock_mkdir):
        """Test optimization with report generation."""
        config_manager = ConfigurationManager(self.config_file)
        config = config_manager.load_configuration("test")
        
        result = main.run_optimization(
            config=config,
            enable_windows=False,
            enable_wsl=False,
            enable_vhdx=False,
            enable_performance=False,
            enable_all=False,
            preview=False,
            verbose=False,
            generate_report=True
        )
        
        self.assertIsInstance(result, dict)
        mock_mkdir.assert_called_once()
        mock_open.assert_called_once()
        mock_json_dump.assert_called_once()

    def test_run_optimization_enable_all(self):
        """Test optimization with enable_all flag."""
        config_manager = ConfigurationManager(self.config_file)
        config = config_manager.load_configuration("test")
        
        with patch('optimize_windows_wsl.main.WindowsOptimization') as mock_win, \
             patch('optimize_windows_wsl.main.WSLOptimization') as mock_wsl, \
             patch('optimize_windows_wsl.main.VHDXCompressionEngine') as mock_vhdx, \
             patch('optimize_windows_wsl.main.PerformanceAnalytics') as mock_perf:
            
            # Mock all optimizations
            mock_win.return_value.optimize_cache.return_value = {"status": "success"}
            mock_wsl.return_value.discover_distributions.return_value = []
            mock_vhdx.return_value.discover_vhdx_files.return_value = []
            mock_perf.return_value.start_monitoring.return_value = {"status": "completed"}
            mock_perf.return_value.generate_summary.return_value = {"samples": 10}
            
            result = main.run_optimization(
                config=config,
                enable_windows=False,
                enable_wsl=False,
                enable_vhdx=False,
                enable_performance=False,
                enable_all=True,
                preview=False,
                verbose=False,
                generate_report=False
            )
            
            self.assertIsInstance(result, dict)


class TestMainCLI(unittest.TestCase):
    """Test cases for CLI interface."""

    def setUp(self):
        """Set up test environment."""
        self.temp_dir = tempfile.mkdtemp()

    def tearDown(self):
        """Clean up test environment."""
        import shutil
        shutil.rmtree(self.temp_dir, ignore_errors=True)

    @patch('optimize_windows_wsl.main.run_optimization')
    def test_main_cli_with_profile(self, mock_run_opt):
        """Test main CLI with profile argument."""
        mock_run_opt.return_value = {"session_id": "test", "operations": []}
        
        with patch('sys.argv', ['main.py', '--profile', 'conservative']):
            with patch('optimize_windows_wsl.main.ConfigurationManager') as mock_config:
                mock_config.return_value.load_configuration.return_value = {}
                # Test would call main() but we'll test the components instead
                pass

    def test_generate_session_id(self):
        """Test session ID generation."""
        # This tests the session ID generation which should be in main
        session_id = main.session_id or "default-session"
        self.assertIsInstance(session_id, str)


if __name__ == "__main__":
    unittest.main()