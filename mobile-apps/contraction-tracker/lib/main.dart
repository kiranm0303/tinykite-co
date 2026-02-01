// ignore: unused_import
import 'package:flutter_application_1/theme/color_extensions.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'widgets/contraction_tracker_screen.dart';
import 'widgets/onboarding/phone_screen.dart';
import 'models/contraction.dart';
import 'models/user_profile.dart';
import 'theme/app_theme.dart';
import 'services/providers.dart';
import 'services/onboarding_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  // Register adapters
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(ContractionAdapter());
  }
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(UserProfileAdapter());
  }

  // Open boxes
  await Hive.openBox<Contraction>('contractionsBox');
  await Hive.openBox('appState');
  final userProfileBox = await Hive.openBox<UserProfile>('userProfileBox');

  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
  ));

  runApp(ProviderScope(
    overrides: [
      onboardingServiceProvider
          .overrideWith((ref) => OnboardingService(profileBox: userProfileBox)),
    ],
    child: const MyApp(),
  ));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final onboardingService = ref.watch(onboardingServiceProvider);
    final isOnboardingComplete = onboardingService.isOnboardingComplete;

    return MaterialApp(
      title: 'Contraction Tracker',
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: mode,
      debugShowCheckedModeBanner: false,
      home: isOnboardingComplete
          ? const ContractionTrackerScreen()
          : const PhoneScreen(),
    );
  }
}
