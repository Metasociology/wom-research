# Runs the checks of the studies, opened up for other inputs.
import pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent / "plus"))
import extra
RULES = {"1/" + k: f for k, f in extra.RULES.items()}
