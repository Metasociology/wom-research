// Runs the checks of the studies, opened up for other inputs.
import {rules as extra} from "./plus/extra.mjs";
export const rules = Object.fromEntries(Object.entries(extra).map(([k, f]) => ["1/" + k, f]));
