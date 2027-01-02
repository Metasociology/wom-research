"""Data-driven execution profiles. No dependency on a particular topic count."""
import json
import os
from pathlib import Path
import re
import shutil
import string
import sys

ROOT = Path(__file__).resolve().parents[1]


def require(ok, reason):
    if not ok:
        raise ValueError(reason)


def unique(items):
    data = dict(items)
    require(len(data) == len(items), "Repeated JSON field")
    return data


def load(name):
    return json.loads((ROOT / name).read_text("utf8"), object_pairs_hook=unique)


def platform_spec(spec, host=sys.platform):
    return {**spec, **spec.get("overrides", {}).get(host, {})}


def checked(config, root=ROOT):
    require(set(config) == {"topics", "implementations", "batches"}, "Registry sections")
    specs = config["implementations"]
    plans = config["batches"]
    require(all(isinstance(x, dict) and x for x in config.values()), "Empty registry")
    for code, path in config["topics"].items():
        require(re.fullmatch("[1-9][0-9]*", code) and re.fullmatch(r"(references|examples)/[\w/-]+", path)
                and (root.parents[1] / path).is_dir(), f"Topic {code}")
    choices = set(specs)
    files = set()
    for name, spec in specs.items():
        require(re.fullmatch(r"[A-Za-z][A-Za-z0-9+#.-]*", name), f"Invalid language {name}")
        require({"source", "run"} <= spec.keys() <=
                {"source", "run", "build", "concat", "platforms", "aliases", "overrides"}, name)
        for host, routes in spec.get("overrides", {}).items():
            require(re.fullmatch("[a-z0-9]+",host) and routes.keys() == {"build","run"}, host)
            for seq in routes.values():
                require(isinstance(seq,list) and seq and all(isinstance(x,str) and x for x in seq), host)
            require(any("{source}" in x for x in routes["build"]+routes["run"]), name)
        for field in ("aliases", "platforms", "build", "run", "concat"):
            if field in spec:
                seq = spec[field]
                require(isinstance(seq, list) and seq and all(isinstance(word, str) and word for word in seq),
                        f"Bad {name} {field}")
        for alias in spec.get("aliases", []):
            require(alias not in choices, f"Repeated alias: {alias}")
            choices.add(alias)
        src = spec["source"]
        require(re.fullmatch(r"[\w-]+\.[\w.-]+", src) and src not in files, f"Source {src}")
        files.add(src)
        fields = set()
        argv = spec["run"] + spec.get("build", []) + spec.get("concat", [])
        variants = [arg for override in spec.get("overrides", {}).values()
                    for seq in override.values() for arg in seq]
        require(any("{source}" in arg for arg in argv), name)
        for arg in argv + variants:
            for _, key, fmt, conv in string.Formatter().parse(arg):
                if key is not None:
                    require(key in {"python", "source", "kit", "tmp", "compile", "exe"}
                            and not fmt and not conv, f"Argument {arg}")
                    fields.add(key)
        require("source" in fields and ("concat" not in spec or "build" in spec), f"Unused source {name}")
    found = {p.name for p in root.iterdir() if p.is_dir() and
             (p.name.startswith("batch") or (p / "cases.jsonl").exists() or (p / "cases.py").exists())}
    require(found == plans.keys(), f"Batch registration: {found ^ plans.keys()}")
    used = set()
    for batch, names in plans.items():
        folder = root / batch
        require(not folder.is_symlink() and re.fullmatch(r"[\w-]+", batch), batch)
        require(isinstance(names, list) and names and len(set(names)) == len(names)
                and set(names) <= specs.keys(), f"Languages in {batch}")
        used.update(names)
        expected = {specs[k]["source"] for k in names}
        actual = {p.name for p in folder.iterdir() if p.is_file() and
                  (p.name in files or re.fullmatch(r"rules(?:[_.-].+)?", p.name, re.I))}
        require(expected == actual, f"{batch} source registration: {expected ^ actual}")
        for item in [*expected, "cases.py", "cases.jsonl"]:
            require((folder/item).is_file() and not (folder/item).is_symlink(), f"Missing {batch}/{item}")
    require(used == specs.keys(), f"Unused languages: {specs.keys()-used}")
    return config


def runtime(name):
    """Prefer explicit user/runner tool locations, then PATH and local defaults."""
    folders = {"java": "JAVA_HOME", "javac": "JAVA_HOME", "Rscript": "R_HOME",
               "julia": "JULIA_BINDIR"}
    env = folders.get(name)
    if env and os.getenv(env):
        directory = Path(os.environ[env])
        if name != "julia":
            directory /= "bin"
        found = shutil.which(name, path=str(directory))
        if found:
            return str(Path(found).absolute())
    found = shutil.which(name)
    if found:
        return str(Path(found).absolute())
    if os.name == "nt":
        patterns = {
            "Rscript": [("LOCALAPPDATA", "Programs/R/R-*/bin/Rscript.exe"),
                        ("ProgramFiles", "R/R-*/bin/Rscript.exe")],
            "julia": [("LOCALAPPDATA", "Programs/Julia-*/bin/julia.exe")],
            "csc": [("SystemRoot", "Microsoft.NET/Framework64/v4.0.30319/csc.exe")],
            "perl": [("ProgramFiles", "Git/usr/bin/perl.exe")],
        }
        if name in ("java", "javac"):
            patterns[name] = [("LOCALAPPDATA", f"Programs/Eclipse Adoptium/jdk-*/bin/{name}.exe")]
        for var, pattern in patterns.get(name, []):
            if var in os.environ:
                for path in sorted(Path(os.environ[var]).glob(pattern), reverse=True):
                    if path.is_file():
                        return str(path)
    return None


def unavailable(spec):
    spec = platform_spec(spec)
    if sys.platform not in spec.get("platforms", [sys.platform]):
        return "unsupported platform " + sys.platform
    for stage in ("build", "run"):
        if stage in spec:
            tool = spec[stage][0]
            if not tool.startswith(("{tmp}/", "{python}")) and not runtime(tool):
                return "missing executable " + tool
    return None


CONFIG = checked(load("registry.json"))
SPECS = CONFIG["implementations"]
PLANS = CONFIG["batches"]
ALIASES = {a: name for name, spec in SPECS.items() for a in spec.get("aliases", [])}
