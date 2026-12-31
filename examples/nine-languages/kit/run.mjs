// usage: node run.mjs rules.mjs < requests. RangeError is a domain rejection, anything else an uncaught error.
import {readFileSync} from "node:fs";
import {pathToFileURL} from "node:url";
const {rules}=await import(pathToFileURL(process.argv[2]).href);
const table=rules instanceof Map?rules:new Map(Object.entries(rules));
const out=[];
for(const line of readFileSync(0,"utf8").split("\n")){
  if(!line)continue;
  const [id,args]=JSON.parse(line);const f=table.get(id)??table.get(id.slice(2));
  let r;
  try{
    if(!f)throw new Error("no rule "+id);
    if(args.length!==f.length)throw new RangeError("argument count");
    const v=f(...args);
    const bad=[];const s=JSON.stringify({s:"ok",v},(k,x)=>{if(x===undefined||typeof x==="number"&&!Number.isFinite(x))bad.push(k);return x});
    r=bad.length?JSON.stringify({s:"error",e:"unserializable: "+bad.join()}):s;
  }catch(e){r=JSON.stringify(e instanceof RangeError?{s:"reject"}:{s:"error",e:e.constructor.name+": "+e.message.slice(0,80)})}
  out.push(r);
}
process.stdout.write(out.join("\n")+"\n");
