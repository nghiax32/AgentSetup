#!/usr/bin/env bash
# PreToolUse hook (Bash): blocks commands that can destroy data outside the
# intended scope, and asks for confirmation on other destructive commands.
# Heuristic, regex-based: it catches common accidents, not deliberate evasion.

set -u

cmd="$(jq -r '.tool_input.command // empty' 2>/dev/null)"
[ -z "$cmd" ] && exit 0

decide() {  # $1 = deny|ask, $2 = reason
  jq -n --arg d "$1" --arg r "$2" \
    '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: $d, permissionDecisionReason: $r}}'
  exit 0
}

S='(^|[;&|(`[:space:]])'        # start of a command word
E='([;&|)`[:space:]]|$)'        # end of an argument
RM_R="${S}(sudo[[:space:]]+)?rm[[:space:]]+([^;&|]*[[:space:]])?(-[a-zA-Z]*[rR][a-zA-Z]*|--recursive)"

# --- deny: catastrophic or almost never intended ---------------------------
if printf '%s' "$cmd" | grep -Eq "$RM_R"; then
  if printf '%s' "$cmd" | grep -Eq "[[:space:]]\"?(/|/\*|~|~/|~/\*|\\\$\{?HOME\}?/?|\\\$\{?HOME\}?/\*|\.\.?/?|\*)\"?${E}"; then
    decide deny "Recursive rm on a root, home, parent, current or wildcard target. Use an explicit path inside the project, or ask the user to run it."
  fi
  if printf '%s' "$cmd" | grep -Eq "[[:space:]]\"?\\\$[A-Za-z_{][^[:space:]]*"; then
    decide deny "Recursive rm with a shell variable in the target: shell state does not persist between Bash calls, so the variable may be empty. Use a literal path."
  fi
fi
printf '%s' "$cmd" | grep -Eq "${S}(mkfs(\.[a-z0-9]+)?|wipefs|shred)[[:space:]]|${S}dd[[:space:]][^;&|]*of=/dev/" \
  && decide deny "Disk or device overwrite."
printf '%s' "$cmd" | grep -Eq "${S}git[[:space:]]+push([[:space:]][^;&|]*)?[[:space:]](--force([[:space:]]|$)|-f([[:space:]]|$)|\+[^[:space:]]+)" \
  && decide deny "Force push without --force-with-lease. Ask the user to run it."

# --- ask: destructive but sometimes intended -------------------------------
printf '%s' "$cmd" | grep -Eq "${S}git[[:space:]]+(reset[[:space:]][^;&|]*--hard|clean[[:space:]][^;&|]*-[a-zA-Z]*f|checkout[[:space:]]+(--[[:space:]]+)?\.${E}|restore[[:space:]][^;&|]*\.${E}|branch[[:space:]][^;&|]*-D|stash[[:space:]]+(drop|clear))" \
  && decide ask "Git command that discards uncommitted work or branches."
printf '%s' "$cmd" | grep -Eiq "(drop[[:space:]]+(database|schema|table|collection)|truncate[[:space:]]|delete[[:space:]]+from[[:space:]][^;]*;?[[:space:]]*$|\.drop\(\)|dropDatabase\(|deleteMany\(\{\}\))" \
  && decide ask "Database command that deletes data."
printf '%s' "$cmd" | grep -Eq "${S}(kubectl|helm)[[:space:]][^;&|]*(delete|uninstall|scale[^;&|]*--replicas[= ]0)" \
  && decide ask "Kubernetes command that deletes or scales down resources."
printf '%s' "$cmd" | grep -Eq "${S}find[[:space:]][^;&|]*(-delete|-exec[[:space:]]+rm)" \
  && decide ask "find with deletion."

exit 0
