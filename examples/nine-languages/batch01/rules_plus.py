# Runs the reference rules with the domain checks in plus/.
import importlib.util, pathlib
RULES = {}
for topic in ("theory", "networks", "health"):
    p = pathlib.Path(__file__).resolve().parent / "plus" / topic / "rules.py"
    s = importlib.util.spec_from_file_location(topic, p); m = importlib.util.module_from_spec(s); s.loader.exec_module(m)
    RULES.update({"1/" + k: f for k, f in m.RULES.items()})
