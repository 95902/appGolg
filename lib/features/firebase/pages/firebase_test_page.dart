import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/golf_card.dart';
import '../../../services/database_service.dart';
import '../../../services/auth_service.dart';
import '../../../providers/firebase_provider.dart';
import '../../../models/golf_session.dart';

class FirebaseTestPage extends ConsumerWidget {
  const FirebaseTestPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectionAsync = ref.watch(firebaseConnectionProvider);
    final sessionsAsync = ref.watch(firebaseSessionsProvider);
    final authService = ref.read(authServiceProvider);
    final dbService = ref.read(databaseServiceProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Firebase'),
        backgroundColor: AppTheme.golfGreen,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '🎯 TESTS FIREBASE ÉTAPE 4', 
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
            ),
            const SizedBox(height: 20),
            
            // Test connexion
            GolfCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Test Connexion Firebase', 
                    style: TextStyle(fontWeight: FontWeight.bold)
                  ),
                  const SizedBox(height: 10),
                  connectionAsync.when(
                    data: (connected) => Row(
                      children: [
                        Icon(
                          connected ? Icons.check_circle : Icons.error, 
                          color: connected ? Colors.green : Colors.red
                        ),
                        const SizedBox(width: 8),
                        Text(connected ? 'Connexion réussie ✅' : 'Échec connexion ❌'),
                      ],
                    ),
                    loading: () => const Row(
                      children: [
                        SizedBox(width: 20, height: 20, child: CircularProgressIndicator()),
                        SizedBox(width: 8),
                        Text('Test en cours...'),
                      ],
                    ),
                    error: (error, _) => Text(
                      'Erreur: $error', 
                      style: const TextStyle(color: Colors.red)
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () => ref.refresh(firebaseConnectionProvider),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.azureBlue,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Retester Connexion'),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Test Auth
            GolfCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Test Authentification', 
                    style: TextStyle(fontWeight: FontWeight.bold)
                  ),
                  const SizedBox(height: 10),
                  Text('Utilisateur: ${authService.currentUser?.uid ?? "test-user-123 (Mode Test)"}'),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () async {
                      final success = await authService.testAuth();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(success ? 'Auth réussie ✅' : 'Échec auth ❌'),
                          backgroundColor: success ? Colors.green : Colors.red,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.mintGreen,
                      foregroundColor: AppTheme.golfGreen,
                    ),
                    child: const Text('Tester Auth'),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Test Sessions Firebase
            GolfCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Sessions Firebase', 
                    style: TextStyle(fontWeight: FontWeight.bold)
                  ),
                  const SizedBox(height: 10),
                  sessionsAsync.when(
                    data: (sessions) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Sessions chargées: ${sessions.length} ✅'),
                        const SizedBox(height: 8),
                        ...sessions.take(2).map((session) => Card(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Text('${session.clubUsed} - ${DateFormat('dd/MM').format(session.date)}'),
                          ),
                        )).toList(),
                      ],
                    ),
                    loading: () => const Row(
                      children: [
                        SizedBox(width: 20, height: 20, child: CircularProgressIndicator()),
                        SizedBox(width: 8),
                        Text('Chargement sessions...'),
                      ],
                    ),
                    error: (error, _) => Text(
                      'Erreur sessions: $error', 
                      style: const TextStyle(color: Colors.red)
                    ),
                  ),
                  const SizedBox(height: 10),
                  
                  // Boutons d'action
                  Wrap(
                    spacing: 8,
                    children: [
                      ElevatedButton(
                        onPressed: () => ref.read(firebaseSessionsProvider.notifier).loadSessions(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.azureBlue,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Recharger'),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          final newSession = GolfSession.test().copyWith(
                            id: 'firebase-test-${DateTime.now().millisecondsSinceEpoch}',
                            date: DateTime.now(),
                          );
                          await ref.read(firebaseSessionsProvider.notifier).addSession(newSession);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.sunnyYellow,
                          foregroundColor: AppTheme.golfGreen,
                        ),
                        child: const Text('Ajouter Session'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Tests unitaires automatiques
            GolfCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tests Automatiques', 
                    style: TextStyle(fontWeight: FontWeight.bold)
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () => _runAutomaticTests(context, ref),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.golfGreen,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Lancer Tests Auto'),
                  ),
                ],
              ),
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
            
            // Checklist
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      '✅ Checklist Étape 4:', 
                      style: TextStyle(fontWeight: FontWeight.bold)
                    ),
                    Text('• Firebase initialisé sans erreur'),
                    Text('• Connexion Firestore testée'),
                    Text('• Auth anonyme fonctionne'),
                    Text('• CRUD sessions opérationnel'),
                    Text('• Provider Firebase réactif'),
                    Text('• Gestion d\'erreurs en place'),
                    Text('• Mode test/production configurable'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Future<void> _runAutomaticTests(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    
    try {
      // Test 1: Connexion
      messenger.showSnackBar(const SnackBar(content: Text('Test 1/4: Connexion...')));
      final connected = await ref.read(databaseServiceProvider).testConnection();
      if (!connected) throw Exception('Connexion échouée');
      
      // Test 2: Auth
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(const SnackBar(content: Text('Test 2/4: Authentification...')));
      final authOk = await ref.read(authServiceProvider).testAuth();
      if (!authOk) throw Exception('Auth échouée');
      
      // Test 3: Lecture sessions
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(const SnackBar(content: Text('Test 3/4: Lecture sessions...')));
      await ref.read(firebaseSessionsProvider.notifier).loadSessions();
      
      // Test 4: Écriture session
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(const SnackBar(content: Text('Test 4/4: Écriture session...')));
      final testSession = GolfSession.test().copyWith(
        id: 'auto-test-${DateTime.now().millisecondsSinceEpoch}',
      );
      await ref.read(firebaseSessionsProvider.notifier).addSession(testSession);
      
      // Succès
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('🎉 Tous les tests réussis !'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 3),
        ),
      );
      
    } catch (e) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text('❌ Test échoué: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }
} 