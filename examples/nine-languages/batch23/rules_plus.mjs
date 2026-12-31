// Runs the three comparison programs, opened up for other inputs.
import {rules as comparisons} from "./plus/comparisons.mjs";
export const rules = Object.fromEntries(Object.entries(comparisons).map(([k, f]) => ["1/" + k, f]));
