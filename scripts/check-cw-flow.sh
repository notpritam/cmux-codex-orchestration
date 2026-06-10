#!/usr/bin/env bash
set -u

failures=0
warnings=0

ok() {
  printf 'OK   %s\n' "$*"
}

warn() {
  warnings=$((warnings + 1))
  printf 'WARN %s\n' "$*"
}

fail() {
  failures=$((failures + 1))
  printf 'FAIL %s\n' "$*"
}

exists_file() {
  local path="$1"
  if [[ -f "$path" ]]; then
    ok "file exists: $path"
  else
    fail "missing file: $path"
  fi
}

exists_exec() {
  local path="$1"
  if [[ -x "$path" ]]; then
    ok "executable exists: $path"
  elif [[ -e "$path" ]]; then
    fail "not executable: $path"
  else
    fail "missing executable: $path"
  fi
}

printf '# cmux Codex orchestration preflight\n'

exists_file "$HOME/.zshrc"
exists_exec "$HOME/.local/bin/claude-codex-orchestrator"
exists_exec "$HOME/.local/bin/codex-worker"
exists_file "$HOME/.claude/codex-orchestrator/system-prompt.md"
exists_exec "$HOME/.claude/skills/orchestrator/scripts/orch-spawn.sh"
exists_exec "$HOME/.claude/skills/orchestrator/scripts/orch-await.sh"
exists_exec "$HOME/.claude/skills/orchestrator/scripts/orch-send.sh"

if command -v zsh >/dev/null 2>&1; then
  aliases="$(zsh -lic 'alias cw 2>/dev/null; alias cx 2>/dev/null' 2>/dev/null || true)"
  if printf '%s\n' "$aliases" | grep -Eq "cw='?claude-codex-orchestrator'?"; then
    ok "cw alias resolves to claude-codex-orchestrator"
  else
    if grep -q "alias cw='claude-codex-orchestrator'" "$HOME/.zshrc" 2>/dev/null; then
      ok "cw alias found in .zshrc"
    else
      warn "cw alias not found in interactive zsh output"
    fi
  fi
  if printf '%s\n' "$aliases" | grep -q "cmux codex-teams"; then
    ok "cx alias includes cmux codex-teams"
  else
    warn "cx alias not found in interactive zsh output"
  fi
else
  warn "zsh not available for alias check"
fi

if command -v cmux >/dev/null 2>&1; then
  ok "cmux found: $(command -v cmux)"
  if cmux ping >/dev/null 2>&1; then
    ok "cmux ping succeeded"
  else
    warn "cmux ping failed; run visible tab workflows from inside a live cmux session"
  fi
  if cmux capabilities --json >/dev/null 2>&1; then
    ok "cmux capabilities --json works"
  else
    warn "cmux capabilities --json unavailable or failed"
  fi
  if cmux identify --json --id-format both >/dev/null 2>&1; then
    ok "cmux identify --json --id-format both works"
  else
    warn "cmux identify --json --id-format both unavailable or blocked"
  fi
else
  fail "cmux not found on PATH"
fi

if command -v codex-worker >/dev/null 2>&1; then
  if codex-worker --help >/dev/null 2>&1; then
    ok "codex-worker --help works"
  else
    fail "codex-worker --help failed"
  fi
else
  fail "codex-worker not found on PATH"
fi

skill_source="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ -e "$HOME/.codex/skills/cmux-codex-orchestration" ]]; then
  linked="$(readlink "$HOME/.codex/skills/cmux-codex-orchestration" 2>/dev/null || true)"
  if [[ "$linked" == "$skill_source" ]]; then
    ok "Codex skill link points at source: $skill_source"
  else
    warn "Codex skill path exists but is not linked to this source"
  fi
else
  warn "Codex skill link missing: $HOME/.codex/skills/cmux-codex-orchestration"
fi

printf '\nSummary: %s failure(s), %s warning(s)\n' "$failures" "$warnings"
if [[ "$failures" -gt 0 ]]; then
  exit 1
fi
exit 0
