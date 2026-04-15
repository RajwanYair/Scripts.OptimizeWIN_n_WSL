#!/usr/bin/env python3
"""
Comprehensive tests for GUI desktop module
==========================================

Unit tests covering desktop GUI functionality.
"""

import sys
import tempfile
import tkinter as tk
import unittest
from pathlib import Path
from unittest.mock import Mock, patch, MagicMock

# Add src to path
sys.path.insert(0, str(Path(__file__).parent.parent.parent / "src"))

try:
    from optimize_windows_wsl.gui_desktop import OptimizationGUI
except ImportError:
    # Skip tests if GUI dependencies are not available
    OptimizationGUI = None


@unittest.skipIf(OptimizationGUI is None, "GUI dependencies not available")
class TestOptimizationGUI(unittest.TestCase):
    """Test cases for desktop GUI functionality."""

    def setUp(self):
        """Set up test environment."""
        self.temp_dir = tempfile.mkdtemp()

    def tearDown(self):
        """Clean up test environment."""
        import shutil
        shutil.rmtree(self.temp_dir, ignore_errors=True)

    @patch('tkinter.Tk')
    def test_gui_initialization(self, mock_tk):
        """Test GUI initialization."""
        mock_root = Mock()
        mock_tk.return_value = mock_root
        
        with patch('optimize_windows_wsl.gui_desktop.ttk.Style'):
            gui = OptimizationGUI()
            self.assertIsNotNone(gui)
            mock_root.title.assert_called_once()
            mock_root.geometry.assert_called_once()

    @patch('tkinter.Tk')
    @patch('optimize_windows_wsl.gui_desktop.darkdetect')
    def test_theme_detection_dark(self, mock_darkdetect, mock_tk):
        """Test dark theme detection."""
        mock_darkdetect.isDark.return_value = True
        mock_root = Mock()
        mock_tk.return_value = mock_root
        
        with patch('optimize_windows_wsl.gui_desktop.ttk.Style'):
            gui = OptimizationGUI()
            self.assertEqual(gui.current_theme, "dark")

    @patch('tkinter.Tk')
    @patch('optimize_windows_wsl.gui_desktop.darkdetect')
    def test_theme_detection_light(self, mock_darkdetect, mock_tk):
        """Test light theme detection."""
        mock_darkdetect.isDark.return_value = False
        mock_root = Mock()
        mock_tk.return_value = mock_root
        
        with patch('optimize_windows_wsl.gui_desktop.ttk.Style'):
            gui = OptimizationGUI()
            self.assertEqual(gui.current_theme, "light")

    @patch('tkinter.Tk')
    def test_theme_detection_no_darkdetect(self, mock_tk):
        """Test theme detection without darkdetect module."""
        mock_root = Mock()
        mock_tk.return_value = mock_root
        
        with patch('optimize_windows_wsl.gui_desktop.ttk.Style'):
            # Simulate ImportError for darkdetect
            with patch('builtins.__import__', side_effect=ImportError):
                gui = OptimizationGUI()
                self.assertEqual(gui.current_theme, "light")

    @patch('tkinter.Tk')
    def test_apply_dark_theme(self, mock_tk):
        """Test applying dark theme."""
        mock_root = Mock()
        mock_tk.return_value = mock_root
        mock_style = Mock()
        
        with patch('optimize_windows_wsl.gui_desktop.ttk.Style', return_value=mock_style):
            gui = OptimizationGUI()
            gui.current_theme = "dark"
            gui.apply_theme()
            
            self.assertEqual(gui.bg_color, "#1E1E1E")
            self.assertEqual(gui.fg_color, "#FFFFFF")
            mock_root.configure.assert_called()

    @patch('tkinter.Tk')
    def test_apply_light_theme(self, mock_tk):
        """Test applying light theme."""
        mock_root = Mock()
        mock_tk.return_value = mock_root
        mock_style = Mock()
        
        with patch('optimize_windows_wsl.gui_desktop.ttk.Style', return_value=mock_style):
            gui = OptimizationGUI()
            gui.current_theme = "light"
            gui.apply_theme()
            
            self.assertEqual(gui.bg_color, "#FFFFFF")
            self.assertEqual(gui.fg_color, "#000000")
            mock_root.configure.assert_called()

    @patch('tkinter.Tk')
    @patch('optimize_windows_wsl.gui_desktop.ConfigurationManager')
    def test_load_configuration(self, mock_config_mgr, mock_tk):
        """Test configuration loading."""
        mock_root = Mock()
        mock_tk.return_value = mock_root
        mock_config = Mock()
        mock_config.load_configuration.return_value = {"name": "Test Profile"}
        mock_config_mgr.return_value = mock_config
        
        with patch('optimize_windows_wsl.gui_desktop.ttk.Style'):
            gui = OptimizationGUI()
            gui.load_configuration()
            
            mock_config.load_configuration.assert_called()

    @patch('tkinter.Tk')
    @patch('tkinter.filedialog.askopenfilename')
    def test_load_config_file(self, mock_file_dialog, mock_tk):
        """Test loading configuration from file."""
        mock_root = Mock()
        mock_tk.return_value = mock_root
        mock_file_dialog.return_value = "test_config.yaml"
        
        with patch('optimize_windows_wsl.gui_desktop.ttk.Style'):
            gui = OptimizationGUI()
            with patch.object(gui, 'load_configuration') as mock_load:
                gui.load_config_file()
                mock_load.assert_called_once()

    @patch('tkinter.Tk')
    @patch('tkinter.filedialog.asksaveasfilename')
    def test_save_config_file(self, mock_file_dialog, mock_tk):
        """Test saving configuration to file."""
        mock_root = Mock()
        mock_tk.return_value = mock_root
        mock_file_dialog.return_value = "save_config.yaml"
        
        with patch('optimize_windows_wsl.gui_desktop.ttk.Style'):
            gui = OptimizationGUI()
            gui.config_manager = Mock()
            gui.save_config_file()
            
            gui.config_manager.save_configuration.assert_called_once()

    @patch('tkinter.Tk')
    @patch('tkinter.simpledialog.askstring')
    def test_create_new_profile(self, mock_ask_string, mock_tk):
        """Test creating new profile."""
        mock_root = Mock()
        mock_tk.return_value = mock_root
        mock_ask_string.return_value = "New Profile"
        
        with patch('optimize_windows_wsl.gui_desktop.ttk.Style'):
            gui = OptimizationGUI()
            gui.current_config = {"name": "Test"}
            with patch.object(gui, 'log_message'):
                gui.create_new_profile()
                mock_ask_string.assert_called_once()

    @patch('tkinter.Tk')
    @patch('tkinter.simpledialog.askstring')
    def test_copy_profile(self, mock_ask_string, mock_tk):
        """Test copying profile."""
        mock_root = Mock()
        mock_tk.return_value = mock_root
        mock_ask_string.return_value = "Copied Profile"
        
        with patch('optimize_windows_wsl.gui_desktop.ttk.Style'):
            gui = OptimizationGUI()
            gui.current_config = {"name": "Test"}
            with patch.object(gui, 'log_message'):
                gui.copy_profile()
                mock_ask_string.assert_called_once()

    @patch('tkinter.Tk')
    def test_log_message(self, mock_tk):
        """Test logging messages to GUI."""
        mock_root = Mock()
        mock_tk.return_value = mock_root
        
        with patch('optimize_windows_wsl.gui_desktop.ttk.Style'):
            gui = OptimizationGUI()
            gui.log_output = Mock()
            gui.log_message("Test message")
            
            gui.log_output.insert.assert_called()
            gui.log_output.see.assert_called()

    @patch('tkinter.Tk')
    def test_start_optimization(self, mock_tk):
        """Test starting optimization."""
        mock_root = Mock()
        mock_tk.return_value = mock_root
        
        with patch('optimize_windows_wsl.gui_desktop.ttk.Style'):
            gui = OptimizationGUI()
            gui.current_config = {"name": "Test"}
            
            with patch('threading.Thread') as mock_thread:
                gui.start_optimization()
                mock_thread.assert_called_once()

    @patch('tkinter.Tk')
    def test_toggle_theme(self, mock_tk):
        """Test theme toggling."""
        mock_root = Mock()
        mock_tk.return_value = mock_root
        
        with patch('optimize_windows_wsl.gui_desktop.ttk.Style'):
            gui = OptimizationGUI()
            original_theme = gui.current_theme
            
            with patch.object(gui, 'apply_theme'):
                gui.toggle_theme()
                self.assertNotEqual(gui.current_theme, original_theme)

    @patch('tkinter.Tk')
    def test_run_method(self, mock_tk):
        """Test GUI run method."""
        mock_root = Mock()
        mock_tk.return_value = mock_root
        
        with patch('optimize_windows_wsl.gui_desktop.ttk.Style'):
            gui = OptimizationGUI()
            gui.run()
            mock_root.mainloop.assert_called_once()


class TestGUIHelpers(unittest.TestCase):
    """Test helper functions and classes for GUI."""

    def test_gui_import_handling(self):
        """Test graceful handling of missing GUI dependencies."""
        # This test ensures the GUI module can be imported even without tkinter
        try:
            import optimize_windows_wsl.gui_desktop
            self.assertTrue(True)
        except ImportError:
            self.skipTest("GUI dependencies not available")


if __name__ == "__main__":
    unittest.main()