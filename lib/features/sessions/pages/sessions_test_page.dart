import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/golf_card.dart';
import '../../../shared/widgets/stat_widget.dart';
import '../../../providers/session_provider.dart';
import '../../../models/golf_session.dart';

class SessionsTestPage extends ConsumerWidget {
  const SessionsTestPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(sessionsHistoryProvider);
    final globalStats = ref.watch(globalStatsProvider);
    final currentSession = ref.watch(currentSessionProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test State Management'),
        backgroundColor: AppTheme.golfGreen,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '🎯 TESTS STATE MANAGEMENT ÉTAPE 3', 
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
            ),
            const SizedBox(height: 20),
            
            // Stats globales
            GolfCard(
              child: Column(
                children: [
                  const Text(
                    'Stats Globales', 
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Expanded(
                        child: StatWidget(
                          icon: Icons.golf_course, 
                          label: 'Total Coups', 
                          value: '${globalStats.totalShots}', 
                          color: AppTheme.mintGreen
                        ),
                      ),
                      Expanded(
                        child: StatWidget(
                          icon: Icons.straighten, 
                          label: 'Distance Moy.', 
                          value: '${globalStats.avgDistance.toStringAsFixed(1)}m', 
                          color: AppTheme.azureBlue
                        ),
                      ),
                      Expanded(
                        child: StatWidget(
                          icon: Icons.center_focus_strong, 
                          label: 'Précision', 
                          value: '${globalStats.accuracy.toStringAsFixed(1)}%', 
                          color: AppTheme.sunnyYellow
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Liste des sessions
            Text(
              'Historique Sessions (${sessions.length})', 
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)
            ),
            const SizedBox(height: 10),
            ...sessions.map((session) => GolfCard(
              onTap: () {
                ref.read(currentSessionProvider.notifier).state = session;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Session ${session.id} sélectionnée')),
                );
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Session: ${session.clubUsed}', 
                    style: const TextStyle(fontWeight: FontWeight.bold)
                  ),
                  Text('Date: ${DateFormat('dd/MM/yyyy').format(session.date)}'),
                  Text('Coups: ${session.stats.totalShots} | Précision: ${session.stats.accuracy.toStringAsFixed(1)}%'),
                ],
              ),
            )).toList(),
            
            const SizedBox(height: 20),
            
            // Session courante
            if (currentSession != null) ...[
              const Text(
                'Session Sélectionnée:', 
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)
              ),
              const SizedBox(height: 10),
              GolfCard(
                backgroundColor: AppTheme.mintGreen.withOpacity(0.1),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ID: ${currentSession.id}'),
                    Text('Club: ${currentSession.clubUsed}'),
                    Text('Nombre de coups: ${currentSession.shots.length}'),
                  ],
                ),
              ),
            ],
            
            const SizedBox(height: 20),
            
            // Boutons de test
            ElevatedButton(
              onPressed: () {
                final newSession = GolfSession(
                  id: 'new-${DateTime.now().millisecondsSinceEpoch}',
                  userId: 'test-user',
                  date: DateTime.now(),
                  clubUsed: 'Test Club',
                  targetDistance: 30.0,
                  numberOfBalls: 10,
                  weather: 'Ensoleillé',
                  shots: [Shot.test(1)],
                  stats: SessionStats.test(),
                );
                ref.read(sessionsHistoryProvider.notifier).addSession(newSession);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.azureBlue,
                foregroundColor: Colors.white,
              ),
              child: const Text('Ajouter Session Test'),
            ),
            
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => context.go('/'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.mintGreen,
                foregroundColor: AppTheme.golfGreen,
              ),
              child: const Text('Retour Accueil'),
            ),
            
            // Checklist
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      '✅ Checklist Étape 3:', 
                      style: TextStyle(fontWeight: FontWeight.bold)
                    ),
                    Text('• Modèles de données fonctionnent'),
                    Text('• Providers Riverpod opérationnels'),
                    Text('• Stats calculées automatiquement'),
                    Text('• State mis à jour en temps réel'),
                    Text('• Sessions listées correctement'),
                    Text('• Sélection session fonctionne'),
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