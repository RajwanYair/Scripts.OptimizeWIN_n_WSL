"""
Unit tests for VHDX Compression Engine module
"""

import os
import platform
import tempfile
from pathlib import Path

import pytest

from optimize_windows_wsl.modules.vhdx_compression import VHDXCompressionEngine, VHDXFile


class TestVHDXFile:
    """Test suite for VHDXFile class."""

    def test_initialization(self):
        """Test VHDXFile initialization."""
        with tempfile.TemporaryDirectory() as tmpdir:
            vhdx_path = os.path.join(tmpdir, "test.vhdx")
            # Create a dummy file
            with open(vhdx_path, "wb") as f:
                f.write(b"0" * 1024 * 1024)  # 1 MB

            vhdx = VHDXFile(vhdx_path)
            assert vhdx.path == vhdx_path
            assert vhdx.name == "test.vhdx"
            assert vhdx.size_gb >= 0

    def test_nonexistent_file(self):
        """Test VHDXFile with nonexistent file."""
        vhdx = VHDXFile("/nonexistent/path/to/file.vhdx")
        assert vhdx.size_gb == 0.0


class TestVHDXCompressionEngine:
    """Test suite for VHDXCompressionEngine."""

    @pytest.fixture
    def config(self):
        """Fixture for test configuration."""
        return {
            "enable_optimization": True,
            "optimization_level": "Balanced",
            "create_backup": True,
            "parallel_processing": False,
            "minimum_file_size_mb": 1,
            "max_concurrent_optimizations": 1,
        }

    @pytest.fixture
    def vhdx_engine(self, config):
        """Fixture for VHDXCompressionEngine instance."""
        return VHDXCompressionEngine(config, verbose=True)

    def test_initialization(self, vhdx_engine):
        """Test VHDXCompressionEngine initialization."""
        assert vhdx_engine.config is not None
        assert vhdx_engine.verbose is True
        assert isinstance(vhdx_engine.vhdx_files, list)
        assert isinstance(vhdx_engine.results, list)

    def test_discover_vhdx_files_non_windows(self, vhdx_engine):
        """Test VHDX file discovery on non-Windows platform."""
        if platform.system() != "Windows":
            files = vhdx_engine.discover_vhdx_files()
            assert isinstance(files, list)
            assert len(files) == 0

    @pytest.mark.skipif(platform.system() != "Windows", reason="Windows-only test")
    def test_discover_vhdx_files_windows(self, vhdx_engine):
        """Test VHDX file discovery on Windows."""
        files = vhdx_engine.discover_vhdx_files()
        assert isinstance(files, list)

    def test_optimize_vhdx_nonexistent(self, vhdx_engine):
        """Test optimizing nonexistent VHDX file."""
        result = vhdx_engine.optimize_vhdx("/nonexistent/path/to/file.vhdx")
        assert result["success"] is False
        assert "not found" in result["message"].lower()

    def test_create_backup(self, vhdx_engine):
        """Test creating backup of VHDX file."""
        with tempfile.TemporaryDirectory() as tmpdir:
            vhdx_path = os.path.join(tmpdir, "test.vhdx")
            with open(vhdx_path, "wb") as f:
                f.write(b"0" * 1024 * 1024)  # 1 MB

            result = vhdx_engine._create_backup(vhdx_path)
            assert result["success"] is True
            assert os.path.exists(result["backup_path"])

    def test_get_results(self, vhdx_engine):
        """Test getting results."""
        results = vhdx_engine.get_results()
        assert isinstance(results, list)

    def test_get_summary(self, vhdx_engine):
        """Test getting summary."""
        summary = vhdx_engine.get_summary()
        assert "total_operations" in summary
        assert "vhdx_files_count" in summary


if __name__ == "__main__":
    pytest.main([__file__, "-v"])
