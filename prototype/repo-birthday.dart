#!/usr/bin/env dart

import 'dsx.dart';

/// Tells the git repository you are in how old it is.
Future<void> main() async {
  final root = await 'git rev-parse --show-toplevel'.dsx().text();
  final days = await 'git log --format=%as'.dsx().lines();
  final age = DateTime.now().difference(DateTime.parse(days.last)).inDays;

  print('${root.split('/').last} was born on ${days.last}.');
  print('It has ${days.length} commits and is this old:');
  print('  $age days');
  print('  ${age ~/ 7} weeks');
  print('  ${age ~/ 365} years');
}
