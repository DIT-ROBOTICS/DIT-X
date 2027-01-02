# 0002. Systems: domains that share one ROS graph

* Status: proposed
* Date: 2027-01-02

## Context

DIT-X assumed that every domain runs on one robot: `contract.yaml` listed the domains, one
integration test started all of them, and a ROS package name had to be unique in the whole
workspace. The SIMAs break this. A SIMA is a robot of its own, with its own computer and
`ROS_DOMAIN_ID`, and has its own modified copy of Nav2. Navigation vendors another modified
Nav2 with the same package names. In the startup handshake, main would wait for a domain it can
never hear.

## Decision

`contract.yaml` groups the domains into **systems**:

```yaml
systems:
  robot: [main, navigation, localization, vision]
  sima: [sima]
```

1. Every domain is in exactly one system. A system is what one `ROS_DOMAIN_ID` contains.
2. Package names must be unique within a system, not across the workspace. `base/` packages may
   not be vendored by anyone.
3. `ditx test --integration` starts each system by itself. A system without `main` has no startup
   handshake: it passes when every domain sends heartbeats and none is in ERROR.
4. Systems talk through a domain bridge that the smaller system owns (`sima_bringup`). Topics that
   cross are in the contract like any other.

The central beacon is not a system: it is a second computer in the big robot's ROS graph that runs
only `vision` (a `robots.ini` entry with the same `domain_id`).

## Alternatives

| Option | Why not |
|---|---|
| A second DIT-X shell for the SIMAs | Two copies of tooling and CI, which is what ADR 0001 ended. |
| SIMA code split over main / navigation / localization | Each of those containers would need two variants, and the SIMA team would own code in three repos. |
| Merge the two Nav2 forks first | The right long-term goal, but it changes the behaviour of robots that worked in 2026. Possible later without touching this decision. |
| One ROS domain with namespaces per SIMA | More discovery traffic on the field Wi-Fi, and a large change to working code. |

## Consequences

* A change that only touches `sima` does not start the big robot in CI, and the other way round.
* The two Nav2 forks stay apart, and so do their bug fixes, until someone merges them.
* The contract cannot express "one topic per SIMA" (`/sima_<id>/pose/global`). Those names stay
  unregistered for now and are listed in the SIMA README.
