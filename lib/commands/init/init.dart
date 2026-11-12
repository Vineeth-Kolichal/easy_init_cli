import 'dart:async';
import 'dart:io';

import 'package:dcli/dcli.dart' as dcli;
import 'package:easy_init_cli/core/structure/models/structure.dart';
import 'package:easy_init_cli/functions/find_current_architecture.dart';
import 'package:easy_init_cli/utils/user_input.dart';
import 'package:easy_init_cli/utils/shell_utils.dart';
import 'package:easy_init_cli/utils/terminal_ui.dart';
import 'package:easy_init_cli/core/structure/export_structure.dart';
import 'package:easy_init_cli/functions/create.dart';
import 'package:easy_init_cli/interfaces/command.dart';
import 'package:easy_init_cli/core/config/config.dart';
import 'package:easy_init_cli/functions/config_manager.dart';
import 'package:easy_init_cli/core/version.dart';

class InitProject extends Command {
  @override
  String get commandName => "init";

  @override
  Future<void> execute() async {
    final lib = Directory('lib');
    if (!lib.existsSync()) {
      TerminalUi.error("lib folder not found",
          hint:
              "Run this command from the root of a Flutter project (the folder containing pubspec.yaml).");
      return;
    }

    final arch = findCurrentArchitecture();
    if (arch != null) {
      if (arch == "tdd-brf") {
        showWarning("tdd clean", "brf");
      } else if (arch == "mvc-grl") {
        showWarning('mvc', "grl");
      } else if (arch == "mvvm-feature") {
        showWarning('mvvm', "feature");
      }
      return;
    }

    TerminalUi.header("⚡ easy init  ·  v$packageVersion");
    print("");
    var choice = UserInput.menu(options: [
      "Clean Architecture - BLoC - Feature wise",
      "MVVM - Provider - Feature wise",
    ], prompt: "Choose architecture pattern (example:1)");

    switch (choice) {
      case 1:
        await _initArchitecture(
          structure: TddCleanStructure(),
          dependencies:
              "dartz flutter_bloc injectable freezed_annotation get_it dio intl go_router",
          devDependencies: "build_runner freezed injectable_generator mocktail",
        );
        break;
      case 2:
        await _initArchitecture(
          structure: MvvmStructure(),
          dependencies:
              "provider injectable freezed_annotation get_it dio intl go_router",
          devDependencies: "build_runner freezed injectable_generator mocktail",
        );
        break;
      default:
        TerminalUi.error("Choice not found");
        break;
    }
  }

  Future<void> _initArchitecture({
    required Structure structure,
    required String dependencies,
    required String devDependencies,
    bool runBuildRunner = true,
  }) async {
    final totalWatch = Stopwatch()..start();
    final shell = ShellUtils();
    final depList = dependencies.split(' ').where((e) => e.isNotEmpty).toList();
    final devDepList =
        devDependencies.split(' ').where((e) => e.isNotEmpty).toList();

    final totalSteps = runBuildRunner ? 6 : 4;
    var step = 0;
    String nextStep() => TerminalUi.stepLabel(++step, totalSteps);

    print("");
    print(
        "${dcli.blue('Initializing')} ${dcli.white(structure.architectureName, bold: true)}");
    print("");

    // 1. Folder structure
    await TerminalUi.task(
      "Creating folder structure",
      step: nextStep(),
      () async => createListDirectories([
        ...structure.directoryStructure.values,
        ...structure.featureStructure.values,
      ]),
    );

    // 2. Core files
    await TerminalUi.task(
      "Writing ${structure.coreFiles.length} core files",
      step: nextStep(),
      () => createFiles(structure.coreFiles),
    );

    // 3. Dependencies (network bound, usually the slowest part)
    final depsOk = await TerminalUi.shellTask(
      "Adding ${depList.length} dependencies & ${devDepList.length} dev dependencies",
      step: nextStep(),
      () => shell.addDependencies(
        dependencies: dependencies,
        devDependencies: devDependencies,
        verbose: false,
      ),
    );
    if (!depsOk) {
      _printAbort();
      return;
    }

    // 4 & 5. pub get + build_runner
    var codegenOk = true;
    if (runBuildRunner) {
      final pubOk = await TerminalUi.shellTask(
        "Fetching packages",
        step: nextStep(),
        () => shell.pubGet(verbose: false),
      );
      if (!pubOk) {
        _printAbort();
        return;
      }

      codegenOk = await TerminalUi.shellTask(
        "Generating code with build_runner",
        step: nextStep(),
        () => shell.runBuildRunner(verbose: false),
      );
    }

    // 6. Config file
    await TerminalUi.task(
      "Saving easy_init.json",
      step: nextStep(),
      () => ConfigManager.createConfig(
        Config(
          architecture: _architectureKey(structure),
          pattern: _patternKey(structure),
          version: packageVersion,
        ),
      ),
    );

    totalWatch.stop();
    final seconds = (totalWatch.elapsedMilliseconds / 1000).toStringAsFixed(1);

    print("");
    TerminalUi.box(
      [
        "${dcli.green('✔')} ${structure.architectureName} is ready ${dcli.grey('(${seconds}s)')}",
        "",
        "${dcli.grey('Dependencies:')} ${depList.join(', ')}",
        "${dcli.grey('Dev deps:    ')} ${devDepList.join(', ')}",
        "",
        dcli.white("Next steps", bold: true),
        if (!codegenOk)
          "  ${dcli.yellow('!')} ${'Re-run code generation'.padRight(26)}${dcli.cyan('easy build')}",
        TerminalUi.nextStep("Create a new feature", "easy create feature"),
        TerminalUi.nextStep("Run your app", "flutter run"),
      ],
      title: dcli.green("Project initialized", bold: true),
      color: dcli.green,
    );
    print("");
  }

  void _printAbort() {
    print("");
    TerminalUi.error("Initialization stopped before completion.",
        hint:
            "Fix the error above (check your network / pubspec.yaml) and run 'easy init' again.");
  }

  String _architectureKey(Structure structure) {
    if (structure is TddCleanStructure) return "tdd_clean";
    if (structure is MvcGetXStructure) return "mvc";
    if (structure is MvvmStructure) return "mvvm";
    return "";
  }

  String _patternKey(Structure structure) {
    if (structure is TddCleanStructure) return "brf";
    if (structure is MvcGetXStructure) return "grl";
    if (structure is MvvmStructure) return "feature";
    return "";
  }

  void showWarning(String archName, String suffix) {
    print("");
    TerminalUi.box(
      [
        "Project is already initialized with ${dcli.white(archName.toUpperCase(), bold: true)} architecture.",
        "",
        "To switch to a different architecture:",
        "  ${dcli.grey('1.')} Remove all folders and files from ${dcli.cyan('lib/')}",
        "  ${dcli.grey('2.')} Delete ${dcli.cyan('easy_init.json')} from the project root",
        "  ${dcli.grey('3.')} Run ${dcli.cyan('easy init')} again",
      ],
      title: dcli.yellow("⚠ Already initialized", bold: true),
      color: dcli.yellow,
    );
    print("");
  }
}
