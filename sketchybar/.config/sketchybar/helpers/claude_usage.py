#!/usr/bin/env python3
"""Read Claude subscription limits through the Anthropic OAuth usage endpoint."""

import datetime as dt
import json
import os
import subprocess
import sys


NAMES = {
    "session": "5-hour",
    "weekly_all": "Weekly",
    "weekly_opus": "Weekly Opus",
    "weekly_sonnet": "Weekly Sonnet",
}


def clean(value):
    return str(value).replace("\t", " ").replace("\r", " ").replace("\n", " ")


def number(value):
    if isinstance(value, bool):
        return None
    try:
        return float(value)
    except (TypeError, ValueError):
        return None


def epoch_seconds(value):
    if value is None or value == "":
        return None
    try:
        if isinstance(value, (int, float)):
            return int(value)
        return int(dt.datetime.fromisoformat(str(value).replace("Z", "+00:00")).timestamp())
    except (TypeError, ValueError, OverflowError):
        return None


def reset_label(timestamp, window_minutes=None):
    epoch = epoch_seconds(timestamp)
    if epoch is None:
        return ""
    date_format = "%d/%m %H:%M" if (window_minutes or 0) >= 1440 else "%H:%M"
    return "resets " + dt.datetime.fromtimestamp(epoch).astimezone().strftime(date_format)


def window_minutes(kind):
    if kind == "session":
        return 300
    if str(kind).startswith("weekly"):
        return 10080
    return None


def limit_name(limit):
    kind = limit.get("kind")
    base = NAMES.get(kind) or str(kind or "Limit").replace("_", " ").title()
    scope = limit.get("scope")
    if isinstance(scope, dict):
        scope = scope.get("display_name") or scope.get("name")
    if isinstance(scope, str) and scope:
        return base + " · " + scope
    return base


def load_credentials():
    config_dir = os.environ.get("CLAUDE_CONFIG_DIR") or os.path.expanduser("~/.claude")
    credentials = os.path.join(config_dir, ".credentials.json")
    try:
        with open(credentials, encoding="utf-8") as stream:
            return json.load(stream), None
    except OSError:
        pass
    except ValueError:
        return None, "Claude credentials unavailable"

    if sys.platform == "darwin":
        try:
            result = subprocess.run(
                ["security", "find-generic-password", "-s", "Claude Code-credentials", "-w"],
                text=True,
                stdout=subprocess.PIPE,
                stderr=subprocess.DEVNULL,
                timeout=3,
            )
        except (OSError, subprocess.SubprocessError):
            result = None
        if result and result.returncode == 0:
            try:
                return json.loads(result.stdout), None
            except ValueError:
                return None, "Claude credentials unavailable"

    return None, "Claude credentials not found"


def fetch_usage():
    data, error = load_credentials()
    if error:
        return None, error
    oauth = data.get("claudeAiOauth") if isinstance(data, dict) else None
    token = oauth.get("accessToken") if isinstance(oauth, dict) else None
    if not isinstance(token, str) or not token.strip():
        return None, "Claude credentials not found"
    token = token.strip()
    if any(char in token for char in "\r\n"):
        return None, "Claude credentials unavailable"
    escaped = token.replace("\\", "\\\\").replace('"', '\\"')

    try:
        result = subprocess.run(
            [
                "curl", "--disable", "--silent", "--fail",
                "--connect-timeout", "3", "--max-time", "8",
                "--config", "-",
                "--header", "anthropic-beta: oauth-2025-04-20",
                "https://api.anthropic.com/api/oauth/usage",
            ],
            input=f'header = "Authorization: Bearer {escaped}"\n',
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.DEVNULL,
            timeout=10,
        )
    except (OSError, subprocess.SubprocessError):
        return None, "Claude limits unavailable"
    if result.returncode != 0:
        return None, "Claude limits unavailable"
    try:
        payload = json.loads(result.stdout)
    except ValueError:
        return None, "Claude limits unavailable"
    if not isinstance(payload, dict):
        return None, "Claude limits unavailable"
    return payload, None


def parse_usage(result):
    rows = []

    def add_row(name, used_percent, minutes, resets_at):
        used = number(used_percent)
        if used is None:
            return
        remaining = max(0, min(100, round(100 - used)))
        rows.append((remaining, clean(name), reset_label(resets_at, minutes)))

    limits = result.get("limits")
    if isinstance(limits, list):
        for limit in limits:
            if not isinstance(limit, dict):
                continue
            used = limit.get("percent_precise")
            if number(used) is None:
                used = limit.get("percent")
            add_row(limit_name(limit), used, window_minutes(limit.get("kind")), limit.get("resets_at"))

    if not rows:
        for name, key, minutes in (("5-hour", "five_hour", 300), ("Weekly", "seven_day", 10080)):
            window = result.get(key)
            if not isinstance(window, dict):
                continue
            used = window.get("utilization_precise")
            if number(used) is None:
                used = window.get("utilization")
            add_row(name, used, minutes, window.get("resets_at"))

    return rows


def main():
    payload, error = fetch_usage()
    if error:
        print("ERR\t" + error)
        return 1

    rows = parse_usage(payload)
    if not rows:
        print("ERR\tNo Claude limits returned")
        return 1

    rows.sort(key=lambda row: row[0])
    print(f"OK\t{rows[0][0]}")
    for remaining, name, reset in rows[:12]:
        print(f"Claude\t{name}\t{remaining}\t{clean(reset)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
