#!/usr/bin/env bash

set -u
set -o pipefail

usage() {
  cat <<'EOF'
Usage: git_snapshot.sh [--repo ROOT] --compare TARGET --compare CANDIDATE

Compare two commits in the local worktree's history (ROOT defaults to .).
Use HEAD, unambiguous branch, tag or remote-tracking names, or full commit IDs.
The first ref is the proposed destination. No fetch, status or branch inventory.
Only for divergent tips with one merge base: look for the candidate's patches
in target history and check the reverse patch against a temporary target index.
Neither check establishes integration or the behavior of the current code.
EOF
}

fail() {
  printf 'error: %s\n' "$1" >&2
  exit 1
}

repo=.
refs=()
while (($#)); do
  case "$1" in
    --repo|--compare)
      if (($# < 2)) || [[ -z "$2" ]]; then usage >&2; exit 2; fi
      if [[ "$1" == --repo ]]; then repo=$2; else refs+=("$2"); fi
      shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
done
if ((${#refs[@]} != 2)); then usage >&2; exit 2; fi

# Even a diff can trigger a partial clone's lazy fetch. Keep all transport
# disabled. Don't forward Git diagnostics containing paths or remote URLs.
export GIT_ALLOW_PROTOCOL='' GIT_NO_LAZY_FETCH=1 GIT_OPTIONAL_LOCKS=0
unset GIT_DIR GIT_COMMON_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_OBJECT_DIRECTORY
unset GIT_ALTERNATE_OBJECT_DIRECTORIES GIT_SHALLOW_FILE GIT_NAMESPACE
local_git() {
  git --no-pager --no-replace-objects -C "$repo" -c core.warnAmbiguousRefs=true \
    -c core.hooksPath=/dev/null -c core.fsmonitor=false -c core.splitIndex=false \
    -c log.showSignature=false "$@" 2>/dev/null
}

# Resolve once. Never put the caller's spelling in a revision range, a
# format string or a diagnostic. In particular, don't accept revision walks.
resolve() {
  local ref=$1 full
  if [[ "$ref" =~ ^([0-9a-f]{40}|[0-9a-f]{64})$ ]]; then
    full=$ref
  else
    [[ "$ref" != -* && "$ref" != @ ]] || return 1
    local_git check-ref-format "refs/$ref" || return 1
    full=$(local_git rev-parse --verify --symbolic-full-name --end-of-options "$ref") || return 1
    case "$full" in
      HEAD|refs/heads/*|refs/remotes/*|refs/tags/*) ;;
      *) return 1 ;;
    esac
  fi
  local_git rev-parse --verify --end-of-options "$full^{commit}"
}

location=$(local_git rev-parse --is-inside-work-tree --show-prefix) || fail 'cannot read local worktree'
[[ "$location" == true ]] || fail 'pass the worktree root with --repo'
target=$(resolve "${refs[0]}") || fail 'target must name one unambiguous local commit'
candidate=$(resolve "${refs[1]}") || fail 'candidate must name one unambiguous local commit'
[[ $(local_git rev-parse --is-shallow-repository) == false ]] || fail 'need complete local history'

printf 'target=%s\ncandidate=%s\n' "$target" "$candidate"
if [[ "$target" == "$candidate" ]]; then
  printf 'relation=same_commit\n'
  exit 0
fi
if ! counts=$(local_git rev-list --left-right --count "$target...$candidate" --); then
  fail 'cannot count commits in local history'
fi
printf 'unique_commits_target_candidate=%s\n' "$counts"
if base=$(local_git merge-base --all "$target" "$candidate"); then
  case "$base" in
    "$candidate") printf 'relation=candidate_is_ancestor_of_target\n'; exit 0 ;;
    "$target") printf 'relation=target_is_ancestor_of_candidate\n'; exit 0 ;;
    *$'\n'*) printf 'relation=multiple_merge_bases\n'; exit 0 ;;
  esac
else
  [[ $? == 1 ]] || fail 'cannot establish merge base'
  printf 'relation=no_common_base\n'
  exit 0
fi
printf 'relation=divergent_history\nmerge_base=%s\n' "$base"

# Compare non-merge patches only. Count merges separately, not as evidence
# of integration. A later revert need not disturb a historical match.
marks=$(local_git rev-list --right-only --cherry-mark --count --no-merges \
  "$target...$candidate" --) || fail 'cannot compare individual patches'
merges=$(local_git rev-list --count --merges "$target..$candidate" --) || fail 'cannot count merges'
printf 'candidate_nonmerges_unmatched_matched=%s\ncandidate_merges=%s\n' "$marks" "$merges"

diff_opts=(--no-color --no-ext-diff --no-textconv --no-renames --no-relative
  --src-prefix=a/ --dst-prefix=b/ --ignore-submodules=none --submodule=short)
net_patch() {
  local_git diff --binary "${diff_opts[@]}" "$base" "$candidate" --
}

candidate_tree=$(local_git rev-parse --verify "$candidate^{tree}") || fail 'cannot read candidate tree'
target_tree=$(local_git rev-parse --verify "$target^{tree}") || fail 'cannot read target tree'
base_tree=$(local_git rev-parse --verify "$base^{tree}") || fail 'cannot read base tree'
if [[ "$candidate_tree" == "$target_tree" ]]; then
  printf 'same_tip_tree=yes\n'
else
  printf 'same_tip_tree=no\n'
fi
if [[ "$candidate_tree" == "$base_tree" ]]; then
  printf 'candidate_net_change=none\n'
  exit 0
fi

patch_id=$(net_patch | local_git patch-id --stable | awk '{print $1}') || fail 'cannot read candidate patch'
[[ -n "$patch_id" ]] || fail 'no patch ID for changed tree'
match=$(local_git log --no-merges --no-notes --format='commit %H' -p --binary \
  "${diff_opts[@]}" "$base..$target" -- | local_git patch-id --stable |
  awk -v id="$patch_id" '$1 == id && !found { print $2; found = 1 }') ||
  fail 'cannot compare net patch with target history'
printf 'target_commit_matching_net_patch=%s\n' "${match:-none}"

# Read the target tree into a private, disposable index; no patch file or
# worktree changes. A failed check is not evidence that the work is absent.
tmp=${TMPDIR:-/tmp}
[[ "$tmp" == /* ]] || fail 'temporary directory must be absolute'
scratch=$(mktemp -d "$tmp/git_snapshot.XXXXXXXX" 2>/dev/null) || fail 'cannot create temporary index directory'
cleanup() {
  if ! rm -f -- "$scratch/index" "$scratch/index.lock" || ! rmdir -- "$scratch"; then
    fail 'cannot remove temporary index directory'
  fi
}
trap cleanup EXIT
export GIT_INDEX_FILE="$scratch/index"
local_git read-tree --no-sparse-checkout "$target" || fail 'cannot prepare temporary target index'
if net_patch | local_git apply --cached --check --reverse -C1 --whitespace=nowarn >/dev/null; then
  printf 'reverse_patch_check=passed\n'
else
  [[ "${PIPESTATUS[*]}" == '0 1' ]] || fail 'cannot check reverse patch'
  printf 'reverse_patch_check=failed\n'
fi
