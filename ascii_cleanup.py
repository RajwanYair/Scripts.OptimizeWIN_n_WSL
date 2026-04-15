#!/usr/bin/env python3
"""
ASCII Character Replacement Utility
===================================

Utility to replace non-ASCII characters with ASCII alternatives.
"""

import re
from pathlib import Path


def replace_unicode_chars(text: str) -> str:
    """Replace Unicode characters with ASCII equivalents."""
    replacements = {
        # Box drawing characters
        '═': '=',
        '─': '-',
        '│': '|',
        '┌': '+',
        '┐': '+',
        '└': '+',
        '┘': '+',
        
        # Emoji replacements
        '🧹': '[CLEAN]',
        'ℹ️': '[INFO]',
        '⚠️': '[WARN]',
        '⚙️': '[CONFIG]',
        '💾': '[MEMORY]',
        '❌': '[ERROR]',
        '🚀': '[START]',
        '📊': '[STATS]',
        '📄': '[REPORT]',
        '🔧': '[OPTIMIZE]',
        '🗜️': '[COMPRESS]',
        '✓': '[OK]',
        '✗': '[ERROR]',
    }
    
    result = text
    for unicode_char, ascii_replacement in replacements.items():
        result = result.replace(unicode_char, ascii_replacement)
    
    return result


def process_file(file_path: Path) -> bool:
    """Process a single file to replace non-ASCII characters."""
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()
        
        # Check if file contains non-ASCII characters
        if not all(ord(char) < 128 for char in content):
            original_content = content
            content = replace_unicode_chars(content)
            
            if content != original_content:
                with open(file_path, 'w', encoding='utf-8') as f:
                    f.write(content)
                print(f"Updated: {file_path}")
                return True
    except Exception as e:
        print(f"Error processing {file_path}: {e}")
    
    return False


def main():
    """Main function to process all Python files."""
    source_dir = Path("src")
    test_dir = Path("Tests")
    
    total_files = 0
    updated_files = 0
    
    # Process all Python files
    for pattern in ["**/*.py"]:
        for directory in [source_dir, test_dir]:
            if directory.exists():
                for file_path in directory.glob(pattern):
                    total_files += 1
                    if process_file(file_path):
                        updated_files += 1
    
    print(f"\nProcessed {total_files} files, updated {updated_files} files")


if __name__ == "__main__":
    main()