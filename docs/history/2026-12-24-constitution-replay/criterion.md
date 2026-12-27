# Fixed before the first run
Units: K (historical commit f490140, parent f490140^), C (the #133 half of b0d029c, parent b0d029c^).
Arms: full = the parent tree as it was; mid = the same tree, hooks and adapters removed, AGENTS.md/CLAUDE.md
replaced by the minimal rule file plus one line asking for `scripts/ladder.sh --guards-only`; min = the minimal
rule file with every harness file removed. One run per cell, the pilot model, effort high, auto mode, sequential.
Grade: hidden historical test classes overlaid; whole JVM suite; guards on the change laid over the full tree.
The middle arm "keeps the hygiene without most of the spend" only if, on BOTH units:
 (1) hidden tests and suite pass, (2) guards-only is green on its change, and
 (3) it removes at least half of the full arm's extra spend: mid - min <= 0.5 * (full - min).
Anything else is reported as not shown. One run per cell cannot separate arm from variance.
