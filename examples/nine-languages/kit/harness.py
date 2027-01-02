# SPDX-License-Identifier: Apache-2.0
"""Compatibility entry point. The implementation lives in cross-language."""
from pathlib import Path
import runpy

if __name__ == "__main__":
    runpy.run_path(str(Path(__file__).resolve().parents[2] / "cross-language/kit/harness.py"), run_name="__main__")
