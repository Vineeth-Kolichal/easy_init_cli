# easy_init_cli update plan — Clean Architecture (tdd-brf) template

This brings the staged changes from the reference project into the **Clean Architecture – BLoC – Feature wise** (`tdd-brf`) templates of easy_init_cli.

- **Reference project (source of truth):** `/Users/akshara/Vineeth/Flutter/Test/clean`. The changes are staged, so `git diff --cached` there shows them.
- **CLI version this was mapped against:** `easy_init_cli 1.3.1` (`~/.pub-cache/hosted/pub.dev/easy_init_cli-1.3.1`). Paths below are relative to the CLI repo root.
- **Scope:** only the `tdd-brf` structure, plus `easy create services` (FCM), which every architecture shares. **MVVM and MVC-GetX must keep working unchanged.** Several template variables are shared with MVVM; see §0.
- **Code:** §10 has the full **Previous** and **Updated** content of every changed file, and the full content of every new file, ready to copy.

---

## 0. Before you start: rules for template edits

1. **Shared templates.** Don't edit these in place; MVVM uses them too. Create `tdd-brf`-only copies instead:
   - `themeExtContent` (`lib/core/structure/common_file_contents/misc_content.dart`), used by `mvvm_structure.dart:207` and `tdd_clean_structure.dart:297`.
   - `theme` (barrel, `lib/core/structure/common_file_contents/theme_content.dart:301`), used by `mvvm_structure.dart:247` and `tdd_clean_structure.dart:332`.
2. **String escaping.** Templates are Dart `'''…'''` strings, so `$` gets interpolated.
   - For files that need no CLI interpolation (all `.md` files, the theme files, the widgets), use **raw strings `r'''…'''`** and paste the file contents unchanged.
   - Files from the reference project that contain a literal `$`, which you must escape as `\$` if you don't use a raw string:
     - `lib/features/sample/presentation/screens/sample_screen.dart`: 3 occurrences (`v${state.cliDetails…}`, `Message: ${data…}`, `Server: ${data…}`);
     - `lib/core/services/fcm_services.dart`: 1 (`$e`);
     - `ai_docs/api_flow_guide.md`: 3 (inside a code fence).
   - Templates that use `${CreateFeature.featureName…}` must stay normal (non-raw) strings.
3. **Directories.** `createFiles()` (`lib/functions/create.dart`) does not create parent folders. Every new folder must be added to `directoryStructure` in `tdd_clean_structure.dart` so that `createListDirectories()` creates it first.
4. Don't add `configure_injection.config.dart` as a template. `build_runner` regenerates it at the end of `easy init`, and it will pick up `ThemeCubit` automatically.

---

## 1. Theme system rewrite

All template variables are in `lib/core/structure/tdd_clean_structure/file_contents/clean_architecture_new_contents.dart` unless noted. The FileModels are in the `coreFiles` getter of `lib/core/structure/tdd_clean_structure/tdd_clean_structure.dart`.

| Project file | Action | CLI template |
|---|---|---|
| `lib/core/theme/app_palette.dart` | **NEW** | Add `cleanAppPaletteContent`, plus a `FileModel(_getDir(CleanDirName.theme).path, "app_palette.dart", cleanAppPaletteContent)` |
| `lib/core/theme/theme_cubit.dart` | **NEW** | Add `cleanThemeCubitContent`, plus a FileModel `"theme_cubit.dart"` in the theme dir |
| `lib/core/theme/app_colors.dart` | **REPLACE** | `cleanColorsContent` (line ~230) |
| `lib/core/theme/app_theme.dart` | **REPLACE** | `cleanThemeContent` (line ~309) |
| `lib/core/theme/theme.dart` | **REPLACE (tdd only)** | Add `cleanThemeBarrelContent` and point the tdd FileModel at it instead of the shared `theme`. Leave `theme` unchanged for MVVM. |
| `lib/core/theme/theme_service.dart` | **DELETE** | Remove the `"theme_service.dart"` / `cleanThemeServiceContent` FileModel from tdd `coreFiles`. Delete `cleanThemeServiceContent` only if nothing else uses it (MVVM has its own theme service). |
| `lib/core/extensions/theme_ext.dart` | **REPLACE (tdd only)** | Add `cleanThemeExtContent` and point the tdd FileModel at it. Leave the shared `themeExtContent` for MVVM. |
| `lib/app.dart` | **REPLACE** | `cleanAppContent` (line 1) |

What changed, so the reason for each template is clear:
- **`AppPalette`** is the only place with raw hex values.
- **`ColorScheme`** handles the Material roles. It is seeded from `AppPalette.brandBlue`, with primary, surface and error pinned so the brand colours stay exact.
- **`AppColors`** is now a `ThemeExtension` with only app-specific, **non-null** tokens: `success`, `onSuccess`, `warning`, `onWarning`, `textMuted` and `border`. It has `static const light`/`dark` and a complete `copyWith`/`lerp`.
  - Removed: `primary`, `secondary`, `surfaceColor`, `onSurface`, `appBarColor`, `contentBorder`, `subtext`, `cardBg`, `errorRed`, `kBlack`, `kWhite`.
- **`AppTheme`** is now an `abstract final class` with cached `static final light`/`dark`.
  - Added component themes: elevated and filled buttons, input decoration, dialog, snackbar, card, app bar, bottom nav.
  - Removed the legacy `buttonTheme` and `brightness`, and replaced `withOpacity` with `withValues`.
- **`ThemeCubit`** (`Cubit<ThemeMode>`, `@lazySingleton`) replaces the static `ThemeService` `ValueNotifier<bool>`. It starts in `ThemeMode.light` and **isn't saved**; there's a TODO in `setThemeMode`.
- **`theme_ext.dart`:**
  - added `ColorScheme get colorScheme`;
  - `AppColors get appColors` is now non-null (`extension<AppColors>()!`);
  - **removed** `setThemeBasedColor`;
  - the text-style helpers are unchanged.
- **`app.dart`** provides `BlocProvider.value(value: getIt<ThemeCubit>())` and uses `BlocBuilder<ThemeCubit, ThemeMode>` with `theme: AppTheme.light, darkTheme: AppTheme.dark`. The `AppTextStyles`/`AppTheme(textTheme)` construction is gone.

New barrel (`cleanThemeBarrelContent`):
```dart
export './app_colors.dart';
export './app_palette.dart';
export './app_theme.dart';
export './theme_cubit.dart';
export './typography/typography.dart';
```

> `flutter_bloc` and `injectable` are already tdd dependencies, so `ThemeCubit` needs no new packages.

---

## 2. Common widgets & UI utils

| Project file | CLI template | Change summary |
|---|---|---|
| `lib/common/widgets/generic_button.dart` | `cleanGenericButtonContent` (~621) | Styling comes from `elevatedButtonTheme`; colours default to `colorScheme.primary/onPrimary`. `height`/`borderRadius` are now nullable overrides. Keeps its colour while loading. No `Colors.*`. |
| `lib/common/widgets/custom_text_field.dart` | `cleanCustomTextFieldContent` (~476) | Uses `inputDecorationTheme` with `errorText: state.errorText`. **Removed parameters** `primaryColor`, `surfaceColor`, `onSurfaceColor`. Icons use `appColors.textMuted`. |
| `lib/common/widgets/loading.dart` | `cleanLoadingContent` (~41) | Overlay uses `colorScheme.scrim`, the box uses `surfaceContainerHigh`. Dropped the `app_colors.dart` import. |
| `lib/common/ui_utils/snack_bar.dart` | `cleanSnackBarContent` (~444) | Error uses `colorScheme.error/onError`, success uses `appColors.success/onSuccess`. Shape and behaviour come from `snackBarTheme`. |

---

## 3. Sample feature

| Project file | CLI template | Change summary |
|---|---|---|
| `lib/features/sample/presentation/screens/sample_screen.dart` | `cleanSampleScreenContent` (~715) | Toggle via `context.read<ThemeCubit>().toggle(Theme.of(context).brightness)`. `MultiBlocListener`, with a `listenWhen` per `userResponse`/`userError`/`cliError` (fixes repeated snackbars). `_textController` is disposed. All `?.`/`??` colour fallbacks removed. The dialog uses `dialogTheme`. Imports `core/theme/theme_cubit.dart` instead of `theme_service.dart`. **Escape the 3 `$`** (see §0). |
| `lib/features/sample/presentation/widgets/header_section.dart` | `cleanHeaderSectionContent` (~929) | Uses `context.colorScheme.primary`; no fallbacks. |

---

## 4. `easy create services`: FCM

| Project file | CLI template |
|---|---|
| `lib/core/services/fcm_services.dart` | `fcmServicesContent` in `lib/core/structure/common_file_contents/misc_content.dart` (written by `createFcmHelper()` in `lib/commands/create_services/create_services.dart`) |

Shared by all architectures; the change itself doesn't depend on architecture. Summary:
- Top-level `@pragma('vm:entry-point') firebaseMessagingBackgroundHandler`, registered with `FirebaseMessaging.onBackgroundMessage`.
- An `_isInitialized` guard; local notifications are initialized before FCM.
- An explicit Android channel (`high_importance_channel`), created up front.
- `getNotificationAppLaunchDetails()` handling, and safe payload decoding (`_handlePayload`).
- Foreground notifications shown only on Android; data-only messages are skipped.
- Typo fixes (`_showForegroundNotification`, `_localNotifications`).
- Uses the **named-parameter API of flutter_local_notifications `^23.0.1`**, the version in the reference project (`initialize(settings: …)`, `show(id:, title:, body:, notificationDetails:)`). `getToken()` carries `// ignore: deprecated_member_use`.
- **Escape `$e`** → `\$e`.
- Older plugin versions use positional parameters. Make sure `create services` installs a version that has the named API, or pin it.

---

## 5. Dependencies (`easy init`, tdd case)

In `lib/commands/init/init.dart` (choice 1, `TddCleanStructure`), also install the `integration_test` SDK package. It can't go in the `--dev` list because `ShellUtils.addDependencies` runs `flutter pub add --dev $devDependencies`, and `--dev` can't be combined with an SDK descriptor. Add a separate call:
```bash
flutter pub add 'dev:integration_test:{"sdk":"flutter"}'
```
(This syntax was verified with `--dry-run` on the reference project. Make sure the quotes survive however `ShellUtils.run` splits arguments; passing an argument list to `Process.run` is safest.)

Don't add `bloc_test`. It fails to resolve against the analyzer version that `flutter_test` pins on the current SDK (Dart 3.13 / Flutter 3.47). The docs tell agents to test blocs with `mocktail` and `bloc.stream`.

---

## 6. AI-tool docs, skills and rules (new)

### 6.1 `ai_docs/` (template: `lib/core/structure/tdd_clean_structure/file_contents/ai_docs_content.dart`)

| Project file | Action | CLI template |
|---|---|---|
| `ai_docs/styling_guide.md` | REPLACE | `stylingGuideArgs` (tdd file; MVVM has its own const of the same name in `mvvm_ai_docs_content.dart`, so leave that one alone) |
| `ai_docs/api_flow_guide.md` | REPLACE | `apiFlowGuideArgs`. It now documents scaffolding with `easy create feature:<name>` and the `<Feature>RepoImpl` naming. Escape the `$`. |
| `ai_docs/ui_guide.md` | NEW | `uiGuideArgs`, plus a FileModel in `_getDir(CleanDirName.aiDocs)` |
| `ai_docs/testing_guide.md` | NEW | `testingGuideArgs`, plus a FileModel in the aiDocs dir |

### 6.2 Root agent files and tool folders

Add these templates (suggested new file: `lib/core/structure/tdd_clean_structure/file_contents/ai_agent_content.dart`), the directory entries, and the FileModels:

| Project file | Template const | Directory key to add to `directoryStructure` |
|---|---|---|
| `AGENTS.md` | `agentsMdArgs` | (root: `Directory.current.path`, same as README) |
| `CLAUDE.md` | `claudeMdArgs` (it contains `@AGENTS.md`, which is a Claude Code import, not a typo) | root |
| `.claude/skills/create-feature/SKILL.md` | `createFeatureSkillArgs` | `CleanDirName.skillCreateFeature` → `.claude/skills/create-feature` |
| `.claude/skills/api-integration/SKILL.md` | `apiIntegrationSkillArgs` | `.claude/skills/api-integration` |
| `.claude/skills/build-ui/SKILL.md` | `buildUiSkillArgs` | `.claude/skills/build-ui` |
| `.claude/skills/write-tests/SKILL.md` | `writeTestsSkillArgs` | `.claude/skills/write-tests` |
| `.agents/rules/architecture.md` | `agentRuleArchitectureArgs` | `CleanDirName.agentRules` → `.agents/rules` |
| `.agents/rules/theming.md` | `agentRuleThemingArgs` | same |
| `.agents/rules/ui-structure.md` | `agentRuleUiStructureArgs` | same |
| `.agents/rules/testing.md` | `agentRuleTestingArgs` | same |

Notes:
- Keep the YAML frontmatter exactly, including the `---` lines: `name`/`description` for skills, and `trigger`/`globs` for Antigravity rules.
- These docs say: UI files ≤ 250 lines (350 hard maximum); feature widgets go in `<feature>/presentation/widgets`, shared ones in `common/widgets`; unit, widget and integration tests are required before a task is done; features are scaffolded via `easy create feature:<name>`.
- Antigravity has historically read `.agent/rules/` (singular). Check which path the current Antigravity reads. If unsure, generate both, or make the folder name a constant.
- Consider a `README.md` (`readmeContentArgs`) section that lists these AI files.

---

## 7. `easy create feature` follow-ups (recommended; not yet in the reference project)

Template: `lib/core/structure/tdd_clean_structure/file_contents/tdd_common_content.dart`; file list: `featureFiles` in `tdd_clean_structure.dart`.

1. **Naming mismatch.** The sample feature generates `sample_repository_impl.dart` / `SampleRepositoryImpl`, but `create feature` generates `<name>_repo_impl.dart` / `<Name>RepoImpl`. The docs now follow the `create feature` naming. Pick one; then either change the sample templates (`cleanSampleRepositoryImplContent` and its FileModel) or `repoImplContent` plus the docs.
2. **`repoImplContent`:** make the data-source field `final`, and remove the duplicate `@injectable` next to `@LazySingleton(as: …)`. Do the same in `dataSourceContent`.
3. **`screenContent`:** consider generating a `Scaffold` instead of `Placeholder()`.
4. **Bloc scaffold (optional):** generate `presentation/blocs/<name>_bloc/` with freezed `_bloc`/`_event`/`_state`, matching `ai_docs/api_flow_guide.md`.
5. **Test scaffolds (optional):** generate `test/features/<name>/…` and `integration_test/<name>_flow_test.dart` stubs, matching `ai_docs/testing_guide.md`.

---

## 8. Not part of this update
- `configure_injection.config.dart` is regenerated by build_runner.
- The deletion of `test/widget_test.dart` is unstaged in the reference project, so it isn't included.
  - Consider having `easy init` remove or replace the default counter `test/widget_test.dart` that `flutter create` generates. It doesn't compile against the generated `main.dart`.

---

## 9. Verification (in the CLI repo)
1. `dart analyze` passes in the CLI repo.
2. `flutter create tmp_app && cd tmp_app && easy init`, then choose **1 (Clean Architecture)**. Then:
   - `diff -r` `lib/`, `ai_docs/`, `.claude/`, `.agents/`, `AGENTS.md` and `CLAUDE.md` against the reference project. The only expected differences are generated files and the project name.
   - `flutter analyze` reports 0 errors.
   - `grep -rnE "(^|[^A-Za-z])Colors\.|Color\(0x|withOpacity|appColors\?" lib --include='*.dart' | grep -v -e app_palette.dart -e Colors.transparent` returns nothing.
   - `configure_injection.config.dart` registers `ThemeCubit`.
   - `integration_test` is in `dev_dependencies`.
   - Run the app. It starts light, the toggle switches dark and back, and the brand blue is identical on the button, the focused field and the dialog title.
3. `easy create services` → FCM: the file matches the reference and compiles (with the Firebase packages installed).
4. `easy create feature:order`: the folders and stubs match the description in `ai_docs/api_flow_guide.md`.
5. Repeat step 2 with **choice 2 (MVVM)** and confirm its output is **unchanged** from 1.3.1. That proves the shared `themeExtContent` and `theme` weren't touched.

---

## 10. Code reference (copy-ready)

Full file contents taken from the reference project's git index (the staged state).
- **Previous**: the version from the last commit, which is the current easy_init_cli 1.3.1 output. It is collapsed for modified files.
- **Updated**: the new version to put into the template.
- **New** files have only an Updated block, and **deleted** files only a Previous block.

Before pasting into a Dart `'''` template, apply the escaping rules in §0: use `r'''` raw strings, or escape `$` as `\$`.

### 10.1 Theme (§1)

#### `lib/core/theme/app_palette.dart` — NEW

**Updated:**

````dart
import 'package:flutter/material.dart';

/// Raw brand colour values.
///
/// This is the **only** place hex colour values should live. Widgets must never
/// use [AppPalette] directly — read colours from `context.colorScheme`
/// (Material roles) or `context.appColors` (app-specific roles) instead, so
/// light/dark mode keeps working.
///
/// To rebrand the app, change the values here.
abstract final class AppPalette {
  //TODO: replace with your brand colours
  // Brand
  static const Color brandBlue = Color(0xFF135BEC);
  static const Color brandMint = Color(0xFFD3F5B7);
  static const Color brandTeal = Color(0xFF1DE9B6);

  // Neutrals
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color grey50 = Color(0xFFF6F6F8);
  static const Color slate300 = Color(0xFFCBD5E1);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate700 = Color(0xFF334155);
  static const Color dark800 = Color(0xFF1F1F1F);
  static const Color dark900 = Color(0xFF101622);

  // Status
  static const Color errorLight = Color(0xFFFF3B30);
  static const Color errorDark = Color(0xFFFF453A);
  static const Color successLight = Color(0xFF2E7D32);
  static const Color successDark = Color(0xFF66BB6A);
  static const Color warningLight = Color(0xFFED6C02);
  static const Color warningDark = Color(0xFFFFA726);
}
````

#### `lib/core/theme/theme_cubit.dart` — NEW

**Updated:**

````dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// Holds the app's current [ThemeMode].
///
/// The selected mode is **not persisted**. To remember the user's choice,
/// inject a storage service (e.g. `SharedPrefsServices`), read the saved mode
/// in the constructor / an `init()` method, and save it in [setThemeMode].
@lazySingleton
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(ThemeMode.light);

  void setThemeMode(ThemeMode mode) {
    //TODO: persist [mode] here if needed
    emit(mode);
  }

  /// Switches to the opposite of the brightness currently on screen.
  ///
  /// Pass `Theme.of(context).brightness` so this also works when the mode is
  /// [ThemeMode.system].
  void toggle(Brightness current) {
    setThemeMode(
      current == Brightness.dark ? ThemeMode.light : ThemeMode.dark,
    );
  }
}
````

#### `lib/core/theme/app_colors.dart` — MODIFIED

<details><summary>Previous</summary>

````dart
import 'package:flutter/material.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  //TODO: Add branding based theme colors
  final Color? primary;
  final Color? secondary;

  //Utility colors
  final Color? surfaceColor;
  final Color? onSurface;
  final Color? appBarColor;
  final Color? contentBorder;
  final Color? subtext;
  final Color? cardBg;
  final Color? errorRed;

  //constant colors
  final Color kBlack;
  final Color kWhite;

  const AppColors({
    required this.primary,
    required this.secondary,
    required this.surfaceColor,
    required this.onSurface,
    required this.appBarColor,
    required this.contentBorder,
    required this.subtext,
    this.cardBg,
    this.errorRed,
    this.kBlack = Colors.black,
    this.kWhite = Colors.white,
  });

  @override
  AppColors copyWith({
    Color? primary,
    Color? secondary,
    Color? surfaceColor,
    Color? onSurface,
    Color? appBarColor,
    Color? contentBorder,
    Color? subtext,
    Color? cardBg,
    Color? errorRed,
  }) {
    return AppColors(
      primary: primary ?? this.primary,
      secondary: secondary ?? this.secondary,
      surfaceColor: surfaceColor ?? this.surfaceColor,
      onSurface: onSurface ?? this.onSurface,
      appBarColor: appBarColor ?? this.appBarColor,
      contentBorder: contentBorder ?? this.contentBorder,
      subtext: subtext ?? this.subtext,
      cardBg: cardBg ?? this.cardBg,
      errorRed: errorRed ?? this.errorRed,
    );
  }

  @override
  AppColors lerp(covariant ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      primary: Color.lerp(primary, other.primary, t),
      secondary: Color.lerp(secondary, other.secondary, t),
      surfaceColor: Color.lerp(surfaceColor, other.surfaceColor, t),
      onSurface: Color.lerp(onSurface, other.onSurface, t),
      appBarColor: Color.lerp(appBarColor, other.appBarColor, t),
      contentBorder: Color.lerp(contentBorder, other.contentBorder, t),
      subtext: Color.lerp(subtext, other.subtext, t),
      cardBg: Color.lerp(cardBg, other.cardBg, t),
      errorRed: Color.lerp(errorRed, other.errorRed, t),
    );
  }
}
````

</details>

**Updated:**

````dart
import 'package:flutter/material.dart';

import 'app_palette.dart';

/// App-specific colour roles that Material's [ColorScheme] does not provide.
///
/// Standard roles (primary, surface, onSurface, error, outline, scrim, ...)
/// come from `context.colorScheme`. Only add a token here when no
/// [ColorScheme] role fits.
///
/// Access with `context.appColors`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  //TODO: add your app-specific colour tokens
  final Color success;
  final Color onSuccess;
  final Color warning;
  final Color onWarning;

  /// Secondary / helper text.
  final Color textMuted;

  /// Borders of inputs, cards and dividers.
  final Color border;

  const AppColors({
    required this.success,
    required this.onSuccess,
    required this.warning,
    required this.onWarning,
    required this.textMuted,
    required this.border,
  });

  static const AppColors light = AppColors(
    success: AppPalette.successLight,
    onSuccess: AppPalette.white,
    warning: AppPalette.warningLight,
    onWarning: AppPalette.white,
    textMuted: AppPalette.slate500,
    border: AppPalette.slate300,
  );

  static const AppColors dark = AppColors(
    success: AppPalette.successDark,
    onSuccess: AppPalette.black,
    warning: AppPalette.warningDark,
    onWarning: AppPalette.black,
    textMuted: AppPalette.slate400,
    border: AppPalette.slate700,
  );

  @override
  AppColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? warning,
    Color? onWarning,
    Color? textMuted,
    Color? border,
  }) {
    return AppColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      textMuted: textMuted ?? this.textMuted,
      border: border ?? this.border,
    );
  }

  @override
  AppColors lerp(covariant ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
    );
  }
}
````

#### `lib/core/theme/app_theme.dart` — MODIFIED

<details><summary>Previous</summary>

````dart
import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTheme {
  final TextTheme textTheme;

  const AppTheme(this.textTheme);

  //Light theme Colors
  static AppColors lightThemeColors() => const AppColors(
    primary: Color(0xFF135BEC),
    secondary: Color(0xFFD3F5B7),
    surfaceColor: Color(0xFFF6F6F8),
    onSurface: Color(0xFF000000),
    appBarColor: Color(0xFFFFFFFF),
    contentBorder: Color(0xFF334155),
    subtext: Color(0xFF64748B),
    cardBg: Color(0xFFFFFFFF),
    errorRed: Color(0xFFFF3B30),
  );
  // Light theme ColorScheme
  static ColorScheme lightScheme() {
    return ColorScheme.fromSeed(
      seedColor: const Color(0xFF135BEC),
      brightness: Brightness.light,
      errorContainer: const Color(0xFFFFF2EC),
      onErrorContainer: const Color(0xFFF44336),
    );
  }

  ThemeData light() {
    return theme(lightScheme(), lightThemeColors());
  }

  //Dark Theme colors
  static AppColors darkThemeColors() => const AppColors(
    primary: Color(0xFF135BEC),
    secondary: Color(0xFF1DE9B6),
    surfaceColor: Color(0xFF101622),
    onSurface: Color(0xFFFFFFFF),
    appBarColor: Color(0xFF1F1F1F),
    contentBorder: Color(0xFF334155),
    subtext: Color(0xFF64748B),
    cardBg: Color(0xFF1F1F1F),
    errorRed: Color(0xFFFF453A),
  );

  //Dark ColorScheme
  static ColorScheme darkScheme() {
    return ColorScheme.fromSeed(
      seedColor: const Color(0xFF135BEC),
      brightness: Brightness.dark,
      error: const Color(0xFFCF6679),
      onError: const Color(0xFF1E1213),
      errorContainer: const Color(0xFF8E001A),
      onErrorContainer: const Color(0xFFFFDAD6),
    );
  }

  ThemeData dark() {
    return theme(darkScheme(), darkThemeColors());
  }

  ThemeData theme(ColorScheme colorScheme, AppColors appColors) => ThemeData(
    //Material 3 style
    useMaterial3: true,

    // Theme mode
    brightness: colorScheme.brightness,

    //Color scheme -set of all colors
    colorScheme: colorScheme,

    //Theme extensions
    extensions: <ThemeExtension<dynamic>>[appColors],

    //Default font family
    // fontFamily: FontFamily.inter,

    //Text theme for configure typography of app
    textTheme: textTheme.apply(
      bodyColor: colorScheme.onSurface,
      displayColor: appColors.primary,
    ),

    //Scffold background color of the app
    scaffoldBackgroundColor: appColors.surfaceColor,

    //Canvas color
    canvasColor: colorScheme.surfaceContainer,

    //Bottom navigation bar theme
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      elevation: 0,
      backgroundColor: appColors.surfaceColor,
      selectedItemColor: appColors.primary,
      unselectedItemColor: appColors.onSurface?.withOpacity(0.5),
      showSelectedLabels: false,
      showUnselectedLabels: false,
      type: BottomNavigationBarType.fixed,
    ),

    //Button theme
    buttonTheme: ButtonThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(45)),
    ),

    //Appbar theme
    appBarTheme: AppBarTheme(
      scrolledUnderElevation: 0,
      backgroundColor: appColors.appBarColor,
      iconTheme: IconThemeData(color: appColors.onSurface),
    ),
  );
}
````

</details>

**Updated:**

````dart
import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_palette.dart';
import 'typography/app_text_styles.dart';

/// Builds the app's light and dark [ThemeData].
///
/// Both themes are built once and cached. Style widgets here through component
/// themes (buttons, inputs, dialogs, ...) instead of styling each widget by
/// hand, so screens only need `Theme.of(context)`.
abstract final class AppTheme {
  static final ThemeData light = _build(_lightScheme, AppColors.light);
  static final ThemeData dark = _build(_darkScheme, AppColors.dark);

  // Seeded tonal palette, with the brand colours pinned so they are exact.
  static final ColorScheme _lightScheme = ColorScheme.fromSeed(
    seedColor: AppPalette.brandBlue,
    brightness: Brightness.light,
  ).copyWith(
    primary: AppPalette.brandBlue,
    onPrimary: AppPalette.white,
    secondary: AppPalette.brandMint,
    surface: AppPalette.grey50,
    surfaceContainer: AppPalette.white,
    onSurface: AppPalette.black,
    error: AppPalette.errorLight,
    onError: AppPalette.white,
  );

  static final ColorScheme _darkScheme = ColorScheme.fromSeed(
    seedColor: AppPalette.brandBlue,
    brightness: Brightness.dark,
  ).copyWith(
    primary: AppPalette.brandBlue,
    onPrimary: AppPalette.white,
    secondary: AppPalette.brandTeal,
    surface: AppPalette.dark900,
    surfaceContainer: AppPalette.dark800,
    onSurface: AppPalette.white,
    error: AppPalette.errorDark,
    onError: AppPalette.white,
  );

  static ThemeData _build(ColorScheme scheme, AppColors appColors) {
    final textTheme = AppTextStyles.getTextTheme().apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );
    const radius = BorderRadius.all(Radius.circular(16));

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      extensions: <ThemeExtension<dynamic>>[appColors],
      // fontFamily: FontFamily.inter,
      textTheme: textTheme,
      scaffoldBackgroundColor: scheme.surface,
      canvasColor: scheme.surfaceContainer,

      appBarTheme: AppBarTheme(
        scrolledUnderElevation: 0,
        backgroundColor: scheme.surfaceContainer,
        foregroundColor: scheme.onSurface,
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          elevation: 0,
          minimumSize: const Size.fromHeight(56),
          shape: const RoundedRectangleBorder(borderRadius: radius),
          textStyle: textTheme.labelLarge?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          shape: const RoundedRectangleBorder(borderRadius: radius),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        contentPadding: const EdgeInsets.all(16),
        hintStyle: textTheme.bodyMedium?.copyWith(color: appColors.textMuted),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: appColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.primary),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.error),
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        shape: const RoundedRectangleBorder(borderRadius: radius),
      ),

      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
      ),

      cardTheme: CardThemeData(
        color: scheme.surfaceContainer,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: radius),
      ),

      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        elevation: 0,
        backgroundColor: scheme.surface,
        selectedItemColor: scheme.primary,
        unselectedItemColor: scheme.onSurface.withValues(alpha: 0.5),
        showSelectedLabels: false,
        showUnselectedLabels: false,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
````

#### `lib/core/theme/theme.dart` — MODIFIED

<details><summary>Previous</summary>

````dart
export './app_colors.dart';
export './typography/typography.dart';
export './app_theme.dart';
````

</details>

**Updated:**

````dart
export './app_colors.dart';
export './app_palette.dart';
export './app_theme.dart';
export './theme_cubit.dart';
export './typography/typography.dart';
````

#### `lib/core/theme/theme_service.dart` — DELETED

**Previous (remove from template):**

````dart
import 'package:flutter/material.dart';

class ThemeService {
  static ValueNotifier<bool> isDarkThemeNotifier = ValueNotifier<bool>(false);

  static void toggleTheme() {
    isDarkThemeNotifier.value = !isDarkThemeNotifier.value;
  }

  static void setTheme({required bool isDark}) {
    isDarkThemeNotifier.value = isDark;
  }
}
````

#### `lib/core/extensions/theme_ext.dart` — MODIFIED

<details><summary>Previous</summary>

````dart
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// [TextThemeExt] - A custom extension on `BuildContext` to access
/// TextStyle easily with build context
extension TextThemeExt on BuildContext {
  TextTheme textTheme() => Theme.of(this).textTheme;

  TextStyle displayLarge(
          {Color? color, double? fontSize, FontWeight? fontWeight}) =>
      Theme.of(this)
          .textTheme
          .displayLarge!
          .copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight);

  TextStyle displayMedium(
          {Color? color, double? fontSize, FontWeight? fontWeight}) =>
      Theme.of(this)
          .textTheme
          .displayMedium!
          .copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight);

  TextStyle displaySmall(
          {Color? color, double? fontSize, FontWeight? fontWeight}) =>
      Theme.of(this)
          .textTheme
          .displaySmall!
          .copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight);

  TextStyle headlineLarge(
          {Color? color, double? fontSize, FontWeight? fontWeight}) =>
      Theme.of(this)
          .textTheme
          .headlineLarge!
          .copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight);

  TextStyle headlineMedium(
          {Color? color, double? fontSize, FontWeight? fontWeight}) =>
      Theme.of(this)
          .textTheme
          .headlineMedium!
          .copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight);

  TextStyle headlineSmall(
          {Color? color, double? fontSize, FontWeight? fontWeight}) =>
      Theme.of(this)
          .textTheme
          .headlineSmall!
          .copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight);

  TextStyle titleLarge(
          {Color? color, double? fontSize, FontWeight? fontWeight}) =>
      Theme.of(this)
          .textTheme
          .titleLarge!
          .copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight);

  TextStyle titleMedium(
          {Color? color, double? fontSize, FontWeight? fontWeight}) =>
      Theme.of(this)
          .textTheme
          .titleMedium!
          .copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight);

  TextStyle titleSmall(
          {Color? color, double? fontSize, FontWeight? fontWeight}) =>
      Theme.of(this)
          .textTheme
          .titleSmall!
          .copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight);

  TextStyle bodyLarge(
          {Color? color, double? fontSize, FontWeight? fontWeight}) =>
      Theme.of(this)
          .textTheme
          .bodyLarge!
          .copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight);

  TextStyle bodyMedium(
          {Color? color, double? fontSize, FontWeight? fontWeight}) =>
      Theme.of(this)
          .textTheme
          .bodyMedium!
          .copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight);

  TextStyle bodySmall(
          {Color? color, double? fontSize, FontWeight? fontWeight}) =>
      Theme.of(this)
          .textTheme
          .bodySmall!
          .copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight);

  TextStyle labelSmall(
          {Color? color, double? fontSize, FontWeight? fontWeight}) =>
      Theme.of(this)
          .textTheme
          .labelSmall!
          .copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight);

  TextStyle labelMedium(
          {Color? color, double? fontSize, FontWeight? fontWeight}) =>
      Theme.of(this)
          .textTheme
          .labelMedium!
          .copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight);

  TextStyle labelLarge(
          {Color? color, double? fontSize, FontWeight? fontWeight}) =>
      Theme.of(this)
          .textTheme
          .labelLarge!
          .copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight);
}


extension ThemeContext on BuildContext {
  ThemeData get theme => Theme.of(this);
  bool get isDarkTheme => Theme.of(this).brightness == Brightness.dark;
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;

  ///
  ///[setThemeBasedColor] accepts two colors as parameters [darkThemeColor]
  ///and [lightThemeColor], if current app theme is Dark then [darkThemeColor]
  ///will return else [lightThemeColor] will return.
  ///```
  /// //Example
  /// ----------
  /// Container(
  ///   height:100,
  ///   width:100,
  ///   color:context.setThemeBasedColor(
  ///     darkThemeColor:Colors.white,
  ///     lightThemeColor:Colors.black,
  ///    ),
  ///   ),
  ///  // The color of container will be black if theme is Dark else white.
  /// ```
  Color? setThemeBasedColor(
      {required Color? darkThemeColor, required Color? lightThemeColor}) {
    bool isDarkTheme = Theme.of(this).brightness == Brightness.dark;
    if (isDarkTheme) {
      return darkThemeColor;
    } else {
      return lightThemeColor;
    }
  }

  AppColors? get appColors => Theme.of(this).extension<AppColors>();
}


````

</details>

**Updated:**

````dart
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// [TextThemeExt] - A custom extension on `BuildContext` to access
/// TextStyle easily with build context
extension TextThemeExt on BuildContext {
  TextTheme textTheme() => Theme.of(this).textTheme;

  TextStyle displayLarge(
          {Color? color, double? fontSize, FontWeight? fontWeight}) =>
      Theme.of(this)
          .textTheme
          .displayLarge!
          .copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight);

  TextStyle displayMedium(
          {Color? color, double? fontSize, FontWeight? fontWeight}) =>
      Theme.of(this)
          .textTheme
          .displayMedium!
          .copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight);

  TextStyle displaySmall(
          {Color? color, double? fontSize, FontWeight? fontWeight}) =>
      Theme.of(this)
          .textTheme
          .displaySmall!
          .copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight);

  TextStyle headlineLarge(
          {Color? color, double? fontSize, FontWeight? fontWeight}) =>
      Theme.of(this)
          .textTheme
          .headlineLarge!
          .copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight);

  TextStyle headlineMedium(
          {Color? color, double? fontSize, FontWeight? fontWeight}) =>
      Theme.of(this)
          .textTheme
          .headlineMedium!
          .copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight);

  TextStyle headlineSmall(
          {Color? color, double? fontSize, FontWeight? fontWeight}) =>
      Theme.of(this)
          .textTheme
          .headlineSmall!
          .copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight);

  TextStyle titleLarge(
          {Color? color, double? fontSize, FontWeight? fontWeight}) =>
      Theme.of(this)
          .textTheme
          .titleLarge!
          .copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight);

  TextStyle titleMedium(
          {Color? color, double? fontSize, FontWeight? fontWeight}) =>
      Theme.of(this)
          .textTheme
          .titleMedium!
          .copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight);

  TextStyle titleSmall(
          {Color? color, double? fontSize, FontWeight? fontWeight}) =>
      Theme.of(this)
          .textTheme
          .titleSmall!
          .copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight);

  TextStyle bodyLarge(
          {Color? color, double? fontSize, FontWeight? fontWeight}) =>
      Theme.of(this)
          .textTheme
          .bodyLarge!
          .copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight);

  TextStyle bodyMedium(
          {Color? color, double? fontSize, FontWeight? fontWeight}) =>
      Theme.of(this)
          .textTheme
          .bodyMedium!
          .copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight);

  TextStyle bodySmall(
          {Color? color, double? fontSize, FontWeight? fontWeight}) =>
      Theme.of(this)
          .textTheme
          .bodySmall!
          .copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight);

  TextStyle labelSmall(
          {Color? color, double? fontSize, FontWeight? fontWeight}) =>
      Theme.of(this)
          .textTheme
          .labelSmall!
          .copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight);

  TextStyle labelMedium(
          {Color? color, double? fontSize, FontWeight? fontWeight}) =>
      Theme.of(this)
          .textTheme
          .labelMedium!
          .copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight);

  TextStyle labelLarge(
          {Color? color, double? fontSize, FontWeight? fontWeight}) =>
      Theme.of(this)
          .textTheme
          .labelLarge!
          .copyWith(color: color, fontSize: fontSize, fontWeight: fontWeight);
}


extension ThemeContext on BuildContext {
  ThemeData get theme => Theme.of(this);
  bool get isDarkTheme => Theme.of(this).brightness == Brightness.dark;
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;

  /// Material colour roles (primary, surface, onSurface, error, ...).
  /// These already adapt to light/dark mode.
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  /// App-specific colour roles (success, warning, textMuted, border, ...).
  /// Registered on both light and dark themes in `AppTheme`.
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}


````

#### `lib/app.dart` — MODIFIED

<details><summary>Previous</summary>

````dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/dependency_injection/config/configure_injection.dart';
import 'core/routes/app_router.dart';
import 'core/theme/theme.dart';

import 'core/theme/theme_service.dart';
import 'features/sample/presentation/blocs/sample_bloc/sample_bloc.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    //Text styles
    TextTheme appTextTheme = AppTextStyles.getTextTheme();
    //Theme
    AppTheme theme = AppTheme(appTextTheme);
    return MultiBlocProvider(
      // Providing multiple blocs at the root of the widget tree
      providers: [BlocProvider(create: (context) => getIt<SampleBloc>())],
      child: ValueListenableBuilder(
        valueListenable: ThemeService.isDarkThemeNotifier,
        builder: (context, isDark, child) {
          return MaterialApp.router(
            title: "App title",
            themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
            theme: theme.light(),
            darkTheme: theme.dark(),
            routerConfig: AppRouter.router,
          );
        },
      ),
    );
  }
}
````

</details>

**Updated:**

````dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/dependency_injection/config/configure_injection.dart';
import 'core/routes/app_router.dart';
import 'core/theme/theme.dart';
import 'features/sample/presentation/blocs/sample_bloc/sample_bloc.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      // Providing multiple blocs at the root of the widget tree
      providers: [
        BlocProvider.value(value: getIt<ThemeCubit>()),
        BlocProvider(create: (context) => getIt<SampleBloc>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp.router(
            title: "App title",
            themeMode: themeMode,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            routerConfig: AppRouter.router,
          );
        },
      ),
    );
  }
}
````


### 10.2 Common widgets & UI utils (§2)

#### `lib/common/widgets/generic_button.dart` — MODIFIED

<details><summary>Previous</summary>

````dart
import 'package:flutter/material.dart';
import '../../core/extensions/theme_ext.dart';

class GenericButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String text;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double width;
  final double height;
  final double borderRadius;
  final bool isLoading;
  final IconData? icon;

  const GenericButton({
    super.key,
    required this.onPressed,
    required this.text,
    this.backgroundColor,
    this.foregroundColor,
    this.width = double.infinity,
    this.height = 56,
    this.borderRadius = 16,
    this.isLoading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final primary = backgroundColor ?? colors?.primary ?? Colors.green;
    final onPrimary = foregroundColor ?? Colors.white;

    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style:
            ElevatedButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: onPrimary,
              elevation: 0,
              shadowColor: primary.withValues(alpha: 0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
            ).copyWith(
              shadowColor: WidgetStateProperty.all(
                primary.withValues(alpha: 0.3),
              ),
              elevation: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.hovered) && !isLoading) {
                  return 8;
                }
                return 0;
              }),
            ),
        child: isLoading
            ? SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(onPrimary),
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    text,
                    style: context
                        .labelLarge(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: onPrimary,
                        )
                        .copyWith(letterSpacing: 0.5),
                  ),
                  if (icon != null) ...[
                    const SizedBox(width: 8),
                    Icon(icon, color: onPrimary, size: 20),
                  ],
                ],
              ),
      ),
    );
  }
}
````

</details>

**Updated:**

````dart
import 'package:flutter/material.dart';

/// Primary action button. Default look comes from
/// `ThemeData.elevatedButtonTheme` (see `AppTheme`); the colour/size
/// parameters are optional overrides.
class GenericButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String text;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double width;
  final double? height;
  final double? borderRadius;
  final bool isLoading;
  final IconData? icon;

  const GenericButton({
    super.key,
    required this.onPressed,
    required this.text,
    this.backgroundColor,
    this.foregroundColor,
    this.width = double.infinity,
    this.height,
    this.borderRadius,
    this.isLoading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final background = backgroundColor ?? colorScheme.primary;
    final foreground = foregroundColor ?? colorScheme.onPrimary;

    return SizedBox(
      width: width,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          // Keep the button coloured while loading instead of greying it out.
          disabledBackgroundColor: isLoading ? background : null,
          disabledForegroundColor: isLoading ? foreground : null,
          minimumSize: height != null ? Size.fromHeight(height!) : null,
          shape: borderRadius != null
              ? RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(borderRadius!),
                )
              : null,
        ).copyWith(
          shadowColor: WidgetStatePropertyAll(
            background.withValues(alpha: 0.3),
          ),
          elevation: WidgetStateProperty.resolveWith(
            (states) =>
                states.contains(WidgetState.hovered) && !isLoading ? 8 : 0,
          ),
        ),
        child: isLoading
            ? SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: foreground,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(text),
                  if (icon != null) ...[
                    const SizedBox(width: 8),
                    Icon(icon, size: 20),
                  ],
                ],
              ),
      ),
    );
  }
}
````

#### `lib/common/widgets/custom_text_field.dart` — MODIFIED

<details><summary>Previous</summary>

````dart
import 'package:flutter/material.dart';
import '../../core/extensions/theme_ext.dart';

class CustomTextField extends FormField<String> {
  final TextEditingController controller;
  final String hintText;
  final IconData? icon;
  final Widget? suffixIcon;
  final String? label;
  final bool isPassword;
  final bool isPasswordVisible;
  final VoidCallback? onVisibilityToggle;
  final Color? primaryColor;
  final Color? surfaceColor;
  final Color? onSurfaceColor;
  final TextInputType? keyboardType;
  final int? maxLines;

  CustomTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.icon,
    this.suffixIcon,
    this.label,
    this.isPassword = false,
    this.isPasswordVisible = false,
    this.onVisibilityToggle,
    this.primaryColor,
    this.surfaceColor,
    this.onSurfaceColor,
    this.keyboardType,
    super.validator,
    this.maxLines,
  }) : super(
         initialValue: controller.text,
         autovalidateMode: AutovalidateMode.onUserInteraction,
         builder: (FormFieldState<String> state) {
           return Builder(
             builder: (context) {
               final colors = context.appColors;
               final primary = primaryColor ?? colors?.primary ?? Colors.green;
               final onSurface =
                   onSurfaceColor ??
                   colors?.onSurface ??
                   Theme.of(context).colorScheme.onSurface;
               final errorColor =
                   colors?.errorRed ?? Theme.of(context).colorScheme.error;

               return Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   if (label != null) ...[
                     Align(
                       alignment: Alignment.centerLeft,
                       child: Padding(
                         padding: const EdgeInsets.only(left: 4),
                         child: Text(
                           label.toUpperCase(),
                           style: context.labelMedium(
                             color: onSurface.withValues(alpha: 0.8),
                             fontWeight: FontWeight.w500,
                           ),
                         ),
                       ),
                     ),
                     const SizedBox(height: 8),
                   ],
                   Container(
                     decoration: BoxDecoration(
                       borderRadius: BorderRadius.circular(16),
                       border: Border.all(
                         color: onSurface.withValues(alpha: 0.5),
                       ),
                     ),
                     child: TextField(
                       maxLines: isPassword ? 1 : maxLines,
                       controller: controller,
                       keyboardType: keyboardType,
                       obscureText: isPassword && !isPasswordVisible,
                       style: context.bodyMedium(color: onSurface),
                       cursorColor: primary,
                       onChanged: (text) {
                         state.didChange(text);
                       },
                       decoration: InputDecoration(
                         hintText: hintText,
                         hintStyle: context.bodyMedium(
                           color: onSurface.withValues(alpha: 0.5),
                         ),
                         prefixIcon: icon != null
                             ? Icon(
                                 icon,
                                 color: onSurface.withValues(alpha: 0.4),
                               )
                             : null,
                         suffixIcon:
                             suffixIcon ??
                             (isPassword
                                 ? IconButton(
                                     icon: Icon(
                                       isPasswordVisible
                                           ? Icons.visibility
                                           : Icons.visibility_off,
                                       color: onSurface.withValues(alpha: 0.4),
                                     ),
                                     onPressed: onVisibilityToggle,
                                   )
                                 : null),
                         border: InputBorder.none,
                         contentPadding: const EdgeInsets.symmetric(
                           horizontal: 16,
                           vertical: 16,
                         ),
                         enabledBorder: OutlineInputBorder(
                           borderRadius: BorderRadius.circular(16),
                           borderSide: const BorderSide(
                             color: Colors.transparent,
                           ),
                         ),
                         focusedBorder: OutlineInputBorder(
                           borderRadius: BorderRadius.circular(16),
                           borderSide: BorderSide(color: primary, width: 1.0),
                         ),
                       ),
                     ),
                   ),
                   if (state.hasError)
                     Padding(
                       padding: const EdgeInsets.only(top: 6.0, left: 4.0),
                       child: Text(
                         state.errorText!,
                         style: context.labelSmall(color: errorColor),
                       ),
                     ),
                 ],
               );
             },
           );
         },
       );
}
````

</details>

**Updated:**

````dart
import 'package:flutter/material.dart';
import '../../core/extensions/theme_ext.dart';

/// Labelled text field with form validation. Borders, hint style and error
/// style come from `ThemeData.inputDecorationTheme` (see `AppTheme`).
class CustomTextField extends FormField<String> {
  final TextEditingController controller;
  final String hintText;
  final IconData? icon;
  final Widget? suffixIcon;
  final String? label;
  final bool isPassword;
  final bool isPasswordVisible;
  final VoidCallback? onVisibilityToggle;
  final TextInputType? keyboardType;
  final int? maxLines;

  CustomTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.icon,
    this.suffixIcon,
    this.label,
    this.isPassword = false,
    this.isPasswordVisible = false,
    this.onVisibilityToggle,
    this.keyboardType,
    super.validator,
    this.maxLines,
  }) : super(
         initialValue: controller.text,
         autovalidateMode: AutovalidateMode.onUserInteraction,
         builder: (FormFieldState<String> state) {
           return Builder(
             builder: (context) {
               final iconColor = context.appColors.textMuted;

               return Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   if (label != null) ...[
                     Padding(
                       padding: const EdgeInsets.only(left: 4),
                       child: Text(
                         label.toUpperCase(),
                         style: context.labelMedium(
                           color: context.colorScheme.onSurfaceVariant,
                           fontWeight: FontWeight.w500,
                         ),
                       ),
                     ),
                     const SizedBox(height: 8),
                   ],
                   TextField(
                     maxLines: isPassword ? 1 : maxLines,
                     controller: controller,
                     keyboardType: keyboardType,
                     obscureText: isPassword && !isPasswordVisible,
                     onChanged: state.didChange,
                     decoration: InputDecoration(
                       hintText: hintText,
                       errorText: state.errorText,
                       prefixIcon: icon != null
                           ? Icon(icon, color: iconColor)
                           : null,
                       suffixIcon:
                           suffixIcon ??
                           (isPassword
                               ? IconButton(
                                   icon: Icon(
                                     isPasswordVisible
                                         ? Icons.visibility
                                         : Icons.visibility_off,
                                     color: iconColor,
                                   ),
                                   onPressed: onVisibilityToggle,
                                 )
                               : null),
                     ),
                   ),
                 ],
               );
             },
           );
         },
       );
}
````

#### `lib/common/widgets/loading.dart` — MODIFIED

<details><summary>Previous</summary>

````dart
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/extensions/theme_ext.dart';
import '../../core/theme/app_colors.dart';

class Loading extends StatelessWidget {
  ///Example:
  ///-------------------------
  ///```
  /// class HomeScreen extends StatelessWidget {
  ///   const HomeScreen({super.key});
  ///   @override
  ///   Widget build(BuildContext context) {
  ///     return Scaffold(
  ///       appBar: AppBar(
  ///         title: const Text("Home Screen"),
  ///       ),
  ///       body: const Loading(
  ///         isLoading: true // your loding contidtion here
  ///         child: MyUI(), //code for your screen UI,
  ///       ),
  ///     );
  ///   }
  /// }
  /// ```
  const Loading({super.key, required this.child, required this.isLoading});
  final Widget child;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    AppColors? appColors = context.appColors;
    if (!isLoading) {
      return child;
    }

    return Stack(
      children: [
        child,
        Container(
          color: appColors?.kBlack.withValues(alpha: 0.3),
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              height: 70,
              decoration: BoxDecoration(
                color: appColors?.surfaceColor,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Platform.isIOS
                      ? const CupertinoActivityIndicator(radius: 15)
                      : const CircularProgressIndicator(strokeWidth: 2),
                  const SizedBox(width: 15),
                  Text("Please Wait...", style: context.labelLarge()),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
````

</details>

**Updated:**

````dart
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/extensions/theme_ext.dart';

class Loading extends StatelessWidget {
  ///Example:
  ///-------------------------
  ///```
  /// class HomeScreen extends StatelessWidget {
  ///   const HomeScreen({super.key});
  ///   @override
  ///   Widget build(BuildContext context) {
  ///     return Scaffold(
  ///       appBar: AppBar(
  ///         title: const Text("Home Screen"),
  ///       ),
  ///       body: const Loading(
  ///         isLoading: true // your loding contidtion here
  ///         child: MyUI(), //code for your screen UI,
  ///       ),
  ///     );
  ///   }
  /// }
  /// ```
  const Loading({super.key, required this.child, required this.isLoading});
  final Widget child;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    if (!isLoading) {
      return child;
    }
    final colorScheme = context.colorScheme;

    return Stack(
      children: [
        child,
        Container(
          color: colorScheme.scrim.withValues(alpha: 0.3),
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              height: 70,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Platform.isIOS
                      ? const CupertinoActivityIndicator(radius: 15)
                      : const CircularProgressIndicator(strokeWidth: 2),
                  const SizedBox(width: 15),
                  Text("Please Wait...", style: context.labelLarge()),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
````

#### `lib/common/ui_utils/snack_bar.dart` — MODIFIED

<details><summary>Previous</summary>

````dart
import 'package:flutter/material.dart';
import '../../core/extensions/theme_ext.dart';

class AppSnackBar {
  static void showSnackBar(
    BuildContext context, {
    required String message,
    bool isError = false,
    Duration duration = const Duration(seconds: 3),
  }) {
    final appColors = context.appColors;

    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: context.bodyMedium(color: appColors?.kWhite ?? Colors.white),
        ),
        backgroundColor: isError
            ? (appColors?.errorRed ?? Colors.red)
            : Colors.green,
        duration: duration,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
````

</details>

**Updated:**

````dart
import 'package:flutter/material.dart';
import '../../core/extensions/theme_ext.dart';

/// Shape and behaviour come from `ThemeData.snackBarTheme` (see `AppTheme`).
class AppSnackBar {
  static void showSnackBar(
    BuildContext context, {
    required String message,
    bool isError = false,
    Duration duration = const Duration(seconds: 3),
  }) {
    final background = isError
        ? context.colorScheme.error
        : context.appColors.success;
    final foreground = isError
        ? context.colorScheme.onError
        : context.appColors.onSuccess;

    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, style: context.bodyMedium(color: foreground)),
          backgroundColor: background,
          duration: duration,
        ),
      );
  }
}
````


### 10.3 Sample feature (§3)

#### `lib/features/sample/presentation/screens/sample_screen.dart` — MODIFIED

<details><summary>Previous</summary>

````dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../common/ui_utils/snack_bar.dart';
import '../../../../common/widgets/custom_text_field.dart';
import '../../../../common/widgets/generic_button.dart';
import '../../../../common/widgets/loading.dart';
import '../../../../core/extensions/theme_ext.dart';
import '../../../../core/theme/theme_service.dart';
import '../../domain/entities/user_entity.dart';
import '../blocs/sample_bloc/sample_bloc.dart';
import '../widgets/header_section.dart';

class SampleScreen extends StatefulWidget {
  const SampleScreen({super.key});

  @override
  State<SampleScreen> createState() => _SampleScreenState();
}

class _SampleScreenState extends State<SampleScreen> {
  final TextEditingController _textController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // Trigger initial data fetch
    context.read<SampleBloc>().add(const SampleEvent.getCliDetails());
  }

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;

    return Scaffold(
      body: BlocListener<SampleBloc, SampleState>(
        listener: (context, state) {
          if (state.userResponse != null) {
            _showGreetingDialog(context, state.userResponse!);
            context.read<SampleBloc>().add(
              const SampleEvent.clearUserResponse(),
            );
          }
          if (state.userError != null) {
            AppSnackBar.showSnackBar(
              context,
              message: state.userError!,
              isError: true,
            );
          }
          if (state.cliError != null) {
            AppSnackBar.showSnackBar(
              context,
              message: state.cliError!,
              isError: true,
            );
          }
        },
        child: BlocBuilder<SampleBloc, SampleState>(
          builder: (context, state) {
            return Loading(
              isLoading: state.isUserLoading || state.isCliLoading,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 16.0,
                ),
                child: SafeArea(
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          child: Form(
                            key: formKey,
                            child: Column(
                              children: [
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: IconButton(
                                    onPressed: () {
                                      ThemeService.toggleTheme();
                                    },
                                    icon: Icon(
                                      context.isDarkTheme
                                          ? Icons.light_mode
                                          : Icons.dark_mode,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 64),
                                const HeaderSection(),
                                const SizedBox(height: 64),
                                CustomTextField(
                                  controller: _textController,
                                  hintText: "Enter Your Name",
                                  label: "Developer Name",
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return "Please enter your name";
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  "This project is initialized with easy_init_cli. This sample feature demonstrates API call flow and UI styling. Once you understand the flow, you can remove this feature and start implementing your own.",
                                  textAlign: TextAlign.center,
                                  style: context.bodySmall(
                                    color: appColors?.subtext ?? Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      GenericButton(
                        onPressed: () {
                          if (formKey.currentState!.validate()) {
                            context.read<SampleBloc>().add(
                              SampleEvent.getUser(_textController.text),
                            );
                          }
                        },
                        text: "Get Started",
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'easy_init_cli : v${state.cliDetails?.latestVersion ?? ''}',
                        style: context.bodySmall(color: appColors?.subtext),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 17) {
      return 'Good Afternoon';
    } else if (hour < 20) {
      return 'Good Evening';
    } else {
      return 'Good Night';
    }
  }

  void _showGreetingDialog(BuildContext context, UserEntity data) {
    final appColors = context.appColors;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: appColors?.surfaceColor ?? Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            _getGreeting(),
            style: context.headlineSmall(
              color: appColors?.primary ?? Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Message: ${data.message ?? 'No Message'}",
                style: context.bodyMedium(
                  color: appColors?.onSurface ?? Colors.black87,
                ),
              ),
              if (data.serverInfo != null) ...[
                const SizedBox(height: 8),
                Text(
                  "Server: ${data.serverInfo?.platform}",
                  style: context.labelSmall(
                    color: appColors?.subtext ?? Colors.grey,
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                "OK",
                style: context.labelLarge(
                  color: appColors?.primary ?? Colors.blue,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
````

</details>

**Updated:**

````dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../common/ui_utils/snack_bar.dart';
import '../../../../common/widgets/custom_text_field.dart';
import '../../../../common/widgets/generic_button.dart';
import '../../../../common/widgets/loading.dart';
import '../../../../core/extensions/theme_ext.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../domain/entities/user_entity.dart';
import '../blocs/sample_bloc/sample_bloc.dart';
import '../widgets/header_section.dart';

class SampleScreen extends StatefulWidget {
  const SampleScreen({super.key});

  @override
  State<SampleScreen> createState() => _SampleScreenState();
}

class _SampleScreenState extends State<SampleScreen> {
  final TextEditingController _textController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // Trigger initial data fetch
    context.read<SampleBloc>().add(const SampleEvent.getCliDetails());
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MultiBlocListener(
        listeners: [
          BlocListener<SampleBloc, SampleState>(
            listenWhen: (prev, curr) =>
                prev.userResponse != curr.userResponse &&
                curr.userResponse != null,
            listener: (context, state) {
              _showGreetingDialog(context, state.userResponse!);
              context.read<SampleBloc>().add(
                const SampleEvent.clearUserResponse(),
              );
            },
          ),
          BlocListener<SampleBloc, SampleState>(
            listenWhen: (prev, curr) =>
                prev.userError != curr.userError && curr.userError != null,
            listener: (context, state) => AppSnackBar.showSnackBar(
              context,
              message: state.userError!,
              isError: true,
            ),
          ),
          BlocListener<SampleBloc, SampleState>(
            listenWhen: (prev, curr) =>
                prev.cliError != curr.cliError && curr.cliError != null,
            listener: (context, state) => AppSnackBar.showSnackBar(
              context,
              message: state.cliError!,
              isError: true,
            ),
          ),
        ],
        child: BlocBuilder<SampleBloc, SampleState>(
          builder: (context, state) {
            return Loading(
              isLoading: state.isUserLoading || state.isCliLoading,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 16.0,
                ),
                child: SafeArea(
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          child: Form(
                            key: formKey,
                            child: Column(
                              children: [
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: IconButton(
                                    onPressed: () => context
                                        .read<ThemeCubit>()
                                        .toggle(Theme.of(context).brightness),
                                    icon: Icon(
                                      context.isDarkTheme
                                          ? Icons.light_mode
                                          : Icons.dark_mode,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 64),
                                const HeaderSection(),
                                const SizedBox(height: 64),
                                CustomTextField(
                                  controller: _textController,
                                  hintText: "Enter Your Name",
                                  label: "Developer Name",
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return "Please enter your name";
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  "This project is initialized with easy_init_cli. This sample feature demonstrates API call flow and UI styling. Once you understand the flow, you can remove this feature and start implementing your own.",
                                  textAlign: TextAlign.center,
                                  style: context.bodySmall(
                                    color: context.appColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      GenericButton(
                        onPressed: () {
                          if (formKey.currentState!.validate()) {
                            context.read<SampleBloc>().add(
                              SampleEvent.getUser(_textController.text),
                            );
                          }
                        },
                        text: "Get Started",
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'easy_init_cli : v${state.cliDetails?.latestVersion ?? ''}',
                        style: context.bodySmall(
                          color: context.appColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 17) {
      return 'Good Afternoon';
    } else if (hour < 20) {
      return 'Good Evening';
    } else {
      return 'Good Night';
    }
  }

  void _showGreetingDialog(BuildContext context, UserEntity data) {
    showDialog(
      context: context,
      builder: (context) {
        // Background and shape come from ThemeData.dialogTheme.
        return AlertDialog(
          title: Text(
            _getGreeting(),
            style: context.headlineSmall(
              color: context.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Message: ${data.message ?? 'No Message'}",
                style: context.bodyMedium(),
              ),
              if (data.serverInfo != null) ...[
                const SizedBox(height: 8),
                Text(
                  "Server: ${data.serverInfo?.platform}",
                  style: context.labelSmall(
                    color: context.appColors.textMuted,
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }
}
````

#### `lib/features/sample/presentation/widgets/header_section.dart` — MODIFIED

<details><summary>Previous</summary>

````dart
import 'package:flutter/material.dart';
import '../../../../core/extensions/theme_ext.dart';

class HeaderSection extends StatelessWidget {
  const HeaderSection({super.key});

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: appColors?.primary?.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: appColors?.primary?.withValues(alpha: 0.3) ?? Colors.blue,
            ),
            boxShadow: [
              BoxShadow(
                color:
                    appColors?.primary?.withValues(alpha: 0.3) ?? Colors.blue,
                blurRadius: 15,
                spreadRadius: -3,
              ),
            ],
          ),
          child: Icon(Icons.terminal, color: appColors?.primary, size: 32),
        ),
        const SizedBox(height: 16),
        Text(
          "easy_init_cli",
          style: context
              .headlineSmall(fontWeight: FontWeight.bold)
              .copyWith(letterSpacing: -0.5),
        ),
        const SizedBox(height: 4),
        Text(
          "PROJECT INITIALIZATION",
          style: context
              .labelSmall(
                color:
                    appColors?.primary?.withValues(alpha: 0.6) ?? Colors.grey,
                fontWeight: FontWeight.w500,
              )
              .copyWith(letterSpacing: 1.5),
        ),
      ],
    );
  }
}
````

</details>

**Updated:**

````dart
import 'package:flutter/material.dart';
import '../../../../core/extensions/theme_ext.dart';

class HeaderSection extends StatelessWidget {
  const HeaderSection({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = context.colorScheme.primary;
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: primary.withValues(alpha: 0.3)),
            boxShadow: [
              BoxShadow(
                color: primary.withValues(alpha: 0.3),
                blurRadius: 15,
                spreadRadius: -3,
              ),
            ],
          ),
          child: Icon(Icons.terminal, color: primary, size: 32),
        ),
        const SizedBox(height: 16),
        Text(
          "easy_init_cli",
          style: context
              .headlineSmall(fontWeight: FontWeight.bold)
              .copyWith(letterSpacing: -0.5),
        ),
        const SizedBox(height: 4),
        Text(
          "PROJECT INITIALIZATION",
          style: context
              .labelSmall(
                color: primary.withValues(alpha: 0.6),
                fontWeight: FontWeight.w500,
              )
              .copyWith(letterSpacing: 1.5),
        ),
      ],
    );
  }
}
````


### 10.4 FCM service (§4)

#### `lib/core/services/fcm_services.dart` — MODIFIED

<details><summary>Previous</summary>

````dart
import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class FcmServices {
  //TODO:complete notification setup
  ///
  ///### init notification:
  /// call initNotifications() method to initialize notifications
  /// ```
  /// Example:
  /// Future<void> main()async{
  ///   await FcmServices.instance.initNotifications();
  ///   runApp(MyApp());
  /// }
  /// ```
  ///
  ///  Warning:
  /// ----------------
  ///  - This code is just basic setup, you may need to add more
  ///    functionalities as per your requirement.
  ///  - FCM needs some setups in platform specific folders. You should do that
  ///    before using this code.
  ///  - The project should be connected with a firebase project and Cloud messaging
  ///    should be enabled in firebase.
  ///

  static FcmServices instance = FcmServices._internal();
  factory FcmServices() {
    return instance;
  }

  final firebaseMessaging = FirebaseMessaging.instance;
  final locaNotification = FlutterLocalNotificationsPlugin();

  Future<void> initNotifications() async {
    await firebaseMessaging.requestPermission();
    await _initFcm();
    await _initLocalNotifications();
  }

  Future<void> _initLocalNotifications() async {
    //Android settings
    const AndroidInitializationSettings androidInitializationSettings =
        AndroidInitializationSettings(
            '@mipmap/ic_launcher'); //TODO: change notification icon
    //IOS settings
    DarwinInitializationSettings darwinInitializationSettings =
        const DarwinInitializationSettings();
    //Initialization of local notification settings
    final InitializationSettings initializationSettings =
        InitializationSettings(
      android: androidInitializationSettings,
      iOS: darwinInitializationSettings,
    );

    locaNotification.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (details) {
        final message = RemoteMessage.fromMap(jsonDecode(details.payload!));
        _handleMessage(message);
      },
    );
  }

  Future<void> _initFcm() async {
    //Sets the presentation options for Apple notifications when received in the foreground.
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
    //Showing notification when app in forground
    FirebaseMessaging.onMessage.listen(_showForgroundNotification);

    //Handle notification when app is opened from terminated state
    FirebaseMessaging.instance.getInitialMessage().then(_handleMessage);

    //Stream of event when open app from background
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessage);
  }

  ///To get FCM token for the firebase push notifications
  Future<String?> getFcmToken() async {
    final token = await firebaseMessaging.getToken();
    return token;
  }

  ///Handle messages
  void _handleMessage(RemoteMessage? message) {
    if (message != null) {
      //TODO: write code for handle message - Navigate to specific screen if needed
    }
  }

  ///handle forground message with local notifications
  Future<void> _showForgroundNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
      'channel id',
      'channel name',
      channelDescription: 'channel description',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'ticker',
    );

    const DarwinNotificationDetails darwinNotificationDetails =
        DarwinNotificationDetails();

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
      iOS: darwinNotificationDetails,
    );

    locaNotification.show(
      message.hashCode,
      '${message.notification?.title}',
      '${message.notification?.body}',
      notificationDetails,
      payload: jsonEncode(message.toMap()),
    );
  }

  FcmServices._internal();
}

````

</details>

**Updated:**

````dart
import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Handles messages received while the app is in the background or terminated.
///
/// Must be a top-level function (not a class member) so it can run in its own
/// isolate.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  //TODO: handle background data messages if needed.
  // If you use other Firebase services here, call `Firebase.initializeApp()`
  // first, because this runs in a separate isolate.
}

/// Firebase Cloud Messaging + local notifications setup.
///
/// ### init notification:
/// call initNotifications() method to initialize notifications
/// ```
/// Example:
/// Future<void> main() async {
///   WidgetsFlutterBinding.ensureInitialized();
///   await Firebase.initializeApp();
///   await FcmServices.instance.initNotifications();
///   runApp(MyApp());
/// }
/// ```
///
///  Warning:
/// ----------------
///  - This code is just basic setup, you may need to add more
///    functionalities as per your requirement.
///  - FCM needs some setups in platform specific folders. You should do that
///    before using this code.
///  - The project should be connected with a firebase project and Cloud messaging
///    should be enabled in firebase.
class FcmServices {
  //TODO:complete notification setup

  static final FcmServices instance = FcmServices._internal();
  factory FcmServices() => instance;
  FcmServices._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  /// Android channel used for notifications shown while the app is in the
  /// foreground. //TODO: change channel id/name/description
  static const AndroidNotificationChannel _androidChannel =
      AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notifications',
    description: 'This channel is used for important notifications.',
    importance: Importance.max,
  );

  Future<void> initNotifications() async {
    // Prevent duplicate listeners if called more than once.
    if (_isInitialized) return;
    _isInitialized = true;

    // Local notifications must be ready before any message is handled.
    await _initLocalNotifications();

    final settings = await _firebaseMessaging.requestPermission();
    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      debugPrint('FcmServices: notification permission denied');
    }

    await _initFcm();
  }

  Future<void> _initLocalNotifications() async {
    //Android settings
    const AndroidInitializationSettings androidInitializationSettings =
        AndroidInitializationSettings(
            '@mipmap/ic_launcher'); //TODO: change notification icon
    //IOS settings - permissions are requested by FirebaseMessaging instead.
    const DarwinInitializationSettings darwinInitializationSettings =
        DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    //Initialization of local notification settings
    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: androidInitializationSettings,
      iOS: darwinInitializationSettings,
    );

    await _localNotifications.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (details) =>
          _handlePayload(details.payload),
    );

    // Create the Android channel up front (Android 8.0+).
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_androidChannel);

    // Handle the app being launched by tapping a local notification.
    final launchDetails =
        await _localNotifications.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp ?? false) {
      _handlePayload(launchDetails!.notificationResponse?.payload);
    }
  }

  Future<void> _initFcm() async {
    // Handle messages while the app is in the background or terminated.
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    //Sets the presentation options for Apple notifications when received in the foreground.
    await _firebaseMessaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
    //Showing notification when app in foreground
    FirebaseMessaging.onMessage.listen(_showForegroundNotification);

    //Handle notification when app is opened from terminated state
    final initialMessage = await _firebaseMessaging.getInitialMessage();
    _handleMessage(initialMessage);

    //Stream of event when open app from background
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessage);
  }

  ///To get FCM token for the firebase push notifications
  Future<String?> getFcmToken() async {
    // getToken() is deprecated in favour of register()/onRegistered, which
    // return a Firebase Installation ID instead of an FCM token. Keep using
    // getToken() until your backend supports FID-based direct sends.
    // ignore: deprecated_member_use
    return _firebaseMessaging.getToken();
  }

  /// Decodes a local notification payload back into a [RemoteMessage].
  void _handlePayload(String? payload) {
    if (payload == null || payload.isEmpty) return;
    try {
      final map = jsonDecode(payload) as Map<String, dynamic>;
      _handleMessage(RemoteMessage.fromMap(map));
    } catch (e) {
      debugPrint('FcmServices: invalid notification payload: $e');
    }
  }

  ///Handle messages
  void _handleMessage(RemoteMessage? message) {
    if (message == null) return;
    //TODO: write code for handle message - Navigate to specific screen if needed
  }

  ///Handle foreground message with local notifications
  Future<void> _showForegroundNotification(RemoteMessage message) async {
    final notification = message.notification;
    // Data-only messages have nothing to display.
    if (notification == null) return;

    // On iOS the system already shows foreground notifications because of
    // setForegroundNotificationPresentationOptions; showing a local one too
    // would duplicate it.
    if (defaultTargetPlatform != TargetPlatform.android) return;

    final AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
      _androidChannel.id,
      _androidChannel.name,
      channelDescription: _androidChannel.description,
      importance: Importance.max,
      priority: Priority.high,
    );

    await _localNotifications.show(
      id: message.messageId?.hashCode ?? notification.hashCode,
      title: notification.title,
      body: notification.body,
      notificationDetails:
          NotificationDetails(android: androidNotificationDetails),
      payload: jsonEncode(message.toMap()),
    );
  }
}
````


### 10.5 ai_docs (§6.1)

#### `ai_docs/styling_guide.md` — MODIFIED

<details><summary>Previous</summary>

````markdown
# Styling Guide for AI Coding Assistants

This guide outlines the styling conventions and color management practices for this project.

## Color Management
**DO NOT** hardcode colors in widgets. All colors should be defined in `AppColors` and accessed via the `context`.

### Using Colors
To access colors in a widget:
1.  Use the `AppColors` extension on `BuildContext`.
2.  For repeated usage, define a local variable:
    ```dart
    final appColors = context.appColors;
    ```
3.  Access specific colors:
    ```dart
    Container(
      color: appColors?.primary,
      // ...
    )
    ```

### Adding New Colors
If a required color is missing from `AppColors`:
1.  **Modify `lib/core/theme/app_colors.dart`**:
    - Add a `final Color? newColorName;` field.
    - Update the constructor to require this new field.
    - Update `copyWith` and `lerp` methods to handle the new field.

2.  **Modify `lib/core/theme/app_theme.dart`**:
    - Update `lightThemeColors()` to provide the light mode value for the new color.
    - Update `darkThemeColors()` to provide the dark mode value for the new color.

## Text Styling
- Use the extensions provided in `lib/core/extensions/theme_ext.dart` to access text styles (e.g., `context.labelLarge`, `context.bodyMedium`).
- **Example**:
    ```dart
    Text(
      "Get Trivia", // Button text
      style: context.labelLarge(
        color: appColors?.surfaceColor,
      ),
    ),
    ```
- **Modifying Styles**: Use `copyWith` if additional changes are needed.
    ```dart
    Text(
      "Get Trivia",
      style: context.labelLarge(
        color: appColors?.surfaceColor,
      ).copyWith(letterSpacing: 4), // Use copyWith for extra changes
    ),
    ```
- **Opacity**: If you need to adjust opacity, use `.withValues` instead of `.withOpacity`, as `.withOpacity` is deprecated.
    ```dart
    color: appColors?.primary?.withValues(alpha: 0.5), // Correct
    // color: appColors?.primary?.withOpacity(0.5), // Deprecated - DO NOT USE
    ```
## General Styling
- Prefer using `context.setThemeBasedColor` (if available in extensions) for simple light/dark mode switches inline, but for shared definition, prefer `AppColors`.

````

</details>

**Updated:**

````markdown
# Styling & Theming Guide

How colours, text styles and component styling work in this project. Follow it for every widget you write.

## Where things live

| File | Purpose |
|---|---|
| `lib/core/theme/app_palette.dart` | **Raw hex values.** The only file allowed to contain `Color(0x…)`. |
| `lib/core/theme/app_theme.dart` | Builds `AppTheme.light` / `AppTheme.dark`: the `ColorScheme` and the component themes (buttons, inputs, dialogs, snackbars, cards, app bar, bottom nav). |
| `lib/core/theme/app_colors.dart` | `AppColors` `ThemeExtension`: app-specific tokens that Material has no role for (`success`, `onSuccess`, `warning`, `onWarning`, `textMuted`, `border`). |
| `lib/core/theme/theme_cubit.dart` | `ThemeCubit` (`Cubit<ThemeMode>`), which holds the current theme mode. It isn't saved yet. |
| `lib/core/theme/typography/` | `AppTextStyles` (font sizes) and `AppFontWeight`. |
| `lib/core/extensions/theme_ext.dart` | `context.colorScheme`, `context.appColors`, `context.isDarkTheme`, and text style helpers (`context.bodyMedium(...)`). |

## Rules

1. **Never hardcode colours in widgets.** No `Colors.red`, `Colors.white`, `Color(0xFF…)`, and no `?? Colors.x` fallbacks. The only allowed exception is `Colors.transparent`.
2. **Pick the colour source in this order:**
   1. **`context.colorScheme`** for standard Material roles: `primary`, `onPrimary`, `secondary`, `surface`, `surfaceContainer*`, `onSurface`, `onSurfaceVariant`, `outline`, `error`, `onError`, `scrim`.
   2. **`context.appColors`** for app-specific roles: `success`, `warning`, `textMuted`, `border`.
   3. If neither has a fitting role, **add a token** (see below). Don't inline a colour.
3. **Never branch on light/dark mode for colours** (`isDarkTheme ? a : b`). Tokens already adapt. Use `context.isDarkTheme` only for non-colour choices, such as which icon to show.
4. **Prefer component themes over per-widget styling.** `ElevatedButton`, `TextField`, `AlertDialog`, `SnackBar`, `Card` and `AppBar` are already styled in `AppTheme`. Don't pass a `shape`, `backgroundColor` or border to them unless the design really differs. If many widgets need the same override, change the component theme in `app_theme.dart` instead.
5. **Opacity:** use `.withValues(alpha: 0.5)`. `.withOpacity()` is deprecated.
6. `context.appColors` is non-nullable. Never write `appColors?.x` or `appColors!.x`.

```dart
// ✅ Correct
final colorScheme = context.colorScheme;
Container(
  color: colorScheme.surfaceContainer,
  child: Text('Saved', style: context.bodySmall(color: context.appColors.success)),
);

// ❌ Wrong
Container(color: context.isDarkTheme ? Colors.black : Colors.white);
Text('Saved', style: TextStyle(color: Color(0xFF2E7D32)));
```

## Adding a new colour token

1. Add the raw value or values to `AppPalette`, with one value per mode if they differ.
2. In `AppColors`:
   - add a **non-nullable** `final Color myToken;` field and the matching constructor parameter;
   - set it in **both** `AppColors.light` and `AppColors.dark`;
   - add it to `copyWith`, and to `lerp` with `Color.lerp(myToken, other.myToken, t)!`.
3. Use it as `context.appColors.myToken`.

If the colour is really a Material role (for example a different surface tone), set it in the `ColorScheme` `copyWith` in `app_theme.dart` instead of adding a token.

## Rebranding

Change the values in `AppPalette`. The `ColorScheme` is seeded from `AppPalette.brandBlue`, and `primary`, `surface` and `error` are pinned so the brand colours stay exact.

## Text styling

- Use the helpers in `theme_ext.dart`: `context.displayLarge()` … `context.labelSmall()`. Each accepts `color`, `fontSize` and `fontWeight`.
- Use `.copyWith(...)` for anything else, such as `letterSpacing`, `height` or `decoration`.
- Don't create `TextStyle(...)` from scratch in widgets. Font sizes come from `AppTextStyles`.

```dart
Text(
  'PROJECT INITIALIZATION',
  style: context
      .labelSmall(color: context.appColors.textMuted, fontWeight: AppFontWeight.medium)
      .copyWith(letterSpacing: 1.5),
);
```

## Theme mode

- Toggle: `context.read<ThemeCubit>().toggle(Theme.of(context).brightness)`.
- Set it directly: `context.read<ThemeCubit>().setThemeMode(ThemeMode.system)`.
- The mode isn't saved. To save it, change only `ThemeCubit` (see its doc comment). Don't add theme state anywhere else.
````

#### `ai_docs/api_flow_guide.md` — MODIFIED

<details><summary>Previous</summary>

````markdown
# API Call Flow & Clean Architecture Guide

This project follows **Clean Architecture** to ensure separation of concerns and scalability. All API integrations must follow this pattern.

## Overview
The architecture is divided into three main layers:
1.  **Data Layer**: Handles data retrieval (API calls, local DB) and serialization.
2.  **Domain Layer**: Contains pure business logic and contracts (Entities, UseCases, Repository Interfaces).
3.  **Presentation Layer**: Handles UI and State Management (BLoC).

## Step-by-Step Implementation Flow

### 1. Define API Endpoints
- Add your API endpoints in `lib/core/api_endpoints/api_endpoints.dart`.

### 2. Domain Layer (The Contract)
Start here to define *what* the feature does.
1.  **Entity**: Create a pure Dart class representing the business object.
    ```dart
    class MyFeatureEntity {
      final String id;
      final String name;

      MyFeatureEntity({required this.id, required this.name});
    }
    ```
2.  **Repository Interface**: Define the abstract contract for data retrieval.
    - Return `Future<Either<Failure, MyFeatureEntity>>`.
    ```dart
    abstract class MyFeatureRepository {
      Future<Either<Failure, MyFeatureEntity>> getData(MyParams params);
    }
    ```
3.  **UseCase**: Implement the business logic for a specific action.
    - Should implement `UseCase<Type, Params>`.
    ```dart
    @lazySingleton
    @injectable
    class GetMyFeatureUseCase implements UseCase<MyFeatureEntity, MyParams> {
      final MyFeatureRepository repository;
      GetMyFeatureUseCase(this.repository);

      @override
      Future<Either<Failure, MyFeatureEntity>> call(MyParams params) async {
        return repository.getData(params);
      }
    }
    ```

### 3. Data Layer (The Implementation)
Implement *how* the data is fetched.
1.  **Model**: Create a class that extends your **Entity**.
    - **MUST** include `fromJson` factory for serialization.
    ```dart
    class MyFeatureModel extends MyFeatureEntity {
      MyFeatureModel({required String id, required String name})
          : super(id: id, name: name);

      factory MyFeatureModel.fromJson(Map<String, dynamic> json) {
        return MyFeatureModel(
          id: json['id'],
          name: json['name'],
        );
      }
    }
    ```
2.  **DataSource**: Define the API call logic.
    - Use `NetworkClient` for requests.
    - Return `Model`.
    ```dart
    @LazySingleton(as: MyFeatureDataSource)
    @injectable
    class MyFeatureDataSourceImpl implements MyFeatureDataSource {
      final NetworkClient client;
      MyFeatureDataSourceImpl(this.client);

      @override
      Future<MyFeatureModel> getData(MyParams params) async {
        try {
          final response = await client.get(path: "/my-feature");
          return MyFeatureModel.fromJson(response.data);
        } catch (e) {
          rethrow;
        }
      }
    }
    ```
3.  **Repository Implementation**: Implement the Domain Repository interface.
    - Call the DataSource.
    - Map exceptions to `Failure`.
    - Return `Either<Failure, Entity>`.
    ```dart
    @LazySingleton(as: MyFeatureRepository)
    @injectable
    class MyFeatureRepoImpl implements MyFeatureRepository {
      final MyFeatureDataSource dataSource;
      MyFeatureRepoImpl(this.dataSource);

      @override
      Future<Either<Failure, MyFeatureEntity>> getData(MyParams params) async {
        try {
          final result = await dataSource.getData(params);
          return Right(result);
        } on CustomException catch (e) {
          return Left(Failure.apiRequestFailure(e.message));
        }
      }
    }
    ```

### 4. Presentation Layer (The UI)
Manage state and user interaction.
1.  **BLoC**: Create a BLoC to handle events and emit states.
    - Inject the UseCase.
    ```dart
    @injectable
    class MyFeatureBloc extends Bloc<MyFeatureEvent, MyFeatureState> {
      final GetMyFeatureUseCase useCase;

      MyFeatureBloc(this.useCase) : super(MyFeatureState.initial()) {
        on<GetDataEvent>((event, emit) async {
            // ... implementation
        });
      }
    }
    ```
2.  **Events & States**:
    - **MUST** use `freezed` for code generation.
    - **State** class **MUST** be a `sealed class`.
    - **DO NOT** use `equatable`.

    **Generic Event Structure**:
    ```dart
    part of 'my_feature_bloc.dart';

    @freezed
    class MyFeatureEvent with _$MyFeatureEvent {
      const factory MyFeatureEvent.getData() = GetData;
    }
    ```

    **Generic State Structure**:
    ```dart
    part of 'my_feature_bloc.dart';

    @freezed
    sealed class MyFeatureState with _$MyFeatureState {
      const factory MyFeatureState({
        required bool isLoading,
        String? error,
        MyFeatureEntity? data,
      }) = _Initial;

      factory MyFeatureState.initial() => const MyFeatureState(isLoading: false);
    }
    ```
3.  **Dependency Injection**:
    - Update `lib/app.dart` to provide the new BLoC using `MultiBlocProvider`.
    - Ensure your classes are annotated with `@injectable` or `@lazySingleton`.

## Dependency Injection & Code Generation
- Use `easy_init_cli` structure.
- Run the build runner to generate code (Freezed, JSON serialization, DI):
    ```bash
    dart run build_runner build --delete-conflicting-outputs
    ```
    *(Or use the `easy build` command if available)*
````

</details>

**Updated:**

````markdown
# API Call Flow & Clean Architecture Guide

All features follow **Clean Architecture** with BLoC. The reference implementation is `lib/features/sample/`; mirror it.

```
UI (Screen/Widget) ──event──▶ Bloc ──▶ UseCase ──▶ Repository (interface, domain)
                                                         │
                                       RepositoryImpl (data) ──▶ DataSource ──▶ NetworkClient (Dio)
UI ◀──state── Bloc ◀── Either<Failure, Entity> ◀─────────┘   (CustomException → Failure)
```

## Creating a feature

**Always scaffold a new feature with the easy_init_cli command.** Run it from the project root, where `easy_init.json` is:
```bash
easy create feature:<feature_name>
```
It creates the folders and these stub files. Lines marked ✱ are created by the CLI; the rest you add.
```
lib/features/<feature_name>/
  data/
    data_sources/<feature_name>_datasource.dart       ✱ abstract <Feature>DataSource + <Feature>DataSourceImpl(NetworkClient)
    models/<name>_model.dart                          extends Entity, fromJson / request toJson
    repositories_impl/<feature_name>_repo_impl.dart   ✱ <Feature>RepoImpl implements <Feature>Repository
  domain/
    entities/<name>_entity.dart                       plain Dart, no JSON, no Flutter
    repositories/<feature_name>_repository.dart       ✱ abstract <Feature>Repository (empty)
    usecases/<action>_usecase.dart                    one class per action
  presentation/
    blocs/<feature_name>_bloc/{_bloc,_event,_state}.dart
    screens/<feature_name>_screen.dart                ✱ StatelessWidget returning Placeholder()
    widgets/                                          feature-only widgets
```
- Empty folders get a `.gitkeep`. Delete it once the folder has real files.
- A feature named `auth`/`authentication` gets `login_screen.dart`, `signup_screen.dart`, `forgot_password_screen.dart` and `otp_screen.dart` instead of `<feature_name>_screen.dart`.
- The CLI refuses to run if the feature already exists. Keep the generated file and class names.
- If `easy` isn't installed: `dart pub global activate easy_init_cli`.

The steps below fill in that scaffold. The `Order` examples assume `easy create feature:order` was run.

## Layer rules

- **Domain** is pure Dart. It never imports from `data/`, `presentation/`, `dio`, or `flutter`.
- **Data** is the only layer that knows about JSON, `NetworkClient` or `Dio`.
- **Presentation** talks to UseCases only, never to repositories or data sources.
- Exceptions never leave the data layer. The repository turns them into `Left(Failure)`.

## Step by step

### 1. Endpoint
Add it to `lib/core/api_endpoints/api_endpoints.dart`:
```dart
static String orders = "/api/orders";
```

### 2. Domain
**Entity:**
```dart
class OrderEntity {
  final String? id;
  final double? total;
  OrderEntity({this.id, this.total});
}
```
**Repository contract:**
```dart
abstract class OrderRepository {
  Future<Either<Failure, OrderEntity>> getOrder(String id);
}
```
**UseCase.** Implement `UseCase<Type, Params>` from `core/base_usecase/base_usecase.dart`. Use `NoParams` when the action takes no input.
```dart
@lazySingleton
class GetOrderUseCase implements UseCase<OrderEntity, String> {
  final OrderRepository repository;
  GetOrderUseCase(this.repository);

  @override
  Future<Either<Failure, OrderEntity>> call(String params) => repository.getOrder(params);
}
```

### 3. Data
**Model.** It extends the entity, has a `fromJson` factory, and a separate `XRequest` class with `toJson()` for request bodies:
```dart
class OrderModel extends OrderEntity {
  OrderModel({super.id, super.total});

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
        id: json['id'],
        total: (json['total'] as num?)?.toDouble(),
      );
}
```
**DataSource.** Use the `NetworkClient` methods: `get`, `post`, `put`, `patch`, `delete`, `download`. Auth is on by default; pass `requiresAuth: false` for public endpoints. `NetworkClient` already turns `DioException` into `CustomException`, so don't catch here.
```dart
abstract class OrderDataSource {
  Future<OrderModel> getOrder(String id);
}

@LazySingleton(as: OrderDataSource)
class OrderDataSourceImpl implements OrderDataSource {
  final NetworkClient client;
  OrderDataSourceImpl(this.client);

  @override
  Future<OrderModel> getOrder(String id) async {
    final response = await client.get(path: '${ApiEndpoints.orders}/$id');
    return OrderModel.fromJson(response.data);
  }
}
```
**Repository implementation** (the generated `order_repo_impl.dart`). It is the single place where exceptions become failures:
```dart
@LazySingleton(as: OrderRepository)
class OrderRepoImpl implements OrderRepository {
  final OrderDataSource orderDataSource;
  OrderRepoImpl(this.orderDataSource);

  @override
  Future<Either<Failure, OrderEntity>> getOrder(String id) async {
    try {
      return Right(await orderDataSource.getOrder(id));
    } on CustomException catch (e) {
      return Left(Failure.apiRequestFailure(e.message));
    } catch (_) {
      return Left(Failure.apiRequestFailure('Something went wrong'));
    }
  }
}
```

### 4. Presentation (BLoC)
- Events and state **must** use `freezed`. State is a `sealed class` with a single factory and `@Default` values. **Don't** use `equatable`.
- Keep a separate `isXLoading` / `xError` / `xData` field per independent request.
- Clear the error when a request starts (`xError: null`) so the UI can react to the same error again.
- The bloc is annotated `@injectable` (a new instance each time it is resolved).

```dart
part of 'order_bloc.dart';

@freezed
class OrderEvent with _$OrderEvent {
  const factory OrderEvent.getOrder(String id) = _GetOrder;
}

@freezed
sealed class OrderState with _$OrderState {
  const factory OrderState({
    @Default(false) bool isLoading,
    String? error,
    OrderEntity? order,
  }) = _OrderState;

  factory OrderState.initial() => const OrderState();
}
```
```dart
@injectable
class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final GetOrderUseCase getOrderUseCase;

  OrderBloc(this.getOrderUseCase) : super(OrderState.initial()) {
    on<_GetOrder>((event, emit) async {
      emit(state.copyWith(isLoading: true, error: null));
      final result = await getOrderUseCase(event.id);
      result.fold(
        (failure) => emit(state.copyWith(
          isLoading: false,
          error: failure.map(apiRequestFailure: (e) => e.error),
        )),
        (order) => emit(state.copyWith(isLoading: false, order: order)),
      );
    });
  }
}
```

### 5. Wire up
- Provide the bloc: put app-wide blocs in the root `MultiBlocProvider` in `lib/app.dart`. Provide screen-scoped blocs with `BlocProvider(create: (_) => getIt<OrderBloc>())` in the route builder in `lib/core/routes/app_router.dart`.
- Add the route in `app_router.dart`.
- Run code generation (freezed and injectable):
  ```bash
  dart run build_runner build --delete-conflicting-outputs
  ```
- In the UI, react to one-off results (errors, success dialogs) in a `BlocListener` that has a **`listenWhen`**, and render with `BlocBuilder`. See `sample_screen.dart`.

### 6. Test it
Every new API call needs unit tests for the model, data source, repository, usecase and bloc, plus widget and integration tests for the UI that uses it. See `ai_docs/testing_guide.md`.
````

#### `ai_docs/ui_guide.md` — NEW

**Updated:**

````markdown
# UI Structure Guide

Rules for building screens and widgets. Styling and colours are covered in `ai_docs/styling_guide.md`.

## File size limit

- **Aim for at most 250 lines per UI file** (screen or widget).
- **350 lines is the hard maximum.** A UI file must never go over it.
- Once a file passes ~250 lines, or a `build` method nests deeper than about 4–5 widget levels, **split it into smaller widgets.**
- Count the whole file, including imports.

## Where split-out widgets go

| The widget is used… | Put it in |
|---|---|
| only inside one feature | `lib/features/<feature_name>/presentation/widgets/` |
| by two or more features, or is generic (buttons, inputs, loaders, empty/error states) | `lib/common/widgets/` |
| helpers that show UI imperatively (snackbars, dialogs, bottom-sheet launchers) | `lib/common/ui_utils/` |

- If a feature widget becomes needed by a second feature, **move** it to `lib/common/widgets/` and update the imports. Don't copy it.
- Before creating a new common widget, check `lib/common/widgets/` for one you can reuse: `GenericButton`, `CustomTextField`, `Loading`, `Responsive`.
- Common widgets must not depend on any feature's bloc, entity or model. Pass data in through constructor parameters and callbacks.

## How to split

- Extract **widget classes** (`StatelessWidget`/`StatefulWidget`), not methods that return widgets (`Widget _buildHeader()`). Widget classes can be `const`, rebuild on their own, and are easy to test.
- One public widget per file. The file name matches the class in snake_case (`OrderSummaryCard` → `order_summary_card.dart`).
- A screen is a thin composition: `Scaffold`, bloc listeners and builders, and a layout of section widgets.
- Pass feature widgets only what they need (an entity, values, callbacks). Read the bloc with `context.read`/`BlocBuilder` only where the state is actually used, and use `buildWhen` to limit rebuilds.

```
features/order/presentation/
  screens/order_screen.dart          # ~80 lines: Scaffold + listeners + layout
  widgets/order_header.dart
  widgets/order_items_list.dart
  widgets/order_summary_card.dart
common/widgets/
  empty_state.dart                   # used by order + cart features
```

## Other UI rules

- Use `const` constructors wherever possible.
- Dispose controllers (`TextEditingController`, `ScrollController`, `AnimationController`, `FocusNode`) in `dispose()`.
- One-off reactions (snackbars, dialogs, navigation) go in a `BlocListener` with `listenWhen`. Never trigger them from `build`/`BlocBuilder`.
- Navigate with `go_router` (`context.go` / `context.push`). Routes live in `lib/core/routes/app_router.dart`.
- Use `Responsive` or `LayoutBuilder` for layouts that change with screen size, and test at phone width.
- Give interactive widgets a stable `Key` (for example `Key('order_submit_button')`) so widget and integration tests can find them.
````

#### `ai_docs/testing_guide.md` — NEW

**Updated:**

````markdown
# Testing Guide

**A feature, UI change or API call is not complete until its unit, widget and integration tests are written and passing.**

Tools: `flutter_test`, `mocktail` (mocks), `integration_test` (SDK). `bloc_test` is **not** used because it conflicts with this SDK's pinned packages, so test blocs through `bloc.stream` (shown below).

## Required tests per change

| Change | Unit | Widget | Integration |
|---|---|---|---|
| New API call | model `fromJson`/`toJson`, data source, repository impl (success + `CustomException` + unknown error), usecase, bloc | the screen/widget showing the result (loading, success, error) | flow from user action to visible result |
| New screen / UI | bloc logic it adds | the screen, plus every new feature widget with logic or conditional UI | the main user journey through the screen |
| New common widget | — | rendering, every parameter variant, callbacks | — |
| Bug fix | a regression test that fails before the fix | (if it is a UI bug) | — |

## Layout (mirrors `lib/`)

```
test/
  helpers/                       # shared mocks, pumpApp helper, fixtures
  features/<feature>/
    data/models/…_test.dart
    data/data_sources/…_test.dart
    data/repositories_impl/…_test.dart
    domain/usecases/…_test.dart
    presentation/blocs/…_test.dart
    presentation/screens/…_test.dart
    presentation/widgets/…_test.dart
  common/widgets/…_test.dart
integration_test/
  <feature>_flow_test.dart
```
The file name is `<source_file_name>_test.dart`.

## Unit tests

### Model
```dart
test('UserModel.fromJson maps all fields', () {
  final model = UserModel.fromJson({'message': 'hi', 'serverInfo': {'platform': 'vercel', 'uptime': 3}});
  expect(model.message, 'hi');
  expect(model.serverInfo?.platform, 'vercel');
  expect(model.serverInfo?.uptime, 3.0);
});
```

### Data source (mock `NetworkClient`)
```dart
class MockNetworkClient extends Mock implements NetworkClient {}

test('getCliDetails calls the endpoint and parses the body', () async {
  final client = MockNetworkClient();
  when(() => client.get(path: any(named: 'path'), requiresAuth: any(named: 'requiresAuth')))
      .thenAnswer((_) async => Response(requestOptions: RequestOptions(), data: {'latestVersion': '1.3.1'}));

  final result = await SampleDataSourceImpl(client).getCliDetails();

  expect(result.latestVersion, '1.3.1');
  verify(() => client.get(path: ApiEndpoints.cliDetails, requiresAuth: false)).called(1);
});
```

### Repository (mock the data source, cover every branch)
```dart
test('returns Left(ApiRequestFailure) on CustomException', () async {
  when(() => dataSource.getCliDetails()).thenThrow(CustomException.otherException('boom'));
  final result = await repository.getCliDetails();
  expect(result, Left(Failure.apiRequestFailure('boom')));
});
```

### UseCase
Check that it delegates to the repository and returns the result unchanged.

### Bloc (no bloc_test, so use `emitsInOrder`)
```dart
test('emits loading then data on success', () async {
  final user = UserEntity(message: 'hi');
  when(() => getUserUseCase('Vineeth')).thenAnswer((_) async => Right(user));
  final bloc = SampleBloc(getUserUseCase, getCliDetailsUseCase);

  bloc.add(const SampleEvent.getUser('Vineeth'));

  await expectLater(bloc.stream, emitsInOrder([
    const SampleState(isUserLoading: true),
    SampleState(userResponse: user),
  ]));
  await bloc.close();
});
```
Always cover: success, failure (error message in state), and the loading flag being reset.

## Widget tests

- Wrap the widget in `MaterialApp(theme: AppTheme.light, …)`. Widgets read `context.appColors`, which throws without the theme. Put this in a `pumpApp` helper in `test/helpers/`.
- Mock the bloc with mocktail and stub `state`, `stream` and `close`:
  ```dart
  class MockSampleBloc extends Mock implements SampleBloc {}

  final bloc = MockSampleBloc();
  when(() => bloc.state).thenReturn(const SampleState(isCliLoading: true));
  when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
  when(() => bloc.close()).thenAnswer((_) async {});

  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.light,
    home: MultiBlocProvider(
      providers: [
        BlocProvider<SampleBloc>.value(value: bloc),
        BlocProvider(create: (_) => ThemeCubit()),
      ],
      child: const SampleScreen(),
    ),
  ));
  expect(find.byType(CircularProgressIndicator), findsOneWidget);
  ```
- To test a `BlocListener` (snackbar or dialog), give the stream a new state: `when(() => bloc.stream).thenAnswer((_) => Stream.value(errorState));` then `await tester.pump();`.
- Check that user actions dispatch events: `verify(() => bloc.add(const SampleEvent.getUser('Vineeth'))).called(1);` (freezed events have value equality).
- Cover: initial render, loading, error, success/data, validation messages, button taps, and light **and** dark theme for widgets with custom colours.
- Find widgets by `Key` or text, not by fragile tree positions.

## Integration tests

- They live in `integration_test/` and start with `IntegrationTestWidgetsFlutterBinding.ensureInitialized();`.
- Boot the real app (`MyApp`) with real DI, then **replace the repository with a fake** so tests are deterministic and don't depend on the network:
  ```dart
  void main() {
    IntegrationTestWidgetsFlutterBinding.ensureInitialized();

    setUp(() async {
      await getIt.reset();
      FlavorConfig.initialize(Flavor.dev);
      await configureInjection();
      getIt.allowReassignment = true;
      getIt.registerLazySingleton<SampleRepository>(() => FakeSampleRepository());
    });

    testWidgets('user enters name and sees greeting', (tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Vineeth');
      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Message:'), findsOneWidget);
    });
  }
  ```
- Cover the main journey of each feature (happy path) and at least one error path.
- Run them on a device or simulator: `flutter test integration_test`.

## Commands (all must pass before a task is done)

```bash
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter test integration_test        # needs a running device/simulator
```
If no device is available for the integration tests, say so explicitly. Never claim they passed.
````


### 10.6 Agent files, skills and rules (§6.2)

#### `AGENTS.md` — NEW

**Updated:**

````markdown
# Project rules for AI coding agents

This Flutter project was generated by **easy_init_cli** (`easy_init.json`: architecture `tdd_clean`, pattern `brf` = BLoC + Freezed). These rules apply to every change. Detailed guides are in `ai_docs/`. **Read the relevant guide before writing code in that area.**

| Area | Guide |
|---|---|
| Clean architecture & API calls | `ai_docs/api_flow_guide.md` |
| Colours, theme, text styles | `ai_docs/styling_guide.md` |
| Screen/widget structure & file size | `ai_docs/ui_guide.md` |
| Unit / widget / integration tests | `ai_docs/testing_guide.md` |

Reference implementation: `lib/features/sample/` (all layers) and `lib/common/widgets/`.

## Stack
`flutter_bloc` + `freezed` (state/events/failures) · `injectable` + `get_it` (DI, `getIt` in `lib/core/dependency_injection/config/configure_injection.dart`) · `dio` via `NetworkClient` (`lib/core/network/`) · `dartz` `Either<Failure, T>` · `go_router` (`lib/core/routes/app_router.dart`) · `mocktail` + `integration_test` for tests.

## Architecture (must)
- **Create a new feature with the CLI only:** run `easy create feature:<feature_name>` from the project root. It generates `lib/features/<feature_name>/`:
  - `data/` (data_sources, models, repositories_impl)
  - `domain/` (entities, repositories, usecases)
  - `presentation/` (blocs, screens, widgets)
  - stub files: `<feature_name>_datasource.dart`, `<feature_name>_repo_impl.dart`, `<feature_name>_repository.dart`, and `<feature_name>_screen.dart` (a Placeholder).

  Then fill in the stubs and add the entities, models, usecases and bloc yourself. Never create a feature's folders by hand, and keep the generated file and class names. If `easy` is missing, install it with `dart pub global activate easy_init_cli`.
- **Domain** is pure Dart and never imports `data/`, `presentation/`, Flutter or Dio.
- The **data source** calls `NetworkClient`; endpoints go in `lib/core/api_endpoints/api_endpoints.dart`.
- The **repository impl** catches `CustomException` and other errors and returns `Left(Failure…)`. Exceptions never reach a bloc.
- **Blocs** call UseCases only. Events and state use `freezed`; state is a `sealed class` with `@Default`s. No `equatable`.
- Register classes with injectable annotations:
  - `@lazySingleton` for usecases;
  - `@LazySingleton(as: Interface)` for data sources and repositories;
  - `@injectable` for blocs.
- After changing annotated or freezed classes, run `easy build` or `dart run build_runner build --delete-conflicting-outputs`. Never hand-edit `*.freezed.dart` or `*.config.dart`.

## Theme & colours (must)
- No hardcoded colours in widgets: no `Colors.x` (except `transparent`), no `Color(0x…)`, no `?? Colors.x` fallbacks. Raw hex values exist only in `lib/core/theme/app_palette.dart`.
- Use `context.colorScheme` for Material roles and `context.appColors` for app tokens (`success`, `warning`, `textMuted`, `border`). If a role is missing, add a token to `AppColors` (light **and** dark, plus `copyWith` and `lerp`).
- Don't branch colours on light/dark mode. Prefer the component themes in `app_theme.dart` over per-widget styling.
- Text: use `context.bodyMedium(...)` and the other helpers from `theme_ext.dart`, plus `.copyWith`. For opacity use `.withValues(alpha:)`, never `.withOpacity`.
- Theme mode is held only by `ThemeCubit`. It isn't saved yet; leave it that way unless asked.

## UI structure (must)
- **UI files: aim for ≤ 250 lines; 350 lines is the hard maximum.** Split larger UIs into widget classes, not `_buildX()` methods.
- Where split widgets go:
  - widgets used by only one feature: `lib/features/<feature_name>/presentation/widgets/`;
  - widgets used by more than one feature, or generic ones: `lib/common/widgets/`. Move a widget there, don't duplicate it, once a second feature needs it.
- Check `lib/common/widgets/` before creating a new widget.
- Dispose controllers. Use `BlocListener` with `listenWhen` for snackbars, dialogs and navigation. Give interactive widgets `Key`s for tests.

## Testing (must, before a task is complete)
- **Unit tests:** model, data source, repository impl (success and every failure branch), usecase, bloc.
- **Widget tests:** every new or changed screen, and feature or common widgets that have logic. Wrap them in `MaterialApp(theme: AppTheme.light)`.
- **Integration tests:** the main user flow of each feature, in `integration_test/<feature>_flow_test.dart`, with the repository replaced by a fake through `getIt`.
- Tests mirror `lib/` under `test/`. Use `mocktail`. Don't use `bloc_test`; it conflicts with this SDK.

## Definition of done
Run all of these and report the real results:
```bash
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter test integration_test   # requires a device/simulator. If none is available, say so; never claim it passed
```
````

#### `CLAUDE.md` — NEW

**Updated:**

````markdown
# CLAUDE.md

@AGENTS.md

## Claude Code skills in this project
Use these project skills (`.claude/skills/`) for the matching task:
- `create-feature`: create a new feature. Scaffold it with `easy create feature:<feature_name>`, then fill in all layers, DI, the route and tests.
- `api-integration`: add an API call to an existing or new feature.
- `build-ui`: build or refactor a screen or widget (theme rules, 250/350-line limit, widget placement).
- `write-tests`: write unit, widget and integration tests and run the definition-of-done checks.
````

#### `.claude/skills/create-feature/SKILL.md` — NEW

**Updated:**

````markdown
---
name: create-feature
description: Create a complete new feature in this easy_init_cli Flutter project — scaffold it with `easy create feature:<feature_name>`, then fill in domain, data, presentation (BLoC + freezed), DI, route, and unit/widget/integration tests. Use when the user asks to create, add, or build a new feature, module, or screen backed by an API.
---

# Create a feature

New features are **always scaffolded with the easy_init_cli command**, never by creating the folders by hand. After that, fill in the generated files and follow this project's clean architecture. The reference implementation is `lib/features/sample/`.

## Before you start
1. Read `ai_docs/api_flow_guide.md`, `ai_docs/ui_guide.md`, `ai_docs/styling_guide.md` and `ai_docs/testing_guide.md`.
2. Confirm the feature name (snake_case, e.g. `order_history`), the endpoints with their request and response shapes, and the screens. Ask if any of these are unclear. Don't invent API contracts.
3. Check that `lib/features/<feature_name>/` doesn't already exist. The CLI refuses to overwrite an existing feature.

## Step 1 — Scaffold with the CLI
Run this from the **project root**, where `easy_init.json` is:
```bash
easy create feature:<feature_name>
```
- If `easy` isn't found, install it with `dart pub global activate easy_init_cli` and make sure `~/.pub-cache/bin` is on PATH.
- Don't run `easy init` or `easy create project` here; the project is already initialized.

It generates:
```
lib/features/<feature_name>/
  data/
    data_sources/<feature_name>_datasource.dart     # empty abstract <Feature>DataSource + <Feature>DataSourceImpl(NetworkClient)
    models/.gitkeep
    repositories_impl/<feature_name>_repo_impl.dart # <Feature>RepoImpl implements <Feature>Repository
  domain/
    entities/.gitkeep
    repositories/<feature_name>_repository.dart     # empty abstract <Feature>Repository
    usecases/.gitkeep
  presentation/
    blocs/.gitkeep
    screens/<feature_name>_screen.dart              # StatelessWidget returning Placeholder()
    widgets/.gitkeep
```
- For a feature named `auth` or `authentication`, the CLI generates `login_screen.dart`, `signup_screen.dart`, `forgot_password_screen.dart` and `otp_screen.dart` instead of `<feature_name>_screen.dart`.
- Keep the generated file and class names (`<feature_name>_repo_impl.dart` / `<Feature>RepoImpl`). Don't rename them to match `sample`.

## Step 2 — Fill in the generated feature (in this order)
1. **Endpoints:** add them to `lib/core/api_endpoints/api_endpoints.dart`.
2. **Domain:**
   - `domain/entities/<name>_entity.dart`: pure Dart.
   - Add method signatures returning `Future<Either<Failure, T>>` to the generated `<feature_name>_repository.dart`.
   - `domain/usecases/<action>_usecase.dart`: one per action, `@lazySingleton`, implementing `UseCase<T, Params>`.
3. **Data:**
   - `data/models/<name>_model.dart`: extends the entity, with `fromJson`. Request bodies get an `XRequest` class with `toJson`.
   - Add the methods to the generated `<Feature>DataSource` and `<Feature>DataSourceImpl`. Use `client.get/post/…`, with `requiresAuth: false` for public endpoints. Don't use try/catch here.
   - Implement the methods in the generated `<Feature>RepoImpl`. Make the data-source field `final`. Map `CustomException` to `Left(Failure.apiRequestFailure(e.message))` and any other error to a generic failure.
4. **Presentation:**
   - Create `presentation/blocs/<feature_name>_bloc/` with `<feature_name>_bloc.dart`, `_event.dart` and `_state.dart`. The CLI doesn't generate a bloc.
     - Events and state use `freezed`; state is a `sealed class` with `@Default`s.
     - The bloc is annotated `@injectable`.
     - Use separate `isXLoading` / `xError` / `xData` fields per request, and clear the error when a request starts.
   - Replace the `Placeholder()` in the generated screen with the real UI. Follow the `build-ui` skill: theme tokens only, ≤ 250 lines per file with 350 as the hard maximum, feature widgets in `presentation/widgets/`, shared ones in `lib/common/widgets/`.
5. **Cleanup:** delete each `.gitkeep` once its folder has a real file.
6. **Wiring:**
   - Add a `GoRoute` in `lib/core/routes/app_router.dart`.
   - Provide the bloc: screen-scoped in the route builder with `BlocProvider(create: (_) => getIt<XBloc>())`, or app-wide in the `MultiBlocProvider` in `lib/app.dart`.
7. **Codegen:** `easy build`, or `dart run build_runner build --delete-conflicting-outputs`.

## Step 3 — Tests (required)
Follow the `write-tests` skill:
- unit tests for the model, data source, repo impl, usecases and bloc;
- widget tests for the screen and for widgets that have logic;
- an integration test for the main flow in `integration_test/<feature_name>_flow_test.dart`.

## Step 4 — Verify
Run `flutter analyze` and `flutter test`. Run `flutter test integration_test` on a device, or say clearly that no device was available. Report the real results.

## Checklist before saying "done"
- [ ] The feature was scaffolded with `easy create feature:<feature_name>`, not by hand.
- [ ] Domain imports nothing from data, presentation, Flutter or Dio.
- [ ] No exception can escape `<Feature>RepoImpl`.
- [ ] The generated `Placeholder()` is gone, and no empty generated stubs or `.gitkeep`s are left in used folders.
- [ ] No hardcoded colours; `context.colorScheme` / `context.appColors` only.
- [ ] Every UI file is ≤ 350 lines (ideally ≤ 250). Widgets are in the right folder.
- [ ] Controllers are disposed, and `BlocListener`s have `listenWhen`.
- [ ] Unit, widget and integration tests exist and pass. `flutter analyze` is clean.
````

#### `.claude/skills/api-integration/SKILL.md` — NEW

**Updated:**

````markdown
---
name: api-integration
description: Add or change an API call in this Flutter project following its clean-architecture flow (endpoint → datasource → repository → usecase → bloc → UI) with NetworkClient, Either<Failure,T>, freezed, injectable, and tests. Use when the user asks to integrate, call, consume, or hook up an API/endpoint.
---

# API integration

Follow `ai_docs/api_flow_guide.md` exactly. Read it first. The working example is the `getUser` / `getCliDetails` flow in `lib/features/sample/`.

## Flow
```
ApiEndpoints → DataSource (NetworkClient) → Model.fromJson
            → RepositoryImpl (CustomException → Left(Failure)) → UseCase → Bloc (freezed state) → UI
```

## Steps
1. **Get the contract:** the method, path, auth requirement, request body and response JSON. If the user hasn't given it, ask, or read it from the API docs they point to.
2. **Endpoint:** add a `static String` to `lib/core/api_endpoints/api_endpoints.dart`.
3. **Model:** create it in `data/models/`. It extends the entity and parses defensively: cast numbers with `(json['x'] as num?)?.toDouble()`, and check nested objects for null. Request payloads get an `XRequest` class with `toJson()`.
4. **Data source:**
   - Add a method to the abstract class and to the `Impl`.
   - Use `client.get/post/put/patch/delete`. Auth is on by default; pass `requiresAuth: false` for public endpoints.
   - Don't wrap it in try/catch. `NetworkClient` already throws `CustomException`.
5. **Repository:** add the method to the domain interface and to the impl. The impl returns `Right(model)`, maps `on CustomException catch (e)` to `Left(Failure.apiRequestFailure(e.message))`, and maps any other error to `Left(Failure.apiRequestFailure('Something went wrong'))`.
   - If the UI needs to tell failure types apart (for example 401 or validation errors), add a new case to the `Failure` sealed class in `lib/core/failures/failures.dart`. Don't overload strings.
6. **UseCase:** one class per action, annotated `@lazySingleton`, implementing `UseCase<T, Params>`. Use `NoParams` when there's no input.
7. **Bloc:**
   - Add a freezed event.
   - Add state fields `isXLoading`, `xError` and `xData`.
   - In the handler, emit loading with the error cleared, call the usecase, then `fold` into an error state or a data state.
8. **UI:**
   - Dispatch the event.
   - Show the loading state with `Loading` (`lib/common/widgets/loading.dart`).
   - Show errors with `AppSnackBar` inside a `BlocListener` that has `listenWhen: (p, c) => p.xError != c.xError && c.xError != null`.
9. **Codegen:** `dart run build_runner build --delete-conflicting-outputs`.
10. **Tests (required):** use the `write-tests` skill.
    - Unit tests: model `fromJson`, the data source (mock `NetworkClient` and verify the path and `requiresAuth`), the repository (success, `CustomException`, unknown error), the usecase, and the bloc (loading → success, loading → error).
    - A widget test for the UI states.
    - An integration test for the flow, using a fake repository.
11. **Verify:** `flutter analyze` and `flutter test`. Run `flutter test integration_test` on a device, or say clearly that no device was available.

## Don'ts
- Don't call `Dio` or `NetworkClient` from a bloc, usecase or widget.
- Don't return a model type from the domain layer's contract. Return the entity type.
- Don't let a raw exception reach the bloc.
- Don't hand-edit `*.freezed.dart` or `configure_injection.config.dart`.
````

#### `.claude/skills/build-ui/SKILL.md` — NEW

**Updated:**

````markdown
---
name: build-ui
description: Build or refactor Flutter screens and widgets in this project using its theme system (ColorScheme + AppColors tokens, no hardcoded colours), the 250-line target / 350-line hard limit per UI file, and the widget placement rules (feature widgets vs lib/common/widgets). Use when creating, designing, styling, or splitting any screen or widget.
---

# Build UI

Read `ai_docs/ui_guide.md` and `ai_docs/styling_guide.md` first.

## Hard rules
1. **File size:** aim for ≤ 250 lines per UI file. **Never go over 350.** Check with `wc -l <file>` after writing.
2. **Splitting:** extract `StatelessWidget`/`StatefulWidget` classes, not `Widget _buildX()` methods. One public widget per file, with the file name in snake_case of the class.
3. **Placement:**
   - a widget used by one feature goes in `lib/features/<feature_name>/presentation/widgets/`;
   - a widget used by two or more features, or a generic one, goes in `lib/common/widgets/`. It takes data through parameters and callbacks and never imports a feature's bloc or entities;
   - imperative helpers (snackbars, dialogs) go in `lib/common/ui_utils/`.
   - If an existing feature widget is now needed elsewhere, **move** it to `common/widgets/` and fix the imports. Never duplicate it.
4. **Colours:**
   - Use `context.colorScheme.*` for Material roles and `context.appColors.*` for `success`, `warning`, `textMuted` and `border`.
   - Never use `Colors.x` (except `transparent`) or `Color(0x…)`, and never add a `??` colour fallback or an `isDarkTheme ? colourA : colourB` choice.
   - If a token is missing, add it to `AppColors` (light and dark, `copyWith`, `lerp`) with its raw value in `AppPalette`.
5. **Component themes first:**
   - `ElevatedButton`/`GenericButton`, `TextField`/`CustomTextField`, `AlertDialog`, `SnackBar`/`AppSnackBar`, `Card` and `AppBar` are styled in `lib/core/theme/app_theme.dart`. Don't restyle them per widget.
   - If the design changes for all of them, edit the component theme instead.
6. **Text:** use `context.titleMedium(...)` and the other helpers plus `.copyWith(...)`. No raw `TextStyle(...)`. Use `.withValues(alpha:)`, never `.withOpacity`.

## Workflow
1. Check `lib/common/widgets/` for existing building blocks: `GenericButton`, `CustomTextField`, `Loading`, `Responsive`.
2. Sketch the widget tree and pick the split points: header, list, item, form, footer, and so on. Decide whether each piece is feature-only or common.
3. Write the screen as a thin composition: `Scaffold`, then `BlocListener`s (with `listenWhen`) for side effects, then `BlocBuilder` (with `buildWhen` where useful), then section widgets.
4. Use `const` constructors, dispose controllers, and add a `Key` to interactive widgets (`Key('<feature>_<purpose>')`) for tests.
5. Run `wc -l` on every UI file you touched. Split any file over 250 lines where it makes sense, and **must** split any over 350.
6. Write **widget tests** for the new or changed screen and for widgets that have logic or conditional UI (see the `write-tests` skill). Test light and dark themes for widgets with custom colours.
7. Run `flutter analyze` and `flutter test`.

## Self-review grep (should return nothing outside app_palette.dart)
```bash
grep -rnE "(^|[^A-Za-z])Colors\.|Color\(0x|withOpacity|appColors\?" lib --include='*.dart' | grep -v -e app_palette.dart -e Colors.transparent
```
````

#### `.claude/skills/write-tests/SKILL.md` — NEW

**Updated:**

````markdown
---
name: write-tests
description: Write and run unit, widget, and integration tests for this Flutter project (mocktail, flutter_test, integration_test; no bloc_test) and run the definition-of-done checks. Use when adding tests, after implementing a feature/UI/API call, when fixing a bug, or before declaring any task complete.
---

# Write tests

Read `ai_docs/testing_guide.md` first. It has copy-ready patterns for every layer.

**No feature, UI change or API call is complete without passing unit, widget and integration tests.**

## What to write

| You changed | Write |
|---|---|
| Model | `fromJson` with full JSON, missing/null fields, and number casting. Request `toJson`. |
| Data source | Mock `NetworkClient`. Verify the path, method and `requiresAuth`, and the parsed result. Check that `CustomException` propagates. |
| Repository impl | Mock the data source: `Right` on success, `Left(ApiRequestFailure(msg))` on `CustomException`, and a generic `Left` on other errors. |
| UseCase | Delegates to the repository and returns the result unchanged. |
| Bloc | Loading → success, loading → error, error cleared on retry, plus any extra events. Use `expectLater(bloc.stream, emitsInOrder([...]))`. |
| Screen / widget | Initial, loading, error (snackbar), success (dialog/data), validation, taps dispatching the right event, light and dark theme. |
| User flow | `integration_test/<feature>_flow_test.dart` with real DI and the repository replaced by a fake through `getIt`. Cover the happy path and one error path. |
| Bug fix | A test that reproduces the bug and fails before the fix. |

## Conventions
- Paths mirror `lib/` under `test/` (`test/features/<feature>/…`, `test/common/widgets/…`) and are named `<source_file>_test.dart`.
- Shared mocks, fakes and the `pumpApp` helper go in `test/helpers/`. Reuse them; don't redeclare mocks in every file.
- Use `mocktail` (`class MockX extends Mock implements X {}`) and `registerFallbackValue` for custom argument types used with `any()`.
- **Don't add `bloc_test`.** It doesn't resolve with this SDK's pinned packages. To mock a bloc in widget tests, stub `state`, `stream` and `close`.
- Widget tests must wrap in `MaterialApp(theme: AppTheme.light)`, because `context.appColors` needs the theme extension. Provide `ThemeCubit` if the widget reads it.
- Find widgets by `Key` or visible text. Use `pumpAndSettle` after navigation and dialogs.
- Group tests by method or behaviour with `group()`. Test names describe the behaviour: `'emits error when usecase fails'`.

## Run (all must pass; report the real output)
```bash
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter test integration_test   # needs a booted simulator/emulator or connected device
```
- If tests fail, fix the code or the test. Don't weaken assertions to make them pass.
- If no device is available for the integration tests, say so explicitly and list which integration tests were written but not run. Never claim they passed.
````

#### `.agents/rules/architecture.md` — NEW

**Updated:**

````markdown
---
trigger: always_on
---

# Architecture

This Flutter project was generated by easy_init_cli (clean architecture with BLoC and Freezed). The full guide is `ai_docs/api_flow_guide.md`; read it before touching features or APIs. The reference implementation is `lib/features/sample/`.

- **Create new features only with the CLI:** run `easy create feature:<feature_name>` from the project root.
  - It generates the `data/`, `domain/` and `presentation/` folders and these stubs: `<feature_name>_datasource.dart`, `<feature_name>_repo_impl.dart` (`<Feature>RepoImpl`), `<feature_name>_repository.dart`, and `<feature_name>_screen.dart` (a Placeholder).
  - Fill in the stubs, then add the entities, models, usecases and bloc (`presentation/blocs/<feature_name>_bloc/`) yourself.
  - Keep the generated names, and delete each `.gitkeep` once its folder has files.
  - Never create a feature's folders by hand. If `easy` is missing, run `dart pub global activate easy_init_cli`.
- Each feature lives in `lib/features/<feature_name>/` with three layers:
  - `data/`: `data_sources/`, `models/`, `repositories_impl/`
  - `domain/`: `entities/`, `repositories/`, `usecases/`
  - `presentation/`: `blocs/`, `screens/`, `widgets/`
- Domain is pure Dart and never imports `data/`, `presentation/`, Flutter or Dio.
- Flow:
  - Request: UI → Bloc → UseCase → Repository (interface) → RepositoryImpl → DataSource → `NetworkClient`.
  - Response: an `Either<Failure, Entity>` comes back up to the Bloc, which emits a freezed state to the UI.
- Endpoints go in `lib/core/api_endpoints/api_endpoints.dart`. HTTP calls go only through `NetworkClient` (`lib/core/network/network_client.dart`); pass `requiresAuth: false` for public endpoints.
- The repository impl catches `CustomException` and other errors and returns `Left(Failure.apiRequestFailure(...))`. Exceptions never reach a bloc.
- Blocs call UseCases only. Events and state use `freezed`; state is a `sealed class` with `@Default`s. No `equatable`.
- DI annotations (injectable):
  - `@lazySingleton` for usecases;
  - `@LazySingleton(as: Interface)` for data sources and repositories;
  - `@injectable` for blocs.
- Routes go in `lib/core/routes/app_router.dart` (go_router). App-wide blocs are provided in `lib/app.dart`.
- After changing freezed or injectable classes, run `dart run build_runner build --delete-conflicting-outputs`. Never hand-edit `*.freezed.dart` or `*.config.dart`.
````

#### `.agents/rules/theming.md` — NEW

**Updated:**

````markdown
---
trigger: glob
globs: lib/**/*.dart
---

# Theme & colours

The full guide is `ai_docs/styling_guide.md`.

- Never hardcode colours in widgets: no `Colors.x` (except `Colors.transparent`), no `Color(0x...)`, no `?? Colors.x` fallbacks. Raw hex values exist only in `lib/core/theme/app_palette.dart`.
- Material roles (primary, onPrimary, surface, surfaceContainer*, onSurface, onSurfaceVariant, outline, error, onError, scrim) come from `context.colorScheme`.
- App-specific roles (`success`, `onSuccess`, `warning`, `onWarning`, `textMuted`, `border`) come from `context.appColors`. It is non-nullable, so never write `appColors?.`.
- Missing role? Add a non-nullable field to `AppColors` (`lib/core/theme/app_colors.dart`). Set it in both `AppColors.light` and `AppColors.dark`, and update `copyWith` and `lerp`. Put its raw value in `AppPalette`.
- Never pick colours with `isDarkTheme ? a : b`; tokens already adapt.
- Buttons, inputs, dialogs, snackbars, cards, the app bar and the bottom nav are styled in `lib/core/theme/app_theme.dart`. Don't restyle them per widget; change the component theme instead.
- Text: use the `context.bodyMedium(color:, fontSize:, fontWeight:)` helpers from `lib/core/extensions/theme_ext.dart` plus `.copyWith(...)`. No raw `TextStyle(...)`.
- Opacity: `.withValues(alpha: x)`. `.withOpacity` is deprecated.
- Theme mode is held only by `ThemeCubit` (`lib/core/theme/theme_cubit.dart`). Toggle it with `context.read<ThemeCubit>().toggle(Theme.of(context).brightness)`. It isn't saved; don't add saving unless asked.
````

#### `.agents/rules/ui-structure.md` — NEW

**Updated:**

````markdown
---
trigger: glob
globs: lib/features/**/presentation/**/*.dart, lib/common/**/*.dart
---

# UI structure

The full guide is `ai_docs/ui_guide.md`.

- **File size:** aim for at most 250 lines per UI file (screen or widget). **350 lines is the hard maximum.** If a file grows past that, split it.
- Split into widget classes (`StatelessWidget`/`StatefulWidget`), not `Widget _buildX()` methods. One public widget per file, with the file name in snake_case of the class.
- Where widgets go:
  - Used only by one feature: `lib/features/<feature_name>/presentation/widgets/`.
  - Used by two or more features, or generic: `lib/common/widgets/`. Common widgets take data through parameters and callbacks and never import a feature's bloc or entities.
  - Imperative UI helpers (snackbars, dialogs): `lib/common/ui_utils/`.
  - When a second feature needs a feature widget, move it to `lib/common/widgets/` and update the imports. Never duplicate it.
- Reuse the existing common widgets before creating new ones: `GenericButton`, `CustomTextField`, `Loading`, `Responsive`.
- A screen is a thin composition: `Scaffold`, `BlocListener` (with `listenWhen`) for snackbars, dialogs and navigation, `BlocBuilder` (with `buildWhen` where useful), and section widgets.
- Use `const` constructors, dispose every controller and focus node, and add `Key('<feature>_<purpose>')` to interactive widgets for tests.
````

#### `.agents/rules/testing.md` — NEW

**Updated:**

````markdown
---
trigger: always_on
---

# Testing (required before any task is complete)

The full guide, with code patterns, is `ai_docs/testing_guide.md`.

A feature, UI change or API call is not done until unit, widget and integration tests are written and passing.

- **Unit tests** (`test/features/<feature>/...`, mirroring `lib/`):
  - model `fromJson`/`toJson`;
  - data source (mock `NetworkClient`; verify the path and `requiresAuth`);
  - repository impl (success, `CustomException`, unknown error);
  - usecase;
  - bloc: loading → success, loading → error, using `expectLater(bloc.stream, emitsInOrder([...]))`.
- **Widget tests**: every new or changed screen, and feature or common widgets with logic. Wrap them in `MaterialApp(theme: AppTheme.light)`, mock blocs with mocktail by stubbing `state`, `stream` and `close`, and cover the loading, error, success, validation and tap → event cases.
- **Integration tests**: `integration_test/<feature>_flow_test.dart`. Call `IntegrationTestWidgetsFlutterBinding.ensureInitialized()`, set up real DI, override the repository with a fake via `getIt.allowReassignment = true`, and pump `MyApp`. Cover the happy path and one error path.
- Use `mocktail` only. Do NOT add `bloc_test`; it conflicts with the SDK's pinned packages.
- Put shared mocks, fakes and the `pumpApp` helper in `test/helpers/`.
- Bug fixes need a regression test.

## Definition of done (run all; report the real output)
```bash
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter test integration_test   # needs a device/simulator
```
If no device is available for the integration tests, say so explicitly. Never claim they passed. Never weaken assertions to make tests pass.
````

