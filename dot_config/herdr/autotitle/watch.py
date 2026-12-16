"""Mirror this agent's OSC title until zsh returns to its prompt."""
import json
import os
import select
import socket
import sys

pane = os.environ["HERDR_PANE_ID"]
path = os.environ.get("HERDR_SOCKET_PATH") or os.path.expanduser("~/.config/herdr/herdr.sock")


def connect(method, **params):
    client = socket.socket(socket.AF_UNIX)
    client.settimeout(1)
    client.connect(path)
    request = dict(id="autotitle", method=method, params=params)
    client.sendall((json.dumps(request) + "\n").encode())
    return client


def call(method, **params):
    with connect(method, **params) as client:
        with client.makefile("rb") as stream:
            return json.loads(stream.readline())["result"]


def watch(last, filename):
    with connect("events.subscribe", subscriptions=[{"type": "pane.updated"}]) as events:
        pending = b""
        while True:
            ready, _, _ = select.select([events, sys.stdin], [], [])
            if sys.stdin in ready:
                return
            chunk = events.recv(65536)
            if not chunk:
                return
            *lines, pending = (pending + chunk).split(b"\n")
            for line in lines:
                data = json.loads(line).get("data", {}).get("pane", {})
                if data.get("pane_id") != pane:
                    continue
                title = " ".join((data.get("terminal_title_stripped") or "").split())[:40]
                if not title or title == last:
                    continue
                tab = data["tab_id"]
                if call("tab.get", tab_id=tab)["tab"]["label"] != last:
                    return  # Someone renamed the tab.
                call("tab.rename", tab_id=tab, label=title)
                last = title
                with open(filename, "r+") as state:
                    state.seek(0)
                    state.write(last)
                    state.truncate()


if __name__ == "__main__":
    watch(*sys.argv[1:])
