import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/golf_card.dart';
import '../../../shared/widgets/stat_widget.dart';

class ComponentsTestPage extends StatelessWidget {
  const ComponentsTestPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Composants'),
        backgroundColor: AppTheme.golfGreen,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              '🎯 TESTS COMPOSANTS ÉTAPE 2', 
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
            ),
            const SizedBox(height: 20),
            
            // Test GolfCard
            GolfCard(
              onTap: () => print('GolfCard cliquée!'),
              child: const Text(
                'Test GolfCard - Cliquez moi!', 
                textAlign: TextAlign.center
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Test StatWidgets
            Row(
              children: [
                Expanded(
                  child: StatWidget(
                    icon: Icons.golf_course, 
                    label: 'Précision', 
                    value: '85%', 
                    color: AppTheme.mintGreen
                  )
                ),
                Expanded(
                  child: StatWidget(
                    icon: Icons.trending_up, 
                    label: 'Progrès', 
                    value: '+12%', 
                    color: AppTheme.azureBlue
                  )
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            ElevatedButton(
              onPressed: () => context.go('/'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.mintGreen,
                foregroundColor: AppTheme.golfGreen,
              ),
              child: const Text('Retour Accueil'),
            ),
            
            const SizedBox(height: 20),
            
            // Checklist tests
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      '✅ Checklist Étape 2:', 
                      style: TextStyle(fontWeight: FontWeight.bold)
                    ),
                    Text('• GolfCard s\'affiche avec style'),
                    Text('• StatWidget montre icône + texte'),
                    Text('• Couleurs thème appliquées'),
                    Text('• Navigation fonctionne'),
                    Text('• Hot reload opérationnel'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
} 