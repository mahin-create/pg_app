import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app.dart';
import 'core/services/notifications/notification_service.dart';
import 'core/services/widget/home_widget_service.dart';
import 'features/auth/model/auth_repository.dart';
import 'features/auth/viewmodel/auth_bloc.dart';
import 'features/auth/viewmodel/auth_event.dart';
import 'firebase_options.dart';
import 'shared/model/pg_repository.dart';
import 'shared/viewmodel/theme_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  unawaited(NotificationService.instance.initialize());
  unawaited(HomeWidgetService.syncWidget());

  final themeCubit = ThemeCubit();
  await themeCubit.loadTheme();

  final authRepository = AuthRepository();
  final pgRepository = PGRepository();

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: authRepository),
        RepositoryProvider.value(value: pgRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => themeCubit),
          BlocProvider(
            create: (_) => AuthBloc(authRepository)..add(AuthCheckEvent()),
          ),
        ],
        child: const PGApp(),
      ),
    ),
  );
}
