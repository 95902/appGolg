import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/golf_card.dart';
import '../../../providers/session_provider.dart';
import '../../../services/photo_service.dart';
import '../../../models/golf_session.dart';

class ShotInputPage extends ConsumerStatefulWidget {
  const ShotInputPage({super.key});

  @override
  ConsumerState<ShotInputPage> createState() => _ShotInputPageState();
}

class _ShotInputPageState extends ConsumerState<ShotInputPage> {
  final TextEditingController _notesController = TextEditingController();
  DateTime? _sessionStartTime;
  Duration _sessionDuration = Duration.zero;
  Timer? _timer;
  String? _photoPath;
  
             @override
  Widget build(BuildContext context) {
    final currentSession = ref.watch(currentSessionProvider);
    
    // Initialiser le timer si pas encore fait
    if (currentSession != null && _sessionStartTime == null) {
      _sessionStartTime = currentSession.sessionStartTime ?? DateTime.now();
      _startTimer();
    }

    if (currentSession == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Erreur')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, size: 64, color: Colors.red),
              const Text('Aucune session active'),
              ElevatedButton(
                onPressed: () => context.go('/'),
                child: const Text('Retour Accueil'),
              ),
            ],
          ),
        ),
      );
    }
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Session Terminée - ${currentSession.shots.length} Coups'),
        backgroundColor: AppTheme.golfGreen,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Info session
            GolfCard(
              backgroundColor: AppTheme.mintGreen.withOpacity(0.1),
              child: Row(
                children: [
                  Icon(Icons.golf_course, color: AppTheme.golfGreen),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Session: ${currentSession.clubUsed}', 
                             style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text('Distance: ${currentSession.targetDistance.toInt()}m | Balles: ${currentSession.numberOfBalls}'),
                        Text('Coups joués: ${currentSession.shots.length}/${currentSession.numberOfBalls}'),
                        Text(
                          'Temps: ${_formatDuration(_sessionDuration)}',
                          style: TextStyle(
                            color: AppTheme.azureBlue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (currentSession.golfCourseName != null)
                          Text('🏌️ ${currentSession.golfCourseName}'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
                        const SizedBox(height: 20),
            
            // Position de toutes les balles jouées sur le green
            GolfCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Toutes les balles jouées', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(
                    '${currentSession.shots.length} balles jouées sur ${currentSession.numberOfBalls}',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 250,
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green.shade300),
                    ),
                    child: Stack(
                      children: [
                        // Green visual avec drapeau au centre
                        Positioned.fill(
                          child: Center(
                            child: Container(
                              width: 20,
                              height: 20,
                              decoration: const BoxDecoration(
                                color: AppTheme.sunnyYellow,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.flag, size: 12),
                            ),
                          ),
                        ),
                        // Toutes les balles jouées
                        ...currentSession.shots.asMap().entries.map((entry) {
                          final index = entry.key;
                          final shot = entry.value;
                          return Positioned(
                            left: (shot.ballPosition.x + 1) * 125,
                            top: (shot.ballPosition.y + 1) * 100,
                            child: Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: AppTheme.azureBlue,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
                                    blurRadius: 3,
                                    offset: const Offset(1, 1),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  '${index + 1}',
                                  style: const TextStyle(
                                    fontSize: 10, 
                                    color: Colors.white, 
                                    fontWeight: FontWeight.bold
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Toutes les balles ont été jouées automatiquement',
                       style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                ],
              ),
            ),
            
                         const SizedBox(height: 20),
             
             // Photo de la session
             GolfCard(
               child: Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   const Text('Photos de la session', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                   const SizedBox(height: 12),
                   if (_photoPath != null) ...[
                     Container(
                       height: 120,
                       width: double.infinity,
                       decoration: BoxDecoration(
                         color: Colors.grey.shade200,
                         borderRadius: BorderRadius.circular(8),
                         border: Border.all(color: Colors.grey.shade300),
                       ),
                       child: Center(
                         child: Column(
                           mainAxisAlignment: MainAxisAlignment.center,
                           children: [
                             Icon(Icons.photo, size: 40, color: AppTheme.golfGreen),
                             Text('Photo capturée ✅', style: TextStyle(color: AppTheme.golfGreen)),
                           ],
                         ),
                       ),
                     ),
                     const SizedBox(height: 8),
                   ],
                   Row(
                     children: [
                       Expanded(
                         child: ElevatedButton.icon(
                           onPressed: _capturePhoto,
                           icon: const Icon(Icons.camera_alt),
                           label: const Text('Prendre Photo'),
                           style: ElevatedButton.styleFrom(
                             backgroundColor: AppTheme.azureBlue,
                             foregroundColor: Colors.white,
                           ),
                         ),
                       ),
                       const SizedBox(width: 8),
                       Expanded(
                         child: ElevatedButton.icon(
                           onPressed: _pickPhoto,
                           icon: const Icon(Icons.photo_library),
                           label: const Text('Galerie'),
                           style: ElevatedButton.styleFrom(
                             backgroundColor: AppTheme.mintGreen,
                             foregroundColor: Colors.white,
                           ),
                         ),
                       ),
                     ],
                   ),
                 ],
               ),
             ),
            
            const SizedBox(height: 20),
            
            // Statistiques de la session
            GolfCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Statistiques de la session', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            Icon(Icons.golf_course, size: 30, color: AppTheme.mintGreen),
                            const SizedBox(height: 4),
                            Text('${currentSession.stats.totalShots}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            Text('Coups', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                          ],
                        ),
                      ),
                                             Expanded(
                         child: Column(
                           children: [
                             Icon(Icons.straighten, size: 30, color: AppTheme.azureBlue),
                             const SizedBox(height: 4),
                             Text('${currentSession.stats.avgDistance.toStringAsFixed(1)}m', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                             Text('Distance au drapeau', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                           ],
                         ),
                       ),
                      Expanded(
                        child: Column(
                          children: [
                            Icon(Icons.center_focus_strong, size: 30, color: AppTheme.sunnyYellow),
                            const SizedBox(height: 4),
                            Text('${currentSession.stats.accuracy.toStringAsFixed(1)}%', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            Text('Précision', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Bouton terminer la session
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _finishSession,
                icon: const Icon(Icons.check_circle),
                label: const Text('Terminer la Session', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.golfGreen,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 12),
            
            TextButton(
              onPressed: () => context.go('/'),
              child: const Text('Retour à l\'accueil'),
            ),
          ],
        ),
      ),
    );
  }
  
   void _startTimer() {
     _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
       if (_sessionStartTime != null) {
         setState(() {
           _sessionDuration = DateTime.now().difference(_sessionStartTime!);
         });
       }
     });
   }
   
   void _capturePhoto() async {
     final photoService = ref.read(photoServiceProvider);
     final path = await photoService.capturePhoto();
     if (path != null) {
       setState(() => _photoPath = path);
       ScaffoldMessenger.of(context).showSnackBar(
         const SnackBar(content: Text('Photo capturée avec succès!')),
       );
     }
   }
   
   void _pickPhoto() async {
     final photoService = ref.read(photoServiceProvider);
     final path = await photoService.pickFromGallery();
     if (path != null) {
       setState(() => _photoPath = path);
       ScaffoldMessenger.of(context).showSnackBar(
         const SnackBar(content: Text('Photo sélectionnée!')),
       );
     }
   }
   
   String _formatDuration(Duration duration) {
     String twoDigits(int n) => n.toString().padLeft(2, '0');
     String hours = twoDigits(duration.inHours);
     String minutes = twoDigits(duration.inMinutes.remainder(60));
     String seconds = twoDigits(duration.inSeconds.remainder(60));
     return '$hours:$minutes:$seconds';
   }
  
           void _finishSession() {
        final currentSession = ref.read(currentSessionProvider);
        if (currentSession == null) return;
        
        // Arrêter le timer
        _timer?.cancel();
        
        // Mettre à jour la session avec l'heure de fin et la photo
        final updatedSession = currentSession.copyWith(
          sessionEndTime: DateTime.now(),
        );
        
        // Si une photo a été prise, l'ajouter à la session
        if (_photoPath != null) {
          // Ici vous pourriez sauvegarder la photo et obtenir son URL
          // Pour l'instant, on garde le chemin local
          print('Photo de session: $_photoPath');
        }
        
        // Mettre à jour les providers
        ref.read(currentSessionProvider.notifier).state = updatedSession;
        ref.read(sessionsHistoryProvider.notifier).updateSession(updatedSession);
        
        // Aller directement à la page de résumé
        ref.read(currentSessionProvider.notifier).state = null;
        context.go('/session-summary/${updatedSession.id}');
      }
  
  @override
  void dispose() {
    _timer?.cancel();
    _notesController.dispose();
    super.dispose();
  }
}