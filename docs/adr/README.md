# Architecture decision records

ADRs 0001 and 0002 cover the whole ABC Tune Book system. The rest cover `abc_docker`. The other repositories keep their own:

- [Site template ADRs](https://github.com/matt20013/abc-tunebook-template/tree/main/docs/adr)
- [Editor ADRs](https://github.com/matt20013/abc-tunebook-editor-template/tree/main/docs/adr)

| ADR | Decision |
| --- | --- |
| [0001](0001-separate-engine-site-and-editor.md) | Separate the engine, site template and editor |
| [0002](0002-abc-in-git-is-the-source-of-truth.md) | Keep ABC text in git as the source of truth |
| [0003](0003-package-the-toolchain-in-one-image.md) | Package the toolchain in one Docker image |
| [0004](0004-composite-action-with-prebuilt-image.md) | Publish a composite action that pulls a prebuilt image |
| [0005](0005-release-please-and-version-matched-images.md) | Release with release-please and version-matched images |
| [0006](0006-python-entrypoint-and-partial-builds.md) | Use a Python entrypoint with selectable outputs and partial builds |

## About these records

They were written in December 2026, after the decisions were made, from the code, commit history and pull requests. Each one marks whether its reasoning is **documented** (stated in a pull request or commit) or **inferred** (worked out from the result). Please correct any inferred reasoning that is wrong.

To add one, copy the headings of an existing record and use the next number. Do not rewrite an accepted record when a decision changes: add a new one and mark the old one as superseded.
