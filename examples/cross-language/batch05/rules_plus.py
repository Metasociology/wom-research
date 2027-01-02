# Runs the reference rules with the domain checks in plus/.
import importlib, pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent / "plus"))
RULES = {"1/" + k: f for m in ['fields', 'health'] for k, f in importlib.import_module(m).RULES.items()}
