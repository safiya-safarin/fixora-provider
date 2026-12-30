import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'firebase_options.dart';
import 'shared/constants/app_languages.dart';
import 'shared/screens/auth/splash_screen.dart';
import 'shared/constants/app_colors.dart';
import 'shared/api/api_client.dart';
import 'shared/api/api_interceptor.dart';
import 'shared/services/auth_service.dart';
import 'shared/repositories/auth_repository.dart';
import 'shared/providers/auth_provider.dart';
import 'shared/repositories/notification_repository.dart';
import 'shared/services/notification_service.dart';
import 'shared/providers/notification_provider.dart';
import 'provider/screens/auth/provider_login_screen.dart';

import 'provider/repositories/provider_rfq_repository.dart';
import 'provider/repositories/provider_project_repository.dart';
import 'provider/repositories/provider_earnings_repository.dart';
import 'provider/repositories/provider_execution_repository.dart';
import 'provider/repositories/provider_job_confirmed_repository.dart';
import 'provider/repositories/provider_demo_repository.dart';

final GlobalKey<NavigatorState> globalNavigatorKey =
    GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint("Firebase already initialized: $e");
  }

  // Set FCM Background Message Handler
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  final apiClient = ApiClient();
  final authService = AuthService(apiClient);
  final authRepository = AuthRepository(authService);
  final notificationRepository = NotificationRepository(apiClient);

  // Initialize Notification Service
  await NotificationService.initialize(
    repository: notificationRepository,
    navigatorKey: globalNavigatorKey,
  );

  // Register global 401 expired-session redirect
  ApiInterceptor.onSessionExpired = () {
    final nav = globalNavigatorKey.currentState;
    if (nav == null) return;
    nav.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const ProviderLoginScreen()),
      (route) => false,
    );
  };

  runApp(
    EasyLocalization(
      supportedLocales: AppLanguages.supportedLocales,
      path: 'assets/translations',
      fallbackLocale: AppLanguages.defaultLocale,
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => AuthProvider(authRepository, notificationRepository),
          ),
          ChangeNotifierProvider(
            create: (_) => NotificationProvider(notificationRepository),
          ),
          Provider<IProviderRfqRepository>(
            create: (_) => ProviderRfqRepository(),
          ),
          Provider<IProviderProjectRepository>(
            create: (_) => ProviderProjectRepository(),
          ),
          Provider<IProviderEarningsRepository>(
            create: (_) => ProviderEarningsRepository(),
          ),
          Provider<IProviderExecutionRepository>(
            create: (_) => ProviderExecutionRepository(),
          ),
          Provider<IProviderJobConfirmedRepository>(
            create: (_) => ProviderJobConfirmedRepository(),
          ),
          Provider<ProviderDemoRepository>(
            create: (_) => ProviderDemoRepository(),
          ),
        ],
        child: const MasonBeesProviderApp(),
      ),
    ),
  );
}

class MasonBeesProviderApp extends StatelessWidget {
  const MasonBeesProviderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: globalNavigatorKey,
      title: 'MasonBees Provider',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          surface: AppColors.background,
        ),
        scaffoldBackgroundColor: AppColors.background,
        textTheme: GoogleFonts.poppinsTextTheme(Theme.of(context).textTheme),
        useMaterial3: true,
      ),
      builder: (context, child) {
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            FocusManager.instance.primaryFocus?.unfocus();
          },
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const SplashScreen(),
    );
  }
}
