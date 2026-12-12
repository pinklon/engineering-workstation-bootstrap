#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
t="$(mktemp -d)"
trap 'rm -rf "$t"' EXIT
cat > "$t/source.toml" <<'TOML'
model = "gpt-6-sol"
model_reasoning_effort = "max"
approval_policy = "never"
sandbox_mode = "danger-full-access"
[mcp_servers.fixture]
model = "mcp-specific-setting"
enabled = true
TOML
bash "$ROOT/bin/render-codex-config" --source "$t/source.toml" --output "$t/without.toml"
bash "$ROOT/bin/render-codex-config" --source "$t/source.toml" --output "$t/with.toml" --model-override gpt-6-astra
python3 - "$t/without.toml" "$t/with.toml" <<'PY'
import sys,tomllib,pathlib
before=tomllib.loads(pathlib.Path(sys.argv[1]).read_text())
after=tomllib.loads(pathlib.Path(sys.argv[2]).read_text())
assert before['model']=='gpt-6-sol',before
assert after['model']=='gpt-6-astra',after
assert after['model_reasoning_effort']=='max'
assert after['mcp_servers']==before['mcp_servers']
assert after['approval_policy']=='on-request'
assert after['approvals_reviewer']=='auto_review'
assert after['sandbox_mode']=='workspace-write'
assert pathlib.Path(sys.argv[2]).read_text().count('model = "gpt-6-astra"')==1
print('PASS: managed model pin keeps effort, MCP and policy controls')
PY
if bash "$ROOT/bin/render-codex-config" --source "$t/source.toml" --output "$t/bad.toml" --model-override 'gpt-6-astra"; model = "evil' >/dev/null 2>&1; then
  echo 'FAIL: malformed model override admitted' >&2
  exit 1
fi
if bash "$ROOT/bin/render-codex-config" --source "$t/source.toml" --output "$t/bad.toml" --model-override '../bad' >/dev/null 2>&1; then
  echo 'FAIL: invalid model override admitted' >&2
  exit 1
fi
# Repeated managed releases must never accumulate a second policy banner.
cat > "$t/duplicated.toml" <<'TOML'
# Managed routine-execution posture; high-risk stops remain in AGENTS.md.
model = "gpt-6.1-sol"
# Managed routine-execution posture; high-risk stops remain in AGENTS.md.
model_reasoning_effort = "high"
# Managed routine-execution posture; high-risk stops remain in AGENTS.md.
personality = "pragmatic"
[projects."/private/tmp/legacy-absent"]
trust_level = "trusted"
[mcp_servers.example]
url = "https://example.invalid/mcp"
TOML
bash "$ROOT/bin/render-codex-config" --source "$t/duplicated.toml" --output "$t/cleaned.toml"
bash "$ROOT/bin/render-codex-config" --source "$t/cleaned.toml" --output "$t/cleaned-twice.toml"
cmp "$t/cleaned.toml" "$t/cleaned-twice.toml"
python3 - "$t/duplicated.toml" "$t/cleaned.toml" <<'PY'
import pathlib,sys,tomllib
source,output=(pathlib.Path(p) for p in sys.argv[1:])
before=tomllib.loads(source.read_text()); after=tomllib.loads(output.read_text())
assert output.read_text().count('# Managed routine-execution posture; high-risk stops remain in AGENTS.md.')==1
assert after['model']=='gpt-6.1-sol' and after['model_reasoning_effort']=='high'
assert after['personality']==before['personality']
assert after['projects']==before['projects'] and after['mcp_servers']==before['mcp_servers']
assert after['approval_policy']=='on-request' and after['approvals_reviewer']=='auto_review' and after['sandbox_mode']=='workspace-write'
print('PASS: managed renderer idempotent; config semantics retained')
PY
echo 'PASS: invalid model IDs rejected'

cat > "$t/guardian.toml" <<'TOML'
approvals_reviewer = 'guardian_subagent' # installed reviewer
[profiles.test]
approvals_reviewer = "auto_review"
TOML
bash "$ROOT/bin/render-codex-config" --source "$t/guardian.toml" --output "$t/managed.toml"
python3 "$ROOT/lib/codex_policy.py" check "$t/managed.toml"
grep -qx 'approvals_reviewer = "guardian_subagent"' "$t/managed.toml"
bash "$ROOT/bin/render-codex-config" --source "$t/managed.toml" --output "$t/again.toml"
cmp "$t/managed.toml" "$t/again.toml"
for invalid in 'approvals_reviewer = "unknown"' 'approvals_reviewer = "guardian_subagent"'; do
  printf '%s\n' "$invalid" > "$t/invalid.toml"
  if [[ "$invalid" == *guardian* ]]; then printf '%s\n' "$invalid" >> "$t/invalid.toml"; fi
  if bash "$ROOT/bin/render-codex-config" --source "$t/invalid.toml" --output "$t/unsafe.toml" 2>/dev/null; then
    echo 'FAIL: invalid approval reviewer admitted' >&2
    exit 1
  fi
done
sed '1i\
[profiles.decoy]
' "$t/managed.toml" > "$t/nested.toml"
if python3 "$ROOT/lib/codex_policy.py" check "$t/nested.toml" 2>/dev/null; then
  echo 'FAIL: nested policy accepted as root policy' >&2
  exit 1
fi
echo 'PASS: guardian reviewer retained and malformed or nested policy rejected'

cat > "$t/quoted.toml" <<'TOML'
'approvals_reviewer' = 'guardian_subagent'
"approval_policy" = "on-request"
"sandbox_mode" = "workspace-write"
[profiles.other]
approvals_reviewer = "user"
TOML
bash "$ROOT/bin/render-codex-config" --source "$t/quoted.toml" --output "$t/quoted.toml"
python3 - "$t/quoted.toml" <<'PY'
import sys, tomllib
with open(sys.argv[1], 'rb') as source:
    policy = tomllib.load(source)
assert policy['approvals_reviewer'] == 'guardian_subagent'
assert policy['profiles']['other']['approvals_reviewer'] == 'user'
PY
# Human review and invalid TOML both leave the original in place.
for setting in 'approvals_reviewer = "user"' 'approvals_reviewer = "unterminated'; do
  printf '%s\n' "$setting" > "$t/hold.toml"
  cp "$t/hold.toml" "$t/original.toml"
  if bash "$ROOT/bin/render-codex-config" --source "$t/hold.toml" --output "$t/hold.toml" 2>/dev/null; then
    echo 'FAIL: unsafe root reviewer transition admitted' >&2
    exit 1
  fi
  cmp "$t/original.toml" "$t/hold.toml"
done
echo 'PASS: quoted guardian preserved, human reviewer and invalid output leave input untouched'

cat > "$t/multi.toml" <<'TOML'
notes = """
'approvals_reviewer' = 'guardian_subagent'
[profiles.fake]
# Managed routine-execution posture; high-risk stops remain in AGENTS.md.
"""
"approvals_\u0072eviewer" = "guardian_subagent"
[mcp_servers."offline"]
text = '''
enabled = true
[profiles.decoy]
'''
enabled = true
TOML
echo offline > "$t/optional"
bash "$ROOT/bin/render-codex-config" --source "$t/multi.toml" --output "$t/out.toml" --optional-mcp-file "$t/optional"
python3 - "$t/multi.toml" "$t/out.toml" <<'PY'
from pathlib import Path
import sys, tomllib
source, rendered = (tomllib.loads(Path(p).read_text()) for p in sys.argv[1:])
assert rendered['notes'] == source['notes']
assert rendered['approvals_reviewer'] == 'guardian_subagent'
assert rendered['mcp_servers']['offline'] == dict(source['mcp_servers']['offline'], enabled=False)
PY
# Even valid TOML must be refused when an unrelated value changed.
sed 's/decoy/changed/g' "$t/out.toml" > "$t/tamper.toml"
cp "$t/out.toml" "$t/kept.toml"
if python3 "$ROOT/lib/codex_policy.py" publish "$t/multi.toml" "$t/tamper.toml" "$t/optional" '' '' "$t/kept.toml" 2>/dev/null; then
  echo 'FAIL: unrelated content mutation admitted' >&2
  exit 1
fi
cmp "$t/kept.toml" "$t/out.toml"
echo 'PASS: multiline settings intact and unrelated mutations refused'
