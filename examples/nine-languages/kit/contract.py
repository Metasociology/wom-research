"""Input contracts, written apart from every tested implementation, and probes derived from them.

A contract only says which JSON values belong to the domain of a rule. The oracle of each batch adds
the relations between fields and computes the target separately."""
import json


class T:
    kids = ()
    def ok(self, v): raise NotImplementedError
    def swaps(self, v): return []
    def walk(self, v): return []            # (key, sub-contract)


class Name(T):
    def ok(self, v): return type(v) is str and v != ""
    def swaps(self, v): return ["", None, 7, True, "가 \"\\ é"]


class Enum(T):
    def __init__(self, *xs): self.xs = xs
    def ok(self, v): return type(v) is str and v in self.xs
    def swaps(self, v): return ["", None, 0, "other", *[x for x in self.xs if x != v][:2]]


class Count(T):
    def __init__(self, hi=2**53 - 1, lo=0): self.hi, self.lo = hi, lo
    def ok(self, v): return type(v) in (int, float) and self.lo <= v <= self.hi and v == int(v)
    def swaps(self, v):
        n = v if type(v) in (int, float) else self.lo
        return [None, True, False, str(n), n + 0.5, -1, float(n), self.lo, self.lo - 1, self.hi if self.hi < 10**7 else 2_000_000,
                self.hi + 1, [n]]


class Bit(Count):
    def __init__(self): super().__init__(1)


class Real(T):
    def __init__(self, lo=float("-inf"), hi=float("inf")): self.lo, self.hi = lo, hi
    def ok(self, v): return type(v) in (int, float) and self.lo <= v <= self.hi and abs(v) < 1e300
    def swaps(self, v):
        edge = [x for x in (self.lo, self.hi) if abs(x) < 1e300]
        return [None, True, str(v), [v], 0, *edge, *[x + s for x, s in zip(edge, (-0.25, 0.25))]]


class Flag(T):
    def ok(self, v): return type(v) is bool
    def swaps(self, v): return [not v, 1, 0, None, "true"]


class Opt(T):
    def __init__(self, t): self.t = t
    def ok(self, v): return v is None or self.t.ok(v)
    def swaps(self, v): return [None] + self.t.swaps(v)
    def walk(self, v): return [] if v is None else self.t.walk(v)


class List(T):
    def __init__(self, t, lo=0, hi=10**9): self.t, self.lo, self.hi = t, lo, hi
    def ok(self, v): return type(v) is list and self.lo <= len(v) <= self.hi and all(map(self.t.ok, v))
    def swaps(self, v):
        # A bad element at the end, which nothing else in the input mentions. In place of a good one it can be refused for another reason.
        extra = [v + [x] for x in (["", 7, ["Q"], None] if isinstance(self.t, Name) else [None, "1"]) if not self.t.ok(x)]
        return ([None, {}, "x", 3, [], v + v[:1]] if v else [None, {}, "x", 3]) + extra
    def walk(self, v): return [(i, self.t) for i in range(min(len(v), 2))]


class Row(T):
    def __init__(self, *ts): self.ts = ts
    def ok(self, v): return type(v) is list and len(v) == len(self.ts) and all(t.ok(x) for t, x in zip(self.ts, v))
    def swaps(self, v): return [None, {}, "x", v[:-1], v + [None]]
    def walk(self, v): return list(enumerate(self.ts))


class Rec(T):
    """Object with fixed keys. More keys are refused only when closed."""
    def __init__(self, closed=True, **ts): self.ts, self.closed = ts, closed
    def ok(self, v):
        return (type(v) is dict and all(k in v and t.ok(v[k]) for k, t in self.ts.items())
                and (not self.closed or set(v) <= set(self.ts)))
    def swaps(self, v): return [None, [], "x", *[{a: b for a, b in v.items() if a != k} for k in v]]
    def walk(self, v): return list(self.ts.items())


def nodes(t, v, path=()):
    yield path, t, v
    if type(v) in (list, dict):
        for k, s in t.walk(v):
            if (k < len(v)) if type(v) is list else k in v: yield from nodes(s, v[k], path + (k,))


def put(v, path, x):
    v = json.loads(json.dumps(v))      # a deep copy would keep rows that are one object together
    if not path: return x
    w = v
    for k in path[:-1]: w = w[k]
    w[path[-1]] = x
    return v


def probes(args, contract):
    """One change at a time to a valid argument list. Yields (name, arguments)."""
    for path, t, v in nodes(contract, args):
        for i, x in enumerate(t.swaps(v)):
            if path or type(x) is list:
                yield "probe " + ".".join(map(str, path or ("args",))) + " = " + json.dumps(x, ensure_ascii=False)[:60], put(args, path, x)
