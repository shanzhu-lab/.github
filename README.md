# .github

[![CI](https://github.com/shanzhu-lab/.github/actions/workflows/ci.yml/badge.svg)](https://github.com/shanzhu-lab/.github/actions/workflows/ci.yml)

`.github` is the CI that every repository of [shanzhu-lab](https://github.com/shanzhu-lab) shares. Each repository runs its hooks and its flake checks through these workflows, so they run the same way everywhere, from the tools of the repository's own dev shell. It is for the repositories of the organization, and anyone who builds with Nix and prek may copy it.

## Contents

- **`actions/setup`**: installs Nix and restores the Nix store of earlier runs.
- **`checks.yml`**: runs `nix develop -c prek run --all-files` and `nix flake check`, and in a data repository builds the dataset a second time, which fails when the two builds differ.
- **`release.yml`**: on a tag `v<major>.<minor>.<patch>`, builds `result/`, attaches it to the release as `<repository>-<tag>.tar.gz` with its SHA-256.

## Usage

A repository calls the workflows from its `.github/workflows/ci.yml`, pinned to a commit of this repository:

```yaml
name: CI
on:
  push:
    branches: [main]
  pull_request:
  workflow_dispatch:
permissions:
  contents: read
jobs:
  checks:
    uses: shanzhu-lab/.github/.github/workflows/checks.yml@<commit>
    with:
      dataset: true
```

and from its `.github/workflows/release.yml`:

```yaml
name: Release
on:
  push:
    tags: ["v*.*.*"]
permissions: {}
jobs:
  release:
    uses: shanzhu-lab/.github/.github/workflows/release.yml@<commit>
    permissions:
      contents: write
```

The workflows name the action as `$/actions/setup`, which resolves to this repository at the commit the caller pinned, so a caller always runs the action and the workflows of one commit.

## Development

```sh
nix develop            # the dev shell, or `direnv allow` once
nix flake check        # the checks of the flake
nix fmt                # format every file
prek install           # run the hooks before every commit
prek run --all-files   # run them by hand
```

## License

The code is under [MIT](LICENSE-MIT) or [Apache-2.0](LICENSE-APACHE), at your option. [`REUSE.toml`](REUSE.toml) states the license of every file.
