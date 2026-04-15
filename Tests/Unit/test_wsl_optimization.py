"""
Unit tests for WSL Optimization module
"""

import platform

import pytest

from optimize_windows_wsl.modules.wsl_optimization import WSLDistribution, WSLOptimization


class TestWSLDistribution:
    """Test suite for WSL Distribution class."""

    def test_initialization(self):
        """Test WSLDistribution initialization."""
        distro = WSLDistribution("Ubuntu", "Running", "2")

        assert distro.name == "Ubuntu"
        assert distro.state == "Running"
        assert distro.version == "2"
        assert distro.os_type == "Unknown"
        assert distro.package_manager == "Unknown"

    def test_repr(self):
        """Test WSLDistribution string representation."""
        distro = WSLDistribution("Debian", "Stopped", "2")
        repr_str = repr(distro)

        assert "WSLDistribution" in repr_str
        assert "Debian" in repr_str


class TestWSLOptimization:
    """Test suite for WSL Optimization."""

    @pytest.fixture
    def config(self):
        """Fixture for test configuration."""
        return {
            "optimize_distribution": True,
            "compress_vhdx": True,
            "clean_package_cache": True,
            "optimize_kernel": False,
            "update_packages": False,
        }

    @pytest.fixture
    def wsl_opt(self, config):
        """Fixture for WSLOptimization instance."""
        return WSLOptimization(config, verbose=True)

    def test_initialization(self, wsl_opt):
        """Test WSLOptimization initialization."""
        assert wsl_opt.config is not None
        assert wsl_opt.verbose is True
        assert isinstance(wsl_opt.distributions, list)
        assert isinstance(wsl_opt.results, list)

    def test_check_wsl_available(self, wsl_opt):
        """Test WSL availability check."""
        is_available = wsl_opt._check_wsl_available()

        assert isinstance(is_available, bool)
        if platform.system() != "Windows":
            assert is_available is False

    def test_discover_distributions_non_windows(self, config):
        """Test distribution discovery on non-Windows platform."""
        if platform.system() != "Windows":
            wsl_opt = WSLOptimization(config)
            distributions = wsl_opt.discover_distributions()

            assert isinstance(distributions, list)
            assert len(distributions) == 0

    @pytest.mark.skipif(platform.system() != "Windows", reason="Windows-only test")
    def test_discover_distributions_windows(self, wsl_opt):
        """Test distribution discovery on Windows."""
        if wsl_opt.wsl_available:
            distributions = wsl_opt.discover_distributions()

            assert isinstance(distributions, list)
            for distro in distributions:
                assert isinstance(distro, WSLDistribution)
                assert distro.name
                assert distro.state in ["Running", "Stopped"]

    def test_optimize_distribution_not_available(self, wsl_opt):
        """Test distribution optimization when WSL is not available."""
        if not wsl_opt.wsl_available:
            result = wsl_opt.optimize_distribution("Ubuntu")

            assert result["success"] is False
            assert "not available" in result["message"].lower()

    def test_optimize_distribution_not_found(self, wsl_opt):
        """Test distribution optimization for nonexistent distribution."""
        if wsl_opt.wsl_available:
            result = wsl_opt.optimize_distribution(
                "NonexistentDistribution123",
                clean_cache=True,
            )

            assert result["success"] is False
            assert "not found" in result["message"].lower()

    def test_clean_package_cache(self, wsl_opt):
        """Test package cache cleaning."""
        distro = WSLDistribution("test", "Stopped", "2")
        distro.package_manager = "apt"

        result = wsl_opt._clean_package_cache(distro)

        assert "operation" in result
        assert result["operation"] == "clean_cache"

    def test_clean_temp_files(self, wsl_opt):
        """Test temporary files cleaning."""
        distro = WSLDistribution("test", "Stopped", "2")

        result = wsl_opt._clean_temp_files(distro)

        assert "operation" in result
        assert result["operation"] == "clean_temp"

    def test_clean_logs(self, wsl_opt):
        """Test log files cleaning."""
        distro = WSLDistribution("test", "Stopped", "2")

        result = wsl_opt._clean_logs(distro)

        assert "operation" in result
        assert result["operation"] == "clean_logs"

    def test_get_results(self, wsl_opt):
        """Test getting results."""
        results = wsl_opt.get_results()
        assert isinstance(results, list)

    def test_get_summary(self, wsl_opt):
        """Test getting summary."""
        summary = wsl_opt.get_summary()

        assert "total_operations" in summary
        assert "distributions_count" in summary
        assert "wsl_available" in summary
        assert summary["wsl_available"] == wsl_opt.wsl_available


if __name__ == "__main__":
    pytest.main([__file__, "-v"])
