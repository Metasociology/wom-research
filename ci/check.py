# SPDX-License-Identifier: Apache-2.0
"""Run public examples or check documentation from a clean repository root."""
import argparse
import csv
import json
from pathlib import Path
import posixpath
import re
import subprocess
import sys
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parents[1]
LANGUAGES = {"en": "", "ko": ".ko", "ja": ".ja", "es": ".es", "pt-br": ".pt-BR"}
LABELS = ("English", "한국어", "日本語", "Español", "Português (Brasil)")
CORE = {
    "author-order", "citation-networks", "citation-requests", "citation-window",
    "editor-comments", "prestige-review", "review-agreement",
}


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


def document_routes(groups):
    pending = {folder.rstrip("/") for folder, stem in groups if folder and stem == "README"}
    columns = "document_id ko en ja es pt-BR claims_or_input local_check group".split()
    with (ROOT / "documents.tsv").open(encoding="utf8", newline="") as stream:
        rows = csv.DictReader(stream, delimiter="\t")
        require(rows.fieldnames == columns, "Unexpected documents.tsv columns")
        for row in rows:
            folder = row["document_id"]
            require(folder in pending, f"Unknown or duplicate document: {folder}")
            pending.remove(folder)
            for col in columns[1:6]:
                expected = f"{folder}/README{LANGUAGES[col.lower()]}.md"
                require(row[col] == expected, f"documents.tsv {col}: expected {expected}")
    require(not pending, f"Missing documents.tsv entries: {sorted(pending)}")


def indexed_studies():
    folders = {p.parent.name for p in (ROOT / "references").glob("*/claims.json")}
    schemas = {p.parent.name for p in (ROOT / "references").glob("*/schema.json")}
    require(CORE <= folders == schemas, "Missing claim index or unmatched schema")
    return sorted(folders)


def examples():
    calls = 0

    def run(path, *args):
        nonlocal calls
        program = ["node"] if path.endswith((".mjs", ".cjs")) else [sys.executable, "-B"]
        print("Running", path, *args, flush=True)
        subprocess.run([*program, path, *args], check=True, cwd=ROOT, timeout=420)
        calls += 1

    run("examples/01-advice/check.py")
    run("examples/01-advice/compare_networkx.py")
    run("examples/02-third-party/check.py")
    run("examples/nine-languages/check.py")
    social = "references/social-capital/"
    run(social + "twins.py")
    for name in ("core", "claims", "arguments", "calculations", "bridges",
                 "corrections", "comparisons", "ports"):
        run(social + "studies/" + name + "/check.py")
    run(social + "studies/core/networkx_check.py")
    for name in ("arguments", "calculations"):
        run(social + "studies/" + name + "/test_mutations.py")
    run("references/health-networks/check.py", "--rust")
    for name in indexed_studies():
        directory = "references/" + name + "/"
        run(directory + "check.py")
        scripts = sorted((ROOT / directory).glob("crosscheck.*js"))
        require(len(scripts) == 1, f"Expected one JavaScript comparison in {directory}")
        run(directory + scripts[0].name)
    print(f"Completed {calls} entry points. Live Lean is a separate step.")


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
    require(len(groups) >= 25 and ("references/wom-problem/", "README") in groups,
            "Missing language group")
    document_routes(groups)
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
        for n in range(1, 17):
            require(f"{lang}-{n:02}" in anchors["RESEARCH.md"], f"Missing research record: {lang}-{n:02}")
        for n in range(9, 17):
            link = f"RESEARCH.md#{lang}-{n:02}"
            require(link in links["README" + suffix + ".md"], f"Missing navigation: {link}")

    claims = 0
    studies = indexed_studies()
    for study in studies:
        folder = "references/" + study + "/"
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
    cli.add_argument("mode", choices=("documents", "examples"))
    mode = cli.parse_args().mode
    (documents if mode == "documents" else examples)()
