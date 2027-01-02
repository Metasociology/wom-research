"""Use the repository containing this example unless WOM_INPUT names another checkout."""
import os
from pathlib import Path

INPUT = Path(os.environ.get("WOM_INPUT", Path(__file__).resolve().parents[3])).resolve()
