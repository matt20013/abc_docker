# 0005. Release with release-please and version-matched images

- **Status:** Accepted, recorded retrospectively. Floating tags do not work yet.
- **Decided:** February 2026
- **Reasoning:** Documented ([#26](https://github.com/matt20013/abc_docker/pull/26), [#35](https://github.com/matt20013/abc_docker/pull/35), [#39](https://github.com/matt20013/abc_docker/pull/39), [#42](https://github.com/matt20013/abc_docker/pull/42))

## Context

Tunebooks need to pin an engine version and get the same tools each time. Releases should not need manual tagging. GitHub also does not start workflows from events created with the default `GITHUB_TOKEN`, so a release made by release-please cannot trigger a separate publishing workflow.

## Decision

- Conventional Commits on `master` drive release-please, which keeps a release pull request open. Merging it creates the release.
- The versioned image is built in the same workflow run as the release, which avoids the `GITHUB_TOKEN` limit.
- The action pulls the image tagged with its own ref (`github.action_ref`).
- Each release moves the floating git tags, such as `v1` and `v1.4`.

## Consequences

- Pinning a full version such as `@v1.4.0` gives matching scripts and tools.
- **`@v1` and `@v1.4` fail.** The release publishes images tagged `1` and `1.4`, without the `v`, so the image the action asks for does not exist. Publishing extra `v`-prefixed image tags would fix it.
- Commits to `master` must use `feat:` or `fix:` to produce a release.
- The `release` trigger in `dockerhub.yml` is affected by the same `GITHUB_TOKEN` limit, so Docker Hub probably receives only `latest`.
- The `VERSION` file still says `0.0.0` and is not used.
