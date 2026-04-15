#!/usr/bin/env python3
"""
Professional Windows & WSL Optimization Suite
==============================================

Main entry point for the cross-platform optimization suite.

Version: 4.0.0
"""

import json
import os
import signal
import sys
from datetime import datetime
from pathlib import Path
from typing import Optional

import click
from colorama import Fore, Style, init

from optimize_windows_wsl.modules.configuration_manager import ConfigurationManager
from optimize_windows_wsl.modules.performance_analytics import PerformanceAnalytics
from optimize_windows_wsl.modules.vhdx_compression import VHDXCompressionEngine
from optimize_windows_wsl.modules.windows_optimization import WindowsOptimization
from optimize_windows_wsl.modules.wsl_optimization import WSLOptimization
from optimize_windows_wsl.modules import ui_utils

# Initialize colorama for Windows
init(autoreset=True)

# Global state for signal handling
interrupted = False
session_id = None


def signal_handler(signum, frame):
    """Handle interrupt signals gracefully."""
    global interrupted
    interrupted = True
    print(ui_utils.format_warning("Shutdown requested. Cleaning up...", colored=True))
    cleanup_and_exit(0)


def cleanup_and_exit(exit_code: int = 0):
    """Perform cleanup operations before exit."""
    if session_id:
        print(ui_utils.format_info(f"Session ID: {session_id}", colored=True))
    sys.exit(exit_code)


def print_banner():
    """Print application banner."""
    banner_text = ui_utils.print_banner()
    print(f"{Fore.CYAN}{banner_text}{Style.RESET_ALL}")



@click.group(invoke_without_command=True)
@click.option(
    "--profile",
    "-p",
    type=click.Choice(["conservative", "balanced", "aggressive", "enterprise"], case_sensitive=False),
    default="balanced",
    help="Optimization profile to use",
)
@click.option(
    "--config",
    "-c",
    type=click.Path(exists=True),
    default="config/default.yaml",
    help="Configuration file path",
)
@click.option("--verbose", "-v", is_flag=True, help="Enable verbose output")
@click.option("--quiet", "-q", is_flag=True, help="Quiet mode - minimal output")
@click.pass_context
def cli(ctx, profile, config, verbose, quiet):
    """
    Professional Windows & WSL Optimization Suite.

    A cross-platform system optimization platform with enterprise-grade features.
    """
    # Setup context
    ctx.ensure_object(dict)
    ctx.obj["profile"] = profile
    ctx.obj["config_file"] = config
    ctx.obj["verbose"] = verbose
    ctx.obj["quiet"] = quiet

    # Load configuration and initialize UI utilities
    try:
        config_manager = ConfigurationManager(config)
        config_data = config_manager.load_configuration(profile)
        if config_data:
            # Initialize UI utilities with config
            ui_utils.initialize_ui_config(config_data.model_dump())
        else:
            # Initialize with defaults
            ui_utils.initialize_ui_config({})
    except Exception as e:
        # Initialize with defaults on error
        ui_utils.initialize_ui_config({})
        if verbose:
            print(ui_utils.format_warning(f"Config load warning: {e}", colored=True))

    # Setup signal handlers
    signal.signal(signal.SIGINT, signal_handler)
    signal.signal(signal.SIGTERM, signal_handler)

    # Generate session ID
    global session_id
    session_id = datetime.now().strftime("%Y%m%d_%H%M%S")
    ctx.obj["session_id"] = session_id

    # If no subcommand, show help
    if ctx.invoked_subcommand is None:
        if not quiet:
            print_banner()
        click.echo(ctx.get_help())


@cli.command()
@click.option("--enable-vhdx", is_flag=True, help="Enable VHDX optimization")
@click.option("--enable-performance", is_flag=True, help="Enable performance monitoring")
@click.option("--enable-wsl", is_flag=True, help="Enable WSL optimization")
@click.option("--enable-all", is_flag=True, help="Enable all optimizations")
@click.option("--generate-report", is_flag=True, help="Generate optimization report")
@click.option("--preview", is_flag=True, help="Preview mode - no changes")
@click.pass_context
def optimize(
    ctx,
    enable_vhdx,
    enable_performance,
    enable_wsl,
    enable_all,
    generate_report,
    preview,
):
    """Run system optimization."""
    if not ctx.obj.get("quiet"):
        print_banner()

    profile = ctx.obj["profile"]
    config_file = ctx.obj["config_file"]
    verbose = ctx.obj["verbose"]
    session_id = ctx.obj["session_id"]

    print(ui_utils.format_info("Starting optimization session...", colored=True))
    print(f"   Profile: {Fore.GREEN}{profile}{Style.RESET_ALL}")
    print(f"   Session ID: {Fore.YELLOW}{session_id}{Style.RESET_ALL}")

    if preview:
        print(ui_utils.format_warning("PREVIEW MODE - No changes will be made", colored=True))
        print()

    # Load configuration
    config_manager = ConfigurationManager(config_file)
    config = config_manager.load_configuration(profile)

    results = {"session_id": session_id, "profile": profile, "operations": []}

    # Windows optimization
    if config["windows_optimization"]["clean_cache"]:
        print(f"\n{Fore.CYAN}=== Windows Optimization ==={Style.RESET_ALL}")
        win_opt = WindowsOptimization(config["windows_optimization"], verbose)

        if not preview:
            cache_result = win_opt.optimize_cache(
                aggressive=config["windows_optimization"]["aggressive_cleanup"]
            )
            results["operations"].append({"type": "windows_cache", "result": cache_result})

            if config["windows_optimization"]["optimize_memory"]:
                memory_result = win_opt.optimize_memory()
                results["operations"].append({"type": "windows_memory", "result": memory_result})

            if config["windows_optimization"]["optimize_services"]:
                service_result = win_opt.optimize_services(
                    safe_mode=config["windows_optimization"]["safe_mode"]
                )
                results["operations"].append({"type": "windows_services", "result": service_result})

            results["windows_summary"] = win_opt.get_summary()

    # WSL optimization
    if enable_wsl or enable_all:
        print(f"\n{Fore.CYAN}=== WSL Optimization ==={Style.RESET_ALL}")
        wsl_opt = WSLOptimization(config["wsl_optimization"], verbose)

        distributions = wsl_opt.discover_distributions()

        if not preview and distributions:
            for distro in distributions:
                distro_result = wsl_opt.optimize_distribution(
                    distro.name,
                    clean_cache=config["wsl_optimization"]["clean_package_cache"],
                )
                results["operations"].append({"type": f"wsl_{distro.name}", "result": distro_result})

                if enable_vhdx or enable_all:
                    if config["wsl_optimization"]["compress_vhdx"]:
                        vhdx_result = wsl_opt.compress_vhdx(distro.name)
                        results["operations"].append(
                            {"type": f"wsl_vhdx_{distro.name}", "result": vhdx_result}
                        )

            results["wsl_summary"] = wsl_opt.get_summary()

    # VHDX optimization
    if enable_vhdx or enable_all:
        print(f"\n{Fore.CYAN}=== VHDX Optimization ==={Style.RESET_ALL}")
        vhdx_engine = VHDXCompressionEngine(config["vhdx_optimization"], verbose)

        vhdx_files = vhdx_engine.discover_vhdx_files(
            minimum_size_mb=config["vhdx_optimization"]["minimum_file_size_mb"]
        )

        if not preview and vhdx_files:
            optimization_result = vhdx_engine.optimize_all(
                create_backup=config["vhdx_optimization"]["create_backup"],
                optimization_level=config["vhdx_optimization"]["optimization_level"],
                parallel=config["vhdx_optimization"]["parallel_processing"],
            )
            results["operations"].append({"type": "vhdx_batch", "result": optimization_result})
            results["vhdx_summary"] = vhdx_engine.get_summary()

    # Performance monitoring
    if enable_performance or enable_all:
        print(f"\n{Fore.CYAN}=== Performance Monitoring ==={Style.RESET_ALL}")
        perf_analytics = PerformanceAnalytics(config["performance_monitoring"], verbose)

        if not preview:
            monitoring_result = perf_analytics.start_monitoring(
                duration_minutes=config["performance_monitoring"]["monitoring_duration_minutes"],
                interval_seconds=config["performance_monitoring"]["sample_interval_seconds"],
                realtime_display=config["performance_monitoring"]["enable_realtime_display"],
            )
            results["operations"].append({"type": "performance_monitoring", "result": monitoring_result})
            results["performance_summary"] = perf_analytics.generate_summary()

    # Generate report
    if generate_report and not preview:
        print(f"\n{Fore.CYAN}=== Generating Report ==={Style.RESET_ALL}")
        report_dir = Path("reports")
        report_dir.mkdir(exist_ok=True)

        report_file = report_dir / f"optimization-report-{session_id}.json"

        results["timestamp"] = datetime.now().isoformat()
        results["environment"] = config.get("environment", {})

        with open(report_file, "w") as f:
            json.dump(results, f, indent=2)

        print(ui_utils.format_success(f"Report saved to: {report_file}", colored=True))

    # Print summary
    print(f"\n{Fore.GREEN}{'=' * 70}{Style.RESET_ALL}")
    print(ui_utils.format_success("Optimization Complete!", colored=True))
    print(f"{Fore.GREEN}{'=' * 70}{Style.RESET_ALL}")
    print(f"   Session ID: {session_id}")
    print(f"   Total operations: {len(results['operations'])}")

    if "windows_summary" in results:
        print(f"\n   Windows optimization:")
        print(f"     Space reclaimed: {results['windows_summary']['total_space_reclaimed_mb']:.2f} MB")
        print(f"     Files removed: {results['windows_summary']['total_files_removed']}")

    if "wsl_summary" in results:
        print(f"\n   WSL optimization:")
        print(f"     Space reclaimed: {results['wsl_summary']['total_space_reclaimed_mb']:.2f} MB")
        print(f"     Distributions: {results['wsl_summary']['distributions_count']}")

    if "vhdx_summary" in results:
        print(f"\n   VHDX optimization:")
        print(f"     Space saved: {results['vhdx_summary']['total_space_saved_mb']:.2f} MB")
        print(f"     Files optimized: {results['vhdx_summary']['vhdx_files_count']}")

    print()


@cli.command()
@click.pass_context
def list_profiles(ctx):
    """List available optimization profiles."""
    config_file = ctx.obj["config_file"]
    config_manager = ConfigurationManager(config_file)

    profiles = config_manager.list_profiles()

    print(f"\n{Fore.CYAN}Available Optimization Profiles:{Style.RESET_ALL}\n")
    for profile in profiles:
        print(f"  - {Fore.GREEN}{profile}{Style.RESET_ALL}")
    print()


@cli.command()
@click.pass_context
def discover(ctx):
    """Discover WSL distributions and VHDX files."""
    if not ctx.obj.get("quiet"):
        print_banner()

    verbose = ctx.obj["verbose"]

    print(ui_utils.format_info("Discovering system resources...", colored=True))
    print()

    # Discover WSL distributions
    wsl_opt = WSLOptimization({}, verbose)
    distributions = wsl_opt.discover_distributions()

    if distributions:
        print(f"\n{Fore.CYAN}WSL Distributions:{Style.RESET_ALL}")
        for distro in distributions:
            print(f"  - {distro.name}")
            print(f"      State: {distro.state}")
            print(f"      OS: {distro.os_type}")
            print(f"      Package Manager: {distro.package_manager}")
            if distro.vhdx_path:
                print(f"      VHDX: {distro.vhdx_path} ({distro.vhdx_size_gb} GB)")

    # Discover VHDX files
    vhdx_engine = VHDXCompressionEngine({}, verbose)
    vhdx_files = vhdx_engine.discover_vhdx_files()

    if vhdx_files:
        print(f"\n{Fore.CYAN}VHDX Files:{Style.RESET_ALL}")
        for vhdx in vhdx_files:
            print(f"  - {vhdx.name} ({vhdx.size_gb} GB)")
            print(f"      Path: {vhdx.path}")

    print()


@cli.command()
@click.option(
    "--duration",
    "-d",
    default=5,
    type=int,
    help="Monitoring duration in minutes",
)
@click.option(
    "--interval",
    "-i",
    default=60,
    type=int,
    help="Sampling interval in seconds",
)
@click.option("--realtime", is_flag=True, help="Display real-time metrics")
@click.option("--output", "-o", type=click.Path(), help="Output report file")
@click.pass_context
def monitor(ctx, duration, interval, realtime, output):
    """Monitor system performance."""
    if not ctx.obj.get("quiet"):
        print_banner()

    verbose = ctx.obj["verbose"]

    perf_analytics = PerformanceAnalytics({}, verbose)

    monitoring_result = perf_analytics.start_monitoring(
        duration_minutes=duration,
        interval_seconds=interval,
        realtime_display=realtime,
    )

    if output:
        perf_analytics.generate_report(output)

    print(ui_utils.format_success("Monitoring session complete", colored=True))
    print(f"   Samples collected: {monitoring_result['sample_count']}")
    print(f"   Average CPU: {monitoring_result['averages']['cpu_percent']:.1f}%")
    print(f"   Average Memory: {monitoring_result['averages']['memory_percent']:.1f}%")
    print()


@cli.command()
@click.pass_context
def version(ctx):
    """Show version information."""
    from optimize_windows_wsl import __version__

    print(f"\n{Fore.CYAN}optimize-windows-wsl version {__version__}{Style.RESET_ALL}\n")


def main():
    """Main entry point."""
    try:
        cli(obj={})
    except KeyboardInterrupt:
        print(ui_utils.format_warning("Interrupted by user", colored=True))
        cleanup_and_exit(130)
    except Exception as e:
        print(ui_utils.format_error(f"Error: {e}", colored=True))
        cleanup_and_exit(1)


if __name__ == "__main__":
    main()
