# 0001. Separate the engine, site template and editor

- **Status:** Accepted, recorded retrospectively
- **Decided:** February 2026
- **Scope:** All three repositories
- **Reasoning:** Inferred

## Context

Publishing a tunebook takes three things: tools that compile ABC, a website, and a comfortable way to edit. They change at different rates and run in different places. The compiler also existed first, from July 2020, and is useful without the others.

## Decision

Keep three repositories. `abc_docker` compiles, `abc-tunebook-template` is copied to make a site, and `abc-tunebook-editor-template` is a deployed app. They connect only through the files in a tunebook repository and a versioned action reference.

## Consequences

- Each part can be used alone. The editor works on any repository with `.abc` files.
- A tunebook repository stays small, with no compiler code in it.
- Existing tunebooks do not receive template or engine updates automatically. Their owners must change the version or copy the changes.
- Shared conventions, such as `abcs/repertoire.abc`, are repeated in each repository with nothing to enforce them.
- abcjs versions have already drifted: 6.2.2 on the site and 6.6.2 in the editor.
