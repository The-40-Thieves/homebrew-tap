#!/usr/bin/env bash
# Run after the workflow has verified all four binaries and updated the formula.
set -euo pipefail

: "${GITHUB_STEP_SUMMARY:?missing step summary}"
: "${GITHUB_REPOSITORY:?missing repository}"
: "${GITHUB_SERVER_URL:?missing server URL}"
if [[ ! ${TAG:-} =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "::error::Expected a stable release tag such as v2.0.1"
  exit 1
fi

formula=Formula/reliquary-tc.rb
branch="codex/reliquary-tc-${TAG}"
ref="refs/heads/${branch}"
url="${GITHUB_SERVER_URL}/${GITHUB_REPOSITORY}/compare/main...${branch}?expand=1"

# Only publish a change to this formula, based on the current main branch.
git fetch --no-tags origin refs/heads/main
main=$(git rev-parse FETCH_HEAD)
if [[ $(git rev-parse HEAD) != "$main" ]]; then
  echo "::error::main changed during verification. Rerun on the latest main."
  exit 1
fi
git diff --exit-code --quiet HEAD -- . ":(exclude)$formula"
git diff --cached --exit-code --quiet
if ! grep -Fxq "  version \"${TAG#v}\"" "$formula"; then
  echo "::error::Formula version does not match the verified tag."
  exit 1
fi
remote=$(git ls-remote --refs origin "$ref")
if [[ -n "$remote" ]]; then
  git fetch --no-tags origin "$ref"
  # A repeated timer must never overwrite a maintainer's changes or recommend
  # a branch containing unrelated edits.
  base=$(git merge-base "$main" FETCH_HEAD)
  if ! git diff --quiet "$base" FETCH_HEAD -- . ":(exclude)$formula" ||
     ! git diff --quiet FETCH_HEAD -- "$formula"; then
    echo "::error::Existing update branch differs. Inspect it before retrying."
    exit 1
  fi
else
  git add -- "$formula"
  git -c user.name="github-actions[bot]" \
    -c user.email="41898282+github-actions[bot]@users.noreply.github.com" \
    commit -m "reliquary-tc ${TAG}: bump formula" -- "$formula"
  git push origin "HEAD:$ref"
fi

printf '### Reliquary-TC %s\n\n[Review the formula and open a pull request](%s)\n' \
  "$TAG" "$url" >> "$GITHUB_STEP_SUMMARY"
echo "::notice::Review the formula update at $url"
