# SPDX-License-Identifier: Apache-2.0
"""Compile the existing sources with a local SDK. No project, restore, server or NuGet."""
import json
from pathlib import Path
import re
import subprocess
import sys


def installed(flag, prefix=""):
    lines = subprocess.check_output(["dotnet", flag], encoding="utf8").splitlines()
    for line in lines:
        match = re.fullmatch(re.escape(prefix) + r"(\d+)\.(\d+)\.(\d+) \[(.*)\]", line)
        if match:
            yield tuple(map(int,match.groups()[:3])), Path(match[4])


def compile_local(sources):
    runtimes = {version[:2] for version, _ in installed("--list-runtimes","Microsoft.NETCore.App ")}
    for version, home in sorted(installed("--list-sdks"), reverse=True):
        if version[:2] not in runtimes or version[0] < 8:
            continue
        compiler = home/".".join(map(str,version))/"Roslyn/bincore/csc.dll"
        base = f"{version[0]}.{version[1]}"
        refs = home.parent/"packs/Microsoft.NETCore.App.Ref"
        folders = sorted(refs.glob(base + ".*"), reverse=True)
        if not compiler.is_file() or not folders:
            continue
        libs = sorted((folders[0]/"ref"/("net"+base)).glob("*.dll"))
        if not libs:
            continue
        subprocess.run(["dotnet", compiler, "-noconfig", "-nostdlib+", "-nologo", "-optimize+",
                        "-codepage:65001", "-out:rules.dll", *["-r:"+str(p) for p in libs],
                        *sources], check=True)
        config = {"runtimeOptions":{"tfm":"net"+base,"framework":{
            "name":"Microsoft.NETCore.App","version":base+".0"}}}
        Path("rules.runtimeconfig.json").write_text(json.dumps(config), encoding="utf8")
        return
    raise SystemExit("Need .NET SDK 8+ with matching reference pack and runtime")


if __name__ == "__main__":
    compile_local(sys.argv[1:])
