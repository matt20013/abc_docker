# 0006. Use a Python entrypoint with selectable outputs and partial builds

- **Status:** Accepted, recorded retrospectively
- **Decided:** February 2026, released in v1.4.0
- **Reasoning:** Documented ([#53](https://github.com/matt20013/abc_docker/pull/53)); the reason for the `skip_errors` default is inferred

## Context

The first entrypoint was a shell script that always built every output for every file. That is slow for a large collection, because each tune is rendered to audio.

## Decision

Replace it with `action_entrypoint.py`, which:

- builds only the outputs chosen by `action` (`all`, `pdfs`, `mp3s`, `midi`, `csvs` or `jpgs`);
- on a push, compares the commits before and after and builds only the `.abc` files that changed;
- builds everything if it cannot work out what changed;
- continues after a failed file by default (`skip_errors: true`), so one bad file does not block the rest.

`create_pdf.sh`, `generate_mp3.py` and `generate_csv.py` still do the work and can be run alone.

## Consequences

- Workflows can ask for just the output they need.
- The changed-only build works only if the checkout includes history. Use `actions/checkout` with `fetch-depth: 0`.
- Changing a `.fmt` file or an image does not rebuild the tunes that use it.
- With the default `skip_errors`, a build can pass with media missing. Set it to `false` to make failures visible.
- `action_entrypoint.sh` is no longer used and can be removed.
