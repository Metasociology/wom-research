// Runs the reference rules with the domain checks in plus/.
import {rules as classics} from "./plus/classics.mjs";
export const rules = Object.fromEntries(Object.entries({...classics}).map(([k, f]) => ["1/" + k, f]));
