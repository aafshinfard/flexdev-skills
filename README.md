# Dotfiles

Personal dotfiles for Ona environments.

## What it does

On every new environment start, `install.sh` pulls the `.ona/` directory from the
[XOOS repo](https://github.com/Roche-DIA-RDS-CSI/XOOS) and copies MCP configs and
skills into the project workspace — so they're available regardless of which repo
the session is based on.

If the project already has its own `.ona/mcp-config.json` or a skill with the same
name, the project's version takes priority (nothing is overwritten).

## Skipped skills

The following XOOS-specific skills are excluded (edit the `SKIP_SKILLS` array in
`install.sh` to change):

- `benchmark-slurm`
- `benchmark-standalone`
- `ci-workflows`
- `cmake-build`
- `cpp-development`
- `nextflow-pipeline`

## Setup

Set this repo as your dotfiles in Ona:

```bash
ona user dotfiles set --repository <this-repo-url>
```

Or paste the URL at [Settings > Preferences](https://app.ona.com/settings/preferences).
