String cleanAppContent = r'''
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
''';

String cleanLoadingContent = r'''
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
''';

String cleanResponsiveContent = '''
import 'package:flutter/material.dart';

class Responsive extends StatelessWidget {
  const Responsive({
    super.key,
    required this.desktop,
    this.tablet,
    required this.mobile,
  });
  final Widget desktop;
  final Widget? tablet;
  final Widget mobile;

  static bool isMobile(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    return width < 500;
  }

  static bool isTabltet(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    return width > 500 && width < 1024;
  }

  static bool isDestop(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    return width >= 1024;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 1024) {
          return desktop;
        } else if (constraints.maxWidth > 500 && constraints.maxWidth < 1024) {
          return tablet == null ? mobile : tablet!;
        } else {
          return mobile;
        }
      },
    );
  }
}
''';

String cleanApiEndpointContent = '''
class ApiEndpoints {
  static String users = "/api/user";
  static String cliDetails = "/api/cli-details";
}
''';

String cleanFlavorConfigContent = '''
enum Flavor {
  dev,
  prod;

  @override
  String toString() => name;
}

class FlavorConfig {
  final String baseUrl;

  final Flavor flavor;

  FlavorConfig({required this.baseUrl, required this.flavor});

  static FlavorConfig? _instance;

  static void initialize(Flavor flavor) {
    switch (flavor) {
      case Flavor.dev:
        _instance = FlavorConfig(
          baseUrl: "https://easy-init-demo-api.vercel.app",
          flavor: Flavor.dev,
        );
        break;

      case Flavor.prod:
        _instance = FlavorConfig(
          baseUrl: "https://easy-init-demo-api.vercel.app",
          flavor: Flavor.prod,
        );
        break;
    }
  }

  static FlavorConfig get instance {
    _instance ??= FlavorConfig(
      baseUrl: "https://easy-init-demo-api.vercel.app",
      flavor: Flavor.dev,
    );
    return _instance!;
  }
}
''';

String cleanAppRouterContent = '''
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/sample/presentation/screens/sample_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SampleScreen()),
    ],
    errorBuilder: (context, state) =>
        const Scaffold(body: Center(child: Text('Something Error'))),
  );
}
''';

String cleanColorsContent = r'''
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
''';

String cleanThemeContent = r'''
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
''';

String cleanSnackBarContent = r'''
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
''';

String cleanCustomTextFieldContent = r'''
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
''';

String cleanGenericButtonContent = r'''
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
''';

String cleanSampleScreenContent = r'''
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
''';

String cleanHeaderSectionContent = r'''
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
''';

String cleanSampleDataSourceContent = '''
import 'package:injectable/injectable.dart';
import '../../../../core/api_endpoints/api_endpoints.dart';
import '../../../../core/network/network_client.dart';
import '../models/cli_details_model.dart';
import '../models/user_model.dart';

abstract class SampleDataSource {
  Future<UserModel> getUser(UserRequest request);
  Future<CliDetailsModel> getCliDetails();
}

@LazySingleton(as: SampleDataSource)
@injectable
class SampleDataSourceImpl implements SampleDataSource {
  final NetworkClient client;

  SampleDataSourceImpl(this.client);

  @override
  Future<UserModel> getUser(UserRequest request) async {
    try {
      final response = await client.post(
        path: ApiEndpoints.users,
        data: request.toJson(),
        requiresAuth: false,
      );
      return UserModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<CliDetailsModel> getCliDetails() async {
    try {
      final response = await client.get(
        path: ApiEndpoints.cliDetails,
        requiresAuth: false,
      );
      return CliDetailsModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
}
''';

String cleanCliDetailsModelContent = '''
import '../../domain/entities/cli_details_entity.dart';

class CliDetailsModel extends CliDetailsEntity {
  CliDetailsModel({
    super.name,
    super.latestVersion,
    super.description,
    super.homepage,
    super.fetchedAt,
  });

  factory CliDetailsModel.fromJson(Map<String, dynamic> json) {
    return CliDetailsModel(
      name: json['name'],
      latestVersion: json['latestVersion'],
      description: json['description'],
      homepage: json['homepage'],
      fetchedAt: json['fetchedAt'],
    );
  }
}
''';

String cleanUserModelContent = '''
import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  UserModel({
    super.message,
    super.timestamp,
    super.status,
    super.serverInfo,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      message: json['message'],
      timestamp: json['timestamp'],
      status: json['status'],
      serverInfo: json['serverInfo'] != null
          ? ServerInfoModel.fromJson(json['serverInfo'])
          : null,
    );
  }
}

class ServerInfoModel extends ServerInfoEntity {
  ServerInfoModel({super.platform, super.uptime});

  factory ServerInfoModel.fromJson(Map<String, dynamic> json) {
    return ServerInfoModel(
      platform: json['platform'],
      uptime: (json['uptime'] as num?)?.toDouble(),
    );
  }
}

class UserRequest {
  final String? username;

  UserRequest({this.username});

  Map<String, dynamic> toJson() {
    return {'userName': username};
  }
}
''';

String cleanSampleRepositoryImplContent = '''
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/failures/failures.dart';
import '../../../../core/network/network_exceptions.dart';
import '../../domain/entities/cli_details_entity.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/sample_repository.dart';
import '../data_sources/sample_datasource.dart';
import '../models/user_model.dart';

@LazySingleton(as: SampleRepository)
@injectable
class SampleRepositoryImpl implements SampleRepository {
  final SampleDataSource dataSource;

  SampleRepositoryImpl(this.dataSource);

  @override
  Future<Either<Failure, UserEntity>> getUser(String username) async {
    try {
      final request = UserRequest(username: username);
      final result = await dataSource.getUser(request);
      return Right(result);
    } on CustomException catch (e) {
      return Left(Failure.apiRequestFailure(e.message));
    } catch (e) {
      return Left(Failure.apiRequestFailure("Something went wrong"));
    }
  }

  @override
  Future<Either<Failure, CliDetailsEntity>> getCliDetails() async {
    try {
      final result = await dataSource.getCliDetails();
      return Right(result);
    } on CustomException catch (e) {
      return Left(Failure.apiRequestFailure(e.message));
    } catch (e) {
      return Left(Failure.apiRequestFailure("Something went wrong"));
    }
  }
}
''';

String cleanCliDetailsEntityContent = '''
class CliDetailsEntity {
  final String? name;
  final String? latestVersion;
  final String? description;
  final String? homepage;
  final String? fetchedAt;

  CliDetailsEntity({
    this.name,
    this.latestVersion,
    this.description,
    this.homepage,
    this.fetchedAt,
  });
}
''';

String cleanUserEntityContent = '''
class UserEntity {
  final String? message;
  final String? timestamp;
  final String? status;
  final ServerInfoEntity? serverInfo;

  UserEntity({this.message, this.timestamp, this.status, this.serverInfo});
}

class ServerInfoEntity {
  final String? platform;
  final double? uptime;

  ServerInfoEntity({this.platform, this.uptime});
}
''';

String cleanSampleRepositoryContent = '''
import 'package:dartz/dartz.dart';
import '../../../../core/failures/failures.dart';
import '../entities/cli_details_entity.dart';
import '../entities/user_entity.dart';

abstract class SampleRepository {
  Future<Either<Failure, UserEntity>> getUser(String username);
  Future<Either<Failure, CliDetailsEntity>> getCliDetails();
}
''';

String cleanGetCliDetailsUseCaseContent = '''
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/base_usecase/base_usecase.dart';
import '../../../../core/failures/failures.dart';
import '../entities/cli_details_entity.dart';
import '../repositories/sample_repository.dart';

@lazySingleton
@injectable
class GetCliDetailsUseCase implements UseCase<CliDetailsEntity, NoParams> {
  final SampleRepository repository;

  GetCliDetailsUseCase(this.repository);

  @override
  Future<Either<Failure, CliDetailsEntity>> call(NoParams params) async {
    return await repository.getCliDetails();
  }
}
''';

String cleanGetUserUseCaseContent = '''
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/base_usecase/base_usecase.dart';
import '../../../../core/failures/failures.dart';
import '../entities/user_entity.dart';
import '../repositories/sample_repository.dart';

@lazySingleton
@injectable
class GetUserUseCase implements UseCase<UserEntity, String> {
  final SampleRepository repository;

  GetUserUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(String params) async {
    return await repository.getUser(params);
  }
}
''';

String cleanSampleBlocContent = '''
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../../core/base_usecase/base_usecase.dart';
import '../../../../../core/failures/failures.dart';
import '../../../domain/entities/cli_details_entity.dart';
import '../../../domain/entities/user_entity.dart';
import '../../../domain/usecases/get_cli_details_usecase.dart';
import '../../../domain/usecases/get_user_usecase.dart';

part 'sample_event.dart';
part 'sample_state.dart';
part 'sample_bloc.freezed.dart';

@injectable
class SampleBloc extends Bloc<SampleEvent, SampleState> {
  final GetUserUseCase getUserUseCase;
  final GetCliDetailsUseCase getCliDetailsUseCase;

  SampleBloc(this.getUserUseCase, this.getCliDetailsUseCase)
    : super(SampleState.initial()) {
    on<_GetUser>((event, emit) async {
      emit(state.copyWith(isUserLoading: true, userError: null));
      final result = await getUserUseCase(event.username);
      result.fold(
        (failure) => emit(
          state.copyWith(
            isUserLoading: false,
            userError: failure.map(apiRequestFailure: (e) => e.error),
          ),
        ),
        (success) =>
            emit(state.copyWith(isUserLoading: false, userResponse: success)),
      );
    });

    on<_GetCliDetails>((event, emit) async {
      emit(state.copyWith(isCliLoading: true, cliError: null));
      final result = await getCliDetailsUseCase(NoParams());
      result.fold(
        (failure) => emit(
          state.copyWith(
            isCliLoading: false,
            cliError: failure.map(apiRequestFailure: (e) => e.error),
          ),
        ),
        (success) =>
            emit(state.copyWith(isCliLoading: false, cliDetails: success)),
      );
    });

    on<_ClearUserResponse>((event, emit) {
      emit(state.copyWith(userResponse: null));
    });
  }
}
''';

String cleanSampleEventContent = '''
part of 'sample_bloc.dart';

@freezed
class SampleEvent with _\$SampleEvent {
  const factory SampleEvent.started() = _Started;
  const factory SampleEvent.getUser(String username) = _GetUser;
  const factory SampleEvent.getCliDetails() = _GetCliDetails;
  const factory SampleEvent.clearUserResponse() = _ClearUserResponse;
}
''';

String cleanSampleStateContent = '''
part of 'sample_bloc.dart';

@freezed
sealed class SampleState with _\$SampleState {
  const factory SampleState({
    @Default(false) bool isUserLoading,
    String? userError,
    UserEntity? userResponse,
    @Default(false) bool isCliLoading,
    String? cliError,
    CliDetailsEntity? cliDetails,
  }) = _Initial;

  factory SampleState.initial() => const SampleState();
}
''';

String cleanAppPaletteContent = r'''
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
''';

String cleanThemeCubitContent = r'''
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
''';

String cleanThemeBarrelContent = r'''
export './app_colors.dart';
export './app_palette.dart';
export './app_theme.dart';
export './theme_cubit.dart';
export './typography/typography.dart';
''';

String cleanThemeExtContent = r'''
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


''';
