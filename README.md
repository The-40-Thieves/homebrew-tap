# homebrew-tap

[![homebrew-tap project overview](https://the40thieves.dev/og/card/homebrew-tap.svg?v=glass-1)](https://the40thieves.dev/homebrew-tap/)

Homebrew tap for The 40 Thieves tools.

[Project page](https://the40thieves.dev/homebrew-tap/) · [Getting started](#install) · [Issues](https://github.com/The-40-Thieves/homebrew-tap/issues)

## Install

```
brew install the-40-thieves/tap/agent-graph
brew install the-40-thieves/tap/alexandria-mcp
brew install the-40-thieves/tap/reliquary-tc
```

### Check or upgrade one installation

Choose the formula you installed. For agent-graph or Reliquary-TC, replace alexandria-mcp with agent-graph or reliquary-tc in each command that names the package.

```sh
brew list --versions alexandria-mcp
brew update
brew upgrade the-40-thieves/tap/alexandria-mcp
brew list --versions alexandria-mcp
```

## Formulae

- `agent-graph`: turns transcripts from Claude Code, Codex, Cursor and other
  coding agents into one queryable graph; installs the `agent-graph` CLI and the
  `agent-graph-mcp` server from the prebuilt archives on each GitHub release
  (macOS arm64, and x64 from the release after v0.1.0; Linux arm64/x64). Homepage:
  https://github.com/The-40-Thieves/agent-graph
- `alexandria-mcp`: MCP server for natural-language search, full-text reading,
  and cited answers across 152 public research libraries (papers, books, law,
  government records, security advisories, news, and developer docs). Wraps
  the `@the-40-thieves/alexandria-mcp` npm package. Homepage:
  https://github.com/The-40-Thieves/alexandria-mcp
- `reliquary-tc`: model-agnostic, agent-ready MCP server for Obsidian vaults
  with RBAC, SLSA provenance, and native search. Installs the prebuilt Bun
  standalone binary published on each GitHub release (macOS arm64/x64, Linux
  arm64/x64). Homepage: https://github.com/The-40-Thieves/reliquary-tc

## Assets

`assets/alexandria-logo-400.png` is a 400x400 logo used in third-party
directory submissions (for example the Cline MCP Marketplace).

## Status

This tap has not yet been audited on macOS. Homebrew is not installed on the
Linux host that authored this formula, so `brew audit --new --formula
Formula/alexandria-mcp.rb` still needs to run on a Mac before this tap is
considered fully verified. The formula was written against the documented
`std_npm_args` / `libexec` pattern for npm-based formulae and the tarball
sha256 was computed directly from the published npm package.

`reliquary-tc.rb` has the same gap — no `brew` on the authoring host, so
`brew audit`/`brew install --formula`/`brew test` for it still need to run on
a Mac (or a Linux box with Homebrew) before it is fully verified. Its four
`sha256` values were independently computed (`shasum -a 256`) from the
downloaded `v1.28.4` release assets and cross-checked against that release's
`SHASUMS256.txt` and GitHub's own per-asset `digest` field; the linux-arm64
binary was executed directly (`--version` printed `1.28.4`) as evidence the
asset matches what the formula installs.

## Reviewing formula updates

Every six hours, the [formula workflow](https://github.com/The-40-Thieves/homebrew-tap/actions/workflows/bump-reliquary-tc.yml)
checks the latest stable Reliquary-TC release. If the version matches, it stops.
Otherwise it downloads all four binaries and verifies their SHA-256 digests against
the release checksums before updating the formula.

1. Open the workflow run summary and follow **Review the formula and open a pull request**.
2. Check the version and four digests in `Formula/reliquary-tc.rb`. Open the PR
   against `main` or continue with the existing PR for that version.
3. Wait for `license/cla` and the other checks to pass before merging.

GitHub signs the bot commit using the workflow token. The workflow checks
that signature and the exact formula change before linking to a branch such as
`codex/reliquary-tc-v2.0.1`. Later runs reuse the branch only while its parent
is still the current main and the signed formula change matches. A mismatch
or missing signature stops the run for review.
If the API call failed after branch creation, retry on the same main commit.
The workflow never force-pushes. Inspect stale or edited branches manually.
To retry, select **Run workflow** on `main`. Leave the tag blank for the latest
stable release or supply a stable tag such as `v2.0.1`.
