import 'cmd.dart';

extension OnListOfString on List<String> {
  /// Turns an argv list into a command. Arguments are never parsed by a shell,
  /// so interpolated values cannot inject anything.
  Cmd dsx({
    String? cwd,
    Map<String, String>? env,
    String? stdin,
    bool noThrow = false,
    bool quiet = false,
  }) => Cmd(
    this,
    cwd: cwd,
    env: env,
    stdin: stdin,
    noThrow: noThrow,
    quiet: quiet,
  );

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
