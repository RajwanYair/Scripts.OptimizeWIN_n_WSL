# Test runner for all unit tests
# Usage: python run_tests.py

import sys
import pytest

if __name__ == "__main__":
    sys.exit(pytest.main(["tests/unit", "-v", "--tb=short"]))
