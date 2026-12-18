<div align="center">

# FIXSessionDiff

**Deterministic PASS / FAIL / INCONCLUSIVE verdicts for Nasdaq INET FIX 4.2 session logs.**

One command. One report. An exit code your pipeline can act on — and logs that never leave your machine.

<a href="https://vmzhelifonov-hub.github.io/FIXSessionDiff-prod/">
  <img src="assets/img/hero-demo.gif" alt="FIXSessionDiff: three one-line runs of the same command produce deterministic verdicts and exit codes — PASS/0, FAIL/1, INCONCLUSIVE/2" width="100%">
</a>

[![Release](https://img.shields.io/badge/release-v1.0.1-79a8ff?style=flat-square)](https://github.com/vmzhelifonov-hub/FIXSessionDiff-prod/releases)
[![Tests](https://img.shields.io/badge/tests-169%20passing-6fd08c?style=flat-square)](TEST-REPORT-v1.0.1.md)
[![Platforms](https://img.shields.io/badge/Windows%20x64%20%C2%B7%20Linux%20x64%20%C2%B7%20macOS%20arm64-official%20builds-7d8db0?style=flat-square)](https://github.com/vmzhelifonov-hub/FIXSessionDiff-prod/releases)
[![License](https://img.shields.io/badge/repo%20content-Apache--2.0-e5c07b?style=flat-square)](LICENSE)
[![Privacy](https://img.shields.io/badge/logs-never%20leave%20your%20machine-c792ea?style=flat-square)](#-faq)

[Live page](https://vmzhelifonov-hub.github.io/FIXSessionDiff-prod/) · [Sample reports](#-evidence-you-can-hand-to-auditors) · [Try free](https://github.com/vmzhelifonov-hub/FIXSessionDiff-prod/releases/latest) · [Get a license](#-pricing--license)

</div>

## Why

Plain `diff` says two FIX logs "differ" — it cannot say **which order fields broke**, and it cannot say **nothing broke with confidence**. FIXSessionDiff is built for the question release managers actually ask:

> *Are these two session logs equivalent — and if not, exactly which order events changed?*

It parses both sessions, aligns them field by field, and prints a machine-readable verdict. When the logs have gaps it **fails closed** with `INCONCLUSIVE` — it never guesses a `PASS`.

```text
$ fixsession diff baseline.raw candidate.raw --license demo-license.json --report report.html
FAIL completeness=complete breaking=2 unresolved=0 allowed=0
$ echo exit code: 1
```

## Quickstart

Download two files:

- the binary for your platform (Windows x64, Linux x64, or macOS Apple silicon) from the [latest release](https://github.com/vmzhelifonov-hub/FIXSessionDiff-prod/releases/latest)
- the [demo kit](https://vmzhelifonov-hub.github.io/FIXSessionDiff-prod/demo/demo-sessions.zip) — demo license plus three pairs of demo session logs (`pass/`, `fail/`, `inc/`)

The demo kit is **refreshed automatically**, so the license inside is always valid — no matter how old the release is.

Unpack both into one directory and run:

```text
fixsession diff pass\baseline.raw pass\candidate.raw --license demo-license.json --report pass.html
fixsession diff fail\baseline.raw fail\candidate.raw --license demo-license.json --report fail.html
fixsession diff inc\baseline.raw inc\candidate.raw --license demo-license.json --report inc.html
```

(On Linux/macOS use `/` separators and `./fixsession`.) Each run prints a one-line verdict and exits with 0, 1 or 2; the reports are self-contained HTML that render offline. The demo license is not locked to the fixtures — run it on your own session logs. Same inputs → **byte-identical** report, every time.

## Verdicts & exit codes

| Exit | Verdict        | Meaning                                                        |
| :--: | -------------- | -------------------------------------------------------------- |
| `0`  | `PASS`         | Sessions are equivalent                                         |
| `1`  | `FAIL`         | Differences found — see the report, every one is classified     |
| `2`  | `INCONCLUSIVE` | Gaps or ambiguity — fails closed instead of guessing            |
| `64` | usage error    | Wrong arguments                                                 |
| `74` | `OUTPUT_EXISTS`| Refuses to overwrite an existing report (audit-safe)            |
| `78` | license        | Missing, expired or invalid license                             |

## Evidence you can hand to auditors

Every report pins the SHA-256 of both compared inputs, the tool version, and the ruleset profile (with its own hash) — and every finding carries a JSON path you can re-verify yourself. The JSON report additionally records the SHA-256 of the exact configuration (`config_sha256`):

```json
{
  "id": "f000001",
  "code": "F-DIFF-EXECUTION",
  "disposition": "breaking",
  "path": "ledger.fills[0]",
  "expected": { "value": "qty=30,px=10" },
  "actual":   { "value": "qty=30,px=12" }
}
```

<a href="assets/img/demo-evidence.gif">
  <img src="assets/img/demo-evidence.gif" alt="Extracting verdict, finding ids, dispositions and field paths from report.json with jq" width="85%">
</a>

Extract the same facts with plain `jq` — the report JSON is a public, documented schema:

```text
$ jq -r '.verdict' report.json
FAIL
$ jq -r '.findings[].path, .findings[].disposition' report.json
ledger.fills[0]
state.avg
breaking
breaking
$ jq -r '.findings[0].sources[]' report.json
N01 §§3–4.7
F01
$ jq -c '.findings[0].evidence[] | [.run, .offset, .len]' report.json
["baseline",499,167]
["candidate",499,167]
```

Every breaking finding cites the normative profile documents behind its rule (SHA-256-pinned in the manifest) and carries byte-exact spans of the venue messages that prove it.

**Real reports, generated by the shipped v1.0.1 binary** — open them from this page:

- [`report-pass.html` — exit 0](https://vmzhelifonov-hub.github.io/FIXSessionDiff-prod/reports/report-pass.html)
- [`report-fail.html` — exit 1, two breaking findings](https://vmzhelifonov-hub.github.io/FIXSessionDiff-prod/reports/report-fail.html)
- [`report-inconclusive.html` — exit 2, fails closed](https://vmzhelifonov-hub.github.io/FIXSessionDiff-prod/reports/report-inconclusive.html)

The same three reports as raw JSON, ready for pipeline validation: [`report-pass.json`](https://vmzhelifonov-hub.github.io/FIXSessionDiff-prod/reports/report-pass.json) · [`report-fail.json`](https://vmzhelifonov-hub.github.io/FIXSessionDiff-prod/reports/report-fail.json) · [`report-inconclusive.json`](https://vmzhelifonov-hub.github.io/FIXSessionDiff-prod/reports/report-inconclusive.json). Note the INCONCLUSIVE shape: `completeness=complete` (every message was seen) with `unresolved=1` (one difference the tool refuses to guess about) — failing closed, not shrugging.

## Performance — measured, not promised

Shipped v1.0.0 binary (Windows x64) on an AMD Ryzen 5 5500U laptop, 16 GB RAM. Identical order-session pairs, one order per symbol, peak memory sampled at 20 Hz:

| Capture pair | Orders | Wall time | Peak memory |
|---|---|---|---|
| 0.7 MB | 1,000 | 0.4 s | — |
| 22 MB | 32,000 | 14 s | 1.1 GB |
| 113 MB | 159,000 | 233 s | 5.3 GB |
| 226 MB | 318,000 | 1,053 s | 8.6 GB |

v1.0 is tuned for session-sized captures. Memory grows linearly (~30 KB per order); time grows superlinearly between the measured points — extrapolated, 1 GB pairs are hours and tens of GB of memory, and multi-gigabyte archives are a known limitation and a performance roadmap item. The curve is published rather than a marketing number.

## Coverage & verification

- **JSON contract**: the report format and the pipeline config are published JSON Schemas — [`schema/report-v1.schema.json`](schema/report-v1.schema.json), [`schema/config-v1.schema.json`](schema/config-v1.schema.json). 1.x releases keep them backwards-compatible.
- **Coverage boundary**: what is compared, which differences are administrative noise, where the tool fails closed, and the venue behaviours that stay opaque by design — all written down in [COVERAGE.md](COVERAGE.md).
- **Verify your download (integrity)**: every release ships `checksums.txt` (SHA-256). `sha256sum -c checksums.txt` (Linux/macOS) or `Get-FileHash fixsession-*.zip -Algorithm SHA256` (PowerShell). The auto-refreshed demo kit carries its own `demo/demo-sessions.zip.sha256`.
- **Verify your download (authenticity)**: a checksum only proves the file is the one you downloaded — it does not prove who produced it. Every release asset therefore carries a Sigstore signature bundle (`*.sigstore.json`), produced keylessly by the release workflow and logged in the public Sigstore transparency log: there is no long-lived signing key to trust, and the signature is pinned to this repository's CI identity. Verify with [`cosign`](https://github.com/sigstore/cosign):

  ```text
  cosign verify-blob fixsession-v1.0.1-x86_64-pc-windows-msvc.zip \
    --bundle fixsession-v1.0.1-x86_64-pc-windows-msvc.zip.sigstore.json \
    --certificate-identity-regexp '^https://github.com/vmzhelifonov-hub/FIXSessionDiff-prod/' \
    --certificate-oidc-issuer https://token.actions.githubusercontent.com
  ```

  Expected output: `Verified OK`. Bundles verify offline; only `cosign` itself is needed.

## What it is — and is not

|                                                    | FIXSessionDiff | plain diff / ad-hoc scripts |
| -------------------------------------------------- | :------------: | :-------------------------: |
| Understands FIX fields, repeating groups, sessions |       ✓        |              —              |
| Verdict + exit codes a pipeline can gate on        |       ✓        |     byte-equality only      |
| Fails closed (`INCONCLUSIVE`) on gaps              |       ✓        |      silent false PASS      |
| Byte-identical reports for audit trails            |       ✓        |              —              |
| Works fully offline, no telemetry                  |       ✓        |           depends           |
| Supported dialect                                  | Nasdaq INET FIX 4.2 |            —           |

FIXSessionDiff deliberately supports **one profile deeply** rather than many shallowly. Other venues' dialects are on the roadmap — and the verdict schema is designed so they slot in without changing your pipeline.

## <a id="-faq"></a>FAQ

<details>
<summary><b>Do my logs leave the machine?</b></summary>
No. FIXSessionDiff is a single offline binary with zero network calls. Sessions are parsed locally; only the report file is written, next to your terminal.
</details>

<details>
<summary><b>Are the reports deterministic?</b></summary>
Yes. The same inputs and configuration produce a byte-identical report — including tool version, profile and config SHA-256. That is what makes reports comparable across releases and safe to attach to audit tickets. The sample reports above are regenerated byte-for-byte from the shipped binary.
</details>

<details>
<summary><b>What happens if a log is truncated or has gaps?</b></summary>
<code>INCONCLUSIVE</code>, exit code <code>2</code>. FIXSessionDiff refuses to pass what it cannot fully verify — a false <code>PASS</code> is the one failure mode we treat as a defect.
</details>

<details>
<summary><b>Will it overwrite yesterday's report?</b></summary>
No. An existing output file is never overwritten — the tool exits with <code>OUTPUT_EXISTS</code> (74). Deleting an old report is always an explicit act.
</details>

<details>
<summary><b>Which FIX dialect is supported?</b></summary>
Nasdaq INET FIX 4.2 session logs, deeply. Additional venues are roadmap items, not today's claims.
</details>

<details>
<summary><b>How is it tested?</b></summary>
169 automated tests cover parsing, alignment, verdict logic, licensing and report generation — run on every commit in CI. The full, verbatim test report for v1.0.1 is published in this repository: <a href="TEST-REPORT-v1.0.1.md">TEST-REPORT-v1.0.1.md</a>.
</details>

<details>
<summary><b>How does the subscription work?</b></summary>
$517.86 per month, per organization: all updates included, internal use on any number of your machines, support via GitHub. Try free anytime — the <a href="https://vmzhelifonov-hub.github.io/FIXSessionDiff-prod/demo/demo-sessions.zip">demo kit</a> is refreshed automatically, so the downloadable demo license is always valid.
</details>

## Reproducibility

Everything on this page is generated from the real binary, not mocked:

- [Releases](https://github.com/vmzhelifonov-hub/FIXSessionDiff-prod/releases) — binaries for all three platforms, every asset with a SHA-256 in `checksums.txt` and a Sigstore signature bundle (verify integrity with the checksums, authenticity with `cosign verify-blob` — see [Coverage & verification](#coverage--verification)). The archives bundle `demo/` with the demo license as of the release date; the [always-current demo kit](https://vmzhelifonov-hub.github.io/FIXSessionDiff-prod/demo/demo-sessions.zip) is refreshed automatically.
- [TEST-REPORT-v1.0.1.md](TEST-REPORT-v1.0.1.md) — verbatim `cargo test --workspace`, clippy and fmt output for the exact source tree that produced the v1.0.1 binaries (169 tests, 0 failed).
- `reports/` — outputs of `fixsession diff` on those same demo sessions; regenerate them with the release binary and get byte-identical files.
- `demos/*.tape` — [VHS](https://github.com/charmbracelet/vhs) scripts that record every GIF on this page from the actual CLI: `vhs demos/hero.tape`.

## Pricing & license

<div align="center">

### $517.86 / month — per organization

All updates included · unlimited internal machines · offline by design

<a href="https://app.lava.top/products/6cbb5bd8-5ae7-45ba-92aa-a0a953295bfc/c5b1f74b-6815-49a1-b704-f32f8b183edd"><img src="https://img.shields.io/badge/Buy%20a%20license-via%20Lava.top-6fd08c?style=for-the-badge" alt="Buy a license via Lava.top"></a>

Or start free: the [demo kit](https://vmzhelifonov-hub.github.io/FIXSessionDiff-prod/demo/demo-sessions.zip) is refreshed automatically — the license inside never lapses.

</div>

Repository content (this site, demos, sample reports) is Apache-2.0. The `fixsession` binary is commercial software and requires a license key to run.
