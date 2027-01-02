# 0005. Domain repos publish their own images; this public repo never sees them

* Status: proposed
* Date: 2027-01-02

## Context

DIT-X is public, the domain repos are private. Its CI cloned all of them with `DIT_SYNC_TOKEN`,
compiled them and published one runtime image per domain. On a public repo everybody can read

* the **logs**: compiler warnings quote the private source, line by line;
* the **artifacts** (test results) and the **packages** the workflow creates;
* the **caches** of `develop`: a pull request from any fork can restore them, and the build cache of
  an image contains the source it was built from.

Making the packages private fixes only the last step. Compiling every domain in every pipeline
also filled the disk of a private runner and used up to an hour of a limited budget.

## Decision

1. **DIT-X builds and publishes only what is public**: `eurobot-base`, `eurobot-dev`,
   `eurobot-cross`. It has no token for the domain repos. What they need from apt is declared in
   `docker/manifests/<domain>/package.xml` (`tools/manifests.py` writes it: package names only). Its
   CI tests the tools on a generated domain (`tools/ci/smoke.sh`).
2. **Each domain repo publishes `eurobot-<domain>`** with the `GITHUB_TOKEN` of its own workflow. The
   recipe stays here (`domain-ci.yml`), the run and everything it leaves behind is in the private repo.
3. **One build per pipeline**: what the unit tests ran on is what goes into the image
   (`ditx image --prebuilt`), arm64 cross compiled, never under qemu.
4. **The whole system is tested in the domain pipeline** (`ditx ci stack`): this domain's new image
   plus the published images of the others, started like on a robot and checked against the
   contract. An image that is missing or was built for another base makes it a warning, so the
   first repo of a contract change can merge.
5. **Robots hold no registry login.** `ditx up` pulls on the laptop of whoever runs it and
   sends the image over SSH.

## Alternatives

| Option | Why not |
|---|---|
| DIT-X publishes to private packages | Logs and caches stay public. A public repo with write access to private packages is also the wrong way round. |
| Make DIT-X private | Its CI would use the monthly minutes of private repos, and GitHub Free has neither Pages nor required checks for private repos. |
| Make the domain repos public | Shows the strategy before the contest (ADR 0003). |

## Consequences

* `DIT_SYNC_TOKEN` is gone from every repo: nothing to renew, nothing to leak.
* Once per package, by hand: its repo gets *Admin*, the other domain repos *Read*
  (Package settings → Manage Actions access).
* The CI of this repo does not prove that a contract change fits the real domains. Whoever changes
  `base/` runs `ditx ci build && ditx ci test` with every domain synced, then merges DIT-X first.
* After a change of `base/` every domain has to publish again, or the stack refuses to mix them:
  run the `ci` workflow of each domain repo on `develop`.
* Teammates log in to ghcr.io once to run `ditx up` with published images; building needs no login.
