#!/bin/bash
# Cursor beforeShellExecution hook. Reads {"command":"..."} on stdin.
# Prints a permission decision. Dangerous git commands are denied.

INPUT=$(cat)

DANGEROUS_PATTERNS=(
  "git push"
  "git reset --hard"
  "git clean -fd"
  "git clean -f"
  "git branch -D"
  "git checkout \."
  "git restore \."
  "push --force"
  "reset --hard"
)

deny() {
  local command="$1"
  local pattern="$2"
  if command -v jq >/dev/null 2>&1; then
    jq -n \
      --arg command "$command" \
      --arg pattern "$pattern" \
      '{permission:"deny", user_message:("已阻止危险 git 命令: "+$command), agent_message:("BLOCKED: \u0027"+$command+"\u0027 matches dangerous pattern \u0027"+$pattern+"\u0027. The user has prevented you from doing this.")}'
  else
    printf '%s\n' '{"permission":"deny","user_message":"已阻止危险 git 命令","agent_message":"BLOCKED: a dangerous git command matched. The user has prevented you from doing this."}'
  fi
}

allow() {
  printf '%s\n' '{"permission":"allow"}'
}

if ! command -v jq >/dev/null 2>&1; then
  for pattern in "${DANGEROUS_PATTERNS[@]}"; do
    if printf '%s' "$INPUT" | grep -qE "$pattern"; then
      deny "" "$pattern"
      exit 0
    fi
  done
  allow
  exit 0
fi

COMMAND=$(printf '%s' "$INPUT" | jq -r '.command // empty')
if [ $? -ne 0 ]; then
  for pattern in "${DANGEROUS_PATTERNS[@]}"; do
    if printf '%s' "$INPUT" | grep -qE "$pattern"; then
      deny "" "$pattern"
      exit 0
    fi
  done
  allow
  exit 0
fi

for pattern in "${DANGEROUS_PATTERNS[@]}"; do
  if printf '%s' "$COMMAND" | grep -qE "$pattern"; then
    deny "$COMMAND" "$pattern"
    exit 0
  fi
done

allow
exit 0
