#!/usr/bin/env bash
# SessionStart hook: inject this skill's routing facts as additional context.
#
# The file is read from the plugin's own root, which is this skill's directory.
# The injected copy and the copy SKILL.md points at are therefore the same file
# in the same checkout, so they cannot drift.
#
# Prints nothing and exits 0 when the file or a JSON encoder is missing: a
# session without the routing facts is fine, a failing hook is not.
set -u

root="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
routing="$root/references/routing.md"
[ -r "$routing" ] || exit 0

if command -v jq >/dev/null 2>&1; then
  jq -Rs '{hookSpecificOutput:{hookEventName:"SessionStart",additionalContext:.}}' \
    "$routing" 2>/dev/null
elif command -v python3 >/dev/null 2>&1; then
  python3 -I -c 'import json,sys
body=open(sys.argv[1],encoding="utf-8").read()
print(json.dumps({"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":body}}))' \
    "$routing" 2>/dev/null
fi

exit 0
