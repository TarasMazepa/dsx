/// Prototype process helper for Dart scripts: `'git status'.dsx().text()` or
/// `['git', 'commit', '-m', message].dsxRun()`.
library;

import 'cmd.dart';
import 'on-list-of-string.dart';
import 'on-string.dart';

export 'cmd-exception.dart';
export 'cmd.dart';
export 'on-list-of-string.dart';
export 'on-string.dart';

Future<bool> commandExists(String name) => ['which', name].dsx().ok();

/// Function form of the `dsx()` extension methods, for those who prefer it:
/// takes either a fixed command string or an argv list.
///
/// Dart has no overloads or union types, so the parameter is an [Object] and
/// anything else is rejected only when the script runs.
Cmd dsx(
  Object command, {
  String? cwd,
  Map<String, String>? env,
  String? stdin,
  bool noThrow = false,
  bool quiet = false,
}) => switch (command) {
  String() => command.dsx(
    cwd: cwd,
    env: env,
    stdin: stdin,
    noThrow: noThrow,
    quiet: quiet,
  ),
  List<String>() => command.dsx(
    cwd: cwd,
    env: env,
    stdin: stdin,
    noThrow: noThrow,
    quiet: quiet,
  ),
  _ => throw ArgumentError.value(
    command,
    'command',
    'must be a String or a List<String>',
  ),
};
