"""
UI Utilities Module
===================

Provides ASCII-only UI utilities for consistent display across all interfaces.
"""

from typing import Dict, Optional
from colorama import Fore, Style


class UIConfig:
    """UI configuration loaded from YAML."""
    
    def __init__(self, config: Optional[Dict] = None):
        """Initialize UI configuration.
        
        Args:
            config: UI configuration dictionary from YAML
        """
        if config is None:
            config = {}
        
        # Get UI display settings
        ui_display = config.get('ui_display', {})
        self.ascii_only = ui_display.get('ascii_only_mode', True)
        
        # Status symbols (ASCII-only)
        symbols = ui_display.get('symbols', {})
        self.symbols = {
            'success': symbols.get('success', '[OK]'),
            'error': symbols.get('error', '[ERROR]'),
            'warning': symbols.get('warning', '[WARN]'),
            'info': symbols.get('info', '[INFO]'),
            'progress': symbols.get('progress', '[>]'),
            'backup': symbols.get('backup', '[SAVE]'),
            'monitor': symbols.get('monitor', '[STATS]')
        }
        
        # Banner settings
        banner_cfg = ui_display.get('banner', {})
        self.banner_style = banner_cfg.get('style', 'simple')
        self.banner_width = banner_cfg.get('width', 70)
        self.banner_title = banner_cfg.get('title', 'Professional Windows & WSL Optimization Suite')
        self.banner_subtitle = banner_cfg.get('subtitle', 'Version 4.0.0')


# Global UI config instance (will be initialized by main)
_ui_config: Optional[UIConfig] = None


def initialize_ui_config(config: Dict):
    """Initialize global UI configuration.
    
    Args:
        config: Configuration dictionary from YAML
    """
    global _ui_config
    _ui_config = UIConfig(config)


def get_ui_config() -> UIConfig:
    """Get global UI configuration instance."""
    global _ui_config
    if _ui_config is None:
        _ui_config = UIConfig()
    return _ui_config


def format_success(message: str, colored: bool = True) -> str:
    """Format success message with ASCII symbol.
    
    Args:
        message: Message to format
        colored: Whether to apply color (CLI only)
    
    Returns:
        Formatted message string
    """
    config = get_ui_config()
    symbol = config.symbols['success']
    
    if colored:
        return f"{Fore.GREEN}{symbol} {message}{Style.RESET_ALL}"
    return f"{symbol} {message}"


def format_error(message: str, colored: bool = True) -> str:
    """Format error message with ASCII symbol.
    
    Args:
        message: Message to format
        colored: Whether to apply color (CLI only)
    
    Returns:
        Formatted message string
    """
    config = get_ui_config()
    symbol = config.symbols['error']
    
    if colored:
        return f"{Fore.RED}{symbol} {message}{Style.RESET_ALL}"
    return f"{symbol} {message}"


def format_warning(message: str, colored: bool = True) -> str:
    """Format warning message with ASCII symbol.
    
    Args:
        message: Message to format
        colored: Whether to apply color (CLI only)
    
    Returns:
        Formatted message string
    """
    config = get_ui_config()
    symbol = config.symbols['warning']
    
    if colored:
        return f"{Fore.YELLOW}{symbol} {message}{Style.RESET_ALL}"
    return f"{symbol} {message}"


def format_info(message: str, colored: bool = True) -> str:
    """Format info message with ASCII symbol.
    
    Args:
        message: Message to format
        colored: Whether to apply color (CLI only)
    
    Returns:
        Formatted message string
    """
    config = get_ui_config()
    symbol = config.symbols['info']
    
    if colored:
        return f"{Fore.CYAN}{symbol} {message}{Style.RESET_ALL}"
    return f"{symbol} {message}"


def print_banner() -> str:
    """Generate ASCII banner based on configuration.
    
    Returns:
        Banner string
    """
    config = get_ui_config()
    width = config.banner_width
    title = config.banner_title
    subtitle = config.banner_subtitle
    
    # Simple ASCII banner (no box-drawing characters)
    lines = []
    lines.append("=" * width)
    
    # Center title
    title_padding = (width - len(title) - 2) // 2
    lines.append(" " + " " * title_padding + title)
    
    # Center subtitle
    subtitle_padding = (width - len(subtitle) - 2) // 2
    lines.append(" " + " " * subtitle_padding + subtitle)
    
    lines.append("=" * width)
    
    return "\n".join(lines)


def create_section_header(title: str, width: int = 70) -> str:
    """Create a section header with ASCII characters.
    
    Args:
        title: Section title
        width: Total width of header
    
    Returns:
        Formatted section header
    """
    # Format: "--- Title ---"
    title_with_spaces = f" {title} "
    remaining = width - len(title_with_spaces)
    left_dashes = remaining // 2
    right_dashes = remaining - left_dashes
    
    return "-" * left_dashes + title_with_spaces + "-" * right_dashes


def create_progress_bar(current: int, total: int, width: int = 50) -> str:
    """Create ASCII progress bar.
    
    Args:
        current: Current progress value
        total: Total value
        width: Width of progress bar
    
    Returns:
        ASCII progress bar string
    """
    if total == 0:
        percentage = 0
    else:
        percentage = int((current / total) * 100)
    
    filled = int((current / total) * width) if total > 0 else 0
    bar = "#" * filled + "-" * (width - filled)
    
    return f"[{bar}] {percentage}%"


def create_table_header(columns: list, widths: list) -> str:
    """Create ASCII table header.
    
    Args:
        columns: Column names
        widths: Column widths
    
    Returns:
        Formatted table header string
    """
    # Header row
    header_parts = []
    for col, width in zip(columns, widths):
        header_parts.append(col.ljust(width))
    header = " | ".join(header_parts)
    
    # Separator row
    separator_parts = []
    for width in widths:
        separator_parts.append("-" * width)
    separator = "-+-".join(separator_parts)
    
    return f"{header}\n{separator}"


def create_table_row(values: list, widths: list) -> str:
    """Create ASCII table row.
    
    Args:
        values: Cell values
        widths: Column widths
    
    Returns:
        Formatted table row string
    """
    row_parts = []
    for val, width in zip(values, widths):
        row_parts.append(str(val).ljust(width))
    return " | ".join(row_parts)
