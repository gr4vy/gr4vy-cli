#!/usr/bin/env bash
# Writes the release notes for a CLI release to stdout: the commands and flags
# it adds or removes, the API changes it picks up from gr4vy-go, and the
# features and fixes release-please found, above release-please's own notes.
#
#   scripts/release-notes.sh <tag> <release-please notes file> [<previous tag>]
#
# Run it in a clone with every tag. The previous tag defaults to the newest
# release tag before <tag>. Reads gr4vy-go's public GitHub releases with gh.
set -euo pipefail

MARKER='<!-- gr4vy-cli:release-notes v1 -->'
GO_MARKER='<!-- sdk-release:summary v1 -->'
GOLDEN=internal/cli/testdata/command_tree.golden

tag=$1
release_please=$2
previous=${3:-$(git describe --tags --abbrev=0 --match 'v[0-9]*' "$tag^" 2>/dev/null || true)}

if grep -qF "$MARKER" "$release_please"; then
  echo "::error::$release_please already has these notes" >&2
  exit 1
fi

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

go_version() { git show "$1:go.mod" 2>/dev/null | awk '$1 == "github.com/gr4vy/gr4vy-go" { print $2 }'; }

# Commands and flags: "gr4vy <command>  --flag --flag" per line.
git show "$tag:$GOLDEN" > "$work/new" 2>/dev/null || : > "$work/new"
if [ -n "$previous" ] && git show "$previous:$GOLDEN" > "$work/old" 2>/dev/null && [ -s "$work/new" ]; then
  awk -v added="$work/added" -v removed="$work/removed" '
    function parse(line, flags,   parts) {
      split(line, parts, "  ")
      cmd = parts[1]
      flags = parts[2]
      return flags
    }
    FNR == NR { f = parse($0); old[cmd] = 1; n = split(f, fs, " "); for (i = 1; i <= n; i++) oldflag[cmd, fs[i]] = 1; next }
    {
      f = parse($0); new[cmd] = 1; n = split(f, fs, " ")
      for (i = 1; i <= n; i++) {
        newflag[cmd, fs[i]] = 1
        if (cmd in old && !((cmd, fs[i]) in oldflag)) print "- New flag `" fs[i] "` on `" cmd "`" > added
      }
      if (!(cmd in old)) print "- New command `" cmd "`" > added
    }
    END {
      for (c in old) if (!(c in new)) print "- Removed command `" c "`" > removed
      for (k in oldflag) {
        split(k, p, SUBSEP)
        if ((p[1] in new) && !(k in newflag)) print "- Removed flag `" p[2] "` from `" p[1] "`" > removed
      }
    }' "$work/old" "$work/new"
fi
touch "$work/added" "$work/removed"
sort -o "$work/added" "$work/added"
sort -o "$work/removed" "$work/removed"

# API changes: the summary of every gr4vy-go release this one moves past. Its
# new and removed methods are the commands above, and the hand-written breaking
# changes are about Go code, which CLI users don't write.
: > "$work/api"
: > "$work/api-breaking"
old_go=$( [ -n "$previous" ] && go_version "$previous" || true)
new_go=$(go_version "$tag")
if [ -n "$old_go" ] && [ -n "$new_go" ] && [ "$old_go" != "$new_go" ]; then
  gh api --paginate "repos/gr4vy/gr4vy-go/releases?per_page=100" \
    --jq '.[] | select(.draft | not) | select(.prerelease | not) | .tag_name' > "$work/go-tags"
  while read -r go_tag; do
    [ "$(printf '%s\n%s\n' "$old_go" "$go_tag" | sort -V | head -1)" = "$old_go" ] || continue
    [ "$(printf '%s\n%s\n' "$go_tag" "$new_go" | sort -V | tail -1)" = "$new_go" ] || continue
    [ "$go_tag" != "$old_go" ] || continue
    gh api "repos/gr4vy/gr4vy-go/releases/tags/$go_tag" --jq .body | tr -d '\r' |
      awk -v marker="$GO_MARKER" -v api="$work/api" -v breaking="$work/api-breaking" '
        index($0, marker) { after = 1; next }
        after && /^## Summary/ { on = 1; next }
        /^## |^<details>/ { on = 0; next }
        !on || !/^- / { next }
        /^- (New|Removed) method / { next }
        /^- ⚠️ / { sub(/^- ⚠️ /, "- "); print > breaking; next }
        { print > api }'
  done < <(sort -V "$work/go-tags")
fi

# Features and fixes from release-please, less the nightly regeneration and CI.
items() {
  awk -v heading="$1" '
    /^### / { on = ($0 == "### " heading); next }
    on && /^\* / && !/regenerate command surface/ && !/^\* \*\*(ci|deps|build):\*\*/ {
      sub(/^\* (\*\*[^*]+:\*\* )?/, "")
      sub(/( \(\[[^]]+\]\([^)]+\)\))+$/, "")
      print "- " toupper(substr($0, 1, 1)) substr($0, 2)
    }' "$release_please"
}

section() {
  local heading=$1
  shift
  local lines
  lines=$(cat "$@" | awk '!seen[$0]++')
  [ -n "$lines" ] || return 0
  printf '### %s\n\n%s\n\n' "$heading" "$lines"
}

echo "$MARKER"
echo
section "Breaking changes" "$work/removed" "$work/api-breaking"
section "Added" "$work/added" <(items Features)
if [ -n "$old_go" ] && [ -n "$new_go" ] && [ "$old_go" != "$new_go" ]; then
  uses="- Uses [gr4vy-go $new_go](https://github.com/gr4vy/gr4vy-go/releases/tag/$new_go), up from $old_go"
  if [ -s "$work/api" ]; then
    { echo "$uses, which brings these API changes:"; cat "$work/api"; } > "$work/changed"
  else
    echo "$uses." > "$work/changed"
  fi
  section "Changed" "$work/changed"
fi
section "Fixed" <(items "Bug Fixes")
echo "<details>"
echo "<summary>Commits in this release</summary>"
echo
cat "$release_please"
echo
echo "</details>"
