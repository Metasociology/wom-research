# SPDX-License-Identifier: Apache-2.0
"""Run public examples or check documentation from a clean repository root."""
import argparse
import csv
import json
from pathlib import Path
import posixpath
import sqlite3
import re
import subprocess
import sys
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parents[1]
LANGUAGES = {"en": "", "ko": ".ko", "ja": ".ja", "es": ".es", "pt-br": ".pt-BR"}
LABELS = ("English", "한국어", "日本語", "Español", "Português (Brasil)")


def require(ok, message):
    if not ok:
        raise ValueError(message)


def language_menu(path, text, targets, current=None):
    menu = next((s for s in text.splitlines() if "English" in s and "한국어" in s), "")
    menu = menu.replace("Português do Brasil", "Português (Brasil)")
    # Some study guides mark the current edition in bold instead of linking to it.
    items = re.findall(r"\[([^\]]+)\]\(([^)]+)\)|\*\*([^*]+)\*\*", menu)
    actual = [(label or bold, link or current) for label, link, bold in items]
    require(actual == list(zip(LABELS, targets, strict=True)), f"Language menu: {path}")


def read(name):
    def unique(pairs):
        obj = dict(pairs)
        require(len(obj) == len(pairs), f"Duplicate field in {name}")
        return obj
    return json.loads((ROOT / name).read_text("utf8"), object_pairs_hook=unique)


RELEASE = read("ci/edition-e1075d5.json")
CHECKS = read("ci/checks.json")
CROSS = "examples/cross-language"
PREVIOUS = "examples/nine-languages"
KIT = ROOT / CROSS / "kit"
sys.path.insert(0, str(KIT))
from registry import PLANS, SPECS, runtime


def public(name):
    path = ROOT / name
    require(isinstance(name, str) and name == Path(name).as_posix()
            and name.startswith(("references/", "examples/"))
            and ".." not in Path(name).parts and path.is_file() and not path.is_symlink()
            and path.resolve().is_relative_to(ROOT), f"Invalid public path: {name}")
    return name


def document_routes(groups=None):
    pending = {folder.rstrip("/") for folder, stem in groups if folder and stem == "README"} if groups else {
        p.parent.relative_to(ROOT).as_posix() for base in ("references", "examples")
        for p in (ROOT/base).rglob("README.md")}
    columns = "document_id ko en ja es pt-BR claims_or_input local_check group".split()
    routes = {}
    with (ROOT / "documents.tsv").open(encoding="utf8", newline="") as stream:
        rows = csv.DictReader(stream, delimiter="\t")
        require(rows.fieldnames == columns, "Unexpected documents.tsv columns")
        for row in rows:
            folder = row["document_id"]
            require(folder in pending and None not in row and row["group"], f"Invalid or duplicate: {folder}")
            pending.remove(folder)
            for col in columns[1:6]:
                expected = f"{folder}/README{LANGUAGES[col.lower()]}.md"
                require(public(row[col]) == expected, f"documents.tsv {col}: expected {expected}")
            paths = [row["claims_or_input"], row["local_check"]]
            for path in paths:
                if path:
                    require(public(path).startswith(folder + "/"), f"Misrouted entry in {folder}")
            for name, path in zip(("claims.json", "check.py"), paths):
                if (ROOT / folder / name).is_file():
                    require(path == folder + "/" + name, f"Missing {name} route in {folder}")
            routes[folder] = paths
    require(not pending, f"Missing documents.tsv entries: {sorted(pending)}")
    for folder, pair in RELEASE["routes"].items():
        require(folder in routes and all(not old or old == new for old, new in zip(pair, routes[folder])),
                f"Missing release route: {folder}")
    return routes


def indexed_studies():
    def parents(filename):
        return {p.parent.relative_to(ROOT).as_posix() for p in (ROOT/"references").rglob(filename)}
    folders = parents("claims.json")
    require(set(RELEASE["studies"]) <= folders == parents("schema.json"), "Missing claim index or unmatched schema")
    return sorted(folders)


def program(path):
    suffix = Path(path).suffix
    if suffix == ".py":
        return [sys.executable, "-B", "-X", "utf8"]
    if suffix in (".mjs", ".cjs", ".js"):
        return ["node"]
    raise ValueError(f"No registered interpreter for {path}")


def checks(routes):
    """Discover independent entry points. Nested fixtures belong to their versioned parents."""
    paths = {entry for _,entry in routes.values() if entry}
    for study in indexed_studies():
        require(study in routes and routes[study][0] == study+"/claims.json", study)
    for base in ("examples", "references"):
        for path in (ROOT/base).rglob("*"):
            name = path.relative_to(ROOT).as_posix()
            if name.startswith(CROSS + "/") and name.split("/")[2] in PLANS:
                continue  # vendored research sources, never independent CI entry points
            if path.is_file() and re.fullmatch(r"(?:check|[\w-]+_check|test_\w+|crosscheck(?:[._-][\w-]+)*)\.(?:py|[cm]?js)", path.name):
                paths.add(name)
    extras = CHECKS["extra"]
    require(len(set(extras)) == len(extras) and not paths.intersection(extras), "Duplicated auxiliary check")
    paths.update(extras)
    require(set(RELEASE["checks"]) <= paths, f"Missing release checks: {set(RELEASE['checks'])-paths}")
    for path in paths:
        program(public(path))
    parents = CHECKS["delegated"]
    require(parents == RELEASE["delegated"], "Only the recorded edition has delegated leaf checks")
    roots = paths - parents.keys()
    roots.remove(PREVIOUS+"/check.py")  # tested via --help in the common suite
    require(parents.keys() <= paths and set(parents.values()) <= roots and
            all(child.startswith(posixpath.dirname(parent)+"/") or
                posixpath.dirname(parent).endswith("/claims") and child == posixpath.dirname(posixpath.dirname(parent))+"/core/check.py"
                for child,parent in parents.items()), "Missing or invalid parent check")
    require(set(CHECKS["args"]) <= roots and CHECKS["args"].get("references/health-networks/check.py")==["--rust"],
            "Missing arguments or health Rust check")
    require("references/input-checks/check.py" in roots and CROSS+"/check.py" in roots,
            "Missing required live route")
    lanes = CHECKS["profiles"]
    historical = read(CROSS + "/edition-321f5eb.json")["sources"]
    require(set(lanes) == {"linux","darwin","win32"} and
            set().union(*lanes.values()) == SPECS.keys(), "Incomplete CI coverage")
    for host, names in lanes.items():
        require(len(set(names)) == len(names) and historical.keys() <= set(names) and
                all(host in SPECS[name].get("platforms", [host]) for name in names),
                f"Invalid CI profile for {host}")
    return sorted(roots - {CROSS + "/check.py"})


def invoke(path, *args):
    print("Running", path, *args, flush=True)
    subprocess.run([*program(path), path, *args], check=True, cwd=ROOT, timeout=420)


def core(args):
    print("Interpreter", sys.version, "host", sys.platform, "SQLite", sqlite3.sqlite_version,flush=True)
    invoke("ci/test_maintenance.py")
    languages = CHECKS["profiles"][sys.platform] if args.ci else args.language or []
    if args.ci:
        print("Required profile", languages, flush=True)
        for tool, options in CHECKS["versions"].items():
            if sys.platform in options["hosts"]:
                path = runtime(tool)
                require(path, f"Missing required runtime {tool}")
                print("Version:", tool, flush=True)
                info = subprocess.run([path,*options["args"]],check=True,timeout=45,
                                      stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
                print(info.stdout.decode("utf8","replace").splitlines()[0],flush=True)
    flags = [arg for name in languages for arg in ("--language", name)]
    if args.available:
        flags.append("--available")
    return subprocess.run([*program("check.py"), CROSS + "/check.py", "--run", *flags], cwd=ROOT).returncode


def studies(paths):
    import os
    # Legacy study scripts invoke perl by name, including on Windows.
    perl = runtime("perl")
    if perl:
        os.environ["PATH"] = os.pathsep.join([str(Path(perl).parent), os.environ.get("PATH","")])
    for path in paths:
        invoke(path, *CHECKS["args"].get(path, []))
    print(f"Completed {len(paths)} study entry points. Live Lean is a separate step.")


def documents():
    from jsonschema import Draft202012Validator
    from markdown_it import MarkdownIt
    from referencing import Registry

    parser = MarkdownIt("commonmark", {"html": True}).enable("table")
    files = {p.name for p in ROOT.iterdir() if p.is_file()}
    for folder in ("examples", "references", "ci", ".github/workflows"):
        for path in (ROOT / folder).rglob("*"):
            require(not path.is_symlink(), "Unexpected symlink")
            if path.is_file():
                files.add(path.relative_to(ROOT).as_posix())
    directories = {str(parent) for name in files for parent in Path(name).parents}
    directories = {s.replace(chr(92), "/") for s in directories}
    docs = {p: (ROOT / p).read_text("utf8") for p in sorted(files) if p.endswith(".md")}
    anchors, links = {}, {}
    for path, text in docs.items():
        anchors[path] = set(re.findall(r'<a\s+(?:name|id)="([^"]+)"', text, re.I))
        tokens = parser.parse(text)
        links[path] = set()
        for i, token in enumerate(tokens):
            if token.type == "heading_open":
                heading = tokens[i + 1].content
                if re.fullmatch(r"[A-Za-z0-9_-]+", heading):
                    anchors[path].add(heading.lower())
            for child in token.children or ():
                if child.type in ("link_open", "image"):
                    links[path].add(child.attrGet("href" if child.type == "link_open" else "src"))

    local = external = 0
    for name, targets in links.items():
        for link in targets:
            ref = urlsplit(link)
            if ref.scheme or ref.netloc:
                require(ref.scheme == "https" and ref.hostname, f"Invalid external link in {name}")
                external += 1
                continue
            path = posixpath.normpath(posixpath.join(posixpath.dirname(name), unquote(ref.path))) if ref.path else name
            require(path in files or path in directories, f"Missing destination in {name}: {path}")
            require(not unquote(ref.path).endswith(".en.md"), f"Use the canonical English path in {name}: {link}")
            if ref.fragment:
                require(unquote(ref.fragment) in anchors.get(path, set()), f"Missing anchor in {name}: {link}")
            local += 1
    require(docs["CLAUDE.md"].strip() == "@AGENTS.md" and "AGENTS.md" in docs, "Missing agreement")

    groups = set()
    for path, text in docs.items():
        match = re.fullmatch(r"(.*/)?(README|STUDIES|INDEX)(?:\.(?:en|ko|ja|es|pt-BR))?\.md", path)
        if match:
            groups.add(match.groups(default=""))
        sections = re.findall(r'<a (?:name|id)="(en|ko|ja|es|pt-br)">', text)
        if sections or path in ("RESEARCH.md", "LICENSING.md", "CONTRIBUTING.md"):
            require(sections == list(LANGUAGES), f"Language sections: {path}")
            language_menu(path, text, ["#" + lang for lang in LANGUAGES])
    require(("references/wom-problem/", "README") in groups,
            "Missing language group")
    checks(document_routes(groups))
    for directory, stem in sorted(groups):
        family = [stem + suffix + ".md" for suffix in LANGUAGES.values()]
        for filename in family:
            path = directory + filename
            require(path in docs and (set(family) - {filename}) <= links[path], f"Incomplete language links: {path}")
            language_menu(path, docs[path], family, filename)
            require(docs[path].startswith("# ") and len(docs[path].splitlines()) >= 5, f"Empty page: {path}")
        mirror = directory + stem + ".en.md"
        require(mirror in docs and (ROOT / mirror).read_bytes() == (ROOT / (directory + stem + ".md")).read_bytes(),
                f"Missing or stale English mirror: {mirror}")
    for lang, suffix in LANGUAGES.items():
        home, index = f"README{suffix}.md", f"INDEX{suffix}.md"
        require({index, "documents.tsv"} <= links[home], f"Missing index: {home}")
        entries = {folder + stem + suffix + ".md" for folder, stem in groups if stem in ("README", "STUDIES")}
        require(entries | {"documents.tsv"} <= links[index], f"Incomplete index: {index}")
        numbers = {a[len(lang)+1:] for a in anchors["RESEARCH.md"] if re.fullmatch(lang + r"-[0-9]+",a)}
        require(set(RELEASE["records"]) <= numbers == {a[3:] for a in anchors["RESEARCH.md"]
                if re.fullmatch(r"en-[0-9]+",a)}, f"Missing numbered research record: {lang}")
        for n in numbers:
            require(f"RESEARCH.md#{lang}-{n}" in links[home], f"Missing navigation: {lang}-{n}")
        legacy = f"{PREVIOUS}/README{suffix}.md"
        require("design" in anchors[legacy] and f"../cross-language/README{suffix}.md#design" in links[legacy],
                f"Legacy design link: {legacy}")

    for base in ("references","examples","ci"):
        for schema_path in (ROOT/base).rglob("*.schema.json"):
            schema = read(schema_path)
            Draft202012Validator.check_schema(schema)
            data_path = schema_path.with_name(schema_path.name.removesuffix(".schema.json") + ".json")
            Draft202012Validator(schema, registry=Registry()).validate(read(data_path))
    claims = 0
    studies = indexed_studies()
    for study in studies:
        folder = study + "/"
        schema = json.loads((ROOT / folder / "schema.json").read_text("utf8"))
        data = json.loads((ROOT / folder / "claims.json").read_text("utf8"))
        Draft202012Validator.check_schema(schema)
        Draft202012Validator(schema, registry=Registry()).validate(data)
        ids = set()
        for row in data["claims"]:
            key = row.get("id", row.get("claim_id"))
            require(key and key not in ids and row["locator"], f"Missing or duplicate claim in {study}")
            ids.add(key)
            if "source" in row:
                require(row["source"] in data["sources"], f"Unresolved source: {key}")
        for suffix in LANGUAGES.values():
            name = folder + "README" + suffix + ".md"
            require(all(k in docs[name] for k in ids), f"Missing claim identifier in {name}")
        claims += len(ids)
    print(f"{len(docs)} pages, {len(groups)} language groups, {local} local links, "
          f"{external} external link formats, {len(studies)} schemas, {claims} claims")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run without optimization")
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("mode", choices=("documents", "studies", "core", "examples"))
    cli.add_argument("--ci", action="store_true", help="require the current OS profile")
    cli.add_argument("--available", action="store_true", help="run available tools and exit 2 on omissions")
    cli.add_argument("--language", action="append")
    args = cli.parse_args()
    if args.mode in ("documents","studies") and (args.ci or args.available or args.language):
        cli.error("Execution options apply to core or examples only")
    if args.ci and (args.language or args.available):
        cli.error("A CI profile may not be narrowed")
    if args.mode == "documents":
        documents()
    else:
        paths = checks(document_routes())
        if args.mode in ("core","examples"):
            rc = core(args)
            if rc:
                sys.exit(rc)
        if args.mode in ("studies","examples"):
            studies(paths)
