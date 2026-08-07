@AGENTS.md

## Claude Code

Claude Code reads `CLAUDE.md`, not `AGENTS.md`, so the import above is what makes this repo's
guidance load at all. Keep the content in `AGENTS.md` - it is the tool-neutral file - and add only
Claude-specific notes below.

The shared engine lives in a sibling repository and is **outside** this working directory, so reading
or editing it needs `--add-dir ../gallerynet_client_core`.
