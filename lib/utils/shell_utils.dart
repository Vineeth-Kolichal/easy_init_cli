import 'package:dcli/dcli.dart' as dcli;
import 'package:easy_init_cli/core/version.dart';
import 'package:easy_init_cli/easy_init_logo.dart';
import 'package:easy_init_cli/interfaces/logging.dart';
import 'package:process_run/shell.dart';
import 'package:easy_init_cli/core/changelog_fetcher.dart';
import 'package:easy_init_cli/utils/terminal_ui.dart';

class ShellUtils with Logging {
  /// Runs `flutter create` for [projectName] in the current directory.
  Future<void> flutterCreate({
    required String projectName,
    required String org,
    bool verbose = true,
  }) async {
    await run(
      'flutter create $projectName --no-pub --org $org',
      verbose: verbose,
    );
  }

  /// Adds [dependencies] (and optional [devDependencies]) via `flutter pub add`.
  ///
  /// Set [verbose] to false to suppress command output (e.g. while a spinner
  /// is shown). On failure a [ShellException] is thrown; its result holds the
  /// captured stdout/stderr.
  Future<void> addDependencies({
    required String dependencies,
    String? devDependencies,
    bool verbose = true,
  }) async {
    await run("flutter pub add $dependencies", verbose: verbose);
    if (devDependencies != null) {
      await run("flutter pub add --dev $devDependencies", verbose: verbose);
    }
  }

  Future<void> pubGet({bool verbose = true}) async {
    await run("flutter pub get", verbose: verbose);
  }

  /// Runs build_runner and waits for it to complete.
  Future<void> runBuildRunner({bool verbose = true}) async {
    if (verbose) blueLog("Running build_runner");
    await run(
      "dart run build_runner build --delete-conflicting-outputs",
      verbose: verbose,
    );
  }

  /// Activates the latest easy_init_cli from pub.dev and shows what changed.
  Future<void> update() async {
    print(dcli.yellow(logo));

    String? newVersion;
    final ok = await TerminalUi.shellTask(
      "Updating easy_init_cli",
      () async {
        final result =
            await run("dart pub global activate easy_init_cli", verbose: false);
        final output = result.map((e) => e.stdout.toString()).join('\n');
        newVersion = RegExp(r'Activated easy_init_cli (\d+\.\d+\.\d+)')
            .firstMatch(output)
            ?.group(1);
      },
    );

    print("");
    if (!ok) {
      TerminalUi.error("Update failed.",
          hint:
              "Check your network connection, or run 'dart pub global activate easy_init_cli' manually.");
      return;
    }

    final version = newVersion;
    if (version == null) {
      TerminalUi.success("easy_init_cli updated");
    } else if (version == packageVersion) {
      TerminalUi.success(
          "Already on the latest version ${dcli.grey('(v$version)')}");
    } else {
      TerminalUi.success(
          "Updated ${dcli.grey('v$packageVersion')} → ${dcli.green('v$version', bold: true)}");
      await ChangelogFetcher.displayChangelog(version);
    }
  }
}
