# Coverage — what FIXSessionDiff compares, and where it refuses to guess

This document describes the exact behaviour of profile `xnas-inet-fix42-2026.11.14.1`
as shipped in v1.0.0. It is a contract, not marketing: every statement here is
enforced by the automated test suite and, where applicable, pinned by golden
report fixtures.

## Inputs

| | |
|---|---|
| Dialect | Nasdaq Stock Market (XNAS) U.S. Equities, INET FIX 4.2 order entry, `8=FIX.4.2`, plus the port-level purge pair `PQ`/`PR` |
| Capture format | Raw SOH concatenation, or line-formatted captures with SOH / pipe delimiters — format is auto-detected per capture and recorded in the report |
| Scope | One ordinary trading day (America/New_York) per run; order-by-order session model valid from 2026-09-16; frozen message vocabulary as of the 2026-11-14 snapshot |
| Integrity | Whole-file streaming SHA-256 over the original bytes (including damaged regions) is pinned into every report |
| Client dictionaries | `--profile-file DIR` replaces the embedded profile with a client-supplied one (`manifest.json`, `wire.json`, `rules.json`, digest-checked); the report records the client profile id and digest |

## What is compared

**Session layer** — both directions of traffic are parsed, sessions are grouped
per participant and paired between the runs:

* episode machine: open / verify / close, reconnect observation, repeated
  connect-accept and early business messages (`F-SESSION-HANDSHAKE`);
* per-direction, per-epoch sequence tracking: first accepted original defines
  the baseline, holes beyond it are findings; GapFill/Reset control tuples
  never occupy delivery slots; gapfill coverage, forward resets with epoch
  advance, no-op/backward resets and rollbacks (`F-SESSION-RESET`);
* uncovered sequence holes and covered-but-undelivered slots
  (`F-SESSION-GAP`); unanswered TestRequests (`F-SESSION-TEST`); observed
  rejects (`F-SESSION-REJECT`);
* replay normalization: slot-indexed originals with echoes attached
  (possDup handling, `97=Y` application replays stay separate deliveries at
  their own sequence), conflicting copies are flagged.

**Order layer** — order chains (new order, acknowledgements, fills, cancels)
are matched between the runs and compared:

* fills and executions: quantity, price, status transitions, cumulative and
  average state (`ledger`, `state`) — a changed fill price is the classic
  `F-DIFF-EXECUTION` finding;
* order end state and lifecycle: the applied canonical event series is
  compared as a sequence lane — extra venue effects (for example an extra
  pending cancel) and event-order differences are caught even when outcomes
  and end state match (`F-DIFF-LIFECYCLE`);
* in behavioral mode, contiguous fill blocks with equal keys compare by
  aggregation: a pure fill-granularity change (one 100-lot fill vs two
  50-lot fills at the same price) yields one `F-ALLOWED-FILLS` finding, not
  a difference.

**Control layer** — administrative traffic (heartbeats, test requests,
sequence resets) is matched separately; answered TestRequest/Heartbeat pairs
and normal reconnect counts are administrative noise: a noise-only session
difference yields `F-ALLOWED-SESSION`.

**Technical fields never break a verdict by themselves.** Tags 11, 41, 37,
17, 19, 34, 49, 56, 52, 122 and 60 (IDs, sequence numbers, sender/target,
timestamps) are recorded in every report but never form breaking
differences — a proven pair with differing technical values yields one
`F-ALLOWED-TECH`. This is what makes the PASS demo on the landing page work:
two recordings 91 minutes apart have different timestamps in every message
and still compare equivalent.

## Dispositions

Every finding carries exactly one disposition, and the summary line counts them:

| Disposition | Meaning |
|---|---|
| `breaking` | a real semantic difference — FAIL |
| `unresolved` | a difference that cannot be attributed — fails closed |
| `allowed` | classified administrative/technical difference |
| `diagnostic` | context, does not affect the verdict |

Verdicts: `PASS` (exit 0), `FAIL` (exit 1), `INCONCLUSIVE` (exit 2) — plus
`64` usage/profile errors, `74` no-clobber refusals, `78` licensing.

## Provenance — sources and evidence

Every finding is auditable on two axes, both visible in the JSON and the HTML
report:

* `sources` — the normative citations of the rule that produced the finding
  (for example `NASDAQ-EXEC-01` cites `N01 §§3–4.7` and `F01`). Each cited
  document is pinned by SHA-256 in the profile manifest's
  `source_checksums`; engine rules (`R*`, `EQ*`) carry no citations by
  design.
* `evidence` — byte-exact spans in the original input files: `run`,
  `offset`, `len`, `line`, `direction` (`c_to_v` / `v_to_c`), `seq`, `epoch`
  (and `tag`/`range` where a single tag occurrence is the anchor). Breaking
  and unresolved findings point at the venue messages that prove them;
  `F-NO-COVERAGE` legitimately has none — it reports the absence of
  comparable content.

Timelines stay compact in 1.0 (the report carries the `timelines` block for
schema stability; per-order event timelines are a roadmap item). The
omitted-block counters always account for anything left out.

## Matching model

* Auto-unique matching: order chains pair 1:1 within a bucket of
  (common session, symbol, side). A bucket with several same-symbol orders
  needs explicit pairing.
* Explicit selector pairs: `session_pairs`, `order_pairs`, `control_pairs`
  in the config pin pairings by ClOrdID / request id / session key;
  `explicit_only` restricts matching to exactly those pairs. Unseen
  selectors produce `F-MAP-UNRESOLVED` report findings — never usage errors.
* Coverage guard: runs without any comparable pair produce `F-NO-COVERAGE`
  and an `INCONCLUSIVE` verdict.

## Robustness

* Framing: resync over boundary-qualified `8=FIX` markers, per-line recovery
  for line formats, precise byte-span `F-FRAME` faults for everything
  malformed; limits (max frame 65536 bytes, 256 tags per frame, bounded line
  length) become findings, never panics.
* Inputs are read-only: files are never modified, moved or renamed.
* Reports are published atomically (temp file + rename) and never overwrite
  an existing destination (`OUTPUT_EXISTS`, exit 74).
* HTML reports are inert: inline CSS only, no JavaScript,
  CSP `default-src 'none'`; JSON has a published schema
  (`schema/report-v1.schema.json`), config is schema'd too
  (`schema/config-v1.schema.json`, JSON plus restricted YAML).
* Resource guard: a per-capture retained-byte budget stops analysis with
  exit 65 (`RESOURCE_LIMIT`) before memory exhaustion.

## Known unknowns — surfaced as findings, never guessed

| Venue behaviour | How v1.0 handles it |
|---|---|
| Full `22203` response vocabulary beyond `0` is unpublished | non-zero replies stay opaque → `F-CONTROL-OPAQUE` |
| Exact wire shape of all trade breaks | unsupported shapes → `F-BREAK-REF` |
| Retention/replay policy per business type | gaps → `INCONCLUSIVE` |
| `22204` representation beyond the documented hex form | only `0x…` with 4 hex digits auto-decodes; the rest → `F-REASON-OPAQUE` |
| Full `150`/`39` race-condition matrix | unmodelled transitions fail closed → `F-TRANSITION` |
| `141` semantics, cross-day ID/account scope | one trading day, no reset-driven alias rollover |
| TIF vocabulary after GTC retirement, calendars | current enum only; no calendar simulation |
| Global Trading Hours pre-production | out of scope → `F-SCOPE` |

## What FIXSessionDiff deliberately is not

* It is not a multi-venue tool: one profile, deeply, rather than many
  shallowly. Other venues are roadmap items and slot into the same verdict
  schema.
* It observes behaviour; it does not attribute causes to Nasdaq and does not
  predict future runs.
* It is not a network component: local-only, no cloud, no telemetry, no
  account system. The only network-adjacent decision is yours — which two
  files to compare.
* In v1.0 it is tuned for session-sized captures; multi-gigabyte archives
  are a measured, known limitation (see the Performance section on the
  landing page) and a performance roadmap item.
