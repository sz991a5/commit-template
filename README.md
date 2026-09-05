# commit-template

A small commit-message template with scope hints for repositories that use conventional commits. Install it once; git opens the template whenever you run `git commit` without `-m`.

## Quick start

```sh
git clone https://github.com/sz991a5/commit-template.git
cd commit-template
./bin/install-commit-template.sh
```

The installer copies `.gitmessage` to `$HOME/.gitmessage` and points git at it:

```sh
git config --global commit.template "$HOME/.gitmessage"
```

Run the installer again after pulling changes. If a different template already exists, it is copied to a timestamped backup first.

## Dry run and sample output

Preview the changes without touching your home directory:

```sh
./bin/install-commit-template.sh --dry-run
```

```text
dry-run: mkdir -p /home/dev
dry-run: cp /work/commit-template/.gitmessage /home/dev/.gitmessage
dry-run: git config --global commit.template /home/dev/.gitmessage
installed: /home/dev/.gitmessage
```

## How it works

The installer reads the repository copy of `.gitmessage`, writes it to the target directory, and updates the global `commit.template` setting. It refuses to overwrite a different existing template without making a backup. The template itself is plain text; git treats lines beginning with `#` as comments and leaves them out of the final message.

## Options

| Option | Behavior |
| --- | --- |
| `--target DIR` | Install into `DIR` instead of `$HOME`. |
| `--dry-run` | Print planned filesystem and git commands without running them. |
| `--no-config` | Copy the template but leave git config unchanged. |
| `--uninstall` | Remove the installed template and unset `commit.template`. |
| `-h`, `--help` | Show usage text and exit. |

Exit codes: `0` for success, `1` when the source template is missing, and `2` for invalid arguments.

## Example commit

After installation, `git commit` opens an editor with hints for type, scope, summary, body, and footer:

```text
feat(install): add dry-run flag

The installer can now print planned actions without writing files.
This keeps local experiments and CI checks predictable.
```

The available scopes in `.gitmessage` cover `cli`, `install`, `template`, `docs`, `test`, and `config`. Adjust the file to match your own project vocabulary.

## Project layout

```text
bin/install-commit-template.sh  installer and git config wiring
.gitmessage                    commit template with scope hints
tests/run-tests.sh             shell syntax and installer checks
README.md                      usage and maintenance notes
LICENSE                        MIT license text
```

## Development and tests

Run the checks with the standard shell tools:

```sh
bash -n bin/install-commit-template.sh
bash -n tests/run-tests.sh
tests/run-tests.sh
```

The test script uses a temporary directory and does not modify your real git configuration.

## Limitations

The installer is intentionally small and global. It does not manage per-repository templates, validate commit messages, or install hooks. If you need enforcement, pair the template with a commit-msg hook in each repository.

## License

MIT. See `LICENSE`.
