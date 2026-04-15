"""
WSL Distribution Optimization Module
=====================================

WSL-specific optimization including package management, VHDX operations,
and distribution cleanup.

Features:
- Linux package manager cleanup (apt, dnf, yum, pacman, zypper)
- System cache and temporary file cleanup
- Log file management
- VHDX discovery and basic operations
- Automatic distro detection

Version: 4.0.0
"""

import json
import os
import platform
import re
import subprocess
from pathlib import Path
from typing import Dict, List, Optional

from tqdm import tqdm

# Import UI utilities for ASCII-only formatting
try:
    from . import ui_utils
except ImportError:
    import sys
    sys.path.insert(0, str(Path(__file__).parent))
    import ui_utils


class WSLDistribution:
    """Represents a WSL distribution."""

    def __init__(self, name: str, state: str, version: str):
        """Initialize WSL distribution."""
        self.name = name
        self.state = state
        self.version = version
        self.vhdx_path: Optional[str] = None
        self.vhdx_size_gb: float = 0.0
        self.os_type: str = "Unknown"
        self.package_manager: str = "Unknown"

    def __repr__(self) -> str:
        return f"WSLDistribution(name='{self.name}', state='{self.state}', version='{self.version}')"


class WSLOptimization:
    """
    WSL optimization class for managing and optimizing WSL distributions.
    """

    def __init__(self, config: Dict, verbose: bool = False):
        """
        Initialize WSL optimization.

        Args:
            config: Configuration dictionary
            verbose: Enable verbose output
        """
        self.config = config
        self.verbose = verbose
        self.is_windows = platform.system() == "Windows"
        self.wsl_available = self._check_wsl_available()
        self.distributions: List[WSLDistribution] = []
        self.results = []

    def _check_wsl_available(self) -> bool:
        """Check if WSL is available on the system."""
        if not self.is_windows:
            return False

        try:
            result = subprocess.run(
                ["wsl", "--list", "--verbose"],
                capture_output=True,
                text=True,
                timeout=10,
            )
            return result.returncode == 0
        except Exception:
            return False

    def discover_distributions(self) -> List[WSLDistribution]:
        """
        Discover all WSL distributions on the system.

        Returns:
            List of WSL distributions
        """
        print(ui_utils.format_info("Discovering WSL distributions...", colored=True))

        if not self.wsl_available:
            print(ui_utils.format_info("WSL is not available on this system.", colored=True))
            return []

        distributions = []

        try:
            result = subprocess.run(
                ["wsl", "--list", "--verbose"],
                capture_output=True,
                text=True,
                timeout=10,
            )

            if result.returncode != 0:
                return distributions

            # Parse WSL output
            lines = result.stdout.split("\n")
            for line in lines:
                # Match pattern: NAME STATE VERSION
                match = re.search(r"[\*\s]\s*(\S+)\s+(Running|Stopped)\s+(\d+)", line)
                if match:
                    name = match.group(1).strip()
                    state = match.group(2)
                    version = match.group(3)

                    # Skip header line
                    if name.upper() == "NAME":
                        continue

                    distro = WSLDistribution(name, state, version)

                    # Detect OS type and package manager
                    self._detect_distro_info(distro)

                    # Find VHDX file
                    self._find_vhdx_file(distro)

                    distributions.append(distro)

            self.distributions = distributions
            print(f"  Found {len(distributions)} WSL distribution(s)")

            for distro in distributions:
                print(f"    - {distro.name} ({distro.os_type}) - {distro.state}")

        except Exception as e:
            if self.verbose:
                print(ui_utils.format_warning(f"Error discovering distributions: {e}", colored=True))

        return distributions

    def _detect_distro_info(self, distro: WSLDistribution):
        """Detect OS type and package manager for a distribution."""
        try:
            result = subprocess.run(
                ["wsl", "-d", distro.name, "cat", "/etc/os-release"],
                capture_output=True,
                text=True,
                timeout=10,
            )

            if result.returncode == 0:
                output = result.stdout.lower()

                # Extract OS ID
                id_match = re.search(r'id="?([^"\n]+)"?', output)
                if id_match:
                    os_id = id_match.group(1).strip()
                    distro.os_type = os_id

                    # Determine package manager
                    if any(x in os_id for x in ["ubuntu", "debian"]):
                        distro.package_manager = "apt"
                    elif any(x in os_id for x in ["fedora", "rhel", "centos"]):
                        distro.package_manager = "dnf"
                    elif any(x in os_id for x in ["opensuse", "sles"]):
                        distro.package_manager = "zypper"
                    elif any(x in os_id for x in ["arch", "manjaro"]):
                        distro.package_manager = "pacman"
                    elif "alpine" in os_id:
                        distro.package_manager = "apk"
                    else:
                        distro.package_manager = "unknown"

        except Exception:
            pass

    def _find_vhdx_file(self, distro: WSLDistribution):
        """Find VHDX file for a distribution."""
        try:
            # Try to find VHDX file in common locations
            localappdata = os.environ.get("LOCALAPPDATA", "")
            if not localappdata:
                return

            # Common WSL VHDX locations
            search_paths = [
                os.path.join(localappdata, "Packages"),
                os.path.join(localappdata, "Docker"),
            ]

            for search_path in search_paths:
                if not os.path.exists(search_path):
                    continue

                # Search for ext4.vhdx files
                for root, dirs, files in os.walk(search_path):
                    if "ext4.vhdx" in files:
                        vhdx_path = os.path.join(root, "ext4.vhdx")
                        # Check if this might be the right distribution
                        if distro.name.lower() in root.lower():
                            distro.vhdx_path = vhdx_path
                            try:
                                size_bytes = os.path.getsize(vhdx_path)
                                distro.vhdx_size_gb = round(size_bytes / (1024**3), 2)
                            except Exception:
                                pass
                            return

        except Exception:
            pass

    def optimize_distribution(
        self,
        distro_name: str,
        clean_cache: bool = True,
        clean_logs: bool = False,
        update_package_db: bool = False,
    ) -> Dict:
        """
        Optimize a specific WSL distribution.

        Args:
            distro_name: Name of the distribution to optimize
            clean_cache: Clean package manager caches
            clean_logs: Clean system logs
            update_package_db: Update package database

        Returns:
            Optimization results dictionary
        """
        print(f"[OPTIMIZE] Optimizing WSL distribution: {distro_name}")

        if not self.wsl_available:
            return {
                "success": False,
                "message": "WSL not available",
                "space_reclaimed_mb": 0,
            }

        # Find the distribution
        distro = next((d for d in self.distributions if d.name == distro_name), None)
        if not distro:
            # Try to discover distributions if not already done
            self.discover_distributions()
            distro = next((d for d in self.distributions if d.name == distro_name), None)

        if not distro:
            return {
                "success": False,
                "message": f"Distribution '{distro_name}' not found",
                "space_reclaimed_mb": 0,
            }

        result = {
            "success": True,
            "operations": [],
            "space_reclaimed_mb": 0,
            "message": "",
        }

        # Clean package manager cache
        if clean_cache and distro.package_manager != "unknown":
            cache_result = self._clean_package_cache(distro)
            result["operations"].append(cache_result)
            result["space_reclaimed_mb"] += cache_result.get("space_reclaimed_mb", 0)

        # Clean system temporary files
        temp_result = self._clean_temp_files(distro)
        result["operations"].append(temp_result)
        result["space_reclaimed_mb"] += temp_result.get("space_reclaimed_mb", 0)

        # Clean logs if requested
        if clean_logs:
            log_result = self._clean_logs(distro)
            result["operations"].append(log_result)
            result["space_reclaimed_mb"] += log_result.get("space_reclaimed_mb", 0)

        result["message"] = (
            f"Optimized {distro_name}, reclaimed {result['space_reclaimed_mb']:.2f} MB"
        )
        self.results.append((f"optimize_{distro_name}", result))

        print(ui_utils.format_success(f"Distribution optimization complete: {result['message']}", colored=True))
        return result

    def _clean_package_cache(self, distro: WSLDistribution) -> Dict:
        """Clean package manager cache."""
        result = {"operation": "clean_cache", "success": False, "space_reclaimed_mb": 0}

        try:
            commands = {
                "apt": ["apt-get", "clean"],
                "dnf": ["dnf", "clean", "all"],
                "zypper": ["zypper", "clean", "--all"],
                "pacman": ["pacman", "-Sc", "--noconfirm"],
                "apk": ["apk", "cache", "clean"],
            }

            if distro.package_manager in commands:
                cmd = commands[distro.package_manager]

                subprocess.run(
                    ["wsl", "-d", distro.name, "sudo"] + cmd,
                    capture_output=True,
                    timeout=60,
                )

                result["success"] = True
                result["message"] = f"Cleaned {distro.package_manager} cache"

        except Exception as e:
            result["message"] = f"Error: {e}"

        return result

    def _clean_temp_files(self, distro: WSLDistribution) -> Dict:
        """Clean temporary files in WSL distribution."""
        result = {"operation": "clean_temp", "success": False, "space_reclaimed_mb": 0}

        try:
            # Clean /tmp
            subprocess.run(
                ["wsl", "-d", distro.name, "sudo", "rm", "-rf", "/tmp/*"],
                capture_output=True,
                timeout=30,
            )

            # Clean user cache
            subprocess.run(
                ["wsl", "-d", distro.name, "rm", "-rf", "~/.cache/*"],
                capture_output=True,
                timeout=30,
            )

            result["success"] = True
            result["message"] = "Cleaned temporary files"

        except Exception as e:
            result["message"] = f"Error: {e}"

        return result

    def _clean_logs(self, distro: WSLDistribution) -> Dict:
        """Clean log files in WSL distribution."""
        result = {"operation": "clean_logs", "success": False, "space_reclaimed_mb": 0}

        try:
            # Truncate system logs (requires sudo)
            subprocess.run(
                ["wsl", "-d", distro.name, "sudo", "journalctl", "--vacuum-time=7d"],
                capture_output=True,
                timeout=30,
            )

            result["success"] = True
            result["message"] = "Cleaned log files"

        except Exception as e:
            result["message"] = f"Error: {e}"

        return result

    def compress_vhdx(self, distro_name: str) -> Dict:
        """
        Compress VHDX file for a distribution.
        Note: This requires the distribution to be stopped.

        Args:
            distro_name: Name of the distribution

        Returns:
            Compression results dictionary
        """
        print(f"[COMPRESS]  Compressing VHDX for: {distro_name}")

        distro = next((d for d in self.distributions if d.name == distro_name), None)
        if not distro or not distro.vhdx_path:
            return {
                "success": False,
                "message": "Distribution or VHDX path not found",
                "space_saved_mb": 0,
            }

        # Check if distribution is stopped
        if distro.state != "Stopped":
            print(ui_utils.format_warning(f"Stopping distribution {distro_name}...", colored=True))
            try:
                subprocess.run(
                    ["wsl", "--terminate", distro_name],
                    capture_output=True,
                    timeout=30,
                )
            except Exception as e:
                return {
                    "success": False,
                    "message": f"Could not stop distribution: {e}",
                    "space_saved_mb": 0,
                }

        # Get size before compression
        size_before = 0
        if os.path.exists(distro.vhdx_path):
            size_before = os.path.getsize(distro.vhdx_path)

        # Optimize VHDX using diskpart
        try:
            diskpart_script = f"""select vdisk file="{distro.vhdx_path}"
attach vdisk readonly
compact vdisk
detach vdisk
"""
            with open("optimize_vhdx.txt", "w") as f:
                f.write(diskpart_script)

            subprocess.run(
                ["diskpart", "/s", "optimize_vhdx.txt"],
                capture_output=True,
                timeout=300,
            )

            # Clean up script
            if os.path.exists("optimize_vhdx.txt"):
                os.remove("optimize_vhdx.txt")

            # Get size after compression
            size_after = 0
            if os.path.exists(distro.vhdx_path):
                size_after = os.path.getsize(distro.vhdx_path)

            space_saved_mb = (size_before - size_after) / (1024 * 1024)

            result = {
                "success": True,
                "space_saved_mb": round(space_saved_mb, 2),
                "message": f"VHDX compressed, saved {space_saved_mb:.2f} MB",
            }

            self.results.append((f"compress_vhdx_{distro_name}", result))
            print(ui_utils.format_success(f"VHDX compression complete: {result['message']}", colored=True))

            return result

        except Exception as e:
            return {
                "success": False,
                "message": f"Error compressing VHDX: {e}",
                "space_saved_mb": 0,
            }

    def get_results(self) -> List:
        """Get all optimization results."""
        return self.results

    def get_summary(self) -> Dict:
        """Get optimization summary."""
        total_space = sum(
            r[1].get("space_reclaimed_mb", 0) + r[1].get("space_saved_mb", 0)
            for r in self.results
        )

        return {
            "total_operations": len(self.results),
            "total_space_reclaimed_mb": round(total_space, 2),
            "distributions_count": len(self.distributions),
            "wsl_available": self.wsl_available,
            "results": self.results,
        }
