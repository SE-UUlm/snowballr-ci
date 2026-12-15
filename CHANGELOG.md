# Changelog

## [1.4.0] - 2026-12-15

### Added

- Add `footer-repository`, `footer-path` and `footer-ref` parameters to `wiki-publish` action, which publish a footer
  fetched from another repository, so several wikis can share one footer
  ([#45](https://github.com/SE-UUlm/snowballr-ci/issues/45)) (Felix Schlegel)

## [1.3.2] - 2026-12-14

### Fixed

- Replace removed `devmasx/merge-branch` action in `release` workflow
  ([#42](https://github.com/SE-UUlm/snowballr-ci/issues/42)) (Felix Schlegel)

## [1.3.1] - 2026-12-01

_The `lint-md` action now lints Markdown files at every directory level, so it may report violations in files that
were never linted before. Exclude files or directories from linting via a `.markdownlintignore` file._

### Fixed

- Lint Markdown files recursively in `lint-md` action instead of only one directory deep
  ([#34](https://github.com/SE-UUlm/snowballr-ci/issues/34)) (Felix Schlegel)

## [1.3.0] - 2026-12-01

### Added

- Add `throttle` parameter to `lint-md` action, which sets the delay between link checks to the same host
  (100 ms by default) ([#35](https://github.com/SE-UUlm/snowballr-ci/issues/35)) (Felix Schlegel)

### Fixed

- Check github.com file links (`/blob/`) via raw.githubusercontent.com in `lint-md` action to prevent flaky `503`
  errors ([#38](https://github.com/SE-UUlm/snowballr-ci/issues/38)) (Felix Schlegel)

## [1.2.0] - 2026-07-17

### Added

- Add `ensure-conventional-commits` action, which checks that every commit on a pull request follows the
  [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/) specification ([#25](https://github.com/SE-UUlm/snowballr-ci/issues/25)) (Felix Schlegel)
- Add `ensure-conventional-branches` action, which checks that a branch name follows the form
  `<type>/<issue-number>-<slug>` ([#25](https://github.com/SE-UUlm/snowballr-ci/issues/25)) (Felix Schlegel)

## [1.1.0] - 2026-04-20

### Added

- Add `markdownlint-config-path` parameter to lint-md action ([#19](https://github.com/SE-UUlm/snowballr-ci/issues/19)) (Moritz Wieland)

## [1.0.0] - 2025-12-04

_:seedling: Initial release._

[1.4.0]: https://github.com/SE-UUlm/snowballr-ci/releases/tag/v1.4.0

[1.3.2]: https://github.com/SE-UUlm/snowballr-ci/releases/tag/v1.3.2

[1.3.1]: https://github.com/SE-UUlm/snowballr-ci/releases/tag/v1.3.1

[1.3.0]: https://github.com/SE-UUlm/snowballr-ci/releases/tag/v1.3.0

[1.2.0]: https://github.com/SE-UUlm/snowballr-ci/releases/tag/v1.2.0

[1.1.0]: https://github.com/SE-UUlm/snowballr-ci/releases/tag/v1.1.0

[1.0.0]: https://github.com/SE-UUlm/snowballr-ci/releases/tag/v1.0.0
