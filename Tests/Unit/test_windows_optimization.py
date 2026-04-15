"""
Unit tests for Windows Optimization module
"""

import platform
import tempfile
from pathlib import Path

import pytest

from optimize_windows_wsl.modules.windows_optimization import WindowsOptimization


class TestWindowsOptimization:
    """Test suite for Windows Optimization."""

    @pytest.fixture
    def config(self):
        """Fixture for test configuration."""
        return {
            "clean_cache": True,
            "optimize_services": False,
            "optimize_registry": False,
            "optimize_memory": True,
            "aggressive_cleanup": False,
            "safe_mode": True,
        }

    @pytest.fixture
    def win_opt(self, config):
        """Fixture for WindowsOptimization instance."""
        return WindowsOptimization(config, verbose=True)

    def test_initialization(self, win_opt):
        """Test WindowsOptimization initialization."""
        assert win_opt.config is not None
        assert win_opt.verbose is True
        assert isinstance(win_opt.results, list)

    def test_check_elevation(self, win_opt):
        """Test elevation check."""
        is_elevated = win_opt._check_elevation()
        assert isinstance(is_elevated, bool)

    def test_optimize_cache_non_windows(self, config):
        """Test cache optimization on non-Windows platform."""
        if platform.system() != "Windows":
            win_opt = WindowsOptimization(config)
            result = win_opt.optimize_cache()

            assert result["success"] is True
            assert result["space_reclaimed_mb"] == 0
            assert "Not applicable" in result["message"]

    @pytest.mark.skipif(platform.system() != "Windows", reason="Windows-only test")
    def test_optimize_cache_windows(self, win_opt):
        """Test cache optimization on Windows."""
        result = win_opt.optimize_cache(aggressive=False)

        assert "success" in result
        assert "space_reclaimed_mb" in result
        assert "files_removed" in result

    def test_get_cleanup_paths(self, win_opt):
        """Test getting cleanup paths."""
        paths = win_opt._get_cleanup_paths(
            aggressive=False,
            clean_user_profiles=False,
            clean_system_cache=True,
        )

        assert isinstance(paths, list)
        if platform.system() == "Windows":
            assert len(paths) > 0
            assert all("path" in p and "name" in p for p in paths)

    def test_clean_path_nonexistent(self, win_opt):
        """Test cleaning nonexistent path."""
        cleanup_info = {
            "path": "/nonexistent/path/that/does/not/exist",
            "name": "Test Path",
            "recursive": True,
            "skip_in_use": True,
        }

        result = win_opt._clean_path(cleanup_info)

        assert result["space_reclaimed_mb"] == 0
        assert result["files_removed"] == 0

    def test_clean_directory(self, win_opt):
        """Test cleaning a directory."""
        with tempfile.TemporaryDirectory() as tmpdir:
            # Create test files
            test_dir = Path(tmpdir) / "test_clean"
            test_dir.mkdir()

            for i in range(5):
                (test_dir / f"file_{i}.txt").write_text(f"test content {i}")

            result = win_opt._clean_directory(test_dir, recursive=True, skip_in_use=True)

            assert result["files_removed"] >= 0
            assert result["space_reclaimed_mb"] >= 0

    def test_optimize_memory(self, win_opt):
        """Test memory optimization."""
        result = win_opt.optimize_memory()

        assert "success" in result
        assert "message" in result
        assert "action" in result

    @pytest.mark.skipif(platform.system() != "Windows", reason="Windows-only test")
    def test_optimize_services_without_elevation(self, config):
        """Test service optimization without elevation."""
        win_opt = WindowsOptimization(config, verbose=True)

        if not win_opt.is_elevated:
            result = win_opt.optimize_services(safe_mode=True)

            assert result["success"] is False
            assert "elevation" in result["message"].lower()

    def test_get_results(self, win_opt):
        """Test getting results."""
        # Perform an operation
        win_opt.optimize_memory()

        results = win_opt.get_results()
        assert isinstance(results, list)
        assert len(results) > 0

    def test_get_summary(self, win_opt):
        """Test getting summary."""
        # Perform operations
        win_opt.optimize_memory()

        summary = win_opt.get_summary()

        assert "total_operations" in summary
        assert "platform" in summary
        assert summary["platform"] == platform.system()


if __name__ == "__main__":
    pytest.main([__file__, "-v"])
