import 'package:dartz/dartz.dart' show Either, Right;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thressford_admin/app/theme/bloc/theme_bloc.dart';
import 'package:thressford_admin/core/di/service_locator.dart';
import 'package:thressford_admin/core/model/api_model.dart';
import 'package:thressford_admin/features/dashboard/data/models/response/overview_response_model.dart';
import 'package:thressford_admin/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:thressford_admin/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:thressford_admin/features/dashboard/presentation/pages/dashboard_page.dart';

class _FakeThemeBloc extends Cubit<ThemeMode> implements ThemeBloc {
  _FakeThemeBloc() : super(ThemeMode.light);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeDashboardRepository implements DashboardRepository {
  @override
  Future<Either<String, ApiResponse<OverviewModel>>> getOverview() async =>
      Right(
        ApiResponse(
          responseSuccessful: true,
          responseMessage: 'Request completed',
          responseBody: OverviewModel.fromJson({
            'total_users': 39,
            'total_referrals': 25,
            'pending_commissions': 21,
            'paid_commissions': 3,
            'total_paid_sum': 400,
          }),
        ),
      );
}

void main() {
  testWidgets('dashboard tiles show the values from the overview API', (
    tester,
  ) async {
    sl.registerSingleton<ThemeBloc>(_FakeThemeBloc());
    final bloc = DashboardBloc(repo: _FakeDashboardRepository());
    addTearDown(bloc.close);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          home: Scaffold(
            body: BlocProvider<DashboardBloc>.value(
              value: bloc,
              child: const SingleChildScrollView(child: OverviewWidget()),
            ),
          ),
        ),
      ),
    );

    bloc.add(const GetOverviewEvent());
    await tester.pumpAndSettle();

    for (final value in ['39', '25', '21', '£400']) {
      expect(find.text(value, findRichText: true), findsOneWidget);
    }
  });
}
