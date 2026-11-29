#!/bin/sh
# End-to-end test for the two data scripts, on a throwaway fixture
# (fake projects root + fake vault in a temp dir). No network, no tokens.
set -u
repo="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
export ENGINE_PROJECTS="$tmp/projects" ENGINE_VAULT="$tmp/brain"
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
day="$(date +%F)"
[ "$(date +%H)" -lt 4 ] && day="$(date -v-1d +%F 2>/dev/null || date -d yesterday +%F)"
fails=0
expect() {  # expect <label> <pattern> <text>
  if printf '%s' "$3" | grep -q -- "$2"; then echo "pass $1"; else echo "FAIL $1 (wanted: $2)"; fails=$((fails+1)); fi
}
reject() {
  if printf '%s' "$3" | grep -q -- "$2"; then echo "FAIL $1 (did not want: $2)"; fails=$((fails+1)); else echo "pass $1"; fi
}

mkdir -p "$ENGINE_PROJECTS" "$ENGINE_VAULT/Projects" "$ENGINE_VAULT/Questions"
cat >"$ENGINE_PROJECTS/INDEX.md" <<'EOF'
| project | status | one line |
|---------|--------|----------|
| alpha   | active | has work today on a feature branch |
| beta    | active | idle today |
| gamma   | done   | finished |
EOF

for p in alpha beta gamma; do
  d="$ENGINE_PROJECTS/$p"; mkdir -p "$d/docs"; git -C "$d" init -q -b main
  printf '# %s log\n\n## Status\n- Phase: one\n- Next: from-log-%s\n\n---\n' "$p" "$p" >"$d/docs/log.md"
  git -C "$d" add -A; git -C "$d" commit -q -m "start $p" --date="2020-01-01T12:00"
  GIT_COMMITTER_DATE="2020-01-01T12:00" git -C "$d" commit -q --amend --no-edit --date="2020-01-01T12:00"
done

# alpha: today's work + log entry exist ONLY on a feature branch that isn't checked out
a="$ENGINE_PROJECTS/alpha"
git -C "$a" switch -q -c feat/thing
printf '\n## %s: add thing\n- Built: the thing\n- Concepts: Symlink\n' "$day" >>"$a/docs/log.md"
printf '\n## 2001-01-01: old entry\n- Built: ancient\n' >>"$a/docs/log.md"
git -C "$a" commit -q -am "wire-up-xyz"
git -C "$a" switch -q main

# beta has its Status in the vault already; it must win over log.md
printf '# beta\n\n## Status\n- Next: from-vault-beta\n\n## History\n- old\n' >"$ENGINE_VAULT/Projects/beta.md"
printf '# Open questions\n- [ ] why symlinks?\n- [x] done one\n' >"$ENGINE_VAULT/Questions/open.md"

echo "== gather.sh"
g="$("$repo/skills/eod/scripts/gather.sh")"
expect "alpha listed"                 "## alpha  \[active\]"        "$g"
expect "commit on unchecked branch"   "wire-up-xyz  (feat/thing)" "$g"
expect "files touched listed"         "  docs/log.md"               "$g"
expect "log entry from branch"       "Built: the thing"            "$g"
reject "old log entry excluded"       "ancient"                     "$g"
reject "old commit excluded"          "start alpha"                 "$g"
expect "beta reported idle"           "idle active projects: beta"  "$g"
reject "done project not idle"        "gamma"                       "$g"
g2="$("$repo/skills/eod/scripts/gather.sh" 2001-01-01)"
expect "explicit date works"          "Digest for 2001-01-01"       "$g2"

echo "== status.sh"
s="$("$repo/skills/sod/scripts/status.sh")"
expect "alpha status from log.md"     "from-log-alpha"              "$s"
expect "beta status from vault"       "from-vault-beta"             "$s"
reject "vault beats log.md"           "from-log-beta"               "$s"
reject "status stops at next section" "old"                         "$s"
reject "done project skipped"         "## gamma"                    "$s"
expect "open question counted"        "1 unchecked"                 "$s"

echo "== session.sh (eos)"
e="$("$repo/skills/eos/scripts/session.sh" "$a")"; code=$?
expect "refuses on main"              "ON_MAIN"                     "$e"
[ "$code" -eq 2 ] && echo "pass main exits 2" || { echo "FAIL main exits 2 (got $code)"; fails=$((fails+1)); }
git -C "$a" switch -q feat/thing
e="$("$repo/skills/eos/scripts/session.sh" "$a")"
expect "branch commit shown"          "wire-up-xyz"                 "$e"
reject "main commit not shown"        "start alpha"                 "$e"
expect "branch log lines shown"       "Built: the thing"            "$e"
reject "main log lines not shown"     "from-log-alpha"              "$e"
git -C "$a" switch -q main

echo "== check.sh"
"$repo/scripts/check.sh" >/dev/null && echo "pass skills lint" || { echo "FAIL skills lint"; fails=$((fails+1)); }

if [ -x "$repo/scripts/test-tooling.sh" ] && command -v fish >/dev/null; then
  echo "== test-tooling.sh"
  out="$("$repo/scripts/test-tooling.sh")" || fails=$((fails+1))
  printf '%s\n' "$out" | grep -E '^FAIL|PASS$|FAILED$'
fi

echo; [ "$fails" -eq 0 ] && echo "ALL PASS" || echo "$fails FAILED"
exit "$fails"
