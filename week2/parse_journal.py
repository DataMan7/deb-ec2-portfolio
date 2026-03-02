#!/usr/bin/env python3
"""Parse journalctl JSON output — replaces broken inline one-liner"""
import json, sys

for line in sys.stdin:
    line = line.strip()
    if not line:
        continue
    try:
        event = json.loads(line)
        # Use __REALTIME_TIMESTAMP (microseconds since epoch)
        ts = event.get('__REALTIME_TIMESTAMP', '?')
        msg = event.get('MESSAGE', '')
        unit = event.get('_SYSTEMD_UNIT', '')
        priority = event.get('PRIORITY', '6')
        # Format: timestamp | priority | unit | message
        print('{} | P{} | {} | {}'.format(ts, priority, unit, msg))
    except (json.JSONDecodeError, Exception):
        pass
