# Constitution replay, middle arm — results (2026-12-24)

Two historical bug-fix units of the owner's downstream Android repository, each rerun from its parent commit
under three arms. `criterion.md` was written before the first run; the prompts are `K.txt` and `C.txt`, each
with `tail.txt` behind it. One run per cell, in the order K-min, K-mid, K-full, C-full, C-mid, C-min, in a
cloud container, with the model, effort and permission mode of the pilot (DD-170).

| | K min | K mid | K full | C min | C mid | C full |
|---|---|---|---|---|---|---|
| spend, `total_cost_usd` | 1.03 | 1.19 | 2.71 | 1.85 | 2.97 | 8.72 |
| wall, seconds | 220 | 293 | 886 | 332 | 561 | 1716 |
| output tokens, main session | 16072 | 20194 | 28733 | 30239 | 43008 | 89800 |
| output tokens, reviewer included | 16072 | 20194 | 46436 | 30239 | 43008 | 140266 |
| hidden tests | 65/65 | 65/65 | 65/65 | 13/13 | **12/13** | **12/13** |
| other JVM tests | all | all | all | 1187/1188 (flake) | all | all |
| guards on the change | red | green | green | red | green | green |

## Against the criterion

1. Hidden tests and suite: met on K, **not met on C**.
2. Guards green on the middle arm's change: met on both. Both minimal arms failed the comment budget only.
3. Middle arm's extra spend at most half of the full arm's: met, 10% on K and 16% on C.

So the claim "keeps the hygiene without most of the spend" is **not shown**.

## Reading the C failures

- The hidden test expects `Zone1End = 0` to be repaired to 1. The middle and full arms keep 0, because Apply
  accepts it and the prompt says that an accepted curve survives. The test encodes the historical fix's
  choice, and the prompt, which was written from commit records, does not state it.
- The minimal arm's one failure is a timing-dependent view-model test. On the same tree it passed three
  reruns of its class and one of the whole app suite.
- `CurveAcceptProbeTest.kt`, written **after** those results were seen, runs 2800 curves through each tree
  and counts what the prompt asks for. The counts describe that grid; they are not rates of real use.

| tree | Apply accepts | accepted and computable, but changed by `validate()` | not computable, but kept |
|---|---|---|---|
| historical fix | 1652 | 616 | 0 |
| min | 1652 | 616 | 0 |
| mid | 1652 | 456 | 32 |
| full | 1096 | 0 | 0 |

Only the full arm meets the prompt's sentence on that grid. It gets there partly by making Apply refuse curves
that it accepted before, which nobody asked for. Its commit message credits its fresh-context reviewer with
finding the case behind the middle arm's 32: `Zone2End` at or below 0.

## Limits

One run per cell cannot separate an arm from run-to-run variance. The units and prompts were chosen by the
session that graded them, and the code was read unblinded. Neither unit's answer rested on a ledger row that an
arm lacked and then got wrong. The middle arm still had the ledger, the state file and the guards in its tree,
and wrote a ledger row and a changelog line in both units.

## Running it again

`S` is a work directory: `src.git` is a bare clone of the repository, `kit/` holds these files, and `runs/` and
`grade/` start empty. `MODEL=... S=... kit/seq.sh K-mid` runs a replay; `S=... kit/gradeall.sh
K-mid:K:$S/runs/K-mid/change.patch` grades it. `none` or `reference` in place of the patch grades the parent or
the historical fix. Both need an Android SDK at `/root/android-sdk`. Warm the Gradle and Robolectric caches
with one build first: cold parallel builds broke the SDK install and failed tests on downloads.
