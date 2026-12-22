import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thressford_admin/app/theme/app_themes.dart';
import 'package:thressford_admin/app/theme/bloc/theme_bloc.dart';
import 'package:thressford_admin/app/view/widgets/loading/skeleton.dart';
import 'package:thressford_admin/app/view/widgets/state/async_list.dart';
import 'package:thressford_admin/app/view/widgets/state/empty_state.dart';
import 'package:thressford_admin/core/di/service_locator.dart';

class _FakeThemeBloc extends Cubit<ThemeMode> implements ThemeBloc {
  _FakeThemeBloc() : super(ThemeMode.light);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final themeBloc = _FakeThemeBloc();
  setUpAll(() => sl.registerSingleton<ThemeBloc>(themeBloc));

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          theme: themeBloc.state == ThemeMode.dark ? darkTheme : lightTheme,
          home: Scaffold(body: child),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
  }

  AsyncList list({
    bool loading = false,
    String? error,
    int count = 0,
    VoidCallback? onRetry,
  }) => AsyncList(
    loading: loading,
    error: error,
    onRetry: onRetry ?? () {},
    skeleton: const UserSkeleton(),
    empty: const EmptyState(
      icon: Icons.inbox,
      title: "Nothing here",
      message: "Come back later.",
    ),
    itemCount: count,
    itemBuilder: (_, index) => Text("Item $index"),
  );

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    group(mode.name, () {
      setUp(() => themeBloc.emit(mode));

      testWidgets('shows a skeleton while loading', (tester) async {
        await pump(tester, list(loading: true));
        expect(find.byType(UserSkeleton), findsWidgets);
        expect(find.text("Nothing here"), findsNothing);
      });

      testWidgets('shows the empty state when there is no data', (
        tester,
      ) async {
        await pump(tester, list());
        expect(find.text("Nothing here"), findsOneWidget);
      });

      testWidgets('shows the error with a working retry', (tester) async {
        var retries = 0;
        await pump(
          tester,
          list(error: "No internet", onRetry: () => retries++),
        );
        expect(find.text("No internet"), findsOneWidget);
        expect(find.text("Nothing here"), findsNothing);
        await tester.tap(find.text("Try again", findRichText: true));
        expect(retries, 1);
      });

      testWidgets('shows data even if a refresh is running or failed', (
        tester,
      ) async {
        await pump(tester, list(loading: true, error: "x", count: 2));
        expect(find.text("Item 1"), findsOneWidget);
        expect(find.byType(UserSkeleton), findsNothing);
      });

      testWidgets('skeletons fit a small phone', (tester) async {
        for (final skeleton in const [
          UserSkeleton(),
          ReferralSkeleton(showEdit: true, showButtons: true),
          WithdrawalSkeleton(),
          AdminSkeleton(),
          ChartSkeleton(),
          PerformersSkeleton(),
        ]) {
          await pump(
            tester,
            SingleChildScrollView(child: skeleton),
            size: const Size(320, 568),
          );
          expect(tester.takeException(), isNull);
        }
      });
    });
  }
}
