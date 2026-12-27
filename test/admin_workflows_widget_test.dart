import 'package:dio/dio.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/core/theming/app_theme.dart';
import 'package:egypto/features/admin/data/models/admin_api_requests.dart';
import 'package:egypto/features/admin/data/repository/admin_repo.dart';
import 'package:egypto/features/admin/presentation/cubit/admin_cubit.dart';
import 'package:egypto/features/admin/presentation/screens/admin_workflows_screen.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('dashboard displays the latest dynamic statistics', (
    tester,
  ) async {
    final repository = _AdminWorkflowRepo()
      ..dashboardStats = {'pendingProperties': 3};
    final cubit = AdminCubit(repository);
    addTearDown(cubit.close);

    await tester.pumpWidget(
      _app(
        BlocProvider<AdminCubit>.value(
          value: cubit,
          child: const AdminDashboardScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('pendingProperties'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(repository.dashboardLoads, 1);
  });

  testWidgets(
    'financial filters and dispute resolution use the confirmed form',
    (tester) async {
      final repository = _AdminWorkflowRepo()..financialQueue = [];
      final cubit = AdminCubit(repository);
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _app(
          BlocProvider<AdminCubit>.value(
            value: cubit,
            child: const AdminFinancialScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final filterFields = find.byType(TextField);
      await tester.enterText(filterFields.at(0), 'dispute');
      await tester.enterText(filterFields.at(1), 'pending');
      final strings = S.of(tester.element(find.byType(AdminFinancialScreen)));
      await tester.tap(find.text(strings.applyFinancialFilters));
      await tester.pumpAndSettle();
      expect(repository.financialFilters.last, ('dispute', 'pending'));

      await tester.tap(
        find.widgetWithText(OutlinedButton, strings.resolveDispute),
      );
      await tester.pumpAndSettle();
      final actionFields = find.byType(TextFormField);
      await tester.enterText(actionFields.at(0), 'dispute-17');
      await tester.enterText(actionFields.at(1), 'Refund approved');
      await tester.enterText(
        actionFields.at(2),
        'Reviewed the submitted evidence.',
      );
      await tester.tap(
        find.widgetWithText(FilledButton, strings.resolveDispute),
      );
      await tester.pumpAndSettle();

      expect(find.text(strings.invalidUuid), findsOneWidget);
      expect(find.text(strings.confirmFinancialActionTitle), findsNothing);
      await tester.enterText(
        actionFields.at(0),
        '788f40a1-82fb-41a2-8732-43fa49e6e10a',
      );
      await tester.tap(
        find.widgetWithText(FilledButton, strings.resolveDispute),
      );
      await tester.pumpAndSettle();
      expect(find.text(strings.confirmFinancialActionTitle), findsOneWidget);
      await tester.tap(find.text(strings.confirm));
      await tester.pumpAndSettle();

      expect(repository.resolvedDisputeIds, [
        '788f40a1-82fb-41a2-8732-43fa49e6e10a',
      ]);
      expect(repository.disputeRequests.single.toJson(), {
        'resolution': 'Refund approved',
        'notes': 'Reviewed the submitted evidence.',
      });
    },
  );
}

Widget _app(Widget child) => ScreenUtilInit(
  designSize: const Size(428, 875),
  child: MaterialApp(
    theme: AppTheme.lightTheme,
    localizationsDelegates: const [
      S.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: S.delegate.supportedLocales,
    home: child,
  ),
);

class _AdminWorkflowRepo extends AdminRepo {
  _AdminWorkflowRepo() : super(ApiService(Dio()), Dio());

  Object? dashboardStats = const {};
  Object? financialQueue = const [];
  int dashboardLoads = 0;
  final List<(String?, String?)> financialFilters = [];
  final List<String> resolvedDisputeIds = [];
  final List<ResolveDisputeRequest> disputeRequests = [];

  @override
  Future<dynamic> getDashboardStats() async {
    dashboardLoads++;
    return dashboardStats;
  }

  @override
  Future<dynamic> getFinancialQueue({String? type, String? status}) async {
    financialFilters.add((type, status));
    return financialQueue;
  }

  @override
  Future<Object?> resolveDispute(
    String disputeId,
    ResolveDisputeRequest request,
  ) async {
    resolvedDisputeIds.add(disputeId);
    disputeRequests.add(request);
    return null;
  }
}
