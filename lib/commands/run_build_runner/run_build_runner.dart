import 'dart:io';

import 'package:easy_init_cli/interfaces/command.dart';
import 'package:easy_init_cli/utils/shell_utils.dart';
import 'package:easy_init_cli/utils/terminal_ui.dart';

class RunBuildRunner extends Command {
  @override
  String get commandName => "build";

  @override
  Future<void> execute() async {
    if (!File('pubspec.yaml').existsSync()) {
      TerminalUi.error("pubspec.yaml not found",
          hint: "Run this command from the root of your Flutter project.");
      return;
    }

    TerminalUi.header("⚡ easy build");
    print("");
    final ok = await TerminalUi.shellTask(
      "Generating code with build_runner",
      () => ShellUtils().runBuildRunner(verbose: false),
    );
    print("");
    if (ok) {
      TerminalUi.success("Code generation complete");
    } else {
      TerminalUi.error("build_runner failed.",
          hint:
              "Make sure build_runner is in dev_dependencies and fix the errors above.");
    }
  }
}
