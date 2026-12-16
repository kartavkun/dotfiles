#!/usr/bin/env python3
"""Read Codex subscription limits through the local app-server JSON-RPC API."""

import datetime as dt
import json
import os
import shutil
import subprocess
import sys
import time


def find_codex():
    candidates = [
        shutil.which("codex"),
        "/opt/homebrew/bin/codex",
        "/usr/local/bin/codex",
        os.path.expanduser("~/.local/bin/codex"),
        os.path.expanduser("~/.npm-global/bin/codex"),
    ]
    return next((path for path in candidates if path and os.path.isfile(path)), None)


def duration(minutes):
    if minutes and minutes % 1440 == 0:
        return f"{minutes // 1440}d"
    if minutes and minutes % 60 == 0:
        return f"{minutes // 60}h"
    return f"{minutes}m" if minutes else ""


def clean(value):
    return str(value).replace("\t", " ").replace("\r", " ").replace("\n", " ")


def reset_label(timestamp, window_minutes=None):
    if not isinstance(timestamp, (int, float)):
        return ""
    date_format = "%d/%m %H:%M" if (window_minutes or 0) >= 1440 else "%H:%M"
    return "resets " + dt.datetime.fromtimestamp(timestamp).astimezone().strftime(date_format)


def main():
    codex = find_codex()
    if not codex:
        print("ERR\tCodex CLI not found")
        return 1

    process = subprocess.Popen(
        [codex, "app-server"],
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
        stderr=subprocess.DEVNULL,
        bufsize=0,
        cwd=os.path.expanduser("~"),
    )
    deadline = time.monotonic() + 12
    import selectors
    selector = selectors.DefaultSelector()
    selector.register(process.stdout, selectors.EVENT_READ)
    output = bytearray()

    def read_message():
        while time.monotonic() < deadline:
            newline = output.find(b"\n")
            if newline >= 0:
                line = bytes(output[:newline])
                del output[:newline + 1]
                try:
                    return json.loads(line)
                except json.JSONDecodeError:
                    continue
            if not selector.select(max(0, deadline - time.monotonic())):
                break
            chunk = os.read(process.stdout.fileno(), 4096)
            if not chunk:
                break
            output.extend(chunk)
        return None

    try:
        process.stdin.write((json.dumps({
            "id": 1,
            "method": "initialize",
            "params": {"clientInfo": {"name": "sketchybar-usage", "version": "1.0"}},
        }) + "\n").encode())
        process.stdin.flush()

        initialized = False
        while time.monotonic() < deadline:
            message = read_message()
            if not message:
                break
            if message.get("id") == 1 and message.get("result"):
                process.stdin.write((
                    '{"method":"initialized"}\n'
                    '{"id":2,"method":"account/rateLimits/read"}\n'
                ).encode())
                process.stdin.flush()
                initialized = True
                break
            if message.get("id") == 1 and message.get("error"):
                break

        result = None
        if initialized:
            while time.monotonic() < deadline:
                message = read_message()
                if not message:
                    break
                if message.get("id") == 2:
                    result = message.get("result")
                    break

        if not result:
            print("ERR\tCodex limits unavailable")
            return 1

        buckets = result.get("rateLimitsByLimitId") or {}
        snapshots = list(buckets.items()) if buckets else [("codex", result.get("rateLimits"))]
        rows = []
        for key, bucket in snapshots:
            if not isinstance(bucket, dict):
                continue
            label = bucket.get("limitName") or ("Codex" if key == "codex" else key)
            for name in ("primary", "secondary"):
                window = bucket.get(name) or {}
                used = window.get("usedPercent")
                if isinstance(used, (int, float)):
                    remaining = max(0, min(100, round(100 - used)))
                    window_name = duration(window.get("windowDurationMins")) or name
                    rows.append((remaining, clean(label), window_name, reset_label(
                        window.get("resetsAt"), window.get("windowDurationMins")
                    )))

            spend = bucket.get("individualLimit") or {}
            remaining = spend.get("remainingPercent")
            if isinstance(remaining, (int, float)):
                remaining = max(0, min(100, round(remaining)))
                rows.append((remaining, clean(label), "spend", reset_label(spend.get("resetsAt"), 1440)))

        if not rows:
            print("ERR\tNo Codex limits returned")
            return 1

        rows.sort(key=lambda row: row[0])
        print(f"OK\t{rows[0][0]}")
        for remaining, label, window, reset in rows[:12]:
            print(f"{clean(label)}\t{clean(window)}\t{remaining}\t{clean(reset)}")
        return 0
    except (BrokenPipeError, OSError, subprocess.SubprocessError, ValueError):
        print("ERR\tCodex limits unavailable")
        return 1
    finally:
        selector.close()
        if process.poll() is None:
            process.terminate()
            try:
                process.wait(timeout=1)
            except subprocess.TimeoutExpired:
                process.kill()
                process.wait()


if __name__ == "__main__":
    sys.exit(main())
