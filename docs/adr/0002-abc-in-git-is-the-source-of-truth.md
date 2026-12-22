# 0002. Keep ABC text in git as the source of truth

- **Status:** Accepted, recorded retrospectively
- **Decided:** February 2026
- **Scope:** All three repositories
- **Reasoning:** Inferred

## Context

Tunes need to be stored, versioned and shared, and the PDFs and MP3s made from them need to live somewhere. ABC is plain text, so git handles it well.

## Decision

The `.abc` files in a GitHub repository are the only source of truth. Everything else is generated from them. Generated media is committed to the same repository by default (`auto_commit`), with `[skip ci]` in the message to prevent a build loop.

## Consequences

- There is no database or storage service to run, and every change to a tune has history.
- Media can be browsed and downloaded directly from the repository.
- Every rebuild adds binary files to git history, so repositories grow permanently.
- Media for a deleted or renamed tune stays in the repository, because nothing removes old output.
- Workflows need `contents: write` permission, and contributors must pull after each build commit.

## Alternatives

Setting `auto_commit: 'false'` and publishing media only as a Pages or workflow artifact avoids the growth. The site template would still work, since it deploys `public/` straight from the build.
