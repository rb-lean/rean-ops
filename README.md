# rb-pkg-math/ops

Autonomous Ops Orchestrator for the **Redblue Math Packages** registry (`rb-pkg-math`).

## Capabilities & Architecture
- **Target Repository**: [`rb-pkg-math/packages`](https://github.com/rb-pkg-math/packages)
- **Concurrency**: 20 dedicated GitHub-hosted runners running 5-way parallel workers.
- **Key Rotation**: Pinned to organization-level secrets `OPENCODE_KEY_1` through `OPENCODE_KEY_N` with automatic HTTP 429 failover.
- **Single-Target Gates**: Delta testing runs exclusively on the modified package directory (`packages/<pkg>/tests/`), completing in 1–3 seconds.
- **Lease Locking**: Decentralized atomic branch leases prevent worker collisions.
