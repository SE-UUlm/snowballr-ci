This repository provides GitHub Actions and reusable workflows for continuous integration (CI) and continuous deployment
(CD) specifically tailored for the SnowballR project.

On this page, we present an overview of the available actions and workflows, along with instructions on how to use them
in your own repositories.

## Workflows

The following workflows are available in this repository:

- [Docker Build and Publish](#docker-build-and-publish): Builds and publishes a Docker Image to the GitHub Container
  Registry.
- [Release](#release): Creates a new release on GitHub and optionally merges the current branch into a target branch.

### Docker Build and Publish

This reusable workflow builds and publishes a Docker Image to the GitHub Container Registry.

Usage:

```yaml
name: Docker

on:
    push:
        branches: ["develop"]
        tags: ["v*.*.*"]
    pull_request:

jobs:
    build-and-publish-docker-image:
        name: Build and Publish Docker Image
        uses: SE-UUlm/snowballr-ci/.github/workflows/docker.yml@v1
        permissions:
            contents: read
            packages: write
            attestations: write
            id-token: write
        with:
            default-branch: develop
```

This workflow expects a `Dockerfile` in the root of the repository.

Arguments:

| Argument         | Description                                                                           | Required |       Default       |
| ---------------- | ------------------------------------------------------------------------------------- | :------: | :-----------------: |
| `default-branch` | The default development branch on which the latest image is tagged with `latest-dev`. |   Yes    |          -          |
| `registry`       | The container registry to which the image is pushed.                                  |    No    |       ghcr.io       |
| `image-name`     | The name of the Docker image.                                                         |    No    | `github.repository` |
| `docker-context` | The Docker build context.                                                             |    No    |          .          |
| `docker-file`    | The path to the Dockerfile.                                                           |    No    |     Dockerfile      |

### Release

This reusable workflow creates a new release on GitHub and optionally merges the current branch into a target branch.

Usage:

```yaml
name: Release

on:
    push:
        tags: ["v*.*.*"]

jobs:
    release:
        name: Release Current Version
        uses: SE-UUlm/snowballr-ci/.github/workflows/release.yml@v1
        needs: build
        permissions:
            contents: write
        with:
            artifact-name: release-artifact-jar
            asset-path: release-artifact-*.jar
            target-branch: main

# Alternatively, if artifact contains multiple files:
        with:
            artifact-name: release-artifact
            asset-path: release-artifact.zip
            zip-assets: true
            target-branch: main
```

This reusable workflow expects a `CHANGELOG.md` in the root of the repository, which is used to create the release. Also,
the workflow has to be triggered on a tag push, because the tag is used to check which version is released.

Arguments:

| Argument        | Description                                                                             | Required |     Default      |
| --------------- | --------------------------------------------------------------------------------------- | :------: | :--------------: |
| `artifact-name` | The name of the artifact containing the release files.                                  |    No    | `<empty-string>` |
| `asset-path`    | The path to the release assets.                                                         |    No    | `<empty-string>` |
| `zip-assets`    | Whether the assets of the artifacts should be zipped before adding them to the release. |    No    |      false       |
| `target-branch` | The branch into which the current branch should be merged after creating the release.   |    No    | `<empty-string>` |

If `artifact-name` and `asset-path` are provided, the specified artifact is downloaded and its assets attached to the
release. If `zip-assets` is set to `true`, the assets are zipped into a single file before attaching them to the
release. In this case, the `asset-path` refers to the name of the zip file. If `target-branch` is provided, the current
branch is merged into the specified target branch after creating the release.
Otherwise, no merge is performed.

## Actions

The following actions are available in this repository:

- [Ensure Linear Git History](#ensure-linear-git-history): Ensures that the git history of a branch is linear.
- [Ensure Conventional Commits](#ensure-conventional-commits): Ensures that all commits since a target branch follow
  the Conventional Commits specification.
- [Ensure Conventional Branches](#ensure-conventional-branches): Ensures that a branch name follows the form
  `<type>/<issue-number>-<slug>`.
- [Markdown Lint](#markdown-lint): Lints Markdown files for style and formatting issues.
- [Wiki Publish](#wiki-publish): Publishes the wiki directory to the GitHub Wiki.
- [Teamscale Upload](#teamscale-upload): Uploads code coverage reports to Teamscale.

### Ensure Linear Git History

This action checks whether the git history is linear, meaning that it's rebased onto a target branch (e.g., default)
and there are no merge commits in its history. This is important for maintaining a clean and understandable git history.

Usage:

```yaml
ensure-linear-history:
    name: Ensure Linear Git History
    runs-on: ubuntu-latest
    steps:
        - name: Checkout repository
          uses: actions/checkout@v7
          with:
              fetch-depth: 0
              ref: ${{ github.head_ref }}

        - name: Run Check
          uses: SE-UUlm/snowballr-ci/src/ensure-linear-history@v1
          with:
              target-branch: develop
```

Arguments:

| Argument        | Description                                                 | Required | Default |
| --------------- | ----------------------------------------------------------- | :------: | :-----: |
| `target-branch` | The branch onto which the current branch should be rebased. |   Yes    |    -    |

### Ensure Conventional Commits

This action checks that every commit reachable from the current branch but not from a target branch follows the
[Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/) specification, i.e., each commit subject has
the form `<type>[(scope)][!]: <description>`. Merge commits are excluded from the check.

Usage:

```yaml
ensure-conventional-commits:
    name: Ensure Conventional Commits
    runs-on: ubuntu-latest
    steps:
        - name: Checkout repository
          uses: actions/checkout@v7
          with:
              fetch-depth: 0
              ref: ${{ github.head_ref }}

        - name: Run Check
          uses: SE-UUlm/snowballr-ci/src/ensure-conventional-commits@v1
          with:
              target-branch: develop
```

Arguments:

| Argument        | Description                                                                            | Required |                            Default                             |
| --------------- | -------------------------------------------------------------------------------------- | :------: | :------------------------------------------------------------: |
| `target-branch` | The branch that the current branch is based on; commits since this branch are checked. |   Yes    |                               -                                |
| `types`         | A comma-separated list of allowed Conventional Commits types.                          |    No    | `build,chore,ci,docs,feat,fix,perf,refactor,revert,style,test` |

### Ensure Conventional Branches

This action checks that a branch name follows the form `<type>/<issue-number>-<slug>`, e.g. `feat/1-add-login-page`,
where `<type>` is one of the allowed Conventional Commits types. Branches matching an `ignore-branches` glob pattern
(e.g., release or Dependabot branches) are skipped.

Usage:

```yaml
ensure-conventional-branches:
    name: Ensure Conventional Branches
    runs-on: ubuntu-latest
    steps:
        - name: Checkout repository
          uses: actions/checkout@v7

        - name: Run Check
          uses: SE-UUlm/snowballr-ci/src/ensure-conventional-branches@v1
          with:
              branch-name: ${{ github.head_ref }}
```

Arguments:

| Argument          | Description                                                                         | Required |                            Default                             |
| ----------------- | ----------------------------------------------------------------------------------- | :------: | :------------------------------------------------------------: |
| `branch-name`     | The branch name to check.                                                           |   Yes    |                               -                                |
| `types`           | A comma-separated list of allowed Conventional Commits types.                       |    No    | `build,chore,ci,docs,feat,fix,perf,refactor,revert,style,test` |
| `ignore-branches` | A comma-separated list of glob patterns; branches matching any of them are skipped. |    No    |                   `releases/*,dependabot/*`                    |

### Markdown Lint

This action lints the Markdown files in the wiki and other files, e.g., the README.md and CHANGELOG.md for style and
formatting issues. It helps maintain a consistent and professional appearance for the documentation.

Usage:

```yaml
lint-md:
    name: Linting Markdown
    runs-on: ubuntu-latest
    steps:
        - name: Checkout repository
          uses: actions/checkout@v7

        - name: Lint Markdown
          uses: SE-UUlm/snowballr-ci/src/lint-md@v1
          with:
              source-branch: develop
              markdownlint-config-path: markdownlint.json
              ignore-links: "https://dl.acm.org/doi/*"
              ignore-paths: "src"
```

All `*.md` files in the repository are linted recursively, except the top-level `CHANGELOG.md` (linted with
[hallmark](https://github.com/vweevers/hallmark) instead) and files in hidden directories such as `.github/`.
Generated directories that exist at lint time (e.g. `node_modules/` or test reports) are linted as well. To exclude
files or directories from linting, list them in a
[`.markdownlintignore`](https://github.com/igorshubovych/markdownlint-cli#ignoring-files) file in the repository root.
`ignore-paths` only applies to the broken-link check.

By default, `.github/markdownlint.json` is used. You can override the
config file path via `markdownlint-config-path`. For more information, refer to the
[Markdownlint documentation](https://github.com/DavidAnson/markdownlint#optionsconfig).

Arguments:

| Argument                   | Description                                                                                           | Required |           Default           |
| -------------------------- | ----------------------------------------------------------------------------------------------------- | :------: | :-------------------------: |
| `node-version`             | The Node version that is used to execute scripts.                                                     |    No    |             24              |
| `source-branch`            | The source branch in the URLs of the wiki.                                                            |   Yes    |              -              |
| `markdownlint-config-path` | Path to the markdownlint config file.                                                                 |    No    | `.github/markdownlint.json` |
| `ignore-links`             | A comma-separated list of links which shall be ignored when checking for broken links.                |    No    |      `<empty-string>`       |
| `ignore-paths`             | A comma-separated list of directories or files which shall be ignored when checking for broken links. |    No    |      `<empty-string>`       |
| `throttle`                 | Milliseconds to wait between two requests to the same host when checking links.                       |    No    |            `100`            |

For `ignore-links`, `ignore-paths`, and `throttle`, refer to the
[Markup Link Checker (MLC) documentation](https://github.com/marketplace/actions/markup-link-checker-mlc#ci-pipeline).

Hosts such as github.com sometimes reject a burst of link checks (e.g., with `429` or `503`). To avoid such flaky
failures, requests to the same host are throttled by default. Increase `throttle` if this still happens.

Links to files on GitHub (`https://github.com/<owner>/<repo>/blob/<ref>/<path>`) in the `README.md` and the `wiki`
directory are checked via `https://raw.githubusercontent.com/<owner>/<repo>/<ref>/<path>`, because github.com
intermittently rejects requests from GitHub Actions runners to its file pages. This only affects the check, not the
files in your repository. Therefore, always link folders via `/tree/` instead of `/blob/`.

### Wiki Publish

This action publishes the wiki directory to the GitHub Wiki. It automates the process of pushing updates to the wiki,
ensuring that the documentation is always up-to-date. It is recommended to use this action in combination with the
[Markdown Lint](#markdown-lint) action to ensure that the wiki content is properly formatted before publishing.

Usage:

```yaml
publish-wiki:
    name: Publish Wiki
    if: github.ref_name == 'main' && github.ref_type == 'branch' # Only publish from main branch
    runs-on: ubuntu-latest
    needs: lint-md
    permissions:
        contents: write # Required to push to the wiki repository
    steps:
        - name: Checkout repository
          uses: actions/checkout@v7

        - name: Publish Wiki
          uses: SE-UUlm/snowballr-ci/src/wiki-publish@v1
```

This action expects a `wiki` directory in the root of the repository containing the markdown files to be published to
the GitHub Wiki.

Several wikis can share one footer: keep the footer in one repository and set `footer-repository` in the others. The
action then fetches the footer via the GitHub API and publishes it as `wiki/_Footer.md`, replacing the wiki's own
footer if there is one:

```yaml
- name: Publish Wiki
  uses: SE-UUlm/snowballr-ci/src/wiki-publish@v1
  with:
      footer-repository: SE-UUlm/snowballr
```

The footer is fetched only when the wiki is published, so a change to the shared footer shows up in the other wikis
with their next publish. To publish it right away, run their wiki workflows manually (`workflow_dispatch`).

Arguments:

| Argument            | Description                                                                        | Required |      Default      |
| ------------------- | ---------------------------------------------------------------------------------- | :------: | :---------------: |
| `footer-repository` | The repository (`<owner>/<repo>`) to fetch the footer from. If empty, no fetching. |    No    |       `""`        |
| `footer-path`       | The path of the footer in the footer repository.                                   |    No    | `wiki/_Footer.md` |
| `footer-ref`        | The branch, tag or commit to fetch the footer from. If empty, the default branch.  |    No    |       `""`        |

### Teamscale Upload

This action uploads code coverage reports to Teamscale, a code quality and coverage analysis tool. It helps in
monitoring and improving the code quality by providing insights into code coverage metrics.

The action is designed to have sensible defaults for SnowballR projects, but it can be customized using the provided
arguments.

Usage:

```yaml
teamscale-upload:
    name: Teamscale Upload
    runs-on: ubuntu-latest
    needs: coverage-report
    steps:
        - name: Checkout repository
          uses: actions/checkout@v7

        - name: Download coverage report
          uses: actions/download-artifact@v6
          with:
              name: coverage-report
              path: .

        - name: Teamscale Upload
          uses: SE-UUlm/snowballr-ci/src/teamscale-upload@v1
          with:
              project: <project-id>
              access-key: ${{ secrets.TEAMSCALE_ACCESS_KEY }}
              format: <format>
              files: coverage-report.xml
```

In the example above, we assume that there is a previous job named `coverage-report` that generates the coverage report
and uploads it as an artifact named `coverage-report`.

Arguments:

| Argument     | Description                                                                                     | Required |                    Default                     |
| ------------ | ----------------------------------------------------------------------------------------------- | :------: | :--------------------------------------------: |
| `server`     | The URL of the Teamscale server.                                                                |    No    | <https://exia.informatik.uni-ulm.de/teamscale> |
| `project`    | The Teamscale project ID where the coverage report should be uploaded.                          |   Yes    |                       -                        |
| `user`       | The Teamscale username for authentication.                                                      |    No    |                slartibartfass2                 |
| `access-key` | The Teamscale access key for authentication. It is recommended to store this in GitHub Secrets. |   Yes    |                       -                        |
| `format`     | The format of the coverage report.                                                              |   Yes    |                       -                        |
| `files`      | The path(s) or pattern(s) of the coverage report files.                                         |   Yes    |                       -                        |

All arguments are passed to the [Teamscale Upload Action](https://github.com/cqse/teamscale-upload-action), refer to
[its documentation](https://github.com/cqse/teamscale-upload-action/blob/master/action.yml) for more details.
