#!/usr/bin/env bash
# jactionlint does not verify action reference paths at all, and the reusable
# workflows are never executed here, so a typo in one of them would only
# surface in the consumer repositories. Check every form of reference in the
# workflows and the composite actions instead (./ and $/): each must resolve to
# an action.yml. A remote self-reference is refused: $/ already resolves to this
# repository at the commit that runs, so a remote one could only drift from it.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

status=0
fail() {
  echo "::error::$1"
  status=1
}

while read -r ref; do
  dir=${ref#./}
  dir=${dir#'$/'}
  if [[ $ref == muleyuck/github-actions/* ]]; then
    dir=${dir%@*}
    fail "$ref must be written as \$/${dir#muleyuck/github-actions/}"
    continue
  fi
  [[ -f $dir/action.yml ]] || fail "$ref does not resolve to $dir/action.yml"
done < <(grep -rhoE '(\./|\$/|muleyuck/github-actions/)actions/[a-z0-9/-]+(@[A-Za-z0-9._-]+)?' .github/workflows actions | sort -u)

exit $status
