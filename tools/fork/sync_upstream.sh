#!/bin/sh
# Follows mrmjstc/eve-maj-preview, for .github/workflows/sync-upstream.yml.
#   sync_upstream.sh find    prints what to merge next as "tag=" and "commit=" lines: the oldest upstream release
#                            not in here yet, else the newest dev build, else dev's head; nothing when up to date
#   sync_upstream.sh merge <commit> <name>    merges it into the current branch, or fails listing what conflicts
# The docs settle by themselves (.gitattributes), and the workflows here always stay as they are.
set -eu

UPSTREAM=https://github.com/mrmjstc/eve-maj-preview

find_next() {
    # Its tags go beside ours, which can have the same names.
    git fetch -q --no-tags "$UPSTREAM" +refs/heads/dev:refs/upstream/dev '+refs/tags/v*:refs/upstream/tags/v*'
    release=
    dev_build=
    for tag in $(git for-each-ref --sort=creatordate --format='%(refname:lstrip=3)' refs/upstream/tags); do
        if git merge-base --is-ancestor "refs/upstream/tags/$tag" HEAD; then continue; fi
        case $tag in
            *-*) dev_build=$tag ;;
            *) release=${release:-$tag} ;;
        esac
    done
    tag=${release:-$dev_build}
    if [ -n "$tag" ]; then
        echo "tag=$tag"
        echo "commit=$(git rev-parse "refs/upstream/tags/$tag^{commit}")"
    elif ! git merge-base --is-ancestor refs/upstream/dev HEAD; then
        echo "tag="
        echo "commit=$(git rev-parse refs/upstream/dev)"
    fi
}

merge() {
    git config merge.upstream.driver 'cp %B %A'
    git config merge.keep-ours.driver 'git merge-file --ours %A %O %B'
    git merge --no-ff --no-commit "$1" || true
    [ -f "$(git rev-parse --git-dir)/MERGE_HEAD" ] || { echo "ERROR: git couldn't start merging $2" >&2; exit 1; }
    git rm -rqf --ignore-unmatch .github/workflows
    git checkout HEAD -- .github/workflows
    conflicts=$(git diff --name-only --diff-filter=U)
    if [ -n "$conflicts" ]; then
        echo "ERROR: merging $2 conflicts in:" >&2
        echo "$conflicts" >&2
        exit 1
    fi
    git commit -q -m "Merge upstream $2"
}

case ${1:-} in
    find) find_next ;;
    merge) merge "$2" "$3" ;;
    *) echo "usage: sync_upstream.sh find | merge <commit> <name>" >&2; exit 2 ;;
esac
