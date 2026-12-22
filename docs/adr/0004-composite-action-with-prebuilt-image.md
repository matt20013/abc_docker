# 0004. Publish a composite action that pulls a prebuilt image

- **Status:** Accepted, recorded retrospectively
- **Decided:** February 2026
- **Reasoning:** Documented ([#33](https://github.com/matt20013/abc_docker/pull/33), [#53](https://github.com/matt20013/abc_docker/pull/53))

## Context

The engine first became an action that built its Dockerfile on every run. That repeated a slow build, including compiling abcMIDI, in every user's workflow.

## Decision

Build the image once and publish it to GHCR. `action.yml` is a composite action that pulls the image, runs it with the workspace mounted, and then commits the output. It also mounts the action's own `scripts/` folder over `/scripts` in the container, so script changes do not need a new image.

## Consequences

- Workflows start faster, and composite steps allow the auto-commit to run outside the container.
- One run combines two versions: scripts from the action's git ref, and tools from the image tag. They must stay compatible.
- The image's own entrypoint and the action both start `action_entrypoint.py`. Running another command by hand needs `--entrypoint`.
- The image is also pushed to Docker Hub as `matt20013/abc-docker` by a separate workflow, so there are two registries and two image names to maintain. The action uses only GHCR.
