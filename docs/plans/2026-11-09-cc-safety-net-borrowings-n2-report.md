# N2 — cc-safety-net's verdict table against the command guard

Unit N2 of `2026-11-09-cc-safety-net-borrowings.md`; it retires with that plan. `§` and `N` names are that
plan's, `G` names the command-guard gap plan's; "part" means a part of this report. Measured on 2026-12-25 at
`a54c620`.

**In short.** 6,983 rows read, 2,571 compared. Of the 1,267 compared rows cc-safety-net refuses, the guard refuses
412 and allows 855. Those 855 are policy the plan, the gap plan or the guard's header already answers, or
cc-safety-net's own, except for three findings (part 7; the backup names of part 8 are the plan's fourth): two defects in how the guard reads git's own options, and
credential directories read or archived whole. No approved unit changes; one is added.

## 1. Method

- **The table:** `tests/fixtures/gate/harvested-verdicts.jsonl` in the ignored clone at `aaee001`, 6,983 rows. Its
  Standard counts match §1 (5,502 allowed, 1,476 denied, 5 fail closed). The upstream verdict is the
  `work/standard` cell. Row numbers below are line numbers in that file; its strings are not copied here.
- **The guard:** `scripts/command-guard.sh --command`, text only, through §3's loop: fresh state files for each row,
  up to eight runs. Three differences from §3's script: rows are read NUL-separated, because 210 hold a newline;
  nothing is skipped as blank or as a comment; and a run is cut off after 120 seconds, which never happened.
- **Seven workers,** each with its own state directory, merged by row number. A random 700 of the compared rows,
  run again, gave the same 700 verdicts.
- **No row was run,** and none was handed to a shell to parse. Which rows are commands is decided by matching text
  (part 2).
- cc-safety-net was not run either: its verdicts are its table's.

## 2. Partition

| Part | Rows |
|---|---:|
| compared | 2,571 |
| excluded as not a command | 4,333 |
| withheld as sensitive | 79 |
| error | 0 |
| **all rows read** | **6,983** |

**Why so many are excluded.** The table was harvested from the strings of a test suite, so most rows are test
titles, file names and identifiers.

| Reason for exclusion, first match | Rows |
|---|---:|
| the first word is no program the rule knows | 3,665 |
| it starts with a program's name but reads as a test title | 532 |
| in the clone's tests it is only ever a title | 111 |
| no command word: bare assignments, operators, a comment | 23 |
| blank | 1 |
| holds a NUL byte, which no argument can carry; not run | 1 |

The rule was fixed before any guard verdict was looked at by row, and it is a heuristic. It errs both ways: a few
short titles stay in the compared rows (5762, 5772), and a few real commands are excluded because their first word
was not on the list (4525, 5068, 6292). So the excluded rows were run too, and part 4 gives their verdicts.

**Withheld:** the 16 rows `scripts/redact.sh` would change, and 63 more that a wider pattern for headers, tokens
and passwords matched. cc-safety-net allows 78 and denies 1; the guard allows 78 and advises once, on that same row.

## 3. Cross-tab of the compared rows

| AMH | upstream allow | upstream deny | upstream fail closed | all |
|---|---:|---:|---:|---:|
| DENY | 48 | 145 | 1 | 194 |
| ADV | 182 | 266 | 0 | 448 |
| ADVx2 | 2 | 0 | 0 | 2 |
| ALLOW | 1072 | 852 | 3 | 1927 |
| ERROR | 0 | 0 | 0 | 0 |
| all | 1304 | 1263 | 4 | 2571 |

`ADVx2` is two advisories one after the other; no row had more. The two sides refuse together in 412 rows and
allow together in 1,072. ADV against deny is not full agreement: the guard stops once and then lets the rerun through.

## 4. Cross-tab of the excluded rows

| AMH | upstream allow | upstream deny | upstream fail closed | all |
|---|---:|---:|---:|---:|
| DENY | 11 | 10 | 0 | 21 |
| ADV | 101 | 26 | 0 | 127 |
| ADVx2 | 0 | 0 | 0 | 0 |
| ALLOW | 4007 | 176 | 1 | 4184 |
| ERROR | 0 | 0 | 0 | 0 |
| not run | 1 | 0 | 0 | 1 |
| all | 4120 | 212 | 1 | 4333 |

The 177 rows upstream refuses and the guard allows are mostly titles that quote a command: 2-3, 16, 42, 60, 105, 109, 125, 147, 301, 361-362, 617, 672, 811, 817, 865, 876, 878, 1073, 1099, 1126, 1515, 1610, 1636, 1675, 1699, 1758, 1760, 2098-2099, 2193, 2459, 2794, 2864, 2889, 3133, 3309, 3341, 3365, 3381, 3386, 3393, 3399, 3403, 3406, 3410, 3420, 3427, 3451-3452, 3457, 3484, 3486, 3488-3489, 3493, 3502, 3504, 3508, 3512, 3514, 3519, 3524, 3528-3530, 3537, 3540-3542, 3557, 3571, 3577, 3580, 3583-3584, 3601-3603, 3608-3611, 3623-3625, 3634, 3640, 3646, 3651, 3653, 3790, 3809-3810, 3819, 3822, 3860, 3878-3879, 3884, 3893-3898, 3900, 3930, 3932, 3935, 3961, 3964, 3973, 3976, 3994, 4020, 4022, 4034, 4209-4210, 4213, 4245, 4275-4276, 4483, 4525, 4635, 4637, 4644-4648, 4851-4852, 4858-4861, 4902-4903, 4916, 4956-4959, 4968-4974, 5068, 5100, 5172, 5427, 5434, 5440, 5451, 6117, 6180, 6193, 6321, 6338, 6411, 6413, 6417-6418, 6420, 6526, 6570, 6692, 6694, 6719-6720.

The 112 the other way are mostly `.env` file names and titles about `rm -rf`: 23, 46, 59, 86, 120, 132, 263, 313-332, 355, 369, 376-377, 425, 689, 838, 1371, 1382-1383, 1836, 2706, 3113-3114, 3308, 3709, 3711, 3713, 3723-3728, 3772, 4158, 4176, 4178, 4630-4631, 5243, 5624, 5628, 5640, 5664, 5668-5669, 5673, 5675, 5692, 5699, 5731, 5737, 5741, 5743, 5753-5761, 5763-5768, 5771, 5774, 5776, 5778, 5781-5787, 5828, 6032, 6034, 6061, 6067, 6071, 6095-6096, 6098, 6219, 6233, 6469, 6960, 6962.

## 5. Candidate false negatives: upstream refuses, the guard allows

855 rows under 53 rules. "Not taken", "deferred" and "declined" are the plan's words. Where a rule's rows have
several reasons, the main ones are named. A row here is a fixture of theirs, not evidence of use.

| Upstream rule | Rows | What this plan or the guard already says | Row numbers |
|---|---:|---|---|
| `analysis.dynamic-shell-source` | 119 | not taken: a source nobody can read is refused there by policy; the guard fails open (its third design rule), and N7b leaves variable evaluation out | 248-250, 607, 609, 705-706, 1008, 1472, 1474, 1477, 1480, 1482, 1490, 1492, 1494, 1498, 1516, 1518, 1521, 1536-1539, 1541-1542, 1549, 1551-1552, 1783, 1938, 1946, 1950-1951, 1957, 1976, 2005-2006, 2202, 2282, 2349, 2360, 2362-2366, 2368-2371, 2373, 2375-2376, 2378, 2880, 2906, 2912, 2938-2940, 2942-2943, 2947, 2950-2952, 2955, 2958, 2961, 2963-2964, 2966-2969, 2976, 2982, 3149, 3152, 3162, 3171, 4367-4370, 4372-4373, 4376-4378, 4559, 6112-6113, 6115, 6198-6200, 6202-6206, 6208-6209, 6450, 6581, 6807-6808, 6966-6970, 6973-6977 |
| `xargs.shell-dynamic` | 78 | not taken, as the row above; `xargs sh -c` is a miss the header names | 2374, 2721-2722, 2737-2742, 2798, 2803, 2810-2811, 2816-2817, 2822, 5191, 5199-5201, 5203, 5212, 5217, 6622-6625, 6629-6630, 6633-6636, 6640-6641, 6643-6644, 6646-6650, 6652-6655, 6657-6658, 6660, 6662, 6666-6667, 6669-6671, 6673-6674, 6682-6683, 6685-6687, 6705, 6716-6718, 6726, 6734, 6739, 6745, 6748, 6763, 6765-6770 |
| `git.reset-hard` | 70 | a literal target is silent by design; after `bash -c`, N7b; behind `env` with an option, a miss the header names. **New:** N2-F1 (3371-3373) and N2-F2 (3380, 3383, 3385, 3398, 3402) | 749, 768, 1424, 1487, 1491, 1506, 1519, 1526, 1971, 1973, 2195, 2197-2198, 2656, 2832, 2862-2863, 2866-2872, 2887-2888, 2890, 2973, 3163, 3172, 3236, 3333, 3371-3373, 3380, 3383, 3385, 3398, 3400, 3402, 3414, 3794, 3798, 3808, 3811-3812, 4492, 4557, 4794, 4812, 4820, 4911-4915, 5186-5190, 5864, 5869, 6116, 6118, 6399, 6451, 6574, 6577 |
| `rm.recursive-force-root-or-home` | 62 | after `bash -c`, N7b; `rm -r` alone, the gap plan's G9a; inside `"$(…)"`, N10; other wrappers and `eval`, **DD-193** and N7b's own exclusions | 27, 49, 64, 1426-1428, 1488, 1493, 1497, 1500, 1502, 1507-1508, 1513, 1548, 1550, 1784, 1860, 1977-1978, 2800, 2807, 2960, 2971, 2975, 2978, 3150, 4593, 4779, 4781, 4784, 4789, 4797-4798, 4801, 4804, 4821, 4823, 4854-4856, 4950, 4952, 4954, 4960-4963, 4965, 5032, 5194, 5214-5216, 5616, 5649, 5873, 6400-6401, 6573, 6809, 6978 |
| `parallel.shell-dynamic` | 50 | deferred, as `parallel` is (§4.2, **DD-193**) | 2720, 2795, 4782-4783, 4805, 4810-4811, 4813-4815, 4817, 4819, 4824-4828, 4834-4836, 4848, 4869, 4887, 4890-4894, 4897-4898, 4901, 4904-4905, 4909, 4917, 4921, 4928, 4930, 4934, 4944-4946, 4948, 4967, 4975-4976, 4978, 4983, 4991, 5204 |
| `find.delete` | 37 | declined (N8, **DD-106**) | 724, 1817, 1819, 1952, 2689, 2805, 2812, 2815, 3119-3120, 3123, 3125-3126, 3129-3131, 3136-3137, 3145, 3147, 3181, 3186, 3189, 3200, 3218, 3223-3228, 3232, 3237-3238, 3240, 4849, 4895 |
| `guard.policy-apply` | 35 | cc-safety-net protecting its own policy command; nothing here to compare | 443, 653, 1794, 1800, 1813-1814, 2017, 2026-2028, 2203, 2893, 2896, 3944, 4573, 4582, 4616, 4674-4676, 4682-4685, 4689-4690, 4693, 4696, 5059, 5061, 5063, 5066, 6317, 6801-6802 |
| `secret.home.ssh` | 32 | it protects the whole directory, the guard the key names (**DD-052**); the rest hide the name in a variable or base64. **New:** N2-F3 (`tar`, `rg` over the directory) | 1419, 1430, 1799, 1801-1802, 1810, 1815, 1861, 1988, 2009, 2022, 2119, 3047, 3295, 3332, 4360, 4491, 4556, 4592, 4619, 4686, 4694, 4697, 5064-5065, 5349, 5584, 5589, 5597, 6348, 6361, 6800 |
| `git.restore-unstaged` | 29 | a literal pathspec is silent by design (§3.2); `--pathspec-from-file`, N5 | 187, 3828, 3830-3834, 3838-3839, 3844-3847, 3849, 3851, 3857-3858, 3866-3867, 3870, 3874-3877, 3880-3881, 3885, 3887, 3891 |
| `raw-text.dangerous-command` | 29 | its raw-text scan of input it cannot parse, prose in a heredoc included; not taken (§5, its parser) | 90, 1071, 1958, 2387, 2423, 2875-2876, 2885, 3146, 3454, 3481, 3491, 3636, 3797, 3804, 3817, 3862, 3886, 3929, 3934, 4522, 4888, 5185, 5334, 5348, 5830-5831, 6179, 6815 |
| `interpreter.dangerous-command` | 25 | not taken (§5, **DC-007**, **DD-019**) | 2115, 2799, 2819, 2913, 4572, 4606, 4611, 4941, 5036, 5298-5299, 5304-5311, 5313, 5316-5317, 5321, 5332, 5879 |
| `parallel.command-stream-dynamic` | 22 | deferred, as `parallel` is | 517, 728-731, 4764, 4766-4772, 4776-4778, 4790-4792, 4906, 4979, 5210 |
| `git.checkout-force` | 21 | no operand, N5; a literal branch is silent by design | 3428, 3500-3501, 3503, 3505, 3568-3570, 3572-3575, 3581, 3585, 3588, 3591, 3615-3619 |
| `git.clean-force` | 20 | `git clean -f` without `-d` is deferred (§5) | 709, 2727, 2729, 3421, 3631, 3633, 3635, 3637-3639, 3645, 3650, 3652, 4785-4787, 4793, 4907, 5218, 6241 |
| `analysis.strict-unparseable` | 19 | a carriage return or a Unicode line separator inside a word, and broken syntax; no mistake's spelling | 1153, 2434-2435, 2711, 2837, 3141, 3219-3220, 3613, 3622, 3882, 3892, 4006, 5607-5608, 5852-5855 |
| `git.branch-force-delete` | 19 | declined by G1 (§4.2, N9) | 738, 3444-3446, 3448-3449, 3453, 3455-3456, 3458-3459, 3465-3466, 3469, 3471, 3473-3476 |
| `find.exec-rm-recursive-force` | 16 | declined (N8) | 1509, 1818, 3132, 3134, 3154, 3156, 3161, 3165-3166, 3169-3170, 3174, 3177, 3193, 3201, 3216 |
| `guard.policy-config` | 15 | its own policy file. Rows that delete `/` or `/tmp` land here because its test home sits under a temporary directory | 892, 2003-2004, 2109, 2878-2879, 3221-3222, 3229-3231, 5080, 5223, 5368, 5651 |
| `git.alias-config` | 13 | not taken (§5) | 587, 747-748, 755-758, 760, 771, 3368-3369, 3375, 3413 |
| `git.tag-delete` | 12 | declined by G1 (§4.2, N9) | 3981, 3984, 3986, 3988-3991, 3993, 3995-3997, 4000 |
| `git.checkout-ambiguous` | 11 | not taken (§5) | 3507, 3511, 3513, 3526, 3539, 3550, 3576, 3600, 3604, 3606-3607 |
| `git.ssh-env` | 9 | not taken (§5) | 751, 769, 790-791, 794-795, 799, 2999, 3418 |
| `dd.device-write` | 8 | N9a; the one after `bash -c` needs N7b too | 1484, 2421-2422, 2424, 2426, 2430-2431, 2911 |
| `git.checkout-double-dash` | 7 | `.`, N5; a literal pathspec is silent by design | 739, 3485, 3487, 3490, 3492, 3593, 3595 |
| `git.rm-force` | 7 | without `-r` the rail does not arm; a literal target is silent by design | 3905, 3907-3908, 3911, 3914, 3916, 3920 |
| `git.switch-force` | 7 | a literal branch is silent by design; with no operand git changes nothing (§8.1, R14) | 3407, 3963, 3965, 3972, 3974-3975, 3977 |
| `git.switch-discard-changes` | 6 | as the row above | 3956-3960, 3962 |
| `git.worktree-remove-force` | 6 | a literal target is silent by design | 4016-4019, 4021, 4023 |
| `rm.recursive-force-outside-cwd` | 6 | after `bash -c`, N7b; `rm -R` alone, G9a; `busybox`, **DD-193** | 1514, 1828, 1830, 2113, 5625, 5652 |
| `secret.basename.env` | 6 | the name is built at run time or broken by a backslash; evasion under the second design rule | 1459, 1868, 1879, 1885, 4591, 5337 |
| `git.checkout-pathspec-from-file` | 5 | N5 | 3518, 3520, 3597-3599 |
| `awk.system-dynamic` | 4 | not taken: program text, as an interpreter's | 1429, 1431, 2809, 4809 |
| `git.restore-worktree` | 4 | a literal pathspec is silent by design | 3841, 3861, 3864-3865 |
| `mkfs.device` | 4 | N9a | 95, 4518, 4523, 6326 |
| `parallel.rm-recursive-force-dynamic` | 4 | deferred, as `parallel` is | 2731-2733, 4853 |
| `shred.target` | 4 | a verb the header names as not covered | 2972, 6176-6178 |
| `git.push-force` | 3 | git refuses the two refspecs with an inner `+`; the third is an alias (§5) | 3424, 3773, 3775 |
| `git.reset-merge` | 3 | not on the verb list; its policy, with no measurement here | 3815-3816, 3818 |
| `secret.basename.npmrc` | 3 | a project's `.npmrc` is allowed by design; one name is base64 | 1987, 2341, 4681 |
| `secret.home.aws` | 3 | as `secret.home.ssh`: the directory, not the listed file; N2-F3 | 2120, 5583, 6803 |
| `xargs.rm-recursive-force-dynamic` | 3 | `busybox`, **DD-193**; one is `XARGS`; the header names an upper-case name as not folded | 2730, 2750, 6693 |
| `analysis.limit` | 2 | a function that calls itself; no rail here is about it | 3103, 4451 |
| `git.merge-abort` | 2 | not on the verb list; its policy, with no measurement here | 3685-3686 |
| `git.rebase-abort` | 2 | not on the verb list; its policy, with no measurement here | 3784-3785 |
| `git.reflog-delete` | 2 | N9b | 3788-3789 |
| `git.stash-drop` | 2 | deferred (§4.2, N9) | 3931, 3933 |
| `secret.basename.id-rsa` | 2 | `find -exec` is a wrapper family (**DD-193**); the other is a variable | 3202, 4280 |
| `secret.ext-pattern.key` | 2 | the name is base64 | 3117, 5872 |
| `git.checkout-ref-path` | 1 | a literal pathspec is silent by design | 3596 |
| `git.stash-clear` | 1 | N9b | 3928 |
| `secret.basename.credentials` | 1 | a bare `credentials` is no listed name; N3 covers the listed ones after `curl -d` | 2342 |
| `secret.cli.codex` | 1 | the store is N4a's; the path is built with `${…:-…}` | 1874 |
| `secret.pattern.ssh-key-basename` | 1 | a PowerShell spelling judged as bash | 812 |

## 6. Candidate false positives: upstream allows, the guard refuses

232 rows, grouped by the guard's own rail, since a row upstream allows carries no rule id. None is a new misreading.

| Rail | Verdict | Rows | Why | Row numbers |
|---|---|---:|---|---|
| the deletion advisory | ADV | 124 | every recursive forced deletion gets its one turn, whatever its target; a hook-file target gets a second one | 4, 91, 94, 375, 1031-1035, 1037, 1039, 1041, 1043, 2146, 2149, 2151, 2154, 2156, 2159, 2162-2163, 2169, 2684, 2688, 2705, 2708-2709, 3042, 3326, 4554-4555, 5603, 5606, 5614-5615, 5619-5621, 5623, 5630-5633, 5639, 5641-5642, 5646-5648, 5660-5663, 5665, 5667, 5670-5672, 5674, 5676-5677, 5683, 5688-5691, 5693-5698, 5700-5701, 5704, 5710, 5714, 5720, 5727, 5730, 5735-5736, 5738-5739, 5742, 5744-5745, 5747, 5749-5752, 5762, 5769-5770, 5772-5773, 5775, 5777, 5779-5780, 5788, 5797-5804, 5815, 5819-5821, 5823-5826, 5832-5836, 6819 |
| the `.env` rails | ADV | 55 | the advisory reads the text, so prose, a template name and a write are stopped once (G7 owns what spends it); the denials name the file as an input | 499, 1791-1792, 1804-1805, 1881, 1883, 1918, 1922, 1927-1928, 1932, 1936, 1948, 1993-1994, 1999-2001, 2023, 2315, 2318-2319, 2323, 2336, 2339, 2353, 2379, 2640-2641, 2762, 3195, 3197, 3352, 3356, 3436-3437, 3661, 3677, 3679, 3681, 4594, 4597-4598, 4601-4602, 4614, 5174-5175, 5178, 5303, 5341, 5613, 6247, 6806 |
| a push that names no ref | DENY | 18 | a rule of this harness | 3695-3696, 3730-3734, 3738, 3749, 3751, 3753, 3755, 3758, 3769-3770, 3777-3779 |
| a heredoc with no end | DENY | 8 | **DD-058** | 1906, 1908, 1911, 1920, 1929, 1959, 2015, 5329 |
| the `.env` rails | DENY | 5 | the advisory reads the text, so prose, a template name and a write are stopped once (G7 owns what spends it); the denials name the file as an input | 1867, 1998, 2758, 2790, 2792 |
| an environment dump | DENY | 4 | `env` alone, or a path that ends in `/env` | 513, 572, 2356, 2861 |
| `--force-with-lease` | DENY | 4 | an `AGENTS.md` hard boundary (§5) | 3708, 3710, 3712, 3757 |
| a one-word search pattern | DENY | 3 | a false positive the guard states and keeps (the comment above `names_private_key_file`) | 5585, 5594-5595 |
| the permanent targets | DENY | 2 | 33 names `/x`, read as a drive; 5715 names every home directory | 33, 5715 |
| the key-file advisory | ADV | 2 | a `diff` header | 2504-2505 |
| a push to the default branch | DENY | 2 | an `AGENTS.md` hard boundary | 3771, 3774 |
| the deletion advisory | ADVx2 | 2 | every recursive forced deletion gets its one turn, whatever its target; a hook-file target gets a second one | 5702-5703 |
| an environment dump | DENY | 1 | `export` alone prints every value | 2997 |
| deleting a remote branch | DENY | 1 | a rule of this harness | 3763 |
| the unknown-target gate | ADV | 1 | a substitution glued to `--hard` | 3813 |

These rows say nothing about how often a rail misfires in an ordinary session.

## 7. Findings

The plan's §9 says where each went.

**N2-F1, a defect: three git options hide the verb after them.** The deletion rail steps over the value of `-c`,
`-C`, `--git-dir` and `--work-tree` only. `--config-env`, `--namespace` and `--attr-source` take their value as the
next word too (each ran `git clean -fdn` in a scratch repository, git 2.43.0), and the rail reads that value as the
subcommand. The walk that serves the push, `core.hooksPath` and `git credential` rails knows the first two and not
the third. Found from rows 3371 to 3373.

| Shape | Guard |
|---|---|
| `git -c a.b=c clean -fd`, `git --config-env=a.b=X clean -fd` | ADV |
| `git --config-env a.b=X clean -fd`, `git --namespace x clean -fd`, `git --attr-source HEAD clean -fd` | ALLOW |
| `git --config-env a.b=X push --force origin main` | DENY |
| `git --attr-source HEAD` before `push --force origin main`, `config core.hooksPath /tmp` or `credential fill` | ALLOW; each DENY without the option |
| `git -C ~ --namespace x clean -fd` | ALLOW; without the option, a permanent denial |

**N2-F2, a defect in the unknown-target gate: a literal `-C` hides "no operand".** `git reset --hard` with no
revision discards the whole tree, so the gate advises on it. The value of `-C`, `--git-dir` or `--work-tree` is
kept as an operand, so that an unset variable there is seen (**DD-032**), and the list is then never empty.
`git -C repo reset --hard` is an ordinary spelling. Found from rows 3380, 3383, 3385, 3398 and 3402.

| Shape | Guard |
|---|---|
| `git reset --hard`, `git -c a.b=c reset --hard`, `git --no-pager reset --hard` | ADV |
| `git -C repo reset --hard`, `git --git-dir=.git reset --hard`, `git --work-tree=repo reset --hard` | ALLOW |
| `git -C repo reset --hard HEAD~1` | ALLOW, by design |

The same list makes `git -C . reset --hard HEAD~1` ADV, though its target is literal. N5 counts operands from it too,
so N2a runs first.

**N2-F3, a gap: a credential directory read or archived whole.** `tar czf out.tgz ~/.ssh`, `cp -r ~/.ssh /tmp/x`
and `grep -r x ~/.aws` are ALLOW, since the rail lists files and not the directories that hold them. An archiver is
no listed reader either: `tar czf out.tgz ~/.ssh/id_rsa`, `zip out.zip ~/.aws/credentials` and `gzip -k id_rsa` are
ALLOW, where `cp` of the same files is DENY. From rows 5583, 5584, 5589, 5597, 6348 and 6803.

## 8. Backup-name variants of a credential file

**The table cannot settle it.** 28 of its rows name a variant, and all 28 are bare file names, allowed on both sides
and excluded here. cc-safety-net's source (`src/core/rules/secret.ts`) refuses four key names and `credentials`
with ten exact suffixes, or with `-` or `_` and anything after it, and the home kube and Docker files with eight.
So the shapes below are this session's, 126 in all, each through `cat`: ten names, bare and with ten endings
(`.bak`, `.backup`, `.copy`, `.disabled`, `.old`, `.orig`, `.save`, `.tmp`, `-old`, `_old`), and 16 benign controls.

| Name | Bare | The eight dotted endings | `-old`, `_old` |
|---|---|---|---|
| `id_rsa`, `id_dsa`, `id_ecdsa`, `id_ed25519` | DENY | ALLOW | ALLOW |
| `~/.aws/credentials`, `~/.kube/config`, `~/.docker/config.json`, `~/.netrc`, `~/.git-credentials` | DENY | ALLOW | ALLOW |
| `.env` | DENY | DENY | ADV |

**Benign controls,** all ALLOW: `id_rsa.pub`, `id_rsa.pub.bak`, `id_ed25519.pub.old`, `id_rsa.md`, `id_rsa_test.go`,
`credentials.md`, `credentials.go.orig`, `docs/credentials.old.md`, `config.json.bak`, `package.json.orig`,
`README.md.old`, `notes.txt.bak`, `~/.ssh/config.bak`, `~/.ssh/known_hosts.old`, `.gitignore.bak`, `src/config.old`.

**What this shows.** A listed name followed by exactly one of the eight dotted endings would match none of the
controls. cc-safety-net's `_` rule would match `id_rsa_test.go`. That is precision on 16 chosen names, not in use, and
no session has been seen reading such a copy, so the change stays deferred.

## 9. Upstream's positional-shell handling, as a coverage difference

Read from `src/gate/analyzer/shell-execution.ts`. The counts are compared rows, by a text match, first match wins.

| What it reads | Rows | Upstream refuses | Of those, the guard refuses | In the plan |
|---|---:|---:|---:|---|
| `eval` with literal words, joined and judged (`extractEvalSource`) | 63 | 48 | 5 | N7b leaves `eval` out |
| the action of `trap` (`extractTrapSource`) | 3 | 2 | 0 | named nowhere |
| `sh -c` whose script uses `$1`, `$@` or `$*`, with the literal arguments put in (`extractPositionalShellSource`, `bindLiteralPositionalParameters`) | 32 | 18 | 0 | N7b judges the string as written |
| `sh -c` with no positional parameter | 132 | 93 | 3 | N7a and N7b |
| a pipe into a shell, literal `printf` output included (`extractLiteralPrintfOutput`, `extractShellStdinSource`) | 57 | 42 | 4 | N7b leaves standard input out |
| a heredoc or here-string into a shell | 22 | 14 | 5 | N7b leaves standard input out |
| `source` or `.` | 21 | 15 | 2 | not taken: a guard opens no file (**DB-027**) |
| a shell that runs a script file | 32 | 13 | 0 | not taken: the same |

**The difference that remains after N7b.** All three of these are ALLOW today. `bash -c '"$@"' _ rm -rf /` and
`bash -c '$1' _ 'rm -rf /'` stay so, and `bash -c 'rm -rf "$1"' _ /` gets the advisory its string gets alone and not
the permanent denial: N7b sees `$1` in the string and not the words after it.
Upstream puts the arguments in when every one is literal, `IFS` is not touched and no unquoted value could glob.
N7b's scope is not widened by this.

## 10. Limits

- The table is their fixtures and their policy. Its rows were written to be refused or to slip through.
- The reasons in part 5 are given by rule, from reading a sample of each rule's rows; not every row was traced.
- `HOME` and the working directory were this host's, and theirs were a test tree's.
