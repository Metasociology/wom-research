// Runs the reference rules with the domain checks in plus/.
import {rules as ties} from "./plus/ties.mjs";
export const rules = Object.fromEntries(Object.entries({...ties}).map(([k, f]) => ["1/" + k, f]));
