import 'dart:io';

import 'package:dcli/dcli.dart' as dcli;

import 'package:easy_init_cli/core/structure/models/structure.dart';
import 'package:easy_init_cli/core/structure/tdd_clean_structure/file_contents/file_contents.dart';
import 'package:easy_init_cli/core/structure/tdd_clean_structure/tdd_clean_structure.dart';
import 'package:easy_init_cli/functions/create.dart';
import 'package:easy_init_cli/functions/find_current_architecture.dart';
import 'package:easy_init_cli/interfaces/command.dart';
import 'package:easy_init_cli/utils/shell_utils.dart';
import 'package:easy_init_cli/utils/terminal_ui.dart';
import 'package:easy_init_cli/utils/user_input.dart';

class CreateServices extends Command {
  @override
  String get commandName => "services";

  @override
  Future<void> execute() async {
    if (!Directory('lib').existsSync()) {
      TerminalUi.error("lib folder not found",
          hint:
              "Run this command from the root of a Flutter project (the folder containing pubspec.yaml).");
      return;
    }
    if (findCurrentArchitecture() == null) {
      TerminalUi.error("Project is not initialized.",
          hint: "Run 'easy init' first, then add services.");
      return;
    }

    TerminalUi.header("⚡ easy create services");
    print("");
    var choice = UserInput.menu(options: [
      "FCM Services",
      "Token Manager",
      "Shared Preferences Services"
    ], prompt: "Choose any available services (example:1)");
    print("");
    switch (choice) {
      case 1:
        await createFcmHelper();
        break;
      case 2:
        await createTokenManager();
        break;
      case 3:
        await createSharedPrefsHelper();
        break;
      default:
        TerminalUi.error("Choice not found");
        break;
    }
  }

  Future<void> createFcmHelper() => _createService(
        label: "FCM helper",
        dependencies:
            "firebase_core firebase_messaging flutter_local_notifications:^23.0.1",
        fileName: "fcm_services.dart",
        content: fcmServicesContent,
      );

  Future<void> createSharedPrefsHelper() => _createService(
        label: "SharedPrefServices",
        dependencies: "shared_preferences",
        fileName: "sharedprefs_services.dart",
        content: sharedPrefsServices,
      );

  Future<void> createTokenManager() => _createService(
        label: "Token manager",
        dependencies: "flutter_secure_storage",
        fileName: "token_manager.dart",
        content: tokenHandler,
      );

  Future<void> _createService({
    required String label,
    required String dependencies,
    required String fileName,
    required String content,
  }) async {
    final servicesDir =
        TddCleanStructure().directoryStructure[CleanDirName.services]!.path;
    if (!Directory(servicesDir).existsSync()) {
      TerminalUi.error("lib/core/services directory not found",
          hint: "Create the lib/core/services folder and try again.");
      return;
    }

    final packages = dependencies.split(' ').where((e) => e.isNotEmpty);
    final ok = await TerminalUi.shellTask(
      "Adding ${packages.join(', ')}",
      step: TerminalUi.stepLabel(1, 2),
      () => ShellUtils().addDependencies(
        dependencies: dependencies,
        verbose: false,
      ),
    );
    if (!ok) {
      print("");
      TerminalUi.error("Could not add dependencies for $label.",
          hint:
              "Check your network connection and pubspec.yaml, then try again.");
      return;
    }

    await TerminalUi.task(
      "Writing $fileName",
      step: TerminalUi.stepLabel(2, 2),
      () => createFiles([FileModel(servicesDir, fileName, content)]),
    );

    print("");
    TerminalUi.success(
        "$label created ${dcli.grey('→ ${_relative(servicesDir)}/$fileName')}");
  }

  String _relative(String path) {
    final root = Directory.current.path;
    return path.startsWith(root) ? path.substring(root.length + 1) : path;
  }
}
