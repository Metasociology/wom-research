"""Fixed examples from published margins. The reallocations are hypothetical."""
from fractions import Fraction as Q
from pathlib import Path
import json

if not __debug__:
    raise RuntimeError("Run without -O")


def contrast(s, ns, i, ni):
    if any(type(n) is not int for n in (s, ns, i, ni)):
        raise ValueError("integer counts required")
    if not (0 <= s <= ns and 0 <= i <= ni and min(ns, ni) > 0):
        raise ValueError("invalid count or empty denominator")
    return s * ni - i * ns


def floor_at(k):
    """Worst signed cross-product for a budget k in the stated range."""
    if type(k) is not int or not 0 <= k <= 30:
        raise ValueError("use budgets from 0 to 30")
    values = [contrast(127, 195+q, 201+k-q, 386-q) for q in range(k+1)]
    assert values == [9827-328*q-(195+q)*(k-q) for q in range(k+1)]
    assert min(values) == values[-1] == 9827-328*k
    return min(values)


def main():
    assert 107 <= 241 <= 932 and 94 + 149 - 59 <= 373 <= 466
    assert (127+68, 201+185, 195+386) == (195, 386, 581)
    assert round(100*(Q(127,195)-Q(201,386)),2) == Q(1306,100)
    assert Q(72,94) > Q(102,149) and Q(72,373)-Q(102,373) == Q(-30,373)
    assert Q(127,195)-Q(201,386) - (Q(127,195)-Q(202,386)) == Q(1,386)
    assert min(map(floor_at, range(30))) == 315
    assert floor_at(30) == -13
    # If an initially incorporated record is among exactly 30 changes,
    # I can retain at most 200 + 30 - q incorporated requests.
    with_one = [contrast(127,195+q,200+30-q,386-q) for q in range(31)]
    assert min(with_one) == with_one[-1] == 212
    assert contrast(128,225,200,356) == 568
    assert contrast(72,94+7,102,149-7) == -78
    for fn,args in [(floor_at,(-1,)),(floor_at,(31,)),(floor_at,(True,)),
                    (contrast,(0,0,2,3)),(contrast,(1,1,3,2)),(contrast,(1,1,1,2.5))]:
        try:
            fn(*args)
        except ValueError:
            continue
        raise AssertionError("invalid input accepted")
    answer = {
        "CR-U": [str(contrast(127,195,201,386)), "72/94", "102/149", "-30/373"],
        "CR-S": list(map(str,[floor_at(29),floor_at(30),min(with_one),contrast(128,225,200,356)])),
        "CR-M": ["72/101","102/142",str(contrast(72,101,102,142))],
    }
    data = json.loads(Path(__file__).with_name("claims.json").read_text(encoding="utf8"))
    assert len(data["claims"]) == 3
    assert {r["id"]:r["expected"] for r in data["claims"]} == answer
    for key, values in answer.items():
        print(key, *values)


if __name__ == "__main__":
    main()
