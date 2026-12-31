# Runs the three comparison programs, opened up for other inputs.
import pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent / "plus"))
import comparisons
RULES = {"1/" + k: f for k, f in comparisons.RULES.items()}
