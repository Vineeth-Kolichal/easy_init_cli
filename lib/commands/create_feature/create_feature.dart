import 'dart:io';

import 'package:dcli/dcli.dart' as dcli;
import 'package:easy_init_cli/core/structure/models/structure.dart';
import 'package:easy_init_cli/functions/find_current_architecture.dart';
import 'package:easy_init_cli/utils/user_input.dart';
import 'package:easy_init_cli/interfaces/command.dart';
import 'package:easy_init_cli/utils/terminal_ui.dart';
import 'package:recase/recase.dart';

import '../../core/structure/export_structure.dart';
import '../../functions/create.dart';

class CreateFeature extends Command {
  static String featureName = "sample";

  @override
  String get commandName => "feature";

  @override
  Future<void> execute() async {
    final arch = findCurrentArchitecture();
    if (arch == null) {
      TerminalUi.error(
        "Project is not initialized.",
        hint:
            "Run 'easy init' first (easy_init.json is missing from the project root).",
      );
      return;
    }

    TerminalUi.header("⚡ easy create feature");
    print("");
    if (name != '') {
      featureName = name;
    } else {
      featureName = UserInput.askQuestion("Feature name", "home");
      print("");
    }

    final isExist = await isFeatureExist(featureName.snakeCase, arch);
    if (isExist == true) {
      TerminalUi.error(
        "Feature '${featureName.snakeCase}' already exists.",
        hint: "Retry with a different name.",
      );
      return;
    }
    if (isExist == null) {
      TerminalUi.error(
          "Feature creation failed: unsupported architecture '$arch'.");
      return;
    }

    final Structure structure;
    if (arch == 'tdd-brf') {
      structure = TddCleanStructure();
    } else if (arch == "mvvm-feature") {
      structure = MvvmStructure();
    } else {
      structure = MvcGetXStructure();
    }
    await _createFeature(structure: structure, featureName: featureName);
  }

  Future<void> _createFeature({
    required Structure structure,
    required String featureName,
  }) async {
    final files = structure.featureFiles;
    await TerminalUi.task(
      "Creating ${dcli.white(featureName.snakeCase, bold: true)} feature",
      () async {
        createListDirectories(structure.featureStructure.values.toList());
        await createFiles(files);
      },
    );

    const maxShown = 12;
    final root = Directory.current.path;
    for (final f in files.take(maxShown)) {
      var path = f.filePath;
      if (path.startsWith(root)) path = path.substring(root.length + 1);
      print(dcli.grey("    + $path"));
    }
    if (files.length > maxShown) {
      print(dcli.grey("    … and ${files.length - maxShown} more files"));
    }
    print("");
    TerminalUi.success(
        "Feature ${dcli.white(featureName.snakeCase, bold: true)} ready ${dcli.grey('(${files.length} files)')}");
  }

  Future<bool?> isFeatureExist(String featureName, String arch) async {
    var path = Directory.current.path;
    if (arch == "tdd-brf") {
      return await Directory("$path/lib/features/$featureName").exists();
    } else if (arch == "mvvm-feature") {
      return await Directory("$path/lib/features/$featureName").exists();
    } else if (arch == "mvc-grl") {
      return (await Directory("$path/lib/application/views/$featureName")
              .exists() ||
          await Directory("$path/lib/application/controllers/$featureName")
              .exists());
    }
    return null;
  }
}
