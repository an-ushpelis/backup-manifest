# backup-manifest

Generate and verify SHA-256 checksum manifests for home directory backups.

## Quick start

```sh
bin/manifest create --root "$HOME" --output "$HOME/backup.sha256"
bin/manifest verify --root "$HOME" --manifest "$HOME/backup.sha256"
```

## Commands

| Command | Purpose |
| --- | --- |
| `create` | Walk a directory and write a checksum manifest. |
| `verify` | Compare a manifest with the current files. |

## Options

| Flag | Command | Default | Description |
| --- | --- | --- | --- |
| `--root DIR` | both | `$HOME` | Directory to scan or verify. |
| `--output FILE` | create | `DIR/manifest.sha256` | Manifest path to write. |
| `--manifest FILE` | verify | `DIR/manifest.sha256` | Manifest path to read. |
| `--exclude GLOB` | create | none | Skip relative paths matching the shell glob; repeatable. |

Exit codes: `0` success, `1` verification mismatch or missing file, `64` usage error.

## Sample

```text
$ bin/manifest create --root ./home --output ./home.sha256
wrote ./home.sha256
$ bin/manifest verify --root ./home --manifest ./home.sha256
checked 2 file(s)
```

A manifest line contains the SHA-256 digest, two spaces, and the path relative to the root:

```text
9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08  notes/todo.txt
```

## Tests

```sh
tests/run.sh
```

The test suite creates a temporary home tree, checks exclusions, and verifies that modified or missing files are reported.

## Limits

The scanner follows regular files only and does not cross into special files. Manifest paths are relative; verify from the same root or pass `--root` explicitly.
