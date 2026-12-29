import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'cmd-exception.dart';

class Cmd {
  final List<String> argv;
  final String? cwd;
  final Map<String, String>? env;
  final String? stdin;

  /// Return normally on a non-zero exit code instead of throwing.
  final bool noThrow;

  /// Discard the command's stderr instead of passing it to the terminal.
  final bool quiet;

  const Cmd(
    this.argv, {
    this.cwd,
    this.env,
    this.stdin,
    this.noThrow = false,
    this.quiet = false,
  });

  /// Runs with the terminal attached (colors, prompts, progress bars work).
  Future<int> run() async {
    if (stdin != null || quiet)
      return (await _capture(captureStdout: false)).code;
    final process = await Process.start(
      argv.first,
      argv.sublist(1),
      workingDirectory: cwd,
      environment: env,
      mode: ProcessStartMode.inheritStdio,
    );
    return _check(await process.exitCode);
  }

  /// True when the command exits with 0. Prints nothing.
  Future<bool> ok() async =>
      (await Cmd(
        argv,
        cwd: cwd,
        env: env,
        stdin: stdin,
        noThrow: true,
        quiet: true,
      )._capture(captureStdout: true, echoStdout: false)).code ==
      0;

  /// Captured stdout without the trailing newline.
  Future<String> text() async {
    final out = (await _capture(captureStdout: true)).out;
    return out.replaceFirst(RegExp(r'(\r?\n)+$'), '');
  }

  Future<List<String>> lines() async {
    final out = await text();
    return out.isEmpty ? const [] : const LineSplitter().convert(out);
  }

  Future<dynamic> json() async => jsonDecode(await text());

  Future<({int code, String out})> _capture({
    required bool captureStdout,
    bool echoStdout = true,
  }) async {
    final process = await Process.start(
      argv.first,
      argv.sublist(1),
      workingDirectory: cwd,
      environment: env,
    );
    if (stdin != null) process.stdin.write(stdin);
    unawaited(process.stdin.close().catchError((Object _) {}));
    final err = quiet
        ? process.stderr.drain<void>()
        : stderr.addStream(process.stderr);
    final out = captureStdout
        ? process.stdout.transform(utf8.decoder).join()
        : (echoStdout && !quiet
              ? stdout.addStream(process.stdout).then((_) => '')
              : process.stdout.drain<void>().then((_) => ''));
    final results = await (process.exitCode, out, err).wait;
    return (code: _check(results.$1), out: results.$2);
  }

  int _check(int code) {
    if (code != 0 && !noThrow) throw CmdException(argv, code);
    return code;
  }
}
