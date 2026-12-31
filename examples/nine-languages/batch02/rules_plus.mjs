// Runs the reference rules with the domain checks in plus/.
import {rules as fields} from "./plus/fields.mjs";
export const rules = Object.fromEntries(Object.entries({...fields}).map(([k, f]) => ["1/" + k, f]));
