"""
Performance Analytics Module
==============================

Cross-platform performance monitoring and analytics.

Features:
- Real-time system performance monitoring
- Cross-platform metrics collection (CPU, memory, disk, network)
- Performance reporting and analysis
- Historical tracking

Version: 4.0.0
"""

import platform
import time
from datetime import datetime
from pathlib import Path
from typing import Dict, List, Optional

import psutil

# Import UI utilities for ASCII-only formatting
try:
    from . import ui_utils
except ImportError:
    import sys
    sys.path.insert(0, str(Path(__file__).parent))
    import ui_utils


class PerformanceAnalytics:
    """
    Cross-platform performance analytics and monitoring.
    """

    def __init__(self, config: Dict, verbose: bool = False):
        """
        Initialize performance analytics.

        Args:
            config: Configuration dictionary
            verbose: Enable verbose output
        """
        self.config = config
        self.verbose = verbose
        self.samples: List[Dict] = []
        self.start_time: Optional[datetime] = None

    def collect_system_metrics(self) -> Dict:
        """
        Collect current system performance metrics.

        Returns:
            Dictionary of system metrics
        """
        try:
            cpu_percent = psutil.cpu_percent(interval=1)
            memory = psutil.virtual_memory()
            disk = psutil.disk_usage("/")
            net_io = psutil.net_io_counters()

            metrics = {
                "timestamp": datetime.now().isoformat(),
                "cpu": {
                    "percent": cpu_percent,
                    "count": psutil.cpu_count(),
                },
                "memory": {
                    "total_gb": round(memory.total / (1024**3), 2),
                    "available_gb": round(memory.available / (1024**3), 2),
                    "used_gb": round(memory.used / (1024**3), 2),
                    "percent": memory.percent,
                },
                "disk": {
                    "total_gb": round(disk.total / (1024**3), 2),
                    "used_gb": round(disk.used / (1024**3), 2),
                    "free_gb": round(disk.free / (1024**3), 2),
                    "percent": disk.percent,
                },
                "network": {
                    "bytes_sent": net_io.bytes_sent,
                    "bytes_recv": net_io.bytes_recv,
                },
                "platform": platform.system(),
            }

            return metrics

        except Exception as e:
            if self.verbose:
                print(f"[WARN]  Error collecting metrics: {e}")
            return {}

    def start_monitoring(
        self,
        duration_minutes: int = 5,
        interval_seconds: int = 60,
        realtime_display: bool = False,
    ) -> Dict:
        """
        Start performance monitoring session.

        Args:
            duration_minutes: Duration to monitor in minutes
            interval_seconds: Sampling interval in seconds
            realtime_display: Display real-time metrics

        Returns:
            Monitoring session summary
        """
        print(f"[START] Starting performance monitoring...")
        print(f"   Duration: {duration_minutes} minutes")
        print(f"   Interval: {interval_seconds} seconds")

        self.start_time = datetime.now()
        self.samples = []

        total_samples = (duration_minutes * 60) // interval_seconds

        for i in range(total_samples):
            metrics = self.collect_system_metrics()
            self.samples.append(metrics)

            if realtime_display:
                self._display_metrics(metrics, i + 1, total_samples)

            if i < total_samples - 1:
                time.sleep(interval_seconds)

        summary = self.generate_summary()
        print(ui_utils.format_success(f"Monitoring complete: {len(self.samples)} samples collected", colored=True))

        return summary

    def _display_metrics(self, metrics: Dict, current: int, total: int):
        """Display real-time metrics."""
        if not metrics:
            return

        print(f"\n[STATS] Sample {current}/{total} - {metrics['timestamp']}")
        print(f"   CPU: {metrics['cpu']['percent']:.1f}%")
        print(f"   Memory: {metrics['memory']['used_gb']:.1f} GB ({metrics['memory']['percent']:.1f}%)")
        print(f"   Disk: {metrics['disk']['used_gb']:.1f} GB ({metrics['disk']['percent']:.1f}%)")

    def generate_summary(self) -> Dict:
        """
        Generate performance monitoring summary.

        Returns:
            Summary dictionary with statistics
        """
        if not self.samples:
            return {"error": "No samples collected"}

        # Calculate averages
        avg_cpu = sum(s.get("cpu", {}).get("percent", 0) for s in self.samples) / len(self.samples)
        avg_memory = sum(s.get("memory", {}).get("percent", 0) for s in self.samples) / len(self.samples)
        avg_disk = sum(s.get("disk", {}).get("percent", 0) for s in self.samples) / len(self.samples)

        # Handle start_time - it might be a datetime object or ISO string
        session_start = None
        if self.start_time:
            if isinstance(self.start_time, str):
                session_start = self.start_time
            else:
                session_start = self.start_time.isoformat()

        summary = {
            "session_start": session_start,
            "session_end": datetime.now().isoformat(),
            "sample_count": len(self.samples),
            "averages": {
                "cpu_percent": round(avg_cpu, 2),
                "memory_percent": round(avg_memory, 2),
                "disk_percent": round(avg_disk, 2),
            },
            "platform": platform.system(),
        }

        return summary

    def generate_report(self, output_file: Optional[str] = None) -> Dict:
        """
        Generate comprehensive performance report.

        Args:
            output_file: Optional output file path for JSON report

        Returns:
            Report dictionary
        """
        report = {
            "report_generated": datetime.now().isoformat(),
            "summary": self.generate_summary(),
            "samples": self.samples,
        }

        if output_file:
            import json

            try:
                with open(output_file, "w") as f:
                    json.dump(report, f, indent=2)
                print(f"[REPORT] Performance report saved to: {output_file}")
            except Exception as e:
                print(f"[WARN]  Error saving report: {e}")

        return report
