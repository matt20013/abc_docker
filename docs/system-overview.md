# System overview

How the three ABC Tune Book repositories fit together. Terms in *italics* are defined in the [glossary](glossary.md). Decisions are recorded in [adr/](adr/README.md).

_Written December 2026 from `abc_docker` v1.4.0 and the February 2026 `main` branches of the other two repositories._

## The repositories

| Repository | What it is | Main technology | Runs on |
| --- | --- | --- | --- |
| [`abc_docker`](https://github.com/matt20013/abc_docker) | The *engine*. Turns `.abc` files into PDFs, MP3s, MIDI and CSVs. Published as a Docker image and as a GitHub Action. | Bash, Python, Tcl, abcm2ps, abcMIDI | GitHub Actions, or any machine with Docker |
| [`abc-tunebook-template`](https://github.com/matt20013/abc-tunebook-template) | The *site template*. A GitHub template repository that a musician copies to get a *tunebook* with its own website. | Static HTML, abcjs, one Python script | GitHub Actions and GitHub Pages |
| [`abc-tunebook-editor-template`](https://github.com/matt20013/abc-tunebook-editor-template) | The *editor*. A web app for editing any `.abc` file in a GitHub repository, with live notation and playback. | Next.js, NextAuth, Octokit, abcjs | Vercel |

## How they connect

```mermaid
flowchart LR
    M([Musician])
    subgraph Vercel
        E[Editor<br/>abc-tunebook-editor-template]
    end
    subgraph TB[Tunebook repo, copied from abc-tunebook-template]
        A[abcs/*.abc]
        W[deploy-site.yml]
        P[public/ pdfs, mp3s, index.html]
    end
    subgraph Engine[abc_docker]
        ACT[action.yml + scripts]
        IMG[(GHCR image)]
    end
    S[GitHub Pages site]
    M -->|edits| E
    E -->|commits via GitHub API| A
    M -->|or pushes with git| A
    A -->|push to main| W
    W -->|uses| ACT
    ACT -->|pulls and runs| IMG
    ACT -->|commits media| P
    W -->|deploys public/| S
```

The repositories share no code. They meet at two points:

- **The tunebook repository.** The editor writes `.abc` files and the build reads them. The convention is an `abcs/` folder with `repertoire.abc` as the default file.
- **The action reference.** A tunebook names an engine version, such as `matt20013/abc_docker@v1.4.0`.

## What happens when a tune is saved

1. The editor commits the file to the repository's default branch.
2. The push to `main` starts `deploy-site.yml` in the tunebook repository.
3. The action pulls the image whose tag equals its own ref, then runs `scripts/action_entrypoint.py` in it.
4. For each selected file, the engine makes a PDF, one MP3 per tune, and a CSV of tune metadata.
5. The action commits the results with `[skip ci]`, so the commit does not start another build.
6. The workflow copies `repertoire.abc` into `public/`, writes directory index pages, and deploys `public/` to GitHub Pages.

## Inside the engine

| Output | Pipeline | Script |
| --- | --- | --- |
| PDF | `.abc` → abcm2ps → `_raw.ps` → abcmaddidx.tcl (adds the tune index) → `.ps` → ps2pdf → `.pdf` | `create_pdf.sh` |
| MP3 | `.abc` → abc2midi → `.mid` → TiMidity++ → `.raw.wav` → SoX (trims silence) → `.wav` → LAME at 64 kbps → `.mp3` | `generate_mp3.py` |
| CSV | Information fields such as `T:` and `K:` → one row per tune | `generate_csv.py` |
| EPS | `.jpg` → ImageMagick → `.eps`, for images embedded in ABC | `convert_jpg_to_eps.sh` |

Page layout comes from the first *format file* found: `<name>.fmt` beside the ABC file, then `default.fmt` in the ABC folder, then the engine's own `default.fmt`.

`generate_tunebook.sh`, `makesets.py`, `abcmaddidx2.tcl` and `action_entrypoint.sh` are not used by the action. The first two contain hard-coded file names from other tunebooks, and the last was replaced by the Python entrypoint in v1.4.0.

## Known gaps

Found while writing this document. "Tested" means the behaviour was reproduced; "read" means it follows from the code.

| Gap | Effect | Basis |
| --- | --- | --- |
| No `v1` image exists on GHCR. Images are tagged `1` and `v1.4.0`, but the action pulls its own ref. | `uses: matt20013/abc_docker@v1` cannot pull its image. The editor repository's `build-media.yml` uses `@v1`. The same applies to `@v1.4`. | Tested: registry returns 404 for `v1` |
| Changed-file detection needs git history, and `actions/checkout` fetches one commit by default. | Every file is rebuilt unless the workflow sets `fetch-depth: 0`. | Tested |
| The image's entrypoint ignores its arguments. | `docker run <image> <command>` runs the entrypoint, not the command. `integration-test.yml` calls the image this way, so it does not test the scripts it names. | Tested |
| `generate_mp3.py` stops at the first tune that fails, and `skip_errors` defaults to true. | One bad tune silently loses the MP3s for every tune after it, and the job still passes. | Read |
| `generate_mp3.py` splits commands on spaces and needs a `T:` field. | File paths containing spaces and untitled tunes fail. | Read |
| `generate_csv.py` and `generate_mp3.py` reject information fields before the first `X:`. | A *file header* crashes both scripts. | Tested for CSV; MP3 uses the same parsing |
| The CSV keeps only the last value of a repeated field, and cuts values at a second colon. | Alternative titles replace the main title. `T: Set: The Reel` becomes `Set`. | Tested |
| The site page shows only the first tune, and the workflow compiles only `repertoire.abc`. | Other tunes appear in the PDF and MP3 list only. Other `.abc` files are not built. | Tested (page); read (workflow) |
| The editor passes the user's GitHub token to the browser. | See [the editor's ADR 0002](https://github.com/matt20013/abc-tunebook-editor-template/blob/main/docs/adr/0002-github-oauth-with-repo-scope.md). | Read |
| None of the repositories has a licence file. | Others have no stated right to reuse the templates. | Read |
