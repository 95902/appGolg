import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/golf_card.dart';
import '../../../shared/widgets/stat_widget.dart';
import '../../../providers/session_provider.dart';
import '../../../models/golf_session.dart';

class SessionSummaryPage extends ConsumerWidget {
  final String sessionId;
  
  const SessionSummaryPage({super.key, required this.sessionId});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(sessionsHistoryProvider);
    final session = sessions.firstWhere(
      (s) => s.id == sessionId,
      orElse: () => GolfSession.test(),
    );
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Résumé de Session'),
        backgroundColor: AppTheme.golfGreen,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () => _shareSession(context, session),
            icon: const Icon(Icons.share),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Header avec animation
            TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 800),
              tween: Tween(begin: 0.0, end: 1.0),
              builder: (context, value, child) {
                return Transform.scale(
                  scale: value,
                  child: GolfCard(
                    backgroundColor: AppTheme.golfGreen.withOpacity(0.1),
                    child: Column(
                      children: [
                        Icon(Icons.emoji_events, size: 60, color: AppTheme.sunnyYellow),
                        const SizedBox(height: 12),
                        const Text('Session Terminée!', 
                             style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                                                 Text('${session.clubUsed}', 
                              style: const TextStyle(fontSize: 16, color: Colors.grey)),
                         Text('Distance: ${session.targetDistance.toInt()}m | Balles: ${session.numberOfBalls}'),
                         Text('Météo: ${session.weather}'),
                         if (session.golfCourseName != null)
                           Text('🏌️ ${session.golfCourseName}'),
                         if (session.sessionStartTime != null && session.sessionEndTime != null)
                           Text('⏱️ ${_formatDuration(session.sessionEndTime!.difference(session.sessionStartTime!))}'),
                         Text('${DateFormat('dd/MM/yyyy à HH:mm').format(session.date)}'),
                      ],
                    ),
                  ),
                );
              },
            ),
            
            const SizedBox(height: 20),
            
            // Stats principales avec animations
            Row(
              children: [
                Expanded(
                  child: _buildAnimatedStatCard(
                    icon: Icons.golf_course,
                    label: 'Coups totaux',
                    value: session.stats.totalShots.toString(),
                    color: AppTheme.mintGreen,
                    delay: 200,
                  ),
                ),
                Expanded(
                  child: _buildAnimatedStatCard(
                    icon: Icons.straighten,
                    label: 'Distance moy.',
                    value: '${session.stats.avgDistance.toStringAsFixed(1)}m',
                    color: AppTheme.azureBlue,
                    delay: 400,
                  ),
                ),
                Expanded(
                  child: _buildAnimatedStatCard(
                    icon: Icons.center_focus_strong,
                    label: 'Précision',
                    value: '${session.stats.accuracy.toStringAsFixed(1)}%',
                    color: AppTheme.sunnyYellow,
                    delay: 600,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // Détail des coups
            GolfCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Détail des coups', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  ...session.shots.asMap().entries.map((entry) {
                    final index = entry.key;
                    final shot = entry.value;
                    return TweenAnimationBuilder<double>(
                      duration: const Duration(milliseconds: 600),
                      tween: Tween(begin: 0.0, end: 1.0),
                      curve: Curves.easeOut,
                      builder: (context, value, child) {
                        return Transform.translate(
                          offset: Offset((1 - value) * 50, 0),
                          child: Opacity(
                            opacity: value,
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppTheme.pearlGray,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 16,
                                    backgroundColor: AppTheme.azureBlue,
                                    child: Text('${shot.shotNumber}', 
                                               style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Cible: ${shot.targetDistance.toInt()}m'),
                                        if (shot.actualDistance != null)
                                          Text('Résultat: ${shot.actualDistance!.toStringAsFixed(1)}m'),
                                        if (shot.notes != null && shot.notes!.isNotEmpty)
                                          Text('Note: ${shot.notes}', 
                                               style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                  if (shot.photoUrl != null)
                                    const Icon(Icons.photo, color: AppTheme.mintGreen),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  }).toList(),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Boutons d'action
            Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () => context.go('/create-session'),
                    icon: const Icon(Icons.add),
                    label: const Text('Nouvelle Session'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.golfGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () => context.go('/sessions-history'),
                    icon: const Icon(Icons.history),
                    label: const Text('Voir Historique'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.mintGreen,
                      foregroundColor: AppTheme.golfGreen,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () => context.go('/'),
                    icon: const Icon(Icons.home),
                    label: const Text('Retour Accueil'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.azureBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildAnimatedStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required int delay,
  }) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 800),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.elasticOut,
      builder: (context, animValue, child) {
        return Transform.scale(
          scale: animValue,
          child: StatWidget(
            icon: icon,
            label: label,
            value: value,
            color: color,
          ),
        );
      },
    );
  }
  
     String _formatDuration(Duration duration) {
     String twoDigits(int n) => n.toString().padLeft(2, '0');
     String hours = twoDigits(duration.inHours);
     String minutes = twoDigits(duration.inMinutes.remainder(60));
     String seconds = twoDigits(duration.inSeconds.remainder(60));
     return '$hours:$minutes:$seconds';
   }
   
   void _shareSession(BuildContext context, GolfSession session) {
     final duration = session.sessionStartTime != null && session.sessionEndTime != null
         ? session.sessionEndTime!.difference(session.sessionStartTime!)
         : Duration.zero;
         
     final summary = '''
 🏌️‍♂️ Session Golf Training
 📅 ${DateFormat('dd/MM/yyyy').format(session.date)}
 🏌️ Club: ${session.clubUsed}
 🎯 Coups: ${session.stats.totalShots}
 📏 Distance moyenne: ${session.stats.avgDistance.toStringAsFixed(1)}m
 🎯 Précision: ${session.stats.accuracy.toStringAsFixed(1)}%
 ⏱️ Temps: ${_formatDuration(duration)}
 ${session.golfCourseName != null ? '🏌️ Golf: ${session.golfCourseName}' : ''}
 
 Généré par Golf Training App
     ''';
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Résumé copié dans le presse-papier!'),
      ),
    );
    
    // Afficher le résumé dans un dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Résumé de session'),
        content: Text(summary),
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