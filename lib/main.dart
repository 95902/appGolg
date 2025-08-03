import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'features/home/pages/home_page.dart';
import 'features/home/pages/components_test_page.dart';
import 'features/sessions/pages/sessions_test_page.dart';
import 'features/firebase/pages/firebase_test_page.dart';
import 'features/sessions/pages/create_session_page.dart';
import 'features/shots/pages/shot_input_page.dart';
import 'features/sessions/pages/session_summary_page.dart';
import 'features/sessions/pages/sessions_history_page.dart';
import 'features/testing/pages/complete_test_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConstants.appTitle,
      theme: AppTheme.theme,
      routerConfig: GoRouter(
        routes: [
          GoRoute(
            path: AppConstants.homeRoute,
            builder: (context, state) => const HomePage(),
          ),
          GoRoute(
            path: '/test-components',
            builder: (context, state) => const ComponentsTestPage(),
          ),
          GoRoute(
            path: '/test-sessions',
            builder: (context, state) => const SessionsTestPage(),
          ),
          GoRoute(
            path: '/test-firebase',
            builder: (context, state) => const FirebaseTestPage(),
          ),
          GoRoute(
            path: '/test-complete',
            builder: (context, state) => const CompleteTestPage(),
          ),
          GoRoute(
            path: '/create-session',
            builder: (context, state) => const CreateSessionPage(),
          ),
          GoRoute(
            path: '/shot-input',
            builder: (context, state) => const ShotInputPage(),
          ),
          GoRoute(
            path: '/session-summary/:sessionId',
            builder: (context, state) => SessionSummaryPage(sessionId: state.pathParameters['sessionId']!),
          ),
          GoRoute(
            path: '/sessions-history',
            builder: (context, state) => const SessionsHistoryPage(),
          ),
        ],
      ),
    );
  }
} 