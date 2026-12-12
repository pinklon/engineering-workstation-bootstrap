"""Check effective root settings without printing private TOML values."""
from pathlib import Path
import sys
import tomllib


def read(path):
    try:
        with Path(path).open("rb") as source:
            return tomllib.load(source)
    except (OSError, ValueError):
        raise SystemExit("Cannot read valid Codex configuration") from None


def main(mode, path, *args):
    config = read(path)
    reviewer = config.get("approvals_reviewer")
    if mode == "render":
        # Preserve the existing managed enrollment default for new profiles.
        if reviewer == "guardian_subagent":
            print(reviewer)
        elif reviewer in (None, "user", "auto_review"):
            print("auto_review")
        else:
            raise SystemExit("Unsupported Codex approval reviewer")
        return
    if mode != "check":
        raise SystemExit("Unknown policy check")
    if (reviewer not in ("auto_review", "guardian_subagent")
            or config.get("approval_policy") != "on-request"
            or config.get("sandbox_mode") != "workspace-write"):
        raise SystemExit("Codex configuration does not satisfy managed policy")
    if args:
        servers = config.get("mcp_servers", {})
        for name in Path(args[0]).read_text().splitlines():
            if servers.get(name, {}).get("enabled") is not False:
                raise SystemExit("Optional MCP must already be disabled")


if __name__ == "__main__":
    main(*sys.argv[1:])
