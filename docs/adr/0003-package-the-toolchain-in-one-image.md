# 0003. Package the toolchain in one Docker image

- **Status:** Accepted, recorded retrospectively
- **Decided:** July 2020; base image and abcMIDI source changed February 2026
- **Reasoning:** Documented for the 2026 changes ([#16](https://github.com/matt20013/abc_docker/pull/16), [#20](https://github.com/matt20013/abc_docker/pull/20)); otherwise inferred

## Context

Making PDFs and MP3s from ABC takes about eight command-line tools in several languages, plus a music font and a soundfont. Results depend on their versions. For example, the Petaluma font needs an abcm2ps that supports `%%musicfont`, which Ubuntu 18.04 did not provide.

## Decision

Put everything in one image based on Ubuntu 22.04. Most tools come from apt. abcMIDI is built from the latest source on GitHub, to get recent features and fixes. The Petaluma font and the Upright Piano KW soundfont are committed under `dependencies/`.

## Consequences

- Users need only Docker, and output looks and sounds the same everywhere.
- The image is large, and the 57 MB soundfont makes the repository slow to clone.
- abcMIDI is not pinned to a commit, so rebuilding the same `abc_docker` version can give a different abc2midi.
- `default.fmt` asks for MarkerFelt-Wide as the title font, but the image does not include it.
