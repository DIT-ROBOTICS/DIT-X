# 0003. Where the repos live: GitHub first, a prepared way to self-managed GitLab

* Status: proposed
* Date: 2027-01-02

## Context

The domain repos are private and the organization is on GitHub Free. CI has to read the other
domain repos, but there is no `DIT_SYNC_TOKEN`, so every pipeline that needs them fails. The
application for GitHub Team is slow. On Free, organization secrets do not reach private repos.
*Repository* secrets do.

The organization has about 100 members, CI of one domain takes up to an hour, and Free includes
about 2,000 minutes of Linux runner time a month for private repos.

## Decision

1. **Now:** stay on GitHub and set `DIT_SYNC_TOKEN` as a repository secret in DIT-X and in each
   domain repo. This needs no plan change.
2. **When minutes run out:** a self-hosted runner on a lab machine, which is not billed.
3. **Prepared, not switched on:** self-managed GitLab CE (`infra/gitlab`, `.gitlab-ci.yml`,
   `DIT_GIT_BASE`). Trigger: GitHub Team is refused, or step 2 is not enough.

Nothing in DIT-X may depend on one host: CI only calls `bin/ditx`, repo URLs are replaceable with
`DIT_GIT_BASE` and the registry with `REGISTRY`.

## Alternatives

| Option | Why not |
|---|---|
| gitlab.com Free | Private top-level groups are limited to 5 users, and to 400 compute minutes a month. |
| Make the domain repos public | Solves tokens and minutes at once, but shows the strategy to other teams before the contest. |
| Move to GitLab CE right away | A server to patch, back up and keep reachable, run by students who graduate. Worth it only if GitHub does not work out. |
| GitHub push + GitLab CI only | Pull mirroring is a paid GitLab feature, and two places to look at make review harder. |

## Consequences

* One token per repository has to be renewed by hand. It belongs to a machine account with
  read-only access to the domain repos.
* Two pipeline definitions have to stay in step. They stay small because the logic is in `ditx ci`.
* The GitLab pipeline has not run on a real server yet. The first step of a switch is a test group.
