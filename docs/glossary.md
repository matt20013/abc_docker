# Glossary

Shared by all three ABC Tune Book repositories.

## This project

| Term | Meaning |
| --- | --- |
| **Action** | The GitHub Action defined by `action.yml` in `abc_docker`. It runs the engine inside a workflow. |
| **Auto-commit** | The action's last step, which commits generated media back to the repository. Controlled by the `auto_commit` input. |
| **Changed-only rebuild** | On a push, compiling only the `.abc` files that changed. Skipped when `file_name` is set. |
| **Editor** | The web app in `abc-tunebook-editor-template`. |
| **Engine** | The Docker image and scripts in `abc_docker` that compile ABC into media. |
| **Force creation** | The `force_creation` input. Keeps a PDF when abcm2ps reported an error but still produced output. |
| **Media** | The files generated from ABC: PDFs, MP3s, MIDI files and CSVs. |
| **Repertoire** | The default ABC file, `abcs/repertoire.abc`. |
| **Site template** | `abc-tunebook-template`, which is copied to start a new tunebook. |
| **Tunebook** | A collection of tunes. In this project, a GitHub repository holding `.abc` files and usually a website made from them. |

## ABC notation

ABC is a plain-text format for writing music, common in folk and traditional music. The [ABC standard](https://abcnotation.com/wiki/abc:standard) is the full reference.

| Term | Meaning |
| --- | --- |
| **File header** | Information fields before the first tune, which apply to the whole file. |
| **Information field** | A line starting with a letter and a colon, such as `T:`, that describes the tune. |
| **Set** | Several tunes played one after another. |
| **Stub** | A tune entry with a title but no key or music. |
| **Tune** | One piece of music in an ABC file, starting at an `X:` line. A file can hold many. |

The fields used most often here:

| Field | Meaning | Example |
| --- | --- | --- |
| `X:` | Reference number. Starts each tune. | `X: 1` |
| `T:` | Title. A second `T:` gives an alternative title. | `T: Template Jig` |
| `C:` | Composer | `C: Traditional` |
| `R:` | Rhythm, or type of tune | `R: Jig` |
| `M:` | Metre (time signature) | `M: 6/8` |
| `L:` | Default note length | `L: 1/8` |
| `Q:` | Tempo | `Q: 3/8=110` |
| `K:` | Key. Ends the tune's header. | `K: Gmaj` |
| `S:` | Source | |
| `N:` | Notes | |

## Tools and formats

| Term | Meaning |
| --- | --- |
| **abc2midi** | Converts ABC to MIDI. Part of abcMIDI. |
| **abcjs** | JavaScript library that draws and plays ABC in a browser. Used by the site and the editor. |
| **abcm2ps** | Converts ABC to PostScript sheet music. |
| **abcmaddidx** | Tcl script by Jean-François Moine that adds an index of tunes to abcm2ps output. |
| **EPS** | Encapsulated PostScript, the image format abcm2ps can embed. |
| **Format file (`.fmt`)** | Page layout and font settings for abcm2ps. |
| **LAME** | Encodes WAV audio as MP3. |
| **MIDI** | Performance data (which notes, when), not recorded sound. |
| **Petaluma** | The handwritten-style music font used in the PDFs. |
| **PostScript (`.ps`)** | Page description format, converted to PDF by `ps2pdf`. |
| **Soundfont (`.sf2`)** | Instrument samples used to turn MIDI into audio. This project ships an upright piano. |
| **SoX** | Audio tool, used here to trim silence. |
| **TiMidity++** | Plays MIDI through a soundfont to produce WAV audio. |

## Platform

| Term | Meaning |
| --- | --- |
| **ADR** | Architecture decision record: a short note of one decision, its context and its consequences. |
| **Composite action** | A GitHub Action made of workflow steps, as opposed to one that builds its own container. |
| **Conventional Commits** | Commit message format (`feat:`, `fix:`) from which release-please works out the next version. |
| **Floating tag** | A git tag such as `v1` that moves to the newest matching release. |
| **GHCR** | GitHub Container Registry, which hosts the image the action uses. |
| **OAuth scope** | The permissions a user grants an app at sign-in. The editor asks for `repo`. |
| **release-please** | Google's tool that opens a release pull request with the version and changelog. |
| **SHA (in the editor)** | GitHub's identifier for the version of the file that was loaded. Sent on save so a newer version is not overwritten. |
