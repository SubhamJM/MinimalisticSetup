#!/usr/bin/env python3
"""Toggle maximize (fill workspace below swaybar) for the focused Sway window."""

import json
import os
import subprocess
import sys


def swaymsg(args: list[str]) -> str:
    res = subprocess.run(
        ["swaymsg", *args],
        stdout=subprocess.PIPE,
        stderr=subprocess.DEVNULL,
        text=True,
        check=False,
    )
    return res.stdout


def find_focused(node: dict, ws: dict | None = None, in_floating: bool = False):
    """Return (focused_node, workspace_node, is_floating) or (None, None, False)."""
    if node.get("type") == "workspace":
        ws = node

    if node.get("focused") and node.get("type") in ("con", "floating_con"):
        return node, ws, in_floating

    for child in node.get("nodes", []):
        found = find_focused(child, ws, in_floating)
        if found[0] is not None:
            return found

    for child in node.get("floating_nodes", []):
        found = find_focused(child, ws, True)
        if found[0] is not None:
            return found

    return None, None, False


def main() -> None:
    raw = swaymsg(["-t", "get_tree"])
    if not raw:
        sys.exit(1)

    tree = json.loads(raw)
    focused, ws, is_floating = find_focused(tree)
    if not focused or not ws:
        return

    con_id = focused["id"]
    ws_rect = ws["rect"]
    cur_rect = focused["rect"]
    state_path = f"/tmp/sway-max-{con_id}.json"

    if os.path.exists(state_path) and is_floating:
        try:
            with open(state_path, encoding="utf-8") as f:
                saved = json.load(f)
        except Exception:
            saved = {"was_floating": False}
        os.remove(state_path)

        if saved.get("was_floating") and "rect" in saved:
            r = saved["rect"]
            swaymsg(
                [
                    f"resize set {r['width']} px {r['height']} px, "
                    f"move absolute position {r['x']} px {r['y']} px"
                ]
            )
        else:
            swaymsg(["floating disable"])
        return

    with open(state_path, "w", encoding="utf-8") as f:
        json.dump({"was_floating": is_floating, "rect": cur_rect}, f)

    cmds = []
    if focused.get("fullscreen_mode", 0) != 0:
        cmds.append("fullscreen disable")
    cmds.append("floating enable")
    cmds.append(f"resize set {ws_rect['width']} px {ws_rect['height']} px")
    cmds.append(f"move absolute position {ws_rect['x']} px {ws_rect['y']} px")
    swaymsg([", ".join(cmds)])


if __name__ == "__main__":
    main()
