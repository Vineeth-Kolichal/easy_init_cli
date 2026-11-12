import 'dart:async';
import 'dart:io';

import 'package:dcli/dcli.dart' as dcli;
import 'package:process_run/shell.dart' show ShellException;

/// Small helpers for a nicer terminal experience: section headers, boxes,
/// step labels and an animated spinner for long-running tasks.
class TerminalUi {
  TerminalUi._();

  /// Whether stdout is an interactive terminal (spinners and cursor control
  /// only make sense there; CI logs and pipes get plain lines instead).
  static bool get isInteractive {
    try {
      return stdout.hasTerminal;
    } catch (_) {
      return false;
    }
  }

  /// Prints a bold title with an underline rule.
  static void header(String title) {
    print('');
    print(dcli.cyan(title, bold: true));
    print(dcli.grey('─' * _visibleLength(title)));
  }

  /// Prints [lines] inside a rounded box, optionally with a [title].
  static void box(
    List<String> lines, {
    String? title,
    String Function(String) color = _identity,
  }) {
    final contentWidth = [
      if (title != null) _visibleLength(title) + 2,
      ...lines.map(_visibleLength),
    ].fold<int>(0, (a, b) => a > b ? a : b);
    final width = contentWidth + 2;

    final top = title == null
        ? '╭${'─' * width}╮'
        : '╭─ $title ${'─' * (width - _visibleLength(title) - 3)}╮';
    print(color(top));
    for (final line in lines) {
      final pad = ' ' * (contentWidth - _visibleLength(line));
      print('${color('│')} $line$pad ${color('│')}');
    }
    print(color('╰${'─' * width}╯'));
  }

  /// Runs [task] while showing an animated spinner with [message] and the
  /// elapsed time. Prints a ✔ / ✖ line when the task finishes.
  ///
  /// Errors are rethrown after the spinner has been cleared so callers can
  /// decide how to report them.
  static Future<T> task<T>(
    String message,
    Future<T> Function() action, {
    String? step,
  }) async {
    final spinner = Spinner(message, prefix: step)..start();
    try {
      final result = await action();
      spinner.success();
      return result;
    } catch (_) {
      spinner.fail();
      rethrow;
    }
  }

  /// Like [task], but for shell-backed work: on failure the captured command
  /// output is printed below the ✖ line and `false` is returned instead of
  /// throwing.
  static Future<bool> shellTask(
    String message,
    Future<void> Function() action, {
    String? step,
  }) async {
    try {
      await task(message, action, step: step);
      return true;
    } on ShellException catch (e) {
      printShellError(e);
      return false;
    } catch (e) {
      print(dcli.red('    $e'));
      return false;
    }
  }

  /// Prints the tail of a failed command's stdout/stderr.
  static void printShellError(ShellException e, {int maxLines = 15}) {
    final result = e.result;
    final output = [
      if (result != null) result.stderr.toString(),
      if (result != null) result.stdout.toString(),
    ].join('\n').trim();
    final lines = (output.isEmpty ? e.message : output)
        .split('\n')
        .where((l) => l.trim().isNotEmpty)
        .toList();
    if (lines.length > maxLines) {
      print(dcli.grey('    … ${lines.length - maxLines} more lines'));
    }
    final tail = lines.length > maxLines
        ? lines.sublist(lines.length - maxLines)
        : lines;
    for (final line in tail) {
      print(dcli.grey('    │ ') + dcli.red(line));
    }
  }

  /// `✔ message` in green.
  static void success(String message) => print('${dcli.green('✔')} $message');

  /// `✖ message` in red, with an optional grey [hint] line below.
  static void error(String message, {String? hint}) {
    print('${dcli.red('✖')} ${dcli.red(message)}');
    if (hint != null) print(dcli.grey('  $hint'));
  }

  /// `! message` in yellow, with an optional grey [hint] line below.
  static void warning(String message, {String? hint}) {
    print('${dcli.yellow('!')} ${dcli.yellow(message)}');
    if (hint != null) print(dcli.grey('  $hint'));
  }

  /// A `›  label   command` line for "next steps" lists.
  static String nextStep(String label, String command, {int width = 26}) =>
      '  ${dcli.grey('›')} ${label.padRight(width)}${dcli.cyan(command)}';

  /// Formats a step counter such as `[2/5]`.
  static String stepLabel(int current, int total) =>
      dcli.grey('[$current/$total]');

  static String _identity(String s) => s;

  static final _ansi = RegExp(r'\x1B\[[0-9;]*m');

  /// Length of [text] as displayed, ignoring ANSI colour codes.
  static int _visibleLength(String text) =>
      text.replaceAll(_ansi, '').runes.length;
}

/// An animated terminal spinner. Falls back to plain log lines when stdout is
/// not an interactive terminal.
class Spinner {
  Spinner(this.message, {this.prefix});

  final String message;
  final String? prefix;

  static const _frames = ['⠋', '⠙', '⠹', '⠸', '⠼', '⠴', '⠦', '⠧', '⠇', '⠏'];
  static const _hideCursor = '\x1B[?25l';
  static const _showCursor = '\x1B[?25h';
  static const _clearLine = '\r\x1B[2K';

  final _stopwatch = Stopwatch();
  Timer? _timer;
  StreamSubscription<ProcessSignal>? _sigint;
  int _frame = 0;

  bool get _interactive => TerminalUi.isInteractive;

  String get _label => prefix == null ? message : '$prefix $message';

  void start() {
    _stopwatch.start();
    if (!_interactive) {
      print('${dcli.blue('•')} $_label...');
      return;
    }
    stdout.write(_hideCursor);
    // Make sure the cursor comes back if the user hits Ctrl+C mid-task.
    try {
      _sigint = ProcessSignal.sigint.watch().listen((_) {
        _stop();
        stdout.writeln();
        exit(130);
      });
    } catch (_) {
      // Signal watching is not supported on every platform.
    }
    _render();
    _timer = Timer.periodic(const Duration(milliseconds: 80), (_) => _render());
  }

  void _render() {
    final frame = dcli.cyan(_frames[_frame++ % _frames.length]);
    stdout.write('$_clearLine$frame $_label ${dcli.grey(_elapsed())}');
  }

  String _elapsed() {
    final ms = _stopwatch.elapsedMilliseconds;
    if (ms < 60000) return '${(ms / 1000).toStringAsFixed(1)}s';
    final m = ms ~/ 60000;
    final s = (ms % 60000) ~/ 1000;
    return '${m}m ${s}s';
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
    _sigint?.cancel();
    _sigint = null;
    _stopwatch.stop();
    if (_interactive) stdout.write('$_clearLine$_showCursor');
  }

  void success([String? text]) {
    _stop();
    print('${dcli.green('✔')} ${text ?? _label} ${dcli.grey(_elapsed())}');
  }

  void fail([String? text]) {
    _stop();
    print('${dcli.red('✖')} ${text ?? _label} ${dcli.grey(_elapsed())}');
  }
}
