# Speed Demon II — Strategy (prep 21 Dec 2026)

## Rules verified (official pages, 21 Dec 2026)
- Kickoff 29 Jan 2027 15:00 UTC (22:00 WIB); practice day sets grid; 48h race 30 Jan–1 Feb 2027, flag 1 Feb 15:00 UTC (22:00 WIB). Grid freeze ~30 Jan 22:00 WIB (per brief; confirm at specs release).
- Free, 18+, solo–4. $2,000 cash via Wise/Payoneer/bank wire USD.
- 4 tracks, each scored 0–100 vs naive reference ("snail") **in the same language**: time + peak RSS + code lines. Car 0–400, speed = score/2 mph.
- 36 languages, pinned stock runtimes, no JIT/native/FFI/subprocesses. Different language per track allowed.
- **Grand Chelem: 4 tracks in 4 languages = +10% speed.**
- **Underdog $100: fastest car with all 4 tracks in the 10 slowest languages** (Bash, Vim script, XSLT, Jsonnet, R, SNOBOL4, Tcl, Perl, Prolog, Algol 68).
- Class winners: 3 most-populated single-language classes pay $50 best car. Sector bests 4×$50. Podium $700/$300/$150; fastest lap / most hours leading / biggest comeback $100 each; 2 judges' awards $50.
- Failed push (build fail or wrong output hash) = −1% speed, stacking. Latest valid push sets speed even if slower. **Never push untested code.**
- Repo, track specs, GitHub app go public **27 Jan 2027**. AI agents explicitly allowed, no disclosure; every car names its AI agent (Constructors' board).

## Tracks
1. **Ingest**: 310k log lines → per-endpoint+hour counts, p50/p95/p99, 5xx rate.
2. **Index**: 25k docs, 5k Boolean + exact-phrase queries.
3. **Join**: hostile CSV (quoted commas, embedded newlines, BOM, CRLF) 332k records → 200k regions.
4. **Traverse**: 174,051 nodes / 500k edges, 200 shortest-path queries.
Organizer samples (laptop): Lua ingest 2.8×, Perl index 3.9×, Ruby join 5.1×, **Tcl traverse 26.8×** — Traverse has the deepest optimization headroom.

## Language plan (Grand Chelem + Underdog-compatible where cheap)
Scoring is vs same-language snail, so language choice = "where is the snail weakest / our tricks strongest", not absolute speed.
- **Traverse → Tcl**: sample proves 26.8× headroom; Dijkstra + binary heap + flat adjacency arrays. Tcl is Underdog-eligible.
- **Index → Perl**: hash-heavy inverted index is Perl's home turf; sample 3.9×. Underdog-eligible.
- **Ingest → AWK (mawk)** for raw scan speed, BUT AWK is not Underdog-eligible. Decision point for GPT gate: AWK (faster absolute, snail also fast) vs Perl (Underdog path). Local baseline: AWK user 0.66s vs Perl 1.07s on synthetic full-size.
- **Join → Ruby** (sample 5.1×, byte-level parser) vs Perl (Underdog). Ruby not Underdog-eligible.
Two coherent builds:
- **A. Max-speed Chelem**: AWK / Perl / Ruby / Tcl (4 langs, +10%, chase sector bests + podium).
- **B. Underdog Chelem**: Perl / Tcl / R-or-Bash / Perl-variant… needs 4 *distinct* Underdog langs: e.g. Ingest Perl, Index Tcl, Join R, Traverse Prolog?? — R/Prolog joins/traverse are risky. Distinct-4 Underdog set: Perl, Tcl, Bash, R. Bash ingest (builtins-only) is plausible; R join via match() on vectors could be decent.
Recommendation pending GPT gate: **A primary**, keep B as fallback if practice-day board shows Underdog field thin.

## Local harness (synthetic, full-size)
- `gen.py` generates spec-sized synthetic data; solutions: `ingest.pl`, `ingest.awk`, `index.pl`, `join.rb`, `traverse.tcl`.
- Baselines (shared-CPU VM, user time, full-size synthetic): Perl ingest 1.07s, AWK ingest 0.66s, Perl index 6.3s, Ruby join 2.49s (332k/332k matched).
- Traverse Tcl (scale-20 graph, 200 queries): one-way Dijkstra 65.5s → **bidirectional Dijkstra 1.75s (37×)**, outputs identical (diff MATCH). Bidirectional is the Traverse weapon; full-size extrapolation ~35s vs organizer sample 10.56s — further gains: adjacency in flat arrays, integer node remap, ALT landmarks if graph is static across queries.
- Race-week loop: local bench → correctness hash vs reference → push only when local PASS → watch board → iterate. Failed-push penalty makes the local hash check mandatory.

## 48h race plan
- 27 Jan: specs public → adapt harness to real formats, re-benchmark, lock languages (GPT gate #2).
- 29 Jan practice day: grid-setting pushes, all 4 tracks valid early (bank a safe speed), then optimize weakest sector.
- Race: agent loop per track in parallel lanes; push cadence staggered; never push after 1 Feb 21:00 WIB except verified improvements (latest valid push sets speed — a slower push hurts).
- Prize targeting: sector bests ($50×4) + class/Underdog are the realistic cash; podium needs top-decile optimization across all 4.
