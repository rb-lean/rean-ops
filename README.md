# rb-lean/rean-ops

Autonomous Ops Orchestrator for the **Rean: Lean 4 $\leftrightarrow$ Redblue Plain-English Mathematical Bridge** (`rb-lean/rean`).

## Capabilities & Architecture
- **Target Repository**: [`rb-lean/rean`](https://github.com/rb-lean/rean)
- **Engine Inheritance**: Cloned from `rb-pkg-ops` with proven core dispatcher (`dispatch.sh`, `verify.sh`, 3 review rounds, 3 fix rounds).
- **Concurrency**: 5-way parallel workers (strictly capped at 18 runners max per org, reserving 2 permanent CI slots for nightly sweeps and PRs).
- **Key Rotation**: Pinned to organization-level secrets `OPENCODE_KEY_1` through `OPENCODE_KEY_5` with automatic HTTP 429 failover.
- **Single-Target Gates**: Delta testing runs exclusively on modified theorems or translator components, completing in 1–2 seconds.
- **Lease Locking**: Decentralized atomic branch leases in `authorss81/rb-pkg/leases/` prevent worker collisions.
- **Pre-126 Staging**: Workers remain locked (`pending == 0`) until Phase 126 lands on `authorss81/redblue/main`.
