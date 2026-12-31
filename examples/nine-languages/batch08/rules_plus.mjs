// Runs the reference rules with the domain checks in plus/.
import {rules as health} from "./plus/health.mjs";
export const rules = Object.fromEntries(Object.entries({...health}).map(([k, f]) => ["1/" + k, f]));
