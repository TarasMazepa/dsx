import 'cmd.dart';
import 'on-list-of-string.dart';

extension OnString on String {
  /// Splits a fixed command on whitespace and turns it into a command. No
  /// shell is involved, so quotes, pipes, and variables are not interpreted.
  ///
  /// Use the list form when an argument comes from a variable: a value that
  /// contains a space would be split into two arguments here.
  Cmd dsx({
    String? cwd,
    Map<String, String>? env,
    String? stdin,
    bool noThrow = false,
    bool quiet = false,
  }) => trim()
      .split(RegExp(r'\s+'))
      .dsx(cwd: cwd, env: env, stdin: stdin, noThrow: noThrow, quiet: quiet);

  /// Shortcut for `dsx().run()`: runs the command with the terminal attached
  /// and returns its exit code.
  Future<int> dsxRun({
    String? cwd,
    Map<String, String>? env,
    String? stdin,
    bool noThrow = false,
    bool quiet = false,
  }) => dsx(
    cwd: cwd,
    env: env,
    stdin: stdin,
    noThrow: noThrow,
    quiet: quiet,
  ).run();
}
