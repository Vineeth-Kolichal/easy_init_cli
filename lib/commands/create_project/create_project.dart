import 'dart:io';

import 'package:dcli/dcli.dart' as dcli;
import 'package:easy_init_cli/utils/user_input.dart';
import 'package:easy_init_cli/utils/shell_utils.dart';
import 'package:easy_init_cli/utils/terminal_ui.dart';
import 'package:recase/recase.dart';

import '../../interfaces/command.dart';

class CreateProject extends Command {
  @override
  String get commandName => "project";

  @override
  Future<void> execute() async {
    TerminalUi.header("⚡ easy create project");
    print("");
    final name = UserInput.askQuestion("Your project name", "todo app");
    final projectName = name.snakeCase;
    bool isExist = await isProjectExist(projectName);
    if (isExist) {
      TerminalUi.error(
        "A folder named '$projectName' already exists in this directory.",
        hint:
            "Retry with a different name or run the command from another directory.",
      );
      return;
    }

    final org =
        UserInput.askQuestion("Your organization domain", "com.example");
    print("");

    final ok = await TerminalUi.shellTask(
      "Creating Flutter project ${dcli.white(projectName, bold: true)}",
      () => ShellUtils().flutterCreate(
        projectName: projectName,
        org: org,
        verbose: false,
      ),
    );
    if (!ok) {
      print("");
      TerminalUi.error("Project creation failed.",
          hint:
              "Check that Flutter is installed and on your PATH (flutter doctor).");
      return;
    }

    print("");
    TerminalUi.box(
      [
        "${dcli.green('✔')} ${dcli.white(projectName, bold: true)} created ${dcli.grey('($org.$projectName)')}",
        "",
        dcli.white("Next steps", bold: true),
        TerminalUi.nextStep("Go to the project", "cd $projectName"),
        TerminalUi.nextStep("Set up an architecture", "easy init"),
      ],
      title: dcli.green("Project created", bold: true),
      color: dcli.green,
    );
    print("");
  }

  Future<bool> isProjectExist(String name) async {
    var path = Directory.current.path;
    return await Directory("$path/$name").exists();
  }
}
