# Changelog

All notable changes to this workspace are documented here.
Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), versions: [SemVer](https://semver.org/)
(tags `vX.Y.Z` on `main`; the release workflow publishes the matching section below).

## [Unreleased]

### Added
- Shell repo + domain repos layout (`ditx.repos`, `ditx sync`), replacing one copied repo per year.
- `ditx` CLI and TUI: build, test, lint, index, deploy, rollback, overlays, logs, image, sync, status, doctor.
- Layered images: `eurobot-base` (ROS + shared interfaces), `eurobot-dev`, one runtime image per domain.
- Overlay deploys: only build output goes to the robot, with a manifest (who, when, commit);
  verification with automatic rollback; reboot falls back to the stable image.
- Interface contract `contract.yaml` (topics, types, QoS, owners) with generated C++/Python constants
  and a live-graph checker.
- Startup handshake (`ReadySignal`) and module heartbeats shared by all domains.
- CI on GitHub Actions and GitLab CI (lint → build → test → image), reusable domain pipelines.
- Unified logging: one file per container start, retention (7 days / 100 GB), NAS sync, system log export.
- `sima` domain, and **systems** in `contract.yaml`: domains that share one ROS graph. Integration
  tests start each system by itself, and package names must be unique within a system (ADR 0002).
- The 2026 vision code (central beacon, docking and object cameras) in the vision domain.
- Contract: pose, docking, keepout and stop topics of the 2026 code; flags `lazy` and `alt_types`.
- `DIT_TEAM` (blue / yellow) for main, localization, vision and sima (`ditx up` warns without it); `DIT_GIT_BASE` to clone from another git server.
- Template for a new domain repo: `tools/templates/domain/new.sh`.
- GitLab as a prepared alternative: pipelines with the same checks, `infra/gitlab` (server, backup,
  migration) and a runbook (ADR 0003). Not yet run on a real GitLab server.

### Security
- The CI of this public repo no longer reads the private domain repos: its logs quoted their source,
  and its caches and images contained it (ADR 0005). `DIT_SYNC_TOKEN` is not used any more.

### Changed
- Each domain repo builds, tests and publishes its own private image `eurobot-<domain>`
  (`domain-ci.yml`); DIT-X publishes `eurobot-base`, `-dev` and `-cross`. Domain CI compiles only its
  own domain, keeps ccache between runs, and tests the whole system from images (`ditx ci stack`).
- `ditx up` pulls images on your machine and sends the missing ones (`--pull`: also the changed ones)
  to the robot over SSH. Robots need no registry login and no internet.
- `ditx image --prebuilt` and `-d`: runtime images of some domains, from what `ditx build` compiled.
- `ditx ci build` builds `Release`, like the images. `ditx lint` reminds you when
  `docker/manifests` (what the public dev image installs) no longer matches a domain.
- Profile `firmware` runs one micro-ROS agent per board: chassis (`/dev/chassis`) and mission
  (`/dev/mission`), 2000000 and 115200 baud like the 2026 `DIT-MicroRos`. A SIMA uses
  `firmware-sima` (`/dev/ttyAMA0`, 1000000 baud).
- Contract: `LOCALIZATION_POSE` (`/robot/localization/pose`) is `nav_msgs/msg/Odometry` (the 2026
  `final_pose`) on the `stream` QoS (reliable, depth 10), so Nav2's reliable subscribers match it.
- Contract: registers the topics of the 2026 main code (startup sequence, mission board firmware,
  docking and vision feedback). `/robot/dock_side` and `/robot/vision/onTakeSuccess` become
  `/robot/main/dock_side` and `/robot/vision/on_take_success` (main_bringup remaps them).
- `ditx.repos` points at the 2027 baselines `DIT-ROBOTICS/Eurobot-Template-<Domain>` (private).
- Local robots other than `sim` keep their state in `.sim-robot/robots/<name>`, so `sim` and
  `sima-sim` can run at the same time.
- The dev and cross images resolve dependencies one domain at a time.

### Fixed
- The localization container reaches the lidar and the IMU, and main and navigation see
  `/home/share/data` (mission sequence, SIMA plan, rival parameters).
- CI on GitLab no longer writes the access token into the runner's global git config.
- Cross builds (arm64) use a package from the workspace before the apt one of the same name, like
  native builds. SIMA's own `nav2_msgs` was ignored before.
- Contract: names fixed by firmware or external systems may contain capitals (`/robot/isDocking`).

### Removed
- Contract: `NAVIGATION_GOAL` and `NAVIGATION_STATUS`, placeholders of the first domain skeletons;
  the 2026 code drives navigation with the `dock_robot` action instead.

<!--
Template for a release (move Unreleased entries here, then tag):

## [1.2.0] - 2027-03-01
### Added
### Changed
### Fixed
### Removed
-->
