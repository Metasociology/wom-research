"""Recompute all three synthetic examples with standard-library Python."""
import json
from pathlib import Path
from fractions import Fraction

import loss
import vote
import overlap

HERE = Path(__file__).resolve().parent


def reject_bad_margins():
    for bad in ([-1, 1], [1, 3], [True, 1], [1.5, 0]):
        try:
            vote.bounds(2, bad, 1)
        except ValueError:
            continue
        raise AssertionError(bad)
    assert not loss.matches(60945, 40374, -1, loss.rows[-1])


def main():
    raw = json.loads((HERE / "results.json").read_text("utf8"))
    scores = loss.solve()
    counts = vote.solve(scores)
    joint = overlap.solve(counts)
    generated = dict(loss=scores, vote=counts, overlap=joint)
    assert json.dumps(generated, sort_keys=True) == json.dumps(raw, sort_keys=True)
    assert [scores[k]["bound"] for k in ("lower", "upper")] == ["797/1706", "896/1621"]
    for key in ("lower", "upper"):
        case = scores[key]
        x = Fraction(case["bound"])
        errors = [fp + x * (case["m"] - tp) for tp, fp in case["tp_fp"]]
        assert min(errors) == errors[-1] == errors[2]  # tie with the 4-sentence model
    assert [v[2] for v in scores["fixed_m"]["gaps"]] == ["111/2", "-171/2"]
    assert [[t["loss"] for t in counts["rules"][k]] for k in ("4", "3")] == [
        ["2650", "73705/2"], ["0", "70451/2"]]
    examples = joint["examples"]
    assert [examples[i]["loss_minus_H"] for i in ("odd", "even")] == ["5/2", "-5/2"]
    reject_bad_margins()
    print("V-L 797/1706 896/1621 | V-K 4 and 3 | V-J +5/2 -5/2 | tiny", vote.tiny())


if __name__ == "__main__":
    main()
