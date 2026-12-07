import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/routing/app_router.dart';
import 'core/services/notifications/notification_service.dart';
import 'core/services/permissions/permission_service.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/viewmodel/auth_bloc.dart';
import 'features/auth/viewmodel/auth_state.dart';
import 'features/user/viewmodel/compare/compare_cubit.dart';
import 'shared/viewmodel/theme_cubit.dart';

class PGApp extends StatefulWidget {
  const PGApp({super.key});

  @override
  State<PGApp> createState() => _PGAppState();
}

class _PGAppState extends State<PGApp> {
  late final router = AppRouter.createRouter(context.read<AuthBloc>());

  @override
  void initState() {
    super.initState();
    NotificationService.instance.setNavigationHandler(
      (pgId) {
        router.push('/user/pg-details/$pgId');
      },
      onOpenHome: () {
        final auth = context.read<AuthBloc>().state;
        if (auth is Authenticated) {
          router.go(AppRouter.homeForRole(auth.role));
        } else {
          router.go('/');
        }
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      PermissionService.requestStartupPermissions();
    });
  }

  @override
  void dispose() {
    router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => CompareCubit()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp.router(
            title: 'PG App',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            routerConfig: router,
          );
        },
      ),
    );
  }
}
