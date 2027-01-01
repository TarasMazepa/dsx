# dsx

Notes and a prototype for running single-file Dart scripts.

Status: incubation.

## Ground Rules

1. A script is one file, with no `pubspec.yaml` or lock file next to it.
2. A script is ordinary Dart: it passes the analyzer, and it can be moved into a package unchanged.
3. Commands never go through a shell. A fixed command is a string without interpolation, split on whitespace: `'git status'.dsxRun()`. A command with values from variables is an argv list: `['git', 'commit', '-m', message].dsxRun()`.
4. A failed command throws unless the script opts out. Exit codes are not dropped.
5. Native libraries such as SQLite are bundled, and loading the system copy by mistake is an error.
6. Scripts work when started from any directory.
7. The helper library version is tied to the `dsx` version, so there is no pubspec to maintain per script.
8. A script can be compiled once it is worth it.

## Where Things Live

- This repository: the launcher, the environment it manages, and these notes.
- [monolib](https://github.com/TarasMazepa/monolib) (`monolib-dart`): the helper library (process helper, path and file helpers, list-file reader, JSON access).
- [sqliteraw.dart](https://github.com/TarasMazepa/sqliteraw.dart): the SQLite build.

## Design Sketch

- `dsx` keeps one resolved environment in its own cache directory and writes the resulting config to `~/.dart_tool/package_config.json`. Scripts under home then resolve `package:` imports, both when run and in the analyzer. A Dart project keeps using its own, nearer config.
- The home config lists only the dependencies. The environment's own root package is left out, so that home itself is not treated as a package.
- Checked on 2026-12-31 with Dart 3.14.4 on macOS, using a hand-written home config that lists `monolib_dart`:
  - A script outside any project ran from another directory and passed `dart analyze` with a `package:monolib_dart` import.
  - Projects with their own config were unaffected: `dart analyze`, `dart pub get`, and `dart test` gave the same results as before.
  - A project that has not run `dart pub get` yet resolves the home config's packages until it does. Its own dependencies are still reported as missing.
  - Not checked: IntelliJ, Flutter projects, and scripts that need native code.
- `monolib_dart` is available to every script.
- A script without native code starts with `#!/usr/bin/env dart`. A script that needs a bundled native library has to start through `dart run`, for example `#!/usr/bin/env -S dart run`.

## Helpers Needed

Going by what existing Bun + `dax-sh`, shell, and Python scripts use most, roughly in order:

1. Process helper: `cwd`, `noThrow`, `quiet`, `text`, `lines`, `json`, stdin text.
2. Path and file helpers. In the Bun scripts these are used more often than shell commands.
3. Script location and list-file readers, which shell scripts otherwise repeat as boilerplate.
4. JSON access short enough to replace a `jq` one-liner. Shell scripts call `jq`, `awk`, and inline `python3` mostly to read a JSON field, pick a column, count, or build a JSON payload.
5. HTTP, dates with time zones, argument parsing.
6. SQLite with a simple query API over `sqliteraw`.

## Prototype

[prototype/dsx.dart](prototype/dsx.dart) is a process helper of about 130 lines. It adds a `dsx()` method to string lists ([prototype/on-list-of-string.dart](prototype/on-list-of-string.dart)) and to strings ([prototype/on-string.dart](prototype/on-string.dart)) that returns a command ([prototype/cmd.dart](prototype/cmd.dart)). `dsxRun()` is a shortcut for `dsx().run()`. The extension methods are the preferred form; the same is also available as a function, `dsx('git status')` or `dsx(['git', 'status'])`.

[prototype/repo-birthday.dart](prototype/repo-birthday.dart) is a small example script on top of it: run inside a git repository, it prints when the repository was born, how many commits it has, and its age in days, weeks, and years.

There are no tests yet.

## Open Questions

- Per-script version pinning: Bun pins inside the file (`dax-sh@0.44.1`). With one shared library version, a breaking change can break old scripts.
- Startup: whether a cached kernel snapshot narrows the gap to Bun, and how to invalidate it for scripts with relative imports.
- Prebuilt native libraries: cross-compiling SQLite and extension functions (for example with Zig) would remove the first-run build and the compiler requirement.
- Compiled output with native code: `dart compile exe` does not work there; `dart build cli` produces a folder, not a single file.
- Machines without the environment: CI and other people's machines need an install step.
- Windows: no shebang, so the form would be `dsx script.dart`.
- Existing packages to read first: `cli_script`, `dcli`, `process_run`.

## Name

`dsx` was free on pub.dev and in Homebrew when checked on 2026-12-28. The pub.dev package `dsh` is unrelated.
