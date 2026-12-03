#!/usr/bin/env python3
"""Waybar module: Claude 5-hour usage window (reads Claude Code's OAuth token)."""
import json
import os
import time
import urllib.request
from datetime import datetime, timezone

CREDS = os.path.expanduser("~/.claude/.credentials.json")
CACHE = os.path.join(os.environ.get("XDG_RUNTIME_DIR", "/tmp"), "waybar-claude-usage.json")
URL = "https://api.anthropic.com/api/oauth/usage"


def out(text, tooltip="", cls=""):
    print(json.dumps({"text": text, "tooltip": tooltip, "class": cls}))


def fetch():
    with open(CREDS) as f:
        oauth = json.load(f)["claudeAiOauth"]
    if oauth.get("expiresAt", 0) / 1000 < time.time():
        raise RuntimeError("token expired, open Claude Code to refresh it")
    req = urllib.request.Request(URL, headers={
        "Authorization": f"Bearer {oauth['accessToken']}",
        "anthropic-beta": "oauth-2025-04-20",
        "Content-Type": "application/json",
        "User-Agent": "waybar-claude-usage",
    })
    with urllib.request.urlopen(req, timeout=10) as r:
        data = json.load(r)
    with open(CACHE, "w") as f:
        json.dump(data, f)
    return data


def fmt_reset(iso):
    if not iso:
        return "", ""
    reset = datetime.fromisoformat(iso.replace("Z", "+00:00"))
    secs = max(0, int((reset - datetime.now(timezone.utc)).total_seconds()))
    h, m = divmod(secs // 60, 60)
    return f"{h}h{m:02d}m", reset.astimezone().strftime("%H:%M")


def main():
    stale = False
    try:
        data = fetch()
    except Exception as e:
        try:
            with open(CACHE) as f:
                data = json.load(f)
            stale = True
        except Exception:
            out("󰚩  --", f"Claude usage unavailable: {e}", "error")
            return

    five = data.get("five_hour") or {}
    week = data.get("seven_day") or {}
    pct = round(five.get("utilization") or 0)
    left, at = fmt_reset(five.get("resets_at"))

    text = f"󰚩  {pct}%" + (f" · {left}" if left else "")
    tip = [f"Claude 5h window: {pct}% used"]
    if at:
        tip.append(f"Resets in {left} (at {at})")
    if week:
        wl, wat = fmt_reset(week.get("resets_at"))
        tip.append(f"Weekly: {round(week.get('utilization') or 0)}% used" + (f", resets {wat}" if wat else ""))
    if stale:
        tip.append("(cached, last fetch failed)")

    cls = "critical" if pct >= 90 else "warning" if pct >= 70 else "normal"
    out(text, "\n".join(tip), cls + (" stale" if stale else ""))


if __name__ == "__main__":
    main()
