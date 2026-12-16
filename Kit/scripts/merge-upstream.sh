#!/bin/bash
# Merges a release of upstream Stats into AllStatus. Never pushes.
#
#   merge-upstream.sh              merge the latest upstream release
#   merge-upstream.sh v3.1.5       merge a specific release (or "master")
#   merge-upstream.sh --continue   finish after fixing conflicts or leaked names
#   merge-upstream.sh --bump       next AllStatus revision of the same upstream version
#
# Environment:
#   UPSTREAM_URL    upstream repository (default: https://github.com/exelban/stats.git)
#   ALLOW_LEAKS=1   commit even if the merge brings in upstream names or servers
set -euo pipefail

UPSTREAM_URL="${UPSTREAM_URL:-https://github.com/exelban/stats.git}"
ALLOW_LEAKS="${ALLOW_LEAKS:-0}"

cd "$(git rev-parse --show-toplevel)"
PROJECT="Stats.xcodeproj/project.pbxproj"
STATE="$(git rev-parse --git-path ALLSTATUS_MERGE)"

base_version() { git show "$1:$PROJECT" | grep -oE 'MARKETING_VERSION = [0-9]+\.[0-9]+\.[0-9]+;' | grep -oE '[0-9.]+' | sort -V | tail -1; }
revision() { grep -m1 -oE 'ALLSTATUS_REVISION = [0-9]{2};' "$PROJECT" | grep -oE '[0-9]{2}'; }
set_revision() {
    sed "s/ALLSTATUS_REVISION = [0-9][0-9];/ALLSTATUS_REVISION = $1;/" "$PROJECT" > "$PROJECT.tmp"
    mv "$PROJECT.tmp" "$PROJECT"
}

# Upstream identifiers, servers and signing team in the lines this merge adds.
# Queue labels and notification names are private to the process, so they may stay.
leaks() {
    git diff --cached -U0 HEAD -- . ':!README.md' ':!.github/ISSUE_TEMPLATE' ':!Kit/scripts/install.sh' ':!Kit/scripts/merge-upstream.sh' |
        awk '/^\+\+\+ /{f=substr($0,7);next} /^\+/{print f": "substr($0,2)}' |
        grep -E 'eu\.exelban|RP2S87B72W|exelban/stats|mac-stats\.com|system-stats\.com|[^[:alnum:]]Stats\.(app|dmg)|appendingPathComponent\("Stats"\)' |
        grep -vE 'DispatchQueue|queueLabel|label:|Notification\.Name' || true
}

finish() {
    local ref found version
    ref="$(cat "$STATE")"
    if [[ -n "$(git ls-files -u)" ]]; then
        echo "Conflicts remain in:"
        git diff --name-only --diff-filter=U | sed 's/^/  /'
        echo "Fix them, 'git add' them, then run: $0 --continue"
        exit 1
    fi
    git add -u
    found="$(leaks)"
    if [[ -n "$found" && "$ALLOW_LEAKS" != 1 ]]; then
        echo "This merge brings in upstream names or servers:"
        echo "$found" | cut -c1-200 | sed 's/^/  /'
        echo "Change them to the AllStatus equivalents, then run: $0 --continue"
        echo "(or ALLOW_LEAKS=1 $0 --continue if they are harmless)"
        exit 1
    fi
    version="$(git show ":$PROJECT" | grep -oE 'MARKETING_VERSION = [0-9]+\.[0-9]+\.[0-9]+;' | grep -oE '[0-9.]+' | sort -V | tail -1)"
    if [[ "$version" != "$(base_version HEAD)" ]]; then
        set_revision 00
        git add "$PROJECT"
    fi
    git commit -q -m "chore: merged upstream Stats $ref"
    rm -f "$STATE"
    echo "Merged $ref. AllStatus is now $version$(revision)."
    if ! git diff --quiet "$(git merge-base HEAD^1 HEAD^2)" HEAD^2 -- README.md .github/ISSUE_TEMPLATE; then
        echo "Upstream also changed its README or issue templates; ours were kept. To review:"
        echo "  git diff $(git merge-base HEAD^1 HEAD^2 | cut -c1-10) $(git rev-parse --short=10 HEAD^2) -- README.md .github/ISSUE_TEMPLATE"
    fi
    echo "Next: build and test, then push."
}

if [[ "${1:-}" == "--continue" ]]; then
    [[ -f "$STATE" ]] && git rev-parse -q --verify MERGE_HEAD >/dev/null || { echo "No upstream merge is in progress."; exit 1; }
    finish
    exit 0
fi

if git rev-parse -q --verify MERGE_HEAD >/dev/null; then
    echo "A merge is already in progress. Finish it with --continue, or undo it with: git merge --abort"
    exit 1
fi
git diff --quiet && git diff --cached --quiet || { echo "Commit or stash your changes first."; exit 1; }

if [[ "${1:-}" == "--bump" ]]; then
    next=$((10#$(revision) + 1))
    (( next <= 99 )) || { echo "Revision 99 reached; merge a newer upstream release."; exit 1; }
    set_revision "$(printf '%02d' "$next")"
    git commit -q -m "v$(base_version HEAD)$(revision)" -- "$PROJECT"
    echo "AllStatus is now $(base_version HEAD)$(revision)."
    exit 0
fi

# Upstream tags go to their own namespace so they never mix with AllStatus release tags.
git fetch -q --no-tags "$UPSTREAM_URL" '+refs/heads/master:refs/upstream/master' '+refs/tags/v*:refs/upstream/tags/v*'
REF="${1:-$(git for-each-ref --format='%(refname:lstrip=3)' refs/upstream/tags | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -1)}"
if [[ "$REF" == "master" ]]; then FULL="refs/upstream/master"; else FULL="refs/upstream/tags/$REF"; fi
COMMIT="$(git rev-parse -q --verify "$FULL^{commit}")" || { echo "Upstream has no release called $REF."; exit 1; }
if git merge-base --is-ancestor "$COMMIT" HEAD; then
    echo "Already up to date with upstream $REF."
    exit 0
fi

echo "Merging upstream $REF ($(git rev-list --count "HEAD..$COMMIT") commits)..."
echo "$REF" > "$STATE"
git -c merge.ours.driver=true merge --no-ff --no-commit "$COMMIT" >/dev/null 2>&1 || true
git rev-parse -q --verify MERGE_HEAD >/dev/null || { rm -f "$STATE"; echo "git could not start the merge."; exit 1; }
finish
