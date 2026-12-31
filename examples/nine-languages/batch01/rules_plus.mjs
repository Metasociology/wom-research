// Runs the reference rules with the domain checks in plus/.
import {rules as c} from "./plus/theory/rules.mjs";
import {rules as a} from "./plus/networks/rules.mjs";
import {rules as b} from "./plus/health/rules.mjs";
export const rules=new Map([...c,...Object.entries(a),...b].map(([k,f])=>["1/"+k,f]));
