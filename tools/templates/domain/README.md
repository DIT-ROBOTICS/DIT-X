# Eurobot __DOMAIN__

The **__DOMAIN__** domain of the DIT Eurobot software. One sentence: what it does.

This repo is not built on its own: it is checked out into the workspace
([DIT-ROBOTICS/DIT-X](https://github.com/DIT-ROBOTICS/DIT-X)) at `domains/__DOMAIN__` by
`ditx sync` and runs in its own container on the robot.

## Packages

| package | what |
|---|---|
| `__DOMAIN___bringup` | entry point (`bringup.launch.py`) + per-robot parameters |
| `__DOMAIN_____NODE__` | |

## Interface

Everything that crosses into another domain is registered in DIT-X's
[`contract.yaml`](https://github.com/DIT-ROBOTICS/DIT-X/blob/develop/base/eurobot_common/contract.yaml).

| | topic / service | type | with |
|---|---|---|---|

## Develop

```bash
ditx build -d __DOMAIN__
ditx test -d __DOMAIN__
ditx test --integration
ditx lint -d __DOMAIN__
```
