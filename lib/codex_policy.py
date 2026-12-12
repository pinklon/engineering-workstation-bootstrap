"""Render managed settings and verify the effective TOML before publication."""
import json
import os
from pathlib import Path
import sys
import tomllib

BANNER = "# Managed routine-execution posture; high-risk stops remain in AGENTS.md."
REVIEWERS = ("auto_review", "guardian_subagent")


def settings(config, model):
    reviewer = config.get("approvals_reviewer", "auto_review")
    if reviewer == "user":
        raise SystemExit("Explicit user approval reviewer requires separate authorization")
    if reviewer not in REVIEWERS:
        raise SystemExit("Unsupported Codex approval reviewer")
    result = dict(approval_policy="on-request", approvals_reviewer=reviewer,
                  sandbox_mode="workspace-write")
    if model:
        result["model"] = model
    return result


def statements(text):
    """Yield complete TOML statements, including multiline values, verbatim."""
    pending = ""
    for line in text.split("\n"):
        pending += line + "\n"
        try:
            parsed = tomllib.loads(pending)
        except tomllib.TOMLDecodeError:
            continue
        yield pending, parsed
        pending = ""
    if pending:
        raise SystemExit("Incomplete Codex configuration statement")


def render(source, managed, disabled):
    lines = [BANNER + "\n"]
    lines.extend(f"{key} = {json.dumps(value)}\n" for key, value in managed.items())
    root = True
    disable = False
    for raw, parsed in statements(source):
        if raw.rstrip("\n") == BANNER:
            continue
        if raw.lstrip().startswith("["):
            root = False
            servers = parsed.get("mcp_servers", {})
            disable = any(name in disabled and table == {} for name, table in servers.items())
            lines.append(raw)
            if disable:
                lines.append("enabled = false\n")
        elif (root and managed.keys() & parsed.keys()) or (disable and "enabled" in parsed):
            continue
        else:
            lines.append(raw)
    return "".join(lines).rstrip("\n") + "\n"


def main(mode, path, *args):
    source = Path(path).read_text(encoding="utf-8")
    expected = tomllib.loads(source)
    if mode == "check":
        if any(expected.get(key) != value for key, value in settings(expected, "").items()):
            raise SystemExit("Codex configuration does not satisfy managed policy")
        if args:
            servers = expected.get("mcp_servers", {})
            for name in Path(args[0]).read_text().splitlines():
                if servers.get(name, {}).get("enabled") is not False:
                    raise SystemExit("Optional MCP must already be disabled")
        return

    staged, optional, model, profile, destination = args
    disabled = set(Path(optional).read_text().splitlines())
    managed = settings(expected, model)
    if mode == "render":
        Path(staged).write_text(render(source, managed, disabled), encoding="utf-8")
        return
    if mode != "publish":
        raise SystemExit("Unknown policy check")
    expected.update(managed)
    servers = expected.get("mcp_servers", {})
    for name in disabled & servers.keys():
        servers[name]["enabled"] = False
    actual = tomllib.loads(Path(staged).read_text(encoding="utf-8"))
    # The connector renderer may append servers, never modify existing ones.
    if profile and "mcp_servers" in actual:
        added = actual["mcp_servers"].keys() - servers.keys()
        for name in added:
            del actual["mcp_servers"][name]
        if not actual["mcp_servers"] and "mcp_servers" not in expected:
            del actual["mcp_servers"]
    if actual != expected:
        raise SystemExit("Rendered TOML differs outside managed edits")
    os.replace(staged, destination)


if __name__ == "__main__":
    try:
        main(*sys.argv[1:])
    except (OSError, ValueError, TypeError, AttributeError):
        raise SystemExit("Cannot process Codex configuration") from None
