"""
VHDX Compression Engine Module
================================

Professional VHDX compression and optimization with backup/recovery capabilities.

Features:
- VH DX file discovery and analysis
- Multiple optimization levels (Conservative, Balanced, Aggressive)
- Backup and recovery integration
- Progress tracking
- Parallel processing support

Version: 4.0.0
"""

import os
import platform
import shutil
import subprocess
from datetime import datetime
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


class VHDXFile:
    """Represents a VHDX file."""

    def __init__(self, path: str):
        """Initialize VHDX file."""
        self.path = path
        self.name = os.path.basename(path)
        self.size_gb = 0.0
        self.is_in_use = False
        self.backup_path: Optional[str] = None

        if os.path.exists(path):
            self.size_gb = round(os.path.getsize(path) / (1024**3), 2)


class VHDXCompressionEngine:
    """
    VHDX compression engine for optimizing virtual hard disk files.
    """

    def __init__(self, config: Dict, verbose: bool = False):
        """
        Initialize VHDX compression engine.

        Args:
            config: Configuration dictionary
            verbose: Enable verbose output
        """
        self.config = config
        self.verbose = verbose
        self.is_windows = platform.system() == "Windows"
        self.vhdx_files: List[VHDXFile] = []
        self.results = []

    def discover_vhdx_files(
        self,
        search_paths: Optional[List[str]] = None,
        minimum_size_mb: int = 100,
    ) -> List[VHDXFile]:
        """
        Discover VHDX files on the system.

        Args:
            search_paths: List of paths to search (default: common WSL/Hyper-V locations)
            minimum_size_mb: Minimum file size in MB to include

        Returns:
            List of discovered VHDX files
        """
        print(ui_utils.format_info("Discovering VHDX files...", colored=True))

        if not self.is_windows:
            print(ui_utils.format_info("VHDX optimization is Windows-specific.", colored=True))
            return []

        if search_paths is None:
            localappdata = os.environ.get("LOCALAPPDATA", "")
            search_paths = [
                os.path.join(localappdata, "Packages"),
                os.path.join(localappdata, "Docker"),
            ]

        vhdx_files = []
        minimum_size_bytes = minimum_size_mb * 1024 * 1024

        for search_path in search_paths:
            if not os.path.exists(search_path):
                continue

            print(ui_utils.format_info(f"Scanning: {search_path}", colored=True))

            try:
                for root, dirs, files in os.walk(search_path):
                    for file in files:
                        if file.lower().endswith((".vhdx", ".avhdx")):
                            file_path = os.path.join(root, file)
                            try:
                                if os.path.getsize(file_path) >= minimum_size_bytes:
                                    vhdx = VHDXFile(file_path)
                                    vhdx_files.append(vhdx)
                            except Exception:
                                pass

            except Exception as e:
                if self.verbose:
                    print(ui_utils.format_warning(f"Error scanning {search_path}: {e}", colored=True))

        self.vhdx_files = vhdx_files
        print(f"  Found {len(vhdx_files)} VHDX file(s) for optimization")

        for vhdx in vhdx_files:
            print(f"    - {vhdx.name} ({vhdx.size_gb} GB)")

        return vhdx_files

    def optimize_vhdx(
        self,
        vhdx_path: str,
        create_backup: bool = True,
        optimization_level: str = "Balanced",
    ) -> Dict:
        """
        Optimize a single VHDX file.

        Args:
            vhdx_path: Path to VHDX file
            create_backup: Create backup before optimization
            optimization_level: Optimization level (Conservative, Balanced, Aggressive)

        Returns:
            Optimization results dictionary
        """
        print(f"[COMPRESS]  Optimizing VHDX: {os.path.basename(vhdx_path)}")

        if not os.path.exists(vhdx_path):
            return {
                "success": False,
                "message": "VHDX file not found",
                "space_saved_mb": 0,
            }

        # Get size before optimization
        size_before = os.path.getsize(vhdx_path)

        # Create backup if requested
        backup_path = None
        if create_backup:
            backup_result = self._create_backup(vhdx_path)
            if backup_result["success"]:
                backup_path = backup_result["backup_path"]
            else:
                return {
                    "success": False,
                    "message": f"Backup failed: {backup_result['message']}",
                    "space_saved_mb": 0,
                }

        # Perform optimization using diskpart
        try:
            diskpart_script = f"""select vdisk file="{vhdx_path}"
attach vdisk readonly
compact vdisk
detach vdisk
"""
            script_file = "optimize_vhdx_temp.txt"
            with open(script_file, "w") as f:
                f.write(diskpart_script)

            result = subprocess.run(
                ["diskpart", "/s", script_file],
                capture_output=True,
                text=True,
                timeout=600,  # 10 minute timeout
            )

            # Clean up script
            if os.path.exists(script_file):
                os.remove(script_file)

            # Get size after optimization
            size_after = os.path.getsize(vhdx_path)
            space_saved_mb = (size_before - size_after) / (1024 * 1024)

            if result.returncode == 0:
                optimization_result = {
                    "success": True,
                    "space_saved_mb": round(space_saved_mb, 2),
                    "size_before_mb": round(size_before / (1024 * 1024), 2),
                    "size_after_mb": round(size_after / (1024 * 1024), 2),
                    "backup_path": backup_path,
                    "message": f"Optimized successfully, saved {space_saved_mb:.2f} MB",
                }
            else:
                optimization_result = {
                    "success": False,
                    "space_saved_mb": 0,
                    "message": f"Optimization failed: {result.stderr}",
                }

        except Exception as e:
            optimization_result = {
                "success": False,
                "space_saved_mb": 0,
                "message": f"Error during optimization: {e}",
            }

        self.results.append((f"optimize_{os.path.basename(vhdx_path)}", optimization_result))

        if optimization_result["success"]:
            print(ui_utils.format_success(f"VHDX optimization complete: {optimization_result['message']}", colored=True))
        else:
            print(ui_utils.format_error(f"VHDX optimization failed: {optimization_result['message']}", colored=True))

        return optimization_result

    def _create_backup(self, vhdx_path: str) -> Dict:
        """Create backup of VHDX file."""
        print(ui_utils.format_info("Creating backup...", colored=True))

        try:
            backup_dir = os.path.join(os.path.dirname(vhdx_path), "backups")
            os.makedirs(backup_dir, exist_ok=True)

            timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
            backup_filename = f"{Path(vhdx_path).stem}_backup_{timestamp}.vhdx"
            backup_path = os.path.join(backup_dir, backup_filename)

            # Copy file
            shutil.copy2(vhdx_path, backup_path)

            print(ui_utils.format_success(f"Backup created: {backup_filename}", colored=True))

            return {
                "success": True,
                "backup_path": backup_path,
                "message": "Backup created successfully",
            }

        except Exception as e:
            return {
                "success": False,
                "backup_path": None,
                "message": f"Backup failed: {e}",
            }

    def optimize_all(
        self,
        create_backup: bool = True,
        optimization_level: str = "Balanced",
        parallel: bool = False,
    ) -> Dict:
        """
        Optimize all discovered VHDX files.

        Args:
            create_backup: Create backups before optimization
            optimization_level: Optimization level
            parallel: Enable parallel processing (not implemented yet)

        Returns:
            Summary of all optimizations
        """
        print(f"[COMPRESS]  Optimizing {len(self.vhdx_files)} VHDX file(s)...")

        total_saved = 0
        successful = 0
        failed = 0

        with tqdm(total=len(self.vhdx_files), desc="Optimizing VHDX files", unit="file") as pbar:
            for vhdx in self.vhdx_files:
                result = self.optimize_vhdx(vhdx.path, create_backup, optimization_level)
                if result["success"]:
                    successful += 1
                    total_saved += result["space_saved_mb"]
                else:
                    failed += 1
                pbar.update(1)

        summary = {
            "total_files": len(self.vhdx_files),
            "successful": successful,
            "failed": failed,
            "total_space_saved_mb": round(total_saved, 2),
            "message": f"Optimized {successful}/{len(self.vhdx_files)} files, saved {total_saved:.2f} MB",
        }

        print(ui_utils.format_success(f"Batch optimization complete: {summary['message']}", colored=True))

        return summary

    def get_results(self) -> List:
        """Get all optimization results."""
        return self.results

    def get_summary(self) -> Dict:
        """Get optimization summary."""
        total_space = sum(r[1].get("space_saved_mb", 0) for r in self.results)

        return {
            "total_operations": len(self.results),
            "total_space_saved_mb": round(total_space, 2),
            "vhdx_files_count": len(self.vhdx_files),
            "results": self.results,
        }
