# SPDX-License-Identifier: Apache-2.0
"""Maintenance checks on temporary fixtures. No research cases or results are written."""
from copy import deepcopy
import hashlib
import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest

import check
from registry import checked, unique, unavailable, runtime
from harness import judge


class Maintenance(unittest.TestCase):
    def test_inventory(self):
        paths = check.checks(check.document_routes())
        self.assertIn("references/input-checks/check.py", paths)
        for ext in (".js", ".cjs", ".mjs"):
            self.assertEqual(check.program("crosscheck"+ext), ["node"])
        with self.assertRaises(ValueError):
            check.program("unrecognized.rb")
        with self.assertRaises(ValueError):
            json.loads('{"a":1,"a":1}', object_pairs_hook=unique)
        self.assertTrue(unavailable({"platforms":["unavailable"]}))
        self.assertTrue(unavailable({"run":["not-a-runtime-for-this-repository-0102"]}))

    def test_extension(self):
        with TemporaryDirectory(prefix="registry ") as temp:
            root = Path(temp)/"examples"/"cross-language"
            folder = root/"batch100"
            folder.mkdir(parents=True)
            (Path(temp)/"references"/"study").mkdir(parents=True)
            for name in ("rules.py", "cases.py", "cases.jsonl"):
                (folder/name).touch()
            one = dict(topics={"10":"references/study"}, implementations={
                "Alternate":dict(source="rules.py",run=["{python}","{source}"])},
                batches={"batch100":["Alternate"]})
            checked(one,root)
            for section, key in (("topics","010"), ("batches","missing")):
                bad = deepcopy(one)
                bad[section][key] = next(iter(one[section].values()))
                with self.assertRaises(ValueError):
                    checked(bad,root)
            (folder/"rules.rb").touch()
            with self.assertRaises(ValueError):
                checked(one,root)
            one["implementations"]["Other"] = dict(source="rules.rb",run=["ruby","{source}"])
            one["batches"]["batch100"].append("Other")
            checked(one,root)
            (folder/"rules.rb").unlink()
            with self.assertRaises(ValueError):
                checked(one,root)

    def test_compatibility(self):
        old = check.ROOT/check.PREVIOUS
        digest = hashlib.sha256((old/"index.tsv").read_bytes()).hexdigest()
        self.assertEqual(digest, check.read(check.CROSS+"/edition-321f5eb.json")["indexSHA256"])
        for name in ("check.py","kit/harness.py"):
            subprocess.run([sys.executable,"-B",old/name,"--help"],stdout=subprocess.PIPE,
                           check=True,timeout=10)

    def test_rejection(self):
        py = """TOPIC = "10"
class DomainError(ValueError): pass
def bad(): raise DomainError("domain")
RULES = {"ok": lambda: 1, "11/full": lambda: 2, "bad": bad,
         "internal": lambda: int("bad"), "write": lambda: float("nan"),
         "message": lambda: (_ for _ in ()).throw(ValueError("invalid"))}
"""
        js = """export const TOPIC = "10";
export class DomainError extends RangeError {}
export const rules = {ok:()=>1, "11/full":()=>2, bad:()=>{throw new DomainError("domain")},
    internal:()=>Array(-1), write:()=>1n, message:()=>{throw new RangeError("invalid")}};
"""
        cases = [("10/ok",[], "ok"), ("11/full",[], "ok"), ("xxok",[], "error"),
                 ("999/ok",[],"error"), ("1/ok",[],"error"), ("10/ok/tail",[],"error"),
                 ("10/bad",[],"reject"), ("10/ok",[1],"reject"), ("10/internal",[],"error"),
                 ("10/write",[],"error"), ("10/message",[],"error")]
        data = "".join(json.dumps([key,args])+"\n" for key,args,_ in cases)
        with TemporaryDirectory(prefix="검사 path ") as temp:
            for filename, body, adapter, tool in (
                    ("module.py",py,"run_py.py",[sys.executable,"-B","-I"]),
                    ("module.mjs",js,"run.mjs",["node"])):
                if tool == ["node"] and not runtime("node"):
                    print("NOT RUN: JS adapter fixture (Node unavailable)", file=sys.stderr)
                    continue  # The live driver handles strict/available/explicit-subset policies.
                source = Path(temp)/filename
                source.write_text(body,encoding="utf8")
                result = subprocess.run([*tool, check.KIT/adapter, source], input=data, cwd=temp,
                                        capture_output=True,encoding="utf8",check=True,timeout=15)
                rows = list(map(json.loads,result.stdout.splitlines()))
                self.assertEqual([r["s"] for r in rows], [s for _,_,s in cases])
                self.assertEqual([r["v"] for r in rows[:2]], [1,2])
                for row, (_,_,status) in zip(rows,cases,strict=True):
                    self.assertEqual(judge({"s":"reject"},row)=="same", status=="reject")

    def test_boundary(self):
        path = check.ROOT/check.CROSS/"batch22/cases.jsonl"
        row = json.loads(path.read_text("utf8").splitlines()[4651])
        self.assertEqual((row["n"],json.loads(row["raw"])[0]),(4652,"R13.adjusted"))
        want = row["want"]
        self.assertEqual(judge(want,want),"same")
        got = deepcopy(want)
        got["v"]["rounded"] = -99999899.999999
        self.assertEqual(judge(want,got),"diff")
        self.assertEqual(judge({"s":"reject"},{"s":"reject","v":1}),"bad-shape")
        self.assertEqual(judge({"s":"ok","v":True},{"s":"ok","v":1}),"diff")


if __name__ == "__main__":
    unittest.main()
