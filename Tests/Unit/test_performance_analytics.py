"""
Unit tests for Performance Analytics module
"""

import time

import pytest

from optimize_windows_wsl.modules.performance_analytics import PerformanceAnalytics


class TestPerformanceAnalytics:
    """Test suite for Performance Analytics."""

    @pytest.fixture
    def config(self):
        """Fixture for test configuration."""
        return {
            "enable_monitoring": True,
            "sample_interval_seconds": 1,
            "enable_realtime_display": False,
            "enable_predictive_analysis": False,
            "monitoring_duration_minutes": 1,
        }

    @pytest.fixture
    def perf_analytics(self, config):
        """Fixture for PerformanceAnalytics instance."""
        return PerformanceAnalytics(config, verbose=True)

    def test_initialization(self, perf_analytics):
        """Test PerformanceAnalytics initialization."""
        assert perf_analytics.config is not None
        assert perf_analytics.verbose is True
        assert isinstance(perf_analytics.samples, list)
        assert perf_analytics.start_time is None

    def test_collect_system_metrics(self, perf_analytics):
        """Test system metrics collection."""
        metrics = perf_analytics.collect_system_metrics()

        assert metrics is not None
        assert "timestamp" in metrics
        assert "cpu" in metrics
        assert "memory" in metrics
        assert "disk" in metrics
        assert "network" in metrics
        assert "platform" in metrics

        # Check CPU metrics
        assert "percent" in metrics["cpu"]
        assert "count" in metrics["cpu"]
        assert metrics["cpu"]["percent"] >= 0
        assert metrics["cpu"]["count"] > 0

        # Check memory metrics
        assert "total_gb" in metrics["memory"]
        assert "available_gb" in metrics["memory"]
        assert "used_gb" in metrics["memory"]
        assert "percent" in metrics["memory"]

        # Check disk metrics
        assert "total_gb" in metrics["disk"]
        assert "used_gb" in metrics["disk"]
        assert "free_gb" in metrics["disk"]

    def test_start_monitoring_short_duration(self, perf_analytics):
        """Test monitoring with short duration."""
        # Monitor for just 2 samples (2 seconds)
        summary = perf_analytics.start_monitoring(
            duration_minutes=1,
            interval_seconds=1,
            realtime_display=False,
        )

        assert summary is not None
        assert "session_start" in summary
        assert "session_end" in summary
        assert "sample_count" in summary
        assert "averages" in summary

        assert summary["sample_count"] > 0
        assert len(perf_analytics.samples) == summary["sample_count"]

    def test_generate_summary_no_samples(self, perf_analytics):
        """Test generating summary with no samples."""
        summary = perf_analytics.generate_summary()

        assert "error" in summary
        assert summary["error"] == "No samples collected"

    def test_generate_summary_with_samples(self, perf_analytics):
        """Test generating summary with collected samples."""
        # Collect a few samples
        for _ in range(3):
            metrics = perf_analytics.collect_system_metrics()
            perf_analytics.samples.append(metrics)
            time.sleep(0.1)

        perf_analytics.start_time = perf_analytics.samples[0]["timestamp"]

        summary = perf_analytics.generate_summary()

        assert "error" not in summary
        assert "averages" in summary
        assert "cpu_percent" in summary["averages"]
        assert "memory_percent" in summary["averages"]
        assert "disk_percent" in summary["averages"]

    def test_generate_report_without_file(self, perf_analytics):
        """Test generating report without saving to file."""
        # Collect samples
        for _ in range(2):
            metrics = perf_analytics.collect_system_metrics()
            perf_analytics.samples.append(metrics)

        perf_analytics.start_time = perf_analytics.samples[0]["timestamp"]

        report = perf_analytics.generate_report()

        assert report is not None
        assert "report_generated" in report
        assert "summary" in report
        assert "samples" in report

    def test_generate_report_with_file(self, perf_analytics, tmp_path):
        """Test generating report and saving to file."""
        # Collect samples
        for _ in range(2):
            metrics = perf_analytics.collect_system_metrics()
            perf_analytics.samples.append(metrics)

        perf_analytics.start_time = perf_analytics.samples[0]["timestamp"]

        output_file = tmp_path / "test_report.json"
        report = perf_analytics.generate_report(str(output_file))

        assert report is not None
        assert output_file.exists()

        # Verify file contents
        import json

        with open(output_file, "r") as f:
            saved_report = json.load(f)

        assert "report_generated" in saved_report
        assert "summary" in saved_report


if __name__ == "__main__":
    pytest.main([__file__, "-v"])
