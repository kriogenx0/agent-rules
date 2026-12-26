#!/usr/bin/env bash
# Exercises bin/agent-rules end to end. Everything happens in a temp
# directory: a copy of this checkout (so tests can change rules/ freely),
# throwaway repos, and a throwaway HOME for the global install. Nothing under
# your real ~/.claude, ~/.codex or ~/Sites is touched.
set -uo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

AR="$WORK/agent-rules"
mkdir -p "$AR"
cp -R "$SRC/bin" "$SRC/docs" "$SRC/global" "$SRC/templates" "$AR/"
# A stand-in game-rules release, served as local tarballs instead of GitHub.
GR="$WORK/game-rules-src"
make_game_release() {  # make_game_release <version> <extra rule name or "">
  local d="$GR/game-rules-$1"
  mkdir -p "$d/rules"
  printf '# Games\n\nStart here (%s).\n' "$1" > "$d/rules/games.md"
  printf '# Play and feel\n' > "$d/rules/game-play.md"
  printf '# Safe spawning\n' > "$d/rules/game-spawning.md"
  [ -z "$2" ] || printf '# Extra\n' > "$d/rules/$2"
  printf '{\n  "name": "game-rules",\n  "version": "%s"\n}\n' "$1" > "$d/index.json"
  tar -czf "$GR/v$1.tar.gz" -C "$GR" "game-rules-$1"
}
mkdir -p "$GR"; make_game_release 1.0.0 ""; make_game_release 1.1.0 game-frame-rate.md
latest_game_release() { printf '{\n  "tag_name": "%s"\n}\n' "$1" > "$GR/latest.json"; }
latest_game_release v1.0.0
export AGENT_RULES_GAME_RULES_TARBALL="file://$GR/%s.tar.gz" AGENT_RULES_GAME_RULES_LATEST="file://$GR/latest.json" XDG_CACHE_HOME="$WORK/cache"
printf '# Changelog\n\n## Unreleased\n\n## v1.0.0 (2026-01-01)\n\n- First.\n' > "$AR/CHANGELOG.md"
git -C "$AR" init -q && git -C "$AR" add -A && git -C "$AR" -c user.name=t -c user.email=t@t commit -qm init
git -C "$AR" -c user.name=t -c user.email=t@t tag -a v1.0.0 -m v1.0.0
CLI="$AR/bin/agent-rules"
export CLAUDE_HOME="$WORK/home/.claude" CODEX_HOME="$WORK/home/.codex"
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t

PASS=0 FAIL=0
ok() { PASS=$((PASS + 1)); }
bad() { FAIL=$((FAIL + 1)); echo "FAIL: $*"; }
expect() { local desc="$1"; shift; if "$@" >/dev/null 2>&1; then ok; else bad "$desc"; fi; }
expect_not() { local desc="$1"; shift; if "$@" >/dev/null 2>&1; then bad "$desc"; else ok; fi; }
count() { grep -cF -- "$1" "$2" 2>/dev/null || echo 0; }
GAME_SRC() { echo "$GR/game-rules-$(sed -n 's/.*"tag_name": "v\(.*\)".*/\1/p' "$GR/latest.json")/rules"; }
nrules() { ls "$AR"/docs/rules/*.md "$(GAME_SRC)"/*.md | wc -l | tr -d ' '; }

# ── install into a fresh repo ──
R="$WORK/repo"; mkdir -p "$R"
OUT="$("$CLI" install "$R" 2>&1)" && ok || bad "install into a fresh repo succeeds"
grep -qF "Installed agent-rules 1.0.0 (" <<< "$OUT" && ok || bad "install shows the version"
expect "AGENTS.md created" test -f "$R/AGENTS.md"
expect "CLAUDE.md imports AGENTS.md" grep -qx "@AGENTS.md" "$R/CLAUDE.md"
expect "docs/project created" test -d "$R/docs/project"
expect "settings.md created from the template" diff "$AR/templates/settings.md" "$R/docs/project/settings.md"
expect "AGENTS.md loads the project settings" grep -qx "@docs/project/settings.md" "$R/AGENTS.md"
[ "$(grep -m1 '^@docs/rules/' "$R/AGENTS.md")" = "@docs/rules/project-settings.md" ] && ok || bad "project-settings.md loads first"
expect "frontend rules synced for the template's frontend platform" test -f "$R/docs/rules/frontend.md"
expect "backend rules synced for the template's backend platform" test -f "$R/docs/rules/backend.md"
expect_not "game rules not synced to a frontend, backend repo" test -e "$R/docs/rules/games.md"
expect_not "native rules not synced to a frontend, backend repo" test -e "$R/docs/rules/native.md"
expect "synced files carry a header" grep -q "agent-rules:synced" "$R/docs/rules/backlog.md"
expect "synced body matches upstream" diff <(tail -n +2 "$R/docs/rules/backlog.md") "$AR/docs/rules/backlog.md"
[ "$(count "@docs/rules/" "$R/AGENTS.md")" = "$(ls "$R"/docs/rules/*.md | wc -l | tr -d ' ')" ] && ok || bad "loader imports every synced rule"
expect_not "loader doesn't import rules for other platforms" grep -q "games.md" "$R/AGENTS.md"
expect "Makefile has a rules target" grep -q "^rules:" "$R/Makefile"
expect "make rules works from the repo" make -C "$R" rules AGENT_RULES="$AR"
expect "check is clean right after install" "$CLI" check "$R"

# ── reinstall is idempotent ──
"$CLI" install "$R" >/dev/null 2>&1
[ "$(grep -c '^rules:' "$R/Makefile")" = 1 ] && ok || bad "reinstall doesn't duplicate the make target"
[ "$(count "@docs/rules/backlog.md" "$R/AGENTS.md")" = 1 ] && ok || bad "reinstall doesn't duplicate loader lines"

# ── a local edit is never silently overwritten ──
echo "local tweak" >> "$R/docs/rules/backlog.md"
expect_not "check flags a local edit" "$CLI" check "$R"
expect_not "sync refuses to overwrite a local edit" "$CLI" sync "$R"
expect "the edit survives a refused sync" grep -q "local tweak" "$R/docs/rules/backlog.md"
FORCE=1 "$CLI" sync "$R" >/dev/null 2>&1
expect_not "FORCE=1 discards the edit" grep -q "local tweak" "$R/docs/rules/backlog.md"

# ── upstream changes flow down ──
echo "- new upstream line" >> "$AR/docs/rules/conventions.md"
git -C "$AR" -c user.name=t -c user.email=t@t commit -qam change
expect_not "check reports an outdated rule" "$CLI" check "$R"
"$CLI" sync "$R" >/dev/null 2>&1
expect "sync pulls the upstream change" grep -q "new upstream line" "$R/docs/rules/conventions.md"
expect "header records the version and commit" grep -qF "agent-rules@1.0.0+1 ($(git -C "$AR" rev-parse --short HEAD)) " "$R/docs/rules/conventions.md"

# ── new and removed upstream rules ──
printf '## Brand new\n' > "$AR/docs/rules/brand-new.md"
git -C "$AR" rm -q docs/rules/prototyping-mode.md
git -C "$AR" add -A && git -C "$AR" -c user.name=t -c user.email=t@t commit -qm add-remove
"$CLI" sync "$R" >/dev/null 2>&1
expect "new rule is synced" test -f "$R/docs/rules/brand-new.md"
expect "new rule is loaded" grep -qx "@docs/rules/brand-new.md" "$R/AGENTS.md"
expect_not "removed rule is deleted" test -e "$R/docs/rules/prototyping-mode.md"
expect_not "removed rule is no longer loaded" grep -q "prototyping-mode" "$R/AGENTS.md"

# ── only the listed platforms' rules are synced ──
G="$WORK/game"; mkdir -p "$G"
expect_not "install rejects an unknown platform" "$CLI" install "$G" "game, toaster"
expect_not "a rejected install writes nothing" test -e "$G/AGENTS.md"
expect "install takes platforms" "$CLI" install "$G" "game, iOS"
expect "install records the platforms" grep -qx -- "- \*\*Platforms:\*\* game, iOS" "$G/docs/project/settings.md"
expect "the platform's rules are synced" test -f "$G/docs/rules/games.md"
expect "every game rule is synced" test -f "$G/docs/rules/game-play.md"
expect "game rules are loaded" grep -qx "@docs/rules/game-spawning.md" "$G/AGENTS.md"
expect "game rules' header names game-rules and its version" grep -qF "from game-rules@1.0.0 via agent-rules@" "$G/docs/rules/game-play.md"
expect "game rules' header says where to edit them" grep -qF "github.com/kriogenx0/game-rules" "$G/docs/rules/game-play.md"
expect "game rule body matches the release" diff <(tail -n +2 "$G/docs/rules/game-play.md") "$(GAME_SRC)/game-play.md"
expect "the release is cached" test -f "$WORK/cache/agent-rules/game-rules/v1.0.0/index.json"
expect "platforms match case-insensitively" test -f "$G/docs/rules/native.md"
expect "shared rules are synced" test -f "$G/docs/rules/conventions.md"
expect_not "other platforms' rules are not synced" test -e "$G/docs/rules/marketing-sites.md"
expect_not "frontend rules are not synced to a game-only repo" test -e "$G/docs/rules/frontend.md"
expect "check is clean for a platform subset" "$CLI" check "$G"
sed -i.bak 's/game, iOS/marketing-site, sparkles/' "$G/docs/project/settings.md"
expect_not "check reports a platform switch" "$CLI" check "$G"
OUT="$("$CLI" sync "$G" 2>&1)" && ok || bad "sync after switching platforms succeeds"
grep -q "unknown platform(s) ignored: sparkles" <<< "$OUT" && ok || bad "sync warns about an unknown platform"
expect "the new platform's rules are added" test -f "$G/docs/rules/marketing-sites.md"
expect "marketing sites get the frontend code standards" test -f "$G/docs/rules/frontend.md"
expect_not "the old platform's rules are removed" test -e "$G/docs/rules/games.md"
expect_not "the old platform's rules are no longer loaded" grep -q "games.md" "$G/AGENTS.md"
expect_not "marketing sites don't get the design principles" test -e "$G/docs/rules/design-principles.md"
echo "local tweak" >> "$G/docs/rules/marketing-sites.md"
sed -i.bak 's/marketing-site, sparkles/backend/' "$G/docs/project/settings.md"
expect_not "sync won't remove an edited rule for a dropped platform" "$CLI" sync "$G"
expect "the edited rule survives" grep -q "local tweak" "$G/docs/rules/marketing-sites.md"
FORCE=1 "$CLI" sync "$G" >/dev/null 2>&1
expect_not "FORCE=1 removes it" test -e "$G/docs/rules/marketing-sites.md"
"$CLI" install "$G" "frontend" >/dev/null 2>&1
expect "reinstalling with platforms updates the settings" grep -qx -- "- \*\*Platforms:\*\* frontend" "$G/docs/project/settings.md"
expect "reinstalling with platforms switches the rules" test -f "$G/docs/rules/design-principles.md"
expect "reinstalling keeps the other settings" grep -q "Release model" "$G/docs/project/settings.md"
A="$WORK/all-platforms"; mkdir -p "$A"
"$CLI" install "$A" "frontend, backend, mac, iOS, audio-plugin, marketing-site, game" >/dev/null 2>&1
[ "$(ls "$A"/docs/rules/*.md | wc -l | tr -d ' ')" = "$(nrules)" ] && ok || bad "a repo listing every platform gets every rule"
N="$WORK/no-platforms"; mkdir -p "$N/docs/project"; printf '## Project Settings\n' > "$N/docs/project/settings.md"
"$CLI" install "$N" >/dev/null 2>&1
[ "$(ls "$N"/docs/rules/*.md | wc -l | tr -d ' ')" = "$(nrules)" ] && ok || bad "a repo with no Platforms line gets every rule"

# ── game rules come from the latest game-rules release ──
M="$WORK/migrate"; mkdir -p "$M"
"$CLI" install "$M" "game" >/dev/null 2>&1
printf '<!-- agent-rules:synced from agent-rules@0.9.0 sha256:%s. -->\n# Old games\n' "$(printf '# Old games\n' | shasum -a 256 | cut -c1-12)" > "$M/docs/rules/games.md"
"$CLI" sync "$M" >/dev/null 2>&1
expect "an old synced games.md is replaced by game-rules' games.md" diff <(tail -n +2 "$M/docs/rules/games.md") "$(GAME_SRC)/games.md"
latest_game_release v1.1.0
expect_not "check reports a new game-rules release" "$CLI" check "$M"
"$CLI" sync "$M" >/dev/null 2>&1
expect "a rule new in that release is synced" test -f "$M/docs/rules/game-frame-rate.md"
expect "synced game rules name the new release" grep -qF "from game-rules@1.1.0 " "$M/docs/rules/games.md"
OUT="$(AGENT_RULES_GAME_RULES_LATEST="file:///nowhere.json" "$CLI" sync "$M" 2>&1)" && ok || bad "offline, a game repo syncs from the newest cached release"
grep -q "using cached v1.1.0" <<< "$OUT" && ok || bad "offline sync says it used the cached release"
latest_game_release v9.9.9
expect_not "a game repo won't sync when the latest release can't be fetched" "$CLI" sync "$M"
latest_game_release v1.1.0
W="$WORK/web-only"; mkdir -p "$W"
AGENT_RULES_GAME_RULES_LATEST="file:///nowhere.json" AGENT_RULES_GAME_RULES_TARBALL="file:///nowhere/%s.tar.gz" XDG_CACHE_HOME="$WORK/empty-cache" \
  "$CLI" install "$W" "frontend" > "$WORK/web-only.log" 2>&1 && ok || bad "a repo without the game platform syncs without fetching game-rules"
expect_not "a repo without the game platform syncs without errors" grep -qi "missing operand\|error" "$WORK/web-only.log"
expect_not "a repo without the game platform gets no game rules" test -e "$W/docs/rules/games.md"
expect_not "a game repo won't sync with no internet and nothing cached" env AGENT_RULES_GAME_RULES_LATEST="file:///nowhere.json" XDG_CACHE_HOME="$WORK/empty-cache" "$CLI" sync "$M"
expect "a failed fetch leaves the game rules in place" test -f "$M/docs/rules/game-play.md"
echo "local tweak" >> "$M/docs/rules/game-spawning.md"
sed -i.bak 's/^- \*\*Platforms:\*\* game/- **Platforms:** frontend/' "$M/docs/project/settings.md"
expect_not "dropping game keeps an edited game rule" "$CLI" sync "$M"
expect "the edited game rule survives" grep -q "local tweak" "$M/docs/rules/game-spawning.md"
expect_not "unedited game rules are removed when game is dropped" test -e "$M/docs/rules/game-play.md"
sed -i.bak 's/^- \*\*Platforms:\*\* frontend/- **Platforms:** game/' "$M/docs/project/settings.md"
FORCE=1 "$CLI" sync "$M" >/dev/null 2>&1
printf '# Clash\n' > "$AR/docs/rules/game-play.md"
expect_not "sync refuses a rule name in both agent-rules and game-rules" "$CLI" sync "$M"
expect "a refused sync keeps the game rules" test -f "$M/docs/rules/game-play.md"
rm "$AR/docs/rules/game-play.md"

# ── a project file is never touched, even with a clashing name ──
P="$WORK/project-repo"; mkdir -p "$P/docs/rules"
printf '# mine\n' > "$P/docs/rules/backlog.md"
printf '# Existing\n@docs/rules/backlog.md\n' > "$P/AGENTS.md"
printf 'all:\n\techo hi\n' > "$P/Makefile"
expect_not "install reports the name clash" "$CLI" install "$P"
expect "project file is untouched" diff <(printf '# mine\n') "$P/docs/rules/backlog.md"
expect "existing AGENTS.md without markers is untouched" diff <(printf '# Existing\n@docs/rules/backlog.md\n') "$P/AGENTS.md"
expect "existing Makefile keeps its targets" grep -q "^all:" "$P/Makefile"
expect "existing Makefile gains rules" grep -q "^rules:" "$P/Makefile"
expect "other rules still sync" test -f "$P/docs/rules/conventions.md"
printf 'mine\n' > "$P/docs/project/settings.md"
"$CLI" install "$P" >/dev/null 2>&1
expect "an existing settings.md is never replaced" diff <(printf 'mine\n') "$P/docs/project/settings.md"

# ── sync-all only visits installed repos ──
U="$WORK/untouched"; mkdir -p "$U/docs/rules"; printf '# own\n' > "$U/docs/rules/x.md"
echo "- second upstream line" >> "$AR/docs/rules/conventions.md"
git -C "$AR" -c user.name=t -c user.email=t@t commit -qam change2
"$CLI" sync-all "$WORK" >/dev/null 2>&1
expect "sync-all updates installed repos" grep -q "second upstream line" "$R/docs/rules/conventions.md"
[ "$(ls "$U/docs/rules")" = "x.md" ] && ok || bad "sync-all leaves uninstalled repos alone"

# ── releases ──
tagged() { git -C "$AR" rev-parse -q --verify "refs/tags/$1" >/dev/null 2>&1; }
# Released: the changelog has the version and `release` points at HEAD.
released() { grep -q "^## $1 (" "$AR/CHANGELOG.md" && [ "$(git -C "$AR" rev-parse release 2>/dev/null)" = "$(git -C "$AR" rev-parse HEAD)" ]; }
unreleased() { awk -v l="$1" '$0 == "## Unreleased" { print; print ""; print l; next } { print }' "$AR/CHANGELOG.md" > "$WORK/cl" && mv "$WORK/cl" "$AR/CHANGELOG.md"; }
expect_not "release refuses an empty Unreleased section" "$CLI" release
expect_not "a refused release moves no release branch" git -C "$AR" rev-parse -q --verify refs/heads/release
unreleased "- A fix."
echo "- uncommitted" >> "$AR/docs/rules/conventions.md"
expect_not "release refuses a dirty tree" "$CLI" release
git -C "$AR" checkout -q -- docs/rules/conventions.md
git -C "$AR" commit -qam "fix"
expect "release succeeds on a clean tree" "$CLI" release
expect "patch release moves release to HEAD" released v1.0.1
expect_not "release itself makes no tag" tagged v1.0.1
[ "$(git -C "$AR" log -1 --format=%s)" = "Release v1.0.1" ] && ok || bad "release commits the stamped changelog"
expect "changelog gets the version heading" grep -q "^## v1.0.1 ([0-9-]*)$" "$AR/CHANGELOG.md"
[ "$(sed -n '/^## Unreleased$/,/^## v1.0.1/p' "$AR/CHANGELOG.md" | grep -c '^- ')" = 0 ] && ok || bad "Unreleased is empty again"
expect "the entry moves under the version" sh -c "sed -n '/^## v1.0.1/,/^## v1.0.0/p' '$AR/CHANGELOG.md' | grep -qx -- '- A fix.'"
[ "$("$CLI" ci-tag "$WORK/notes")" = v1.0.1 ] && ok || bad "ci-tag tags the newest changelog version"
[ "$(git -C "$AR" rev-parse v1.0.1^{commit})" = "$(git -C "$AR" rev-parse HEAD)" ] && ok || bad "ci-tag tags HEAD"
expect "the tag message carries the notes" sh -c "git -C '$AR' tag -l --format='%(contents)' v1.0.1 | grep -qx -- '- A fix.'"
[ "$(cat "$WORK/notes")" = "- A fix." ] && ok || bad "ci-tag writes only that version's notes"
expect_not "ci-tag refuses a version that is already tagged" "$CLI" ci-tag
expect_not "release refuses an already-released commit" "$CLI" release
MAIN="$(git -C "$AR" symbolic-ref --short HEAD)"
git -C "$AR" checkout -q release
unreleased "- On release."; git -C "$AR" commit -qam on-release
expect_not "release refuses to run on the release branch" "$CLI" release
git -C "$AR" checkout -q "$MAIN" && git -C "$AR" branch -q -f release HEAD
echo "- third upstream line" >> "$AR/docs/rules/conventions.md"
unreleased "- **New:** A new rule."
git -C "$AR" commit -qam change3
expect_not "release rejects an unknown part" "$CLI" release huge
expect "a New entry makes a minor release" "$CLI" release
expect "minor release resets the patch" released v1.1.0
"$CLI" ci-tag >/dev/null 2>&1
expect "version shows the latest tag" sh -c "'$CLI' version | grep -q '^1.1.0 ('"
echo "- fourth upstream line" >> "$AR/docs/rules/conventions.md"
git -C "$AR" commit -qam change4
expect "version counts commits past the tag" sh -c "'$CLI' version | grep -q '^1.1.0+1 ('"
unreleased "- **New:** Another rule."
unreleased "- **Breaking:** A changed rule."
git -C "$AR" commit -qam change5
expect "a Breaking entry makes a major release" "$CLI" release
expect "major release resets minor and patch" released v2.0.0
unreleased "- **Breaking:** Not really."
git -C "$AR" commit -qam change6
expect "an explicit part overrides the changelog" "$CLI" release patch
expect "explicit patch release" released v2.0.1

# ── global install ──
mkdir -p "$CLAUDE_HOME"; printf 'My own note.\n' > "$CLAUDE_HOME/CLAUDE.md"
expect "install-global succeeds" "$CLI" install-global
expect "existing Claude text kept" grep -q "My own note." "$CLAUDE_HOME/CLAUDE.md"
expect "existing Claude file backed up" test -f "$CLAUDE_HOME/CLAUDE.md.before-agent-rules"
expect "Claude imports global rules" grep -qx "@$AR/global/preferences.md" "$CLAUDE_HOME/CLAUDE.md"
expect "Codex gets a copy" grep -q "Screenshots only when they earn it" "$CODEX_HOME/AGENTS.md"
"$CLI" install-global >/dev/null 2>&1
[ "$(count "agent-rules:begin" "$CLAUDE_HOME/CLAUDE.md")" = 1 ] && ok || bad "reinstall keeps one Claude block"
[ "$(count "agent-rules:begin" "$CODEX_HOME/AGENTS.md")" = 1 ] && ok || bad "reinstall keeps one Codex block"
expect "uninstall-global succeeds" "$CLI" uninstall-global
expect "uninstall keeps the user's own text" grep -q "My own note." "$CLAUDE_HOME/CLAUDE.md"
expect_not "uninstall removes the Claude block" grep -q "agent-rules" "$CLAUDE_HOME/CLAUDE.md"
expect_not "uninstall removes a Codex file that held only the block" test -e "$CODEX_HOME/AGENTS.md"

echo "$PASS passed, $FAIL failed"
[ "$FAIL" = 0 ]
