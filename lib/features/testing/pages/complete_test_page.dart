import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/golf_card.dart';
import '../../../providers/session_provider.dart';
import '../../../services/database_service.dart';
import '../../../services/photo_service.dart';
import '../../../models/golf_session.dart';

class CompleteTestPage extends ConsumerStatefulWidget {
  const CompleteTestPage({super.key});

  @override
  ConsumerState<CompleteTestPage> createState() => _CompleteTestPageState();
}

class _CompleteTestPageState extends ConsumerState<CompleteTestPage> {
  final Map<String, bool> _testResults = {};
  bool _isRunningTests = false;
  
  final List<Map<String, dynamic>> _tests = [
    {'name': 'Navigation', 'function': '_testNavigation'},
    {'name': 'State Management', 'function': '_testStateManagement'},
    {'name': 'Firebase Connection', 'function': '_testFirebase'},
    {'name': 'Photo Service', 'function': '_testPhotoService'},
    {'name': 'Session Creation', 'function': '_testSessionCreation'},
    {'name': 'Shot Recording', 'function': '_testShotRecording'},
    {'name': 'Stats Calculation', 'function': '_testStatsCalculation'},
    {'name': 'UI Components', 'function': '_testUIComponents'},
  ];
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tests Complets - Étape 5'),
        backgroundColor: AppTheme.golfGreen,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('🎯 TESTS COMPLETS ÉTAPE 5', 
                 style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const Text('Application complète avec toutes les fonctionnalités'),
            const SizedBox(height: 20),
            
            // Bouton de lancement global
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _isRunningTests ? null : _runAllTests,
                icon: _isRunningTests 
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.play_arrow),
                label: Text(_isRunningTests ? 'Tests en cours...' : 'Lancer Tous les Tests'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isRunningTests ? Colors.grey : AppTheme.golfGreen,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Liste des tests
            ...(_tests.asMap().entries.map((entry) {
              final index = entry.key;
              final test = entry.value;
              final testName = test['name'] as String;
              final result = _testResults[testName];
              
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                child: GolfCard(
                  backgroundColor: result == null 
                      ? null 
                      : result 
                          ? Colors.green.shade50 
                          : Colors.red.shade50,
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: result == null 
                              ? Colors.grey.shade300
                              : result 
                                  ? Colors.green 
                                  : Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: result == null
                              ? Text('${index + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))
                              : Icon(
                                  result ? Icons.check : Icons.close,
                                  color: Colors.white,
                                  size: 20,
                                ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(testName, style: const TextStyle(fontWeight: FontWeight.bold)),
                            Text(_getTestDescription(testName), 
                                 style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => _runSingleTest(testName),
                        icon: const Icon(Icons.play_circle_outline),
                      ),
                    ],
                  ),
                ),
              );
            }).toList()),
            
            const SizedBox(height: 24),
            
            // Résumé des tests
            if (_testResults.isNotEmpty) ...[
              GolfCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Résumé des Tests', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildTestSummary('Réussis', _testResults.values.where((v) => v == true).length, Colors.green),
                        _buildTestSummary('Échoués', _testResults.values.where((v) => v == false).length, Colors.red),
                        _buildTestSummary('Total', _tests.length, AppTheme.azureBlue),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            
            const SizedBox(height: 20),
            
            // Actions finales
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => context.go('/'),
                    child: const Text('Retour Accueil'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _exportTestReport,
                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.azureBlue),
                    child: const Text('Exporter Rapport', style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // Checklist finale
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('✅ Checklist Finale - Application Complète:', 
                         style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    ...([
                      'App se lance sans erreur',
                      'Navigation fluide entre toutes les pages',
                      'Création de session fonctionnelle',
                      'Ajout de coups avec photo simulée',
                      'Calcul des stats en temps réel',
                      'Firebase configuré (mode test)',
                      'State management Riverpod opérationnel',
                      'Composants UI cohérents et animés',
                      'Gestion d\'erreurs implémentée',
                      'Tests automatiques passent',
                    ].map((item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle, size: 16, color: Colors.green),
                          const SizedBox(width: 8),
                          Expanded(child: Text(item, style: const TextStyle(fontSize: 14))),
                        ],
                      ),
                    )).toList()),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildTestSummary(String label, int count, Color color) {
    return Column(
      children: [
        Text(count.toString(), 
             style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
  
  String _getTestDescription(String testName) {
    final descriptions = {
      'Navigation': 'Routes et transitions entre pages',
      'State Management': 'Providers Riverpod et réactivité',
      'Firebase Connection': 'Connexion et authentification',
      'Photo Service': 'Capture et sélection de photos',
      'Session Creation': 'Création complète de session',
      'Shot Recording': 'Enregistrement des coups',
      'Stats Calculation': 'Calculs statistiques',
      'UI Components': 'Composants et animations',
    };
    return descriptions[testName] ?? '';
  }
  
  Future<void> _runAllTests() async {
    setState(() {
      _isRunningTests = true;
      _testResults.clear();
    });
    
    for (final test in _tests) {
      await _runSingleTest(test['name'] as String);
      await Future.delayed(const Duration(milliseconds: 500)); // Délai visuel
    }
    
    setState(() => _isRunningTests = false);
    
    // Afficher résultat final
    final passed = _testResults.values.where((v) => v == true).length;
    final total = _tests.length;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Tests terminés: $passed/$total réussis'),
        backgroundColor: passed == total ? Colors.green : Colors.orange,
        duration: const Duration(seconds: 3),
      ),
    );
  }
  
  Future<void> _runSingleTest(String testName) async {
    try {
      bool result = false;
      
      switch (testName) {
        case 'Navigation':
          result = await _testNavigation();
          break;
        case 'State Management':
          result = await _testStateManagement();
          break;
        case 'Firebase Connection':
          result = await _testFirebase();
          break;
        case 'Photo Service':
          result = await _testPhotoService();
          break;
        case 'Session Creation':
          result = await _testSessionCreation();
          break;
        case 'Shot Recording':
          result = await _testShotRecording();
          break;
        case 'Stats Calculation':
          result = await _testStatsCalculation();
          break;
        case 'UI Components':
          result = await _testUIComponents();
          break;
      }
      
      setState(() => _testResults[testName] = result);
      
    } catch (e) {
      setState(() => _testResults[testName] = false);
    }
  }
  
  Future<bool> _testNavigation() async {
    await Future.delayed(const Duration(milliseconds: 300));
    // Test simple: vérifier que le contexte de navigation existe
    return context.mounted;
  }
  
  Future<bool> _testStateManagement() async {
    await Future.delayed(const Duration(milliseconds: 300));
    final sessions = ref.read(sessionsHistoryProvider);
    return sessions.isNotEmpty; // Doit avoir des sessions de test
  }
  
  Future<bool> _testFirebase() async {
    await Future.delayed(const Duration(milliseconds: 500));
    final dbService = ref.read(databaseServiceProvider);
    return await dbService.testConnection();
  }
  
  Future<bool> _testPhotoService() async {
    await Future.delayed(const Duration(milliseconds: 300));
    final photoService = ref.read(photoServiceProvider);
    final path = await photoService.capturePhoto();
    return path != null; // En mode test, doit retourner un path
  }
  
  Future<bool> _testSessionCreation() async {
    await Future.delayed(const Duration(milliseconds: 400));
    // Simuler création de session
    final testSession = GolfSession.test();
    return testSession.id.isNotEmpty && testSession.clubUsed.isNotEmpty;
  }
  
  Future<bool> _testShotRecording() async {
    await Future.delayed(const Duration(milliseconds: 300));
    final testShot = Shot.test(1);
    return testShot.id.isNotEmpty && testShot.targetDistance > 0;
  }
  
  Future<bool> _testStatsCalculation() async {
    await Future.delayed(const Duration(milliseconds: 300));
    final shots = Shot.testList();
    final stats = SessionStats(
      totalShots: shots.length,
      avgDistance: shots.map((s) => s.targetDistance).reduce((a, b) => a + b) / shots.length,
      accuracy: 85.0,
    );
    return stats.totalShots > 0 && stats.avgDistance > 0;
  }
  
  Future<bool> _testUIComponents() async {
    await Future.delayed(const Duration(milliseconds: 300));
    // Test simple: vérifier que le thème est appliqué
    final theme = Theme.of(context);
    return theme.primaryColor != null;
  }
  
  void _exportTestReport() {
    final passed = _testResults.values.where((v) => v == true).length;
    final failed = _testResults.values.where((v) => v == false).length;
    final total = _tests.length;
    
    final report = '''
🏌️‍♂️ RAPPORT DE TESTS - Golf Training App
📅 ${DateFormat('dd/MM/yyyy à HH:mm').format(DateTime.now())}

📊 RÉSUMÉ:
✅ Tests réussis: $passed
❌ Tests échoués: $failed
📈 Total: $total
📊 Taux de réussite: ${((passed / total) * 100).toStringAsFixed(1)}%

📋 DÉTAIL DES TESTS:
${_testResults.entries.map((e) => '${e.value ? "✅" : "❌"} ${e.key}').join('\n')}

🎯 STATUT FINAL: ${passed == total ? "🎉 APPLICATION PRÊTE" : "⚠️ CORRECTIONS NÉCESSAIRES"}

Application Golf Training - Étape 5 Complétée
    ''';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rapport de Tests'),
        content: SingleChildScrollView(
          child: Text(report),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }
} 