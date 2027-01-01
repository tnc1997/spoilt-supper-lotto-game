# Contributing

Thanks for contributing to Spoilt Supper. This document explains how commit
messages and string literals are written and how a change on `main` becomes a
tagged release and is deployed.

See [`README.md`](README.md) first for the project overview and how to run
and deploy the app, and [`SPECIFICATION.md`](SPECIFICATION.md) for the design
decisions already made.

## Contents

- [Commit Messages](#commit-messages)
- [String Literals](#string-literals)
- [Releasing](#releasing)

## Commit Messages

Commit messages follow [Conventional Commits](https://www.conventionalcommits.org),
as the changelog and version numbers are generated from them. Mark a breaking
change with `!` in the squash commit's title (e.g. `feat(app)!: …`); for a
pull request with a single commit, GitHub takes that title from the commit
rather than the pull request. A `BREAKING CHANGE:` footer in any of a
branch's commits also counts, as the squash commit's message keeps them, so
only use one for a change that's breaking on `main`.

## String Literals

Never split a string literal across lines, even if the line runs over 80
characters, whether into adjacent literals or with `+`. A split string can't be
found by searching for the whole text, e.g. a message copied from a terminal or
a test's name. `dart format` may move a long string onto its own line, e.g.
after an opening parenthesis or a named argument's colon, which is fine.

## Releasing

To release a version, run the [Release workflow](.github/workflows/release.yml)
from the **Actions** tab on `main`. Its `bump` input is `auto` by default,
which works out the next version from the
[Conventional Commits](https://www.conventionalcommits.org) since the last
release; choose `major`, `minor` or `patch` to override it. Before 1.0.0, a
breaking change bumps the minor version rather than the major.

The workflow updates [`CHANGELOG.md`](CHANGELOG.md) and the version in
`app/pubspec.yaml`, commits and tags the release, creates a GitHub release
with that version's changes as its notes, and runs the
[Deploy workflow](.github/workflows/deploy.yml) on the release's tag to
deploy it to GitHub Pages. Deploy also builds the signed
[Android app bundle and APKs](app/README.md#download-the-android-builds-from-a-release) and
the [Linux](app/README.md#download-the-linux-build-from-a-release) and
[Windows](app/README.md#download-the-windows-build-from-a-release) archives,
a Linux `.deb` package and the Windows setup program, in separate jobs.
Release doesn't wait for Deploy, so check Deploy's run to see
which jobs succeeded; if one failed, fix the cause and run Deploy from the
**Actions** tab on the release's tag.

To redeploy, e.g. after changing the custom domain, or to roll back to an
earlier version, run the Deploy workflow from the **Actions** tab and choose
the release's tag (e.g. `v0.1.0`) under **Use workflow from**. Only release
tags can be deployed: the `github-pages` environment allows deployments only
from tags matching `v*`, and Deploy fails on any other ref, so a run on
`main` or another branch is refused.

The build number is derived from the version as
`major * 10000 + minor * 100 + patch`, e.g. `0.5.1+501`, so each release has
a higher build number than the last. This means the minor and patch versions
can't go over 99.

### Naming release files

Name each file attached to a GitHub release as
`spoilt-supper-<version>-<platform>[-<architecture>].<extension>`, so that a
downloaded file says what it is. The
[Build workflow](.github/workflows/build.yml)'s artifacts, and the files inside
them, follow the same names:

- `<version>` is the release's version without the `v` prefix, e.g. `0.4.0`,
  or for Build, the version in `app/pubspec.yaml` without the build number.
- `<platform>` is `android`, `ios`, `linux`, `macos`, `web` or `windows`. Only
  Build has a `web` artifact, a folder without an extension, as releases deploy
  the web app to GitHub Pages instead.
- `<architecture>` uses the platform's own name for it: `arm64-v8a`,
  `armeabi-v7a` or `x86_64` on Android, `x86_64` on Linux and `x64` on Windows.
  Include it in the name of any file built for one processor type, even if it's
  the only one, so that players can tell what it runs on. Leave it out of files
  that aren't, e.g. the `.aab`.
- `<extension>` is that of the package format, e.g. `.aab` or `.apk`.

For example, `spoilt-supper-0.4.0-android-arm64-v8a.apk` and
`spoilt-supper-0.4.0-android.aab`.
