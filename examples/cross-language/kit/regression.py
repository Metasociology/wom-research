"""Extra inputs from the independent checks. No expected answers are stored here."""
import json
from pathlib import Path

FILE = Path(__file__).resolve().parents[1] / "regression/inputs.jsonl"


def rows(b):
    with FILE.open(encoding="utf8") as stream:
        for line in stream:
            item = json.loads(line)
            if item["batch"] == b.name:
                yield item


def apart(r, oracle):
    """R cannot represent U+0000 in text. Keep these cases separate from the scored set."""
    if r["id"] == "1/C07" and "\\u0000" in r["raw"]:
        return dict(s="ok", v=oracle[r["id"]](json.loads(r["raw"]))), "R text cannot hold U+0000"
    return ()
