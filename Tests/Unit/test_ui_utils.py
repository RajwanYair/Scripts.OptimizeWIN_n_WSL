#!/usr/bin/env python3
"""
Unit Tests for UI Utilities
============================

Tests for the ui_utils module.
"""

import pytest
from optimize_windows_wsl.modules import ui_utils


class TestUIConfig:
    """Test UIConfig class."""
    
    def test_default_initialization(self):
        """Test default UI config initialization."""
        config = ui_utils.UIConfig()
        assert config.ascii_only is True
        assert config.symbols['success'] == '[OK]'
        assert config.symbols['error'] == '[ERROR]'
        assert config.symbols['warning'] == '[WARN]'
    
    def test_custom_initialization(self):
        """Test custom UI config initialization."""
        custom_config = {
            'ui_display': {
                'ascii_only_mode': False,
                'symbols': {
                    'success': '[OK]',
                    'error': '[ERROR]'
                }
            }
        }
        config = ui_utils.UIConfig(custom_config)
        assert config.ascii_only is False
        assert config.symbols['success'] == '[OK]'
        assert config.symbols['error'] == '[ERROR]'
    
    def test_banner_settings(self):
        """Test banner configuration."""
        custom_config = {
            'ui_display': {
                'banner': {
                    'width': 80,
                    'title': 'Test Suite',
                    'subtitle': 'v1.0'
                }
            }
        }
        config = ui_utils.UIConfig(custom_config)
        assert config.banner_width == 80
        assert config.banner_title == 'Test Suite'
        assert config.banner_subtitle == 'v1.0'


class TestFormatFunctions:
    """Test formatting functions."""
    
    def setup_method(self):
        """Setup test environment."""
        ui_utils.initialize_ui_config({})
    
    def test_format_success(self):
        """Test success message formatting."""
        msg = ui_utils.format_success("Operation completed", colored=False)
        assert '[OK]' in msg
        assert 'Operation completed' in msg
    
    def test_format_error(self):
        """Test error message formatting."""
        msg = ui_utils.format_error("Operation failed", colored=False)
        assert '[ERROR]' in msg
        assert 'Operation failed' in msg
    
    def test_format_warning(self):
        """Test warning message formatting."""
        msg = ui_utils.format_warning("Proceed with caution", colored=False)
        assert '[WARN]' in msg
        assert 'Proceed with caution' in msg
    
    def test_format_info(self):
        """Test info message formatting."""
        msg = ui_utils.format_info("Starting process", colored=False)
        assert '[INFO]' in msg
        assert 'Starting process' in msg


class TestBannerGeneration:
    """Test banner generation."""
    
    def setup_method(self):
        """Setup test environment."""
        ui_utils.initialize_ui_config({})
    
    def test_print_banner(self):
        """Test banner generation."""
        banner = ui_utils.print_banner()
        assert isinstance(banner, str)
        assert len(banner) > 0
        assert '=' in banner  # Should contain separators
    
    def test_banner_width(self):
        """Test banner respects width setting."""
        custom_config = {
            'ui_display': {
                'banner': {'width': 50}
            }
        }
        ui_utils.initialize_ui_config(custom_config)
        banner = ui_utils.print_banner()
        lines = banner.split('\n')
        # First and last lines should be exactly width
        assert len(lines[0]) == 50


class TestHelperFunctions:
    """Test helper functions."""
    
    def test_create_section_header(self):
        """Test section header creation."""
        header = ui_utils.create_section_header("Test Section", width=50)
        assert isinstance(header, str)
        assert "Test Section" in header
        assert len(header) == 50
        assert '-' in header
    
    def test_create_progress_bar(self):
        """Test progress bar creation."""
        # 50% progress
        bar = ui_utils.create_progress_bar(50, 100, width=20)
        assert '[' in bar and ']' in bar
        assert '50%' in bar
        assert '#' in bar  # Should have filled portion
        assert '-' in bar  # Should have unfilled portion
    
    def test_create_progress_bar_zero_total(self):
        """Test progress bar with zero total."""
        bar = ui_utils.create_progress_bar(0, 0, width=20)
        assert '0%' in bar
    
    def test_create_table_header(self):
        """Test table header creation."""
        header = ui_utils.create_table_header(['Name', 'Value'], [20, 10])
        assert 'Name' in header
        assert 'Value' in header
        assert '|' in header
        assert '-' in header
    
    def test_create_table_row(self):
        """Test table row creation."""
        row = ui_utils.create_table_row(['Test', '123'], [20, 10])
        assert 'Test' in row
        assert '123' in row
        assert '|' in row


class TestGlobalUIConfig:
    """Test global UI config management."""
    
    def test_initialize_and_get(self):
        """Test initialization and retrieval of global config."""
        config_dict = {
            'ui_display': {
                'ascii_only_mode': True
            }
        }
        ui_utils.initialize_ui_config(config_dict)
        config = ui_utils.get_ui_config()
        assert config is not None
        assert config.ascii_only is True
    
    def test_get_uninitialized(self):
        """Test getting config when uninitialized."""
        # Reset global config
        ui_utils._ui_config = None
        config = ui_utils.get_ui_config()
        assert config is not None  # Should create default


if __name__ == "__main__":
    pytest.main([__file__, "-v"])
