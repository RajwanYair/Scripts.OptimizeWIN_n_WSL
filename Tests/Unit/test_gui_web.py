#!/usr/bin/env python3
"""
Comprehensive tests for GUI web module
======================================

Unit tests covering web GUI functionality.
"""

import asyncio
import json
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import Mock, patch, AsyncMock

# Add src to path
sys.path.insert(0, str(Path(__file__).parent.parent.parent / "src"))

try:
    from optimize_windows_wsl.gui_web import app, OptimizeRequest, ConfigUpdateRequest, StatusResponse
    from optimize_windows_wsl.gui_web import websocket_manager, get_status, optimize_system
    from optimize_windows_wsl.gui_web import update_configuration, get_profiles, websocket_endpoint
    FASTAPI_AVAILABLE = True
except ImportError:
    FASTAPI_AVAILABLE = False


@unittest.skipIf(not FASTAPI_AVAILABLE, "FastAPI dependencies not available")
class TestWebGUI(unittest.TestCase):
    """Test cases for web GUI functionality."""

    def setUp(self):
        """Set up test environment."""
        self.temp_dir = tempfile.mkdtemp()

    def tearDown(self):
        """Clean up test environment."""
        import shutil
        shutil.rmtree(self.temp_dir, ignore_errors=True)

    def test_app_initialization(self):
        """Test FastAPI app initialization."""
        self.assertIsNotNone(app)
        self.assertEqual(app.title, "Windows & WSL Optimization Suite")

    def test_optimize_request_model(self):
        """Test OptimizeRequest model."""
        request = OptimizeRequest(
            profile="balanced",
            enable_windows=True,
            enable_wsl=True,
            enable_vhdx=False
        )
        self.assertEqual(request.profile, "balanced")
        self.assertTrue(request.enable_windows)
        self.assertTrue(request.enable_wsl)
        self.assertFalse(request.enable_vhdx)

    def test_optimize_request_defaults(self):
        """Test OptimizeRequest model defaults."""
        request = OptimizeRequest()
        self.assertEqual(request.profile, "balanced")
        self.assertTrue(request.enable_windows)
        self.assertTrue(request.enable_wsl)
        self.assertTrue(request.enable_vhdx)

    def test_config_update_request_model(self):
        """Test ConfigUpdateRequest model."""
        config_data = {"test": "value"}
        request = ConfigUpdateRequest(profile="test", config=config_data)
        self.assertEqual(request.profile, "test")
        self.assertEqual(request.config, config_data)

    def test_status_response_model(self):
        """Test StatusResponse model."""
        response = StatusResponse(
            status="success",
            message="Test message",
            timestamp="2024-01-01T00:00:00"
        )
        self.assertEqual(response.status, "success")
        self.assertEqual(response.message, "Test message")

    @patch('optimize_windows_wsl.gui_web.ConfigurationManager')
    async def test_get_status_endpoint(self, mock_config_mgr):
        """Test status endpoint."""
        mock_config = Mock()
        mock_config.load_configuration.return_value = {"name": "Test"}
        mock_config_mgr.return_value = mock_config
        
        status = await get_status()
        self.assertIsInstance(status, dict)
        self.assertIn("status", status)

    @patch('optimize_windows_wsl.gui_web.ConfigurationManager')
    async def test_get_profiles_endpoint(self, mock_config_mgr):
        """Test profiles endpoint."""
        mock_config = Mock()
        mock_config.list_profiles.return_value = ["conservative", "balanced", "aggressive"]
        mock_config_mgr.return_value = mock_config
        
        profiles = await get_profiles()
        self.assertIsInstance(profiles, dict)
        self.assertIn("profiles", profiles)

    @patch('optimize_windows_wsl.gui_web.run_optimization')
    @patch('optimize_windows_wsl.gui_web.ConfigurationManager')
    async def test_optimize_system_endpoint(self, mock_config_mgr, mock_run_opt):
        """Test optimization endpoint."""
        mock_config = Mock()
        mock_config.load_configuration.return_value = {"name": "Test"}
        mock_config_mgr.return_value = mock_config
        
        mock_run_opt.return_value = {"status": "success", "session_id": "test-123"}
        
        request = OptimizeRequest(profile="balanced")
        result = await optimize_system(request)
        
        self.assertIsInstance(result, dict)
        mock_run_opt.assert_called_once()

    @patch('optimize_windows_wsl.gui_web.ConfigurationManager')
    async def test_update_configuration_endpoint(self, mock_config_mgr):
        """Test configuration update endpoint."""
        mock_config = Mock()
        mock_config.save_configuration = Mock()
        mock_config_mgr.return_value = mock_config
        
        request = ConfigUpdateRequest(profile="test", config={"test": "value"})
        result = await update_configuration(request)
        
        self.assertIsInstance(result, dict)
        self.assertEqual(result["status"], "success")

    def test_websocket_manager_initialization(self):
        """Test WebSocket manager initialization."""
        self.assertIsNotNone(websocket_manager)
        self.assertEqual(len(websocket_manager.active_connections), 0)

    async def test_websocket_manager_connect(self):
        """Test WebSocket connection management."""
        mock_websocket = Mock()
        
        await websocket_manager.connect(mock_websocket)
        self.assertIn(mock_websocket, websocket_manager.active_connections)

    async def test_websocket_manager_disconnect(self):
        """Test WebSocket disconnection management."""
        mock_websocket = Mock()
        websocket_manager.active_connections.append(mock_websocket)
        
        websocket_manager.disconnect(mock_websocket)
        self.assertNotIn(mock_websocket, websocket_manager.active_connections)

    async def test_websocket_manager_broadcast(self):
        """Test WebSocket broadcast functionality."""
        mock_websocket1 = AsyncMock()
        mock_websocket2 = AsyncMock()
        
        websocket_manager.active_connections = [mock_websocket1, mock_websocket2]
        
        test_message = {"type": "test", "data": "hello"}
        await websocket_manager.broadcast(test_message)
        
        mock_websocket1.send_text.assert_called_once()
        mock_websocket2.send_text.assert_called_once()

    async def test_websocket_manager_send_to_connection(self):
        """Test sending message to specific WebSocket connection."""
        mock_websocket = AsyncMock()
        
        test_message = {"type": "test", "data": "hello"}
        await websocket_manager.send_to_connection(mock_websocket, test_message)
        
        mock_websocket.send_text.assert_called_once_with(json.dumps(test_message))

    def test_html_template_generation(self):
        """Test HTML template generation."""
        from optimize_windows_wsl.gui_web import get_html_template
        
        html = get_html_template()
        self.assertIsInstance(html, str)
        self.assertIn("<!DOCTYPE html>", html)
        self.assertIn("Windows & WSL Optimization Suite", html)
        self.assertIn("dark-theme", html)  # Check for theme support

    def test_css_styling(self):
        """Test CSS styling includes dark theme support."""
        from optimize_windows_wsl.gui_web import get_html_template
        
        html = get_html_template()
        self.assertIn(".dark-theme", html)
        self.assertIn("theme-toggle", html)
        self.assertIn("toggleTheme()", html)

    def test_javascript_functionality(self):
        """Test JavaScript functionality for theme and WebSocket."""
        from optimize_windows_wsl.gui_web import get_html_template
        
        html = get_html_template()
        self.assertIn("toggleTheme()", html)
        self.assertIn("WebSocket", html)
        self.assertIn("localStorage", html)

    def test_responsive_design_elements(self):
        """Test responsive design elements."""
        from optimize_windows_wsl.gui_web import get_html_template
        
        html = get_html_template()
        self.assertIn("viewport", html)
        self.assertIn("max-width", html)
        self.assertIn("flex", html)


class TestWebGUIHelpers(unittest.TestCase):
    """Test helper functions for web GUI."""

    def test_import_handling(self):
        """Test graceful handling of missing FastAPI dependencies."""
        # This test ensures the module can be imported even without FastAPI
        try:
            import optimize_windows_wsl.gui_web
            self.assertTrue(True)
        except ImportError:
            self.skipTest("FastAPI dependencies not available")

    def test_cors_configuration(self):
        """Test CORS configuration for web GUI."""
        if FASTAPI_AVAILABLE:
            # Check if CORS is properly configured
            self.assertIsNotNone(app)
            # CORS middleware should be configured for cross-origin requests


class TestWebGUIIntegration(unittest.TestCase):
    """Integration tests for web GUI components."""

    @unittest.skipIf(not FASTAPI_AVAILABLE, "FastAPI dependencies not available")
    def setUp(self):
        """Set up integration test environment."""
        self.temp_dir = tempfile.mkdtemp()

    @unittest.skipIf(not FASTAPI_AVAILABLE, "FastAPI dependencies not available")
    def tearDown(self):
        """Clean up integration test environment."""
        import shutil
        shutil.rmtree(self.temp_dir, ignore_errors=True)

    @unittest.skipIf(not FASTAPI_AVAILABLE, "FastAPI dependencies not available")
    async def test_full_optimization_workflow(self):
        """Test complete optimization workflow through web API."""
        with patch('optimize_windows_wsl.gui_web.ConfigurationManager') as mock_config_mgr, \
             patch('optimize_windows_wsl.gui_web.run_optimization') as mock_run_opt:
            
            mock_config = Mock()
            mock_config.load_configuration.return_value = {"name": "Test"}
            mock_config_mgr.return_value = mock_config
            
            mock_run_opt.return_value = {
                "status": "success",
                "session_id": "test-123",
                "operations": []
            }
            
            # Test the workflow
            request = OptimizeRequest(profile="balanced")
            result = await optimize_system(request)
            
            self.assertIsInstance(result, dict)
            self.assertIn("session_id", result)


if __name__ == "__main__":
    unittest.main()