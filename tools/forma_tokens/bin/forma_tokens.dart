/// Command-line entry point for the Forma token pipeline.
///
/// Subcommands:
///   build  — generate the committed Dart sources and `tokens.resolved.json`.
///   check  — regenerate in memory and fail if anything on disk is stale.
///   hex    — print the DTCG colour value for a hex string (authoring helper).
library;

import 'dart:convert';
import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:forma_tokens/forma_tokens.dart';
import 'package:path/path.dart' as p;

Future<void> main(List<String> args) async {
  final runner =
      CommandRunner<void>(
          'forma_tokens',
          'Generates Forma Dart token sources from the DTCG JSON in tokens/.',
        )
        ..addCommand(BuildCommand())
        ..addCommand(CheckCommand())
        ..addCommand(HexCommand());
  try {
    await runner.run(args);
  } on UsageException catch (e) {
    stderr.writeln(e);
    exitCode = 64;
  } on TokenError catch (e) {
    stderr.writeln('✗ $e');
    exitCode = 1;
  }
}

/// Normalises CRLF (and lone CR) to LF.
///
/// The pipeline always emits LF-terminated files; this lets `check` compare
/// generated contents against a working tree that `core.autocrlf` may have
/// checked out with CRLF, so the `.gitattributes` `eol=lf` rules are a
/// convenience rather than a requirement for the check to pass.
String _lf(String s) => s.replaceAll('\r\n', '\n').replaceAll('\r', '\n');

/// `build`: write the generated files to disk.
class BuildCommand extends Command<void> {
  /// Creates a [BuildCommand].
  new() {
    argParser.addOption(
      'root',
      help: 'Repo root containing the tokens/ directory.',
      defaultsTo: '.',
    );
  }

  @override
  String get name => 'build';

  @override
  String get description =>
      'Generate the committed Dart token sources and tokens.resolved.json.';

  @override
  void run() {
    final root = argResults!['root'] as String;
    final result = TokenPipeline(root: root).run();
    for (final file in result.files) {
      final out = File(p.join(root, file.path));
      out.parent.createSync(recursive: true);
      out.writeAsStringSync(file.contents);
    }
    stdout.writeln('✓ wrote ${result.files.length} generated files');
    _reportWaivers(result);
    _reportOverrides(result);
    if (result.orphans.isNotEmpty) {
      _reportOrphans(result);
      exitCode = 1;
    }
  }
}

/// `check`: fail (exit 1) if any generated file is missing or stale.
class CheckCommand extends Command<void> {
  /// Creates a [CheckCommand].
  new() {
    argParser.addOption(
      'root',
      help: 'Repo root containing the tokens/ directory.',
      defaultsTo: '.',
    );
  }

  @override
  String get name => 'check';

  @override
  String get description =>
      'Regenerate in memory and fail if any committed file is stale.';

  @override
  void run() {
    final root = argResults!['root'] as String;
    final result = TokenPipeline(root: root).run();
    final stale = <String>[];
    for (final file in result.files) {
      final onDisk = File(p.join(root, file.path));
      if (!onDisk.existsSync()) {
        stale.add('${file.path} (missing)');
        continue;
      }
      if (_lf(onDisk.readAsStringSync()) != file.contents) {
        stale.add('${file.path} (out of date)');
      }
    }
    if (stale.isNotEmpty) {
      stderr
        ..writeln('✗ ${stale.length} generated file(s) are stale:')
        ..writeln(stale.map((s) => '  - $s').join('\n'))
        ..writeln('Run `melos run tokens:build` and commit the result.');
      exitCode = 1;
    }
    if (result.orphans.isNotEmpty) {
      _reportOrphans(result);
      exitCode = 1;
    }
    if (exitCode == 0) {
      stdout.writeln(
        '✓ all ${result.files.length} generated files are up to date',
      );
    }
  }
}

/// `hex`: print the DTCG colour `$value` object for a hex string.
class HexCommand extends Command<void> {
  @override
  String get name => 'hex';

  @override
  String get description =>
      'Print the DTCG colour value JSON for a hex string (authoring helper).';

  @override
  String get invocation => 'forma_tokens hex <#RRGGBB>';

  @override
  void run() {
    final rest = argResults!.rest;
    if (rest.length != 1) {
      throw UsageException('Pass exactly one hex string.', usage);
    }
    final color = colorValueFromHex(rest.single);
    const encoder = JsonEncoder.withIndent('  ');
    stdout.writeln(encoder.convert(color.toJson()));
  }
}

void _reportWaivers(PipelineResult result) {
  final waived = result.waived.toList(growable: false);
  if (waived.isEmpty) return;
  stdout.writeln('Contrast waivers in effect (${waived.length}):');
  for (final w in waived) {
    stdout.writeln(
      '  - ${w.brand}/${w.mode} ${w.pair.id}: '
      '${roundRatio(w.ratio)}:1 < ${w.pair.minRatio}:1 '
      '— ${w.waiver!.reason}',
    );
  }
}

void _reportOverrides(PipelineResult result) {
  if (result.overrides.isEmpty) return;
  stdout.writeln('Dart name overrides (${result.overrides.length}):');
  for (final o in result.overrides) {
    stdout.writeln('  - ${o.tokenPath} → ${o.dartName}');
  }
}

void _reportOrphans(PipelineResult result) {
  stderr
    ..writeln(
      '✗ ${result.orphans.length} orphaned generated file(s) this run did '
      'not produce (a removed mode, a renamed target or a deleted brand '
      'leaves them behind):',
    )
    ..writeln(result.orphans.map((o) => '  - $o').join('\n'))
    ..writeln('Delete them and re-run `melos run tokens:build`.');
}
