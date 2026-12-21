#!/usr/bin/env bash
# Run after the workflow has verified the release assets and updated the formula.
# FORMULA_NAME, FORMULA_LABEL and VERIFIED_ASSETS name the formula; the defaults
# are Reliquary-TC's.
set -euo pipefail

: "${GITHUB_STEP_SUMMARY:?missing step summary}"
: "${GITHUB_REPOSITORY:?missing repository}"
: "${GITHUB_SERVER_URL:?missing server URL}"
if [[ ! ${TAG:-} =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "::error::Expected a stable release tag such as v2.0.1"
  exit 1
fi

name=${FORMULA_NAME:-reliquary-tc}
label=${FORMULA_LABEL:-Reliquary-TC}
assets=${VERIFIED_ASSETS:-all four release assets}
formula=Formula/${name}.rb
branch="codex/${name}-${TAG}"
file=$formula
title="${name} ${TAG}: bump formula"
body="Verified ${assets} in Actions run ${GITHUB_RUN_ID}."
git diff --exit-code --quiet HEAD -- . ":(exclude)$formula"
git diff --cached --exit-code --quiet
if ! grep -Fxq "  version \"${TAG#v}\"" "$formula"; then
  echo "::error::Formula version does not match the verified tag."
  exit 1
fi
if git diff --quiet HEAD -- "$file"; then
  echo "Formula unchanged."
  exit 0
fi

# Only HEAD on current main can be the parent. Create the branch without moving
# an existing ref. A failed mutation leaves an empty branch safe to retry.
api="repos/$GITHUB_REPOSITORY"
ref="refs/heads/$branch"
main=$(git rev-parse HEAD)
if [[ $(gh api "$api/git/ref/heads/main" --jq .object.sha) != "$main" ]]; then
  echo "::error::main changed. Rerun from the latest main."
  exit 1
fi
remote=$(git ls-remote --refs origin "$ref")
tip=${remote%%[[:space:]]*}
if [[ -z "$tip" ]]; then
  tip=$(gh api --method POST "$api/git/refs" -f ref="$ref" -f sha="$main" --jq .object.sha)
  [[ "$tip" == "$main" ]]
fi
if [[ "$tip" == "$main" ]]; then
  # GitHub supplies the author and signature from the Actions token. Refuse
  # concurrent changes via expectedHeadOid, even between the read and write.
  # shellcheck disable=SC2016 # $input is a GraphQL variable.
  query='mutation($input: CreateCommitOnBranchInput!) {
    createCommitOnBranch(input: $input) { commit { oid } }
  }'
  # FileAddition.contents is a Base64String. GitHub decodes it before storage.
  tip=$(base64 -w 0 "$file" |
    jq -Rs --arg query "$query" --arg repo "$GITHUB_REPOSITORY" --arg branch "$branch" \
      --arg main "$main" --arg file "$file" --arg title "$title" --arg body "$body" '
      {query: $query, variables: {input: {
        branch: {repositoryNameWithOwner: $repo, branchName: $branch},
        expectedHeadOid: $main, message: {headline: $title, body: $body},
        fileChanges: {additions: [{path: $file, contents: .}]}
      }}}' |
    gh api graphql --input - --jq .data.createCommitOnBranch.commit.oid)
fi
[[ "$tip" =~ ^[0-9a-f]{40}$ ]]

# Apply the same checks to a new commit and a retry. Never replace a
# maintainer's edits or link to an unverified or unrelated branch.
blob=$(git hash-object --no-filters "$file")
gh api "$api/compare/$main...$tip" |
  jq -e --arg main "$main" --arg tip "$tip" --arg file "$file" --arg blob "$blob" '
    .ahead_by == 1 and (.commits | length) == 1 and
    (.commits[0] | .sha == $tip and (.parents | length) == 1 and .parents[0].sha == $main and
      .author.login == "github-actions[bot]" and .commit.verification.verified == true) and
    (.files | length) == 1 and
    (.files[0] | .filename == $file and .status == "modified" and .sha == $blob)
  ' >/dev/null || { echo "::error::Review branch is stale, differs or is unsigned. Inspect $branch."; exit 1; }
[[ $(gh api "$api/git/ref/heads/$branch" --jq .object.sha) == "$tip" ]]
[[ $(gh api "$api/git/ref/heads/main" --jq .object.sha) == "$main" ]]
url="$GITHUB_SERVER_URL/$GITHUB_REPOSITORY/compare/main...$branch?expand=1"

printf '### %s %s\n\n[Review the formula and open a pull request](%s)\n' \
  "$label" "$TAG" "$url" >> "$GITHUB_STEP_SUMMARY"
echo "::notice::Review the formula update at $url"
