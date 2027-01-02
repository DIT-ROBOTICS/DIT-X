#!/usr/bin/env python3
"""Wait until a system is up: every domain sends heartbeats, and (in the system with the main
domain) main reports every domain ready."""

import argparse
import sys
import time

from eurobot_common import contract
from eurobot_interfaces.msg import ModuleHeartbeat, StartupStatus
import rclpy


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--domains', required=True)
    ap.add_argument('--timeout', type=float, default=45)
    a = ap.parse_args()
    want = set(a.domains.split(','))
    handshake = 'main' in want  # a system without main (sima) has no startup handshake

    rclpy.init()
    node = rclpy.create_node('integration_check')
    status, beats = [None], {}
    node.create_subscription(
        StartupStatus,
        contract.STARTUP_STATUS.name,
        lambda m: status.__setitem__(0, m),
        contract.STARTUP_STATUS.qos(),
    )
    node.create_subscription(
        ModuleHeartbeat,
        contract.HEARTBEAT.name,
        lambda m: beats.__setitem__(m.domain, m),
        contract.HEARTBEAT.qos(),
    )
    start = time.monotonic()
    ok = False
    while time.monotonic() - start < a.timeout:
        rclpy.spin_once(node, timeout_sec=0.2)
        s = status[0]
        alive = {d for d, m in beats.items() if m.level != ModuleHeartbeat.ERROR}
        ready = s and s.all_ready and want <= set(s.ready_domains)
        if want <= alive and (ready or not handshake):
            ok = True
            break
    s = status[0]
    took = time.monotonic() - start
    if ok and not handshake:
        print(f'OK    heartbeats: {", ".join(sorted(want))} alive after {took:.1f}s')
    elif not handshake:
        errors = {d: m.detail for d, m in beats.items() if m.level == ModuleHeartbeat.ERROR}
        print(
            f'FAIL  heartbeats not complete after {a.timeout:.0f}s: '
            f'missing={sorted(want - set(beats))}, in error={errors}'
        )
    elif ok:
        print(
            f'OK    startup handshake: {", ".join(sorted(s.ready_domains))} ready after {took:.1f}s'
        )
    else:
        print(
            f'FAIL  startup handshake not complete after {a.timeout:.0f}s: '
            f'ready={list(s.ready_domains) if s else "no status from main"}, '
            f'missing={list(s.missing_domains) if s else sorted(want)}, '
            f'heartbeats from {sorted(beats)}'
        )
    node.destroy_node()
    rclpy.shutdown()
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main())
