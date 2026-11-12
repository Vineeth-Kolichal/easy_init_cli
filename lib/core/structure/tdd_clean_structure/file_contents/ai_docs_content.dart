const String stylingGuideArgs = r'''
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
''';

const String apiFlowGuideArgs = r'''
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
''';

const String readmeContentArgs = '''
# Project Title

This project is initialized with **Easy Init CLI** using **Clean Architecture**.

## 📂 Folder Structure

The project follows a scalable folder structure:

```
lib/
├── common/             # Common utilities and helper classes
├── core/               # Core application layers
│   ├── api_endpoints/  # API endpoint definitions
│   ├── config/         # Application configuration files
│   ├── dependency_injection/ # Dependency injection setup
│   ├── extensions/     # Dart extensions associated with core
│   ├── failures/       # Error handling and failures
│   ├── network/        # Network client and exceptions
│   ├── routes/         # Application routing
│   ├── services/       # External services integrations
│   └── theme/          # App theme, colors, and typography
├── features/           # Feature-based clean architecture modules
│   └── [feature_name]/
│       ├── data/       # Data layer (Repositories Impl, Data Sources, Models)
│       ├── domain/     # Domain layer (Entities, UseCases, Repositories)
│       └── presentation/ # Presentation layer (BLoC, Screens, Widgets)
├── main.dart           # Entry point
└── app.dart            # Main app widget
```

## 🤖 AI Vibe Coding

To get the most accurate and context-aware code generation from AI tools (Vibe Coding tool like Antigravity,Cursor etc), please refer to the documents in the `ai_docs` folder:

- **[Styling Guide](ai_docs/styling_guide.md)**: Follow this guide for UI styling, color usage, and theming.
- **[API Flow Guide](ai_docs/api_flow_guide.md)**: Follow this guide for implementing new features, API integration, and state management.

### How to use these docs with AI:
When asking the AI to implement a new feature or fix a UI issue, you can reference these files to ensure the output matches the project's standards.

**Example Prompt:**
> "Implement a new feature for 'User Profile' following the @[ai_docs/api_flow_guide.md] and using the styles defined in @[ai_docs/styling_guide.md]."
''';

const String uiGuideArgs = r'''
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
''';

const String testingGuideArgs = r'''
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
''';
