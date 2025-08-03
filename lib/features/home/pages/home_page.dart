import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppConstants.appTitle),
        backgroundColor: AppTheme.golfGreen,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.golf_course, 
              size: 100, 
              color: AppTheme.golfGreen
            ),
            const SizedBox(height: 20),
            Text(
              AppConstants.appTitle, 
              style: const TextStyle(
                fontSize: 24, 
                fontWeight: FontWeight.bold
              )
            ),
            const SizedBox(height: 10),
            Text(AppConstants.step1Message),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => print(AppConstants.testButtonMessage),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.mintGreen,
                foregroundColor: AppTheme.golfGreen,
              ),
              child: const Text('Test Navigation'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/test-components'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.azureBlue,
                foregroundColor: Colors.white,
              ),
              child: const Text('Tester Composants UI'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/test-sessions'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.sunnyYellow,
                foregroundColor: AppTheme.golfGreen,
              ),
              child: const Text('Tester State Management'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/test-firebase'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.golfGreen,
                foregroundColor: Colors.white,
              ),
              child: const Text('Tester Firebase'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/test-complete'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.sunnyYellow,
                foregroundColor: Colors.black,
              ),
              child: const Text('🎯 Tests Complets Étape 5'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/create-session'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.azureBlue,
                foregroundColor: Colors.white,
              ),
              child: const Text('🏌️ Nouvelle Session'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/sessions-history'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.mintGreen,
                foregroundColor: AppTheme.golfGreen,
              ),
              child: const Text('📊 Historique Sessions'),
            ),
          ],
        ),
      ),
    );
  }
} 