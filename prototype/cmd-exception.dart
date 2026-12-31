class CmdException implements Exception {
  final List<String> argv;
  final int exitCode;

  const CmdException(this.argv, this.exitCode);

  @override
  String toString() =>
      'Command failed with exit code $exitCode: ${argv.join(' ')}';
}
