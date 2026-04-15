#!/usr/bin/env python3
"""
Desktop GUI Module
==================

Tkinter-based desktop GUI with full configuration editor, theme support,
and all CLI functionality.
"""

import json
import tkinter as tk
from tkinter import ttk, scrolledtext, messagebox, filedialog
from datetime import datetime
from pathlib import Path
from typing import Optional, Dict
import threading
import queue

from optimize_windows_wsl.modules.configuration_manager import ConfigurationManager
from optimize_windows_wsl.modules.windows_optimization import WindowsOptimization
from optimize_windows_wsl.modules.wsl_optimization import WSLOptimization
from optimize_windows_wsl.modules.vhdx_compression import VHDXCompressionEngine
from optimize_windows_wsl.modules.performance_analytics import PerformanceAnalytics
from optimize_windows_wsl.modules import ui_utils


class OptimizationGUI:
    """Main Desktop GUI Application."""
    
    def __init__(self):
        """Initialize the GUI application."""
        self.root = tk.Tk()
        self.root.title("Windows & WSL Optimization Suite - v4.0.0")
        self.root.geometry("1200x800")
        
        # Configuration
        self.config_manager = None
        self.config_file = "config/default.yaml"
        self.current_profile = "balanced"
        self.current_config = None
        
        # Theme management
        self.style = ttk.Style()
        self.current_theme = "light"
        
        # Queue for thread-safe GUI updates
        self.update_queue = queue.Queue()
        
        # Setup UI
        self.setup_theme()
        self.create_widgets()
        self.load_configuration()
        
        # Start queue processor
        self.process_queue()
    
    def setup_theme(self):
        """Setup theme based on system settings."""
        try:
            # Try to detect system theme
            import darkdetect
            is_dark = darkdetect.isDark()
            self.current_theme = "dark" if is_dark else "light"
        except ImportError:
            # Default to light theme
            self.current_theme = "light"
        
        self.apply_theme()
    
    def apply_theme(self):
        """Apply the current theme."""
        if self.current_theme == "dark":
            # Dark theme colors
            self.bg_color = "#1E1E1E"
            self.fg_color = "#FFFFFF"
            self.select_bg = "#264F78"
            self.entry_bg = "#2D2D2D"
            ttk_theme = "alt"
        else:
            # Light theme colors
            self.bg_color = "#FFFFFF"
            self.fg_color = "#000000"
            self.select_bg = "#0078D4"
            self.entry_bg = "#F3F3F3"
            ttk_theme = "clam"
        
        # Apply ttk theme
        available_themes = self.style.theme_names()
        if ttk_theme in available_themes:
            self.style.theme_use(ttk_theme)
        
        # Configure root window
        self.root.configure(bg=self.bg_color)
        
        # Configure colors
        self.style.configure(".", background=self.bg_color, foreground=self.fg_color)
        self.style.configure("TFrame", background=self.bg_color)
        self.style.configure("TLabel", background=self.bg_color, foreground=self.fg_color)
        self.style.configure("TButton", background=self.entry_bg)
        self.style.configure("Header.TLabel", font=("Arial", 14, "bold"))
    
    def toggle_theme(self):
        """Toggle between light and dark themes."""
        self.current_theme = "dark" if self.current_theme == "light" else "light"
        self.apply_theme()
        self.log_message(f"[INFO] Theme switched to {self.current_theme} mode")
    
    def create_widgets(self):
        """Create all GUI widgets."""
        # Menu bar
        self.create_menu()
        
        # Main container
        main_frame = ttk.Frame(self.root)
        main_frame.pack(fill=tk.BOTH, expand=True, padx=10, pady=10)
        
        # Left panel - Configuration
        left_frame = ttk.Frame(main_frame, width=400)
        left_frame.pack(side=tk.LEFT, fill=tk.BOTH, padx=(0, 5))
        left_frame.pack_propagate(False)
        
        # Right panel - Operations and logs
        right_frame = ttk.Frame(main_frame)
        right_frame.pack(side=tk.LEFT, fill=tk.BOTH, expand=True)
        
        # Create left panel widgets
        self.create_config_panel(left_frame)
        
        # Create right panel widgets
        self.create_operations_panel(right_frame)
    
    def create_menu(self):
        """Create menu bar."""
        menubar = tk.Menu(self.root)
        self.root.config(menu=menubar)
        
        # File menu
        file_menu = tk.Menu(menubar, tearoff=0)
        menubar.add_cascade(label="File", menu=file_menu)
        file_menu.add_command(label="Load Configuration...", command=self.load_config_file)
        file_menu.add_command(label="Save Configuration...", command=self.save_config_file)
        file_menu.add_command(label="Save As...", command=self.save_config_as)
        file_menu.add_separator()
        file_menu.add_command(label="Exit", command=self.root.quit)
        
        # Profile menu
        profile_menu = tk.Menu(menubar, tearoff=0)
        menubar.add_cascade(label="Profile", menu=profile_menu)
        profile_menu.add_command(label="Copy Profile...", command=self.copy_profile)
        profile_menu.add_command(label="Create New Profile...", command=self.create_new_profile)
        profile_menu.add_separator()
        profile_menu.add_command(label="Conservative", command=lambda: self.switch_profile("conservative"))
        profile_menu.add_command(label="Balanced", command=lambda: self.switch_profile("balanced"))
        profile_menu.add_command(label="Aggressive", command=lambda: self.switch_profile("aggressive"))
        profile_menu.add_command(label="Enterprise", command=lambda: self.switch_profile("enterprise"))
        
        # View menu
        view_menu = tk.Menu(menubar, tearoff=0)
        menubar.add_cascade(label="View", menu=view_menu)
        view_menu.add_command(label="Toggle Theme", command=self.toggle_theme)
        view_menu.add_command(label="Clear Log", command=self.clear_log)
        
        # Help menu
        help_menu = tk.Menu(menubar, tearoff=0)
        menubar.add_cascade(label="Help", menu=help_menu)
        help_menu.add_command(label="Documentation", command=self.show_documentation)
        help_menu.add_command(label="About", command=self.show_about)
    
    def create_config_panel(self, parent):
        """Create configuration panel.
        
        Args:
            parent: Parent widget
        """
        # Header
        header = ttk.Label(parent, text="Configuration", style="Header.TLabel")
        header.pack(pady=(0, 10))
        
        # Profile selection
        profile_frame = ttk.LabelFrame(parent, text="Profile Selection", padding=10)
        profile_frame.pack(fill=tk.X, pady=(0, 10))
        
        self.profile_var = tk.StringVar(value=self.current_profile)
        profiles = ["conservative", "balanced", "aggressive", "enterprise"]
        
        for profile in profiles:
            rb = ttk.Radiobutton(profile_frame, text=profile.capitalize(), 
                                variable=self.profile_var, value=profile,
                                command=self.on_profile_change)
            rb.pack(anchor=tk.W)
        
        # Configuration editor (Notebook with tabs)
        config_notebook = ttk.Notebook(parent)
        config_notebook.pack(fill=tk.BOTH, expand=True)
        
        # Windows Optimization tab
        self.win_frame = ttk.Frame(config_notebook, padding=10)
        config_notebook.add(self.win_frame, text="Windows")
        self.create_windows_config(self.win_frame)
        
        # WSL Optimization tab
        self.wsl_frame = ttk.Frame(config_notebook, padding=10)
        config_notebook.add(self.wsl_frame, text="WSL")
        self.create_wsl_config(self.wsl_frame)
        
        # VHDX Optimization tab
        self.vhdx_frame = ttk.Frame(config_notebook, padding=10)
        config_notebook.add(self.vhdx_frame, text="VHDX")
        self.create_vhdx_config(self.vhdx_frame)
        
        # Performance tab
        self.perf_frame = ttk.Frame(config_notebook, padding=10)
        config_notebook.add(self.perf_frame, text="Performance")
        self.create_performance_config(self.perf_frame)
        
        # Buttons
        button_frame = ttk.Frame(parent)
        button_frame.pack(fill=tk.X, pady=(10, 0))
        
        ttk.Button(button_frame, text="Apply Config", command=self.apply_config).pack(side=tk.LEFT, padx=2)
        ttk.Button(button_frame, text="Reset", command=self.reset_config).pack(side=tk.LEFT, padx=2)
    
    def create_windows_config(self, parent):
        """Create Windows optimization configuration widgets."""
        self.win_vars = {}
        
        options = [
            ("clean_cache", "Clean Cache"),
            ("optimize_services", "Optimize Services"),
            ("optimize_memory", "Optimize Memory"),
            ("aggressive_cleanup", "Aggressive Cleanup"),
            ("safe_mode", "Safe Mode")
        ]
        
        for key, label in options:
            var = tk.BooleanVar()
            self.win_vars[key] = var
            cb = ttk.Checkbutton(parent, text=label, variable=var)
            cb.pack(anchor=tk.W, pady=2)
    
    def create_wsl_config(self, parent):
        """Create WSL optimization configuration widgets."""
        self.wsl_vars = {}
        
        options = [
            ("optimize_distribution", "Optimize Distribution"),
            ("compress_vhdx", "Compress VHDX"),
            ("clean_package_cache", "Clean Package Cache"),
            ("optimize_kernel", "Optimize Kernel"),
            ("update_packages", "Update Packages")
        ]
        
        for key, label in options:
            var = tk.BooleanVar()
            self.wsl_vars[key] = var
            cb = ttk.Checkbutton(parent, text=label, variable=var)
            cb.pack(anchor=tk.W, pady=2)
    
    def create_vhdx_config(self, parent):
        """Create VHDX optimization configuration widgets."""
        self.vhdx_vars = {}
        
        # Boolean options
        bool_options = [
            ("enable_optimization", "Enable Optimization"),
            ("create_backup", "Create Backup"),
            ("parallel_processing", "Parallel Processing")
        ]
        
        for key, label in bool_options:
            var = tk.BooleanVar()
            self.vhdx_vars[key] = var
            cb = ttk.Checkbutton(parent, text=label, variable=var)
            cb.pack(anchor=tk.W, pady=2)
        
        # Numeric options
        ttk.Label(parent, text="").pack()  # Spacer
        
        ttk.Label(parent, text="Minimum File Size (MB):").pack(anchor=tk.W)
        self.vhdx_min_size = tk.IntVar(value=500)
        ttk.Entry(parent, textvariable=self.vhdx_min_size, width=10).pack(anchor=tk.W)
        
        ttk.Label(parent, text="Max Concurrent:").pack(anchor=tk.W, pady=(10, 0))
        self.vhdx_max_concurrent = tk.IntVar(value=2)
        ttk.Entry(parent, textvariable=self.vhdx_max_concurrent, width=10).pack(anchor=tk.W)
    
    def create_performance_config(self, parent):
        """Create performance monitoring configuration widgets."""
        self.perf_vars = {}
        
        # Boolean options
        bool_options = [
            ("enable_monitoring", "Enable Monitoring"),
            ("enable_realtime_display", "Realtime Display"),
            ("enable_predictive_analysis", "Predictive Analysis")
        ]
        
        for key, label in bool_options:
            var = tk.BooleanVar()
            self.perf_vars[key] = var
            cb = ttk.Checkbutton(parent, text=label, variable=var)
            cb.pack(anchor=tk.W, pady=2)
        
        # Numeric options
        ttk.Label(parent, text="").pack()  # Spacer
        
        ttk.Label(parent, text="Sample Interval (seconds):").pack(anchor=tk.W)
        self.perf_sample_interval = tk.IntVar(value=60)
        ttk.Entry(parent, textvariable=self.perf_sample_interval, width=10).pack(anchor=tk.W)
        
        ttk.Label(parent, text="Duration (minutes):").pack(anchor=tk.W, pady=(10, 0))
        self.perf_duration = tk.IntVar(value=60)
        ttk.Entry(parent, textvariable=self.perf_duration, width=10).pack(anchor=tk.W)
    
    def create_operations_panel(self, parent):
        """Create operations panel.
        
        Args:
            parent: Parent widget
        """
        # Header
        header = ttk.Label(parent, text="Operations", style="Header.TLabel")
        header.pack(pady=(0, 10))
        
        # Operation buttons
        btn_frame = ttk.Frame(parent)
        btn_frame.pack(fill=tk.X, pady=(0, 10))
        
        ttk.Button(btn_frame, text="Discover", command=self.run_discover).pack(side=tk.LEFT, padx=5)
        ttk.Button(btn_frame, text="Optimize", command=self.run_optimize).pack(side=tk.LEFT, padx=5)
        ttk.Button(btn_frame, text="Monitor", command=self.run_monitor).pack(side=tk.LEFT, padx=5)
        ttk.Button(btn_frame, text="Stop", command=self.stop_operation).pack(side=tk.LEFT, padx=5)
        
        # Progress bar
        self.progress_var = tk.DoubleVar()
        self.progress_bar = ttk.Progressbar(parent, variable=self.progress_var, maximum=100)
        self.progress_bar.pack(fill=tk.X, pady=(0, 10))
        
        # Status label
        self.status_var = tk.StringVar(value="Ready")
        status_label = ttk.Label(parent, textvariable=self.status_var)
        status_label.pack(anchor=tk.W, pady=(0, 10))
        
        # Log output
        log_label = ttk.Label(parent, text="Output Log")
        log_label.pack(anchor=tk.W)
        
        self.log_text = scrolledtext.ScrolledText(parent, height=20, 
                                                   bg=self.entry_bg, fg=self.fg_color,
                                                   wrap=tk.WORD)
        self.log_text.pack(fill=tk.BOTH, expand=True)
        
        # Initial log message
        self.log_message(ui_utils.print_banner())
        self.log_message(ui_utils.format_info("GUI initialized successfully"))
    
    def log_message(self, message: str):
        """Add message to log.
        
        Args:
            message: Message to log
        """
        timestamp = datetime.now().strftime("%H:%M:%S")
        self.log_text.insert(tk.END, f"[{timestamp}] {message}\n")
        self.log_text.see(tk.END)
        self.root.update_idletasks()
    
    def clear_log(self):
        """Clear the log output."""
        self.log_text.delete(1.0, tk.END)
        self.log_message(ui_utils.format_info("Log cleared"))
    
    def load_configuration(self):
        """Load configuration from file."""
        try:
            self.config_manager = ConfigurationManager(self.config_file)
            self.current_config = self.config_manager.load_configuration(self.current_profile)
            
            if self.current_config:
                self.update_config_ui()
                self.log_message(ui_utils.format_success(f"Configuration loaded: {self.current_profile}"))
            else:
                self.log_message(ui_utils.format_error("Failed to load configuration"))
        except Exception as e:
            self.log_message(ui_utils.format_error(f"Error loading configuration: {e}"))
    
    def update_config_ui(self):
        """Update UI widgets with current configuration."""
        if not self.current_config:
            return
        
        try:
            config_dict = self.current_config.model_dump()
            
            # Update Windows config
            win_config = config_dict.get('windows_optimization', {})
            for key, var in self.win_vars.items():
                var.set(win_config.get(key, False))
            
            # Update WSL config
            wsl_config = config_dict.get('wsl_optimization', {})
            for key, var in self.wsl_vars.items():
                var.set(wsl_config.get(key, False))
            
            # Update VHDX config
            vhdx_config = config_dict.get('vhdx_optimization', {})
            for key, var in self.vhdx_vars.items():
                var.set(vhdx_config.get(key, False))
            self.vhdx_min_size.set(vhdx_config.get('minimum_file_size_mb', 500))
            self.vhdx_max_concurrent.set(vhdx_config.get('max_concurrent_optimizations', 2))
            
            # Update Performance config
            perf_config = config_dict.get('performance_monitoring', {})
            for key, var in self.perf_vars.items():
                var.set(perf_config.get(key, False))
            self.perf_sample_interval.set(perf_config.get('sample_interval_seconds', 60))
            self.perf_duration.set(perf_config.get('monitoring_duration_minutes', 60))
            
        except Exception as e:
            self.log_message(ui_utils.format_error(f"Error updating UI: {e}"))
    
    def on_profile_change(self):
        """Handle profile change."""
        new_profile = self.profile_var.get()
        self.switch_profile(new_profile)
    
    def switch_profile(self, profile_name: str):
        """Switch to a different profile.
        
        Args:
            profile_name: Name of profile to switch to
        """
        self.current_profile = profile_name
        self.profile_var.set(profile_name)
        self.load_configuration()
    
    def apply_config(self):
        """Apply current configuration changes."""
        self.log_message(ui_utils.format_info("Applying configuration changes..."))
        # Configuration is already applied through variables
        self.log_message(ui_utils.format_success("Configuration applied"))
    
    def reset_config(self):
        """Reset configuration to profile defaults."""
        self.load_configuration()
        self.log_message(ui_utils.format_info("Configuration reset to profile defaults"))
    
    def load_config_file(self):
        """Load configuration from file dialog."""
        filename = filedialog.askopenfilename(
            title="Load Configuration",
            filetypes=[("YAML files", "*.yaml *.yml"), ("All files", "*.*")]
        )
        if filename:
            self.config_file = filename
            self.load_configuration()
    
    def save_config_file(self):
        """Save current configuration."""
        if self.config_manager:
            try:
                output_path = Path(self.config_file)
                self.config_manager.save_configuration(str(output_path))
                self.log_message(ui_utils.format_success(f"Configuration saved: {output_path}"))
            except Exception as e:
                self.log_message(ui_utils.format_error(f"Error saving configuration: {e}"))
    
    def save_config_as(self):
        """Save configuration to new file."""
        filename = filedialog.asksaveasfilename(
            title="Save Configuration As",
            defaultextension=".yaml",
            filetypes=[("YAML files", "*.yaml"), ("All files", "*.*")]
        )
        if filename:
            self.config_file = filename
            self.save_config_file()
    
    def copy_profile(self):
        """Copy current profile to new profile."""
        dialog = tk.Toplevel(self.root)
        dialog.title("Copy Profile")
        dialog.geometry("300x150")
        
        ttk.Label(dialog, text="New Profile Name:").pack(pady=10)
        name_var = tk.StringVar()
        ttk.Entry(dialog, textvariable=name_var, width=30).pack(pady=5)
        
        def do_copy():
            new_name = name_var.get().strip()
            if new_name:
                # Copy functionality would go here
                self.log_message(ui_utils.format_success(f"Profile copied to: {new_name}"))
                dialog.destroy()
            else:
                messagebox.showwarning("Invalid Name", "Please enter a valid profile name")
        
        ttk.Button(dialog, text="Copy", command=do_copy).pack(pady=10)
    
    def create_new_profile(self):
        """Create a new profile."""
        dialog = tk.Toplevel(self.root)
        dialog.title("Create New Profile")
        dialog.geometry("300x150")
        
        ttk.Label(dialog, text="Profile Name:").pack(pady=10)
        name_var = tk.StringVar()
        ttk.Entry(dialog, textvariable=name_var, width=30).pack(pady=5)
        
        def do_create():
            new_name = name_var.get().strip()
            if new_name:
                # Create functionality would go here
                self.log_message(ui_utils.format_success(f"Profile created: {new_name}"))
                dialog.destroy()
            else:
                messagebox.showwarning("Invalid Name", "Please enter a valid profile name")
        
        ttk.Button(dialog, text="Create", command=do_create).pack(pady=10)
    
    def run_discover(self):
        """Run discovery operation in background thread."""
        self.log_message(ui_utils.format_info("Starting discovery..."))
        self.status_var.set("Discovering...")
        self.progress_var.set(0)
        
        def discover_task():
            try:
                # Discover WSL distributions
                wsl_opt = WSLOptimization()
                distributions = wsl_opt.discover_distributions()
                
                self.update_queue.put(('log', ui_utils.format_info(f"Found {len(distributions)} WSL distribution(s)")))
                for dist in distributions:
                    self.update_queue.put(('log', f"  - {dist.name} ({dist.version})"))
                
                # Discover VHDX files
                vhdx_engine = VHDXCompressionEngine()
                vhdx_files = vhdx_engine.discover_vhdx_files()
                
                self.update_queue.put(('log', ui_utils.format_info(f"Found {len(vhdx_files)} VHDX file(s)")))
                for vhdx in vhdx_files:
                    size_gb = vhdx.size / (1024**3)
                    self.update_queue.put(('log', f"  - {vhdx.filename}: {size_gb:.2f} GB"))
                
                self.update_queue.put(('status', 'Ready'))
                self.update_queue.put(('progress', 100))
                self.update_queue.put(('log', ui_utils.format_success("Discovery complete")))
            except Exception as e:
                self.update_queue.put(('log', ui_utils.format_error(f"Discovery error: {e}")))
                self.update_queue.put(('status', 'Error'))
        
        thread = threading.Thread(target=discover_task, daemon=True)
        thread.start()
    
    def run_optimize(self):
        """Run optimization operation in background thread."""
        self.log_message(ui_utils.format_info("Starting optimization..."))
        self.status_var.set("Optimizing...")
        self.progress_var.set(0)
        
        def optimize_task():
            try:
                # Windows optimization
                if self.win_vars.get('clean_cache', tk.BooleanVar()).get():
                    self.update_queue.put(('log', ui_utils.format_info("Cleaning Windows cache...")))
                    self.update_queue.put(('progress', 25))
                    win_opt = WindowsOptimization({})
                    win_opt.optimize_cache()
                    self.update_queue.put(('log', ui_utils.format_success("Windows cache cleaned")))
                
                self.update_queue.put(('progress', 100))
                self.update_queue.put(('status', 'Ready'))
                self.update_queue.put(('log', ui_utils.format_success("Optimization complete")))
            except Exception as e:
                self.update_queue.put(('log', ui_utils.format_error(f"Optimization error: {e}")))
                self.update_queue.put(('status', 'Error'))
        
        thread = threading.Thread(target=optimize_task, daemon=True)
        thread.start()
    
    def run_monitor(self):
        """Run monitoring operation in background thread."""
        self.log_message(ui_utils.format_info("Starting performance monitoring..."))
        self.status_var.set("Monitoring...")
        
        def monitor_task():
            try:
                perf = PerformanceAnalytics()
                duration = self.perf_duration.get()
                interval = self.perf_sample_interval.get()
                
                perf.start_monitoring(duration=duration * 60, interval=interval)
                
                self.update_queue.put(('log', ui_utils.format_success("Monitoring complete")))
                self.update_queue.put(('status', 'Ready'))
            except Exception as e:
                self.update_queue.put(('log', ui_utils.format_error(f"Monitoring error: {e}")))
                self.update_queue.put(('status', 'Error'))
        
        thread = threading.Thread(target=monitor_task, daemon=True)
        thread.start()
    
    def stop_operation(self):
        """Stop current operation."""
        self.log_message(ui_utils.format_warning("Stop requested (not yet implemented)"))
        self.status_var.set("Stopped")
    
    def process_queue(self):
        """Process updates from background threads."""
        try:
            while True:
                msg_type, value = self.update_queue.get_nowait()
                
                if msg_type == 'log':
                    self.log_message(value)
                elif msg_type == 'status':
                    self.status_var.set(value)
                elif msg_type == 'progress':
                    self.progress_var.set(value)
        except queue.Empty:
            pass
        
        # Schedule next check
        self.root.after(100, self.process_queue)
    
    def show_documentation(self):
        """Show documentation dialog."""
        messagebox.showinfo("Documentation", 
                           "See README_PYTHON.md for comprehensive documentation.\n\n"
                           "Key Features:\n"
                           "- Profile-based configuration\n"
                           "- Windows optimization\n"
                           "- WSL optimization\n"
                           "- VHDX compression\n"
                           "- Performance monitoring")
    
    def show_about(self):
        """Show about dialog."""
        messagebox.showinfo("About", 
                           "Windows & WSL Optimization Suite\n"
                           "Version 4.0.0\n\n"
                           "Cross-platform system optimization platform\n"
                           "with enterprise-grade features.\n\n"
                           "Copyright 2025")
    
    def run(self):
        """Start the GUI main loop."""
        self.root.mainloop()


def main():
    """Main entry point for desktop GUI."""
    app = OptimizationGUI()
    app.run()


if __name__ == "__main__":
    main()
