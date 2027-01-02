// One JSON request per line. Reject only declared domain failures.
import {readFileSync} from "node:fs";
import {pathToFileURL} from "node:url";
import {basename, dirname, resolve} from "node:path";
const path = resolve(process.argv[2]);
const mod = await import(pathToFileURL(path).href);
const table = mod.rules instanceof Map ? mod.rules : new Map(Object.entries(mod.rules));
const legacy = new Set(JSON.parse(readFileSync(new URL("rejections.json", import.meta.url), "utf8"))
  [basename(dirname(path))]?.javascript ?? []);

function invoke(id, args) {
  if (typeof id !== "string" || !/^[1-9][0-9]*\/[^/\s]+$/.test(id)) throw Error("invalid rule ID");
  const [prefix, local] = id.split("/");
  const f = table.get(id) ?? (prefix === mod.TOPIC ? table.get(local) : undefined);
  if (typeof f !== "function") throw Error("no rule " + id);
  if (!Array.isArray(args) || args.length !== f.length) return {s:"reject"};
  try {
    return {s:"ok", v:f(...args)};
  } catch (err) {
    if ((err?.constructor === RangeError && legacy.has(err.message)
         && (err.message !== "H20 fixed-point overflow" ||
             (id === "2/contrast.nested" && args[0] === "nested"))) ||
        (mod.DomainError && mod.DomainError.prototype instanceof Error &&
         ![RangeError, TypeError, SyntaxError, ReferenceError, EvalError, URIError].includes(mod.DomainError) &&
         err instanceof mod.DomainError)) return {s:"reject"};
    throw err;
  }
}

const out = [];
for (const line of readFileSync(0,"utf8").split("\n")) {
  if (!line) continue;
  try {
    const [id,args] = JSON.parse(line);
    out.push(JSON.stringify(invoke(id,args), (k,x) => {
      if (["undefined","function","symbol"].includes(typeof x) || typeof x === "number" && !Number.isFinite(x))
        throw Error("unserializable field " + k);
      return x;
    }));
  } catch (err) {
    out.push(JSON.stringify({s:"error", e:String(err).slice(0,100)}));
  }
}
process.stdout.write(out.join("\n")+"\n");
