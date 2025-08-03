import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/golf_card.dart';
import '../../../providers/session_provider.dart';
import '../../../models/golf_session.dart';
import '../../../services/location_service.dart';

class CreateSessionPage extends ConsumerStatefulWidget {
  const CreateSessionPage({super.key});

  @override
  ConsumerState<CreateSessionPage> createState() => _CreateSessionPageState();
}

class _CreateSessionPageState extends ConsumerState<CreateSessionPage> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late AnimationController _animationController;
  
  String _selectedClub = 'Wedge 56°';
  String _weather = 'Ensoleillé';
  double _targetDistance = 30.0;
  int _numberOfBalls = 10;
  String? _golfCourseName;
  bool _isLoadingLocation = false;
  final List<String> _clubs = ['Wedge 56°', 'Wedge 60°', 'Pitching Wedge', 'Sand Wedge'];
  final List<String> _weathers = ['Ensoleillé', 'Nuageux', 'Venteux', 'Pluvieux'];
  
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _animationController.forward();
    _findNearestGolfCourse();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvelle Session'),
        backgroundColor: AppTheme.golfGreen,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Animation d'entrée
              FadeTransition(
                opacity: _animationController,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.1),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: _animationController,
                    curve: Curves.easeOut,
                  )),
                  child: Column(
                    children: [
                      // Header avec icône
                      GolfCard(
                        child: Column(
                          children: [
                            Icon(Icons.golf_course, size: 60, color: AppTheme.golfGreen),
                            const SizedBox(height: 8),
                            const Text('Nouvelle Session d\'Entraînement', 
                                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            Text('Configurez votre session d\'approche', 
                                 style: TextStyle(color: Colors.grey[600])),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Sélection club
                      GolfCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Club utilisé', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              children: _clubs.map((club) => FilterChip(
                                label: Text(club),
                                selected: _selectedClub == club,
                                onSelected: (selected) {
                                  if (selected) {
                                    setState(() => _selectedClub = club);
                                  }
                                },
                                selectedColor: AppTheme.mintGreen,
                                backgroundColor: AppTheme.pearlGray,
                              )).toList(),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                                                   // Distance cible
                             GolfCard(
                               child: Column(
                                 crossAxisAlignment: CrossAxisAlignment.start,
                                 children: [
                                   const Text('Distance cible', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                   const SizedBox(height: 12),
                                   Row(
                                     children: [
                                       Expanded(
                                         child: Slider(
                                           value: _targetDistance,
                                           min: 5.0,
                                           max: 50.0,
                                           divisions: 45,
                                           label: '${_targetDistance.toInt()}m',
                                           activeColor: AppTheme.azureBlue,
                                           onChanged: (value) => setState(() => _targetDistance = value),
                                         ),
                                       ),
                                       Container(
                                         width: 60,
                                         child: Text(
                                           '${_targetDistance.toInt()}m',
                                           style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                         ),
                                       ),
                                     ],
                                   ),
                                   const SizedBox(height: 8),
                                   Text(
                                     'Distance cible pour tous les coups de cette session',
                                     style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                                   ),
                                 ],
                               ),
                             ),
                             
                             const SizedBox(height: 16),
                             
                             // Nombre de balles
                             GolfCard(
                               child: Column(
                                 crossAxisAlignment: CrossAxisAlignment.start,
                                 children: [
                                   const Text('Nombre de balles', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                   const SizedBox(height: 12),
                                   Row(
                                     children: [
                                       Expanded(
                                         child: Slider(
                                           value: _numberOfBalls.toDouble(),
                                           min: 5.0,
                                           max: 20.0,
                                           divisions: 15,
                                           label: '$_numberOfBalls',
                                           activeColor: AppTheme.mintGreen,
                                           onChanged: (value) => setState(() => _numberOfBalls = value.toInt()),
                                         ),
                                       ),
                                       Container(
                                         width: 60,
                                         child: Text(
                                           '$_numberOfBalls',
                                           style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                         ),
                                       ),
                                     ],
                                   ),
                                   const SizedBox(height: 8),
                                   Text(
                                     'Nombre de balles à utiliser pour cette session',
                                     style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                                   ),
                                 ],
                               ),
                             ),
                             
                             const SizedBox(height: 16),
                             
                             // Golf le plus proche
                             GolfCard(
                               child: Column(
                                 crossAxisAlignment: CrossAxisAlignment.start,
                                 children: [
                                   const Text('Golf le plus proche', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                   const SizedBox(height: 12),
                                   if (_isLoadingLocation)
                                     Row(
                                       children: [
                                         SizedBox(
                                           width: 20,
                                           height: 20,
                                           child: CircularProgressIndicator(
                                             strokeWidth: 2,
                                             color: AppTheme.golfGreen,
                                           ),
                                         ),
                                         const SizedBox(width: 12),
                                         Text('Recherche en cours...', style: TextStyle(color: Colors.grey[600])),
                                       ],
                                     )
                                   else if (_golfCourseName != null)
                                     Row(
                                       children: [
                                         Icon(Icons.location_on, color: AppTheme.golfGreen, size: 20),
                                         const SizedBox(width: 8),
                                         Expanded(
                                           child: Text(
                                             _golfCourseName!,
                                             style: const TextStyle(fontWeight: FontWeight.bold),
                                           ),
                                         ),
                                       ],
                                     )
                                   else
                                     Row(
                                       children: [
                                         Icon(Icons.location_off, color: Colors.grey, size: 20),
                                         const SizedBox(width: 8),
                                         Text('Golf non détecté', style: TextStyle(color: Colors.grey[600])),
                                       ],
                                     ),
                                   const SizedBox(height: 8),
                                   ElevatedButton.icon(
                                     onPressed: _isLoadingLocation ? null : _findNearestGolfCourse,
                                     icon: const Icon(Icons.refresh, size: 16),
                                     label: const Text('Actualiser'),
                                     style: ElevatedButton.styleFrom(
                                       backgroundColor: AppTheme.mintGreen,
                                       foregroundColor: AppTheme.golfGreen,
                                       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                     ),
                                   ),
                                 ],
                               ),
                             ),
                             
                             const SizedBox(height: 16),
                             
                             // Conditions météo
                             GolfCard(
                               child: Column(
                                 crossAxisAlignment: CrossAxisAlignment.start,
                                 children: [
                                   const Text('Conditions météo', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                   const SizedBox(height: 12),
                                   GridView.count(
                                     shrinkWrap: true,
                                     physics: const NeverScrollableScrollPhysics(),
                                     crossAxisCount: 2,
                                     mainAxisSpacing: 8,
                                     crossAxisSpacing: 8,
                                     childAspectRatio: 3,
                                     children: _weathers.map((weather) {
                                       final isSelected = _weather == weather;
                                       return InkWell(
                                         onTap: () => setState(() => _weather = weather),
                                         child: Container(
                                           decoration: BoxDecoration(
                                             color: isSelected ? AppTheme.azureBlue : AppTheme.pearlGray,
                                             borderRadius: BorderRadius.circular(8),
                                             border: Border.all(
                                               color: isSelected ? AppTheme.azureBlue : Colors.grey.shade300,
                                             ),
                                           ),
                                           child: Center(
                                             child: Text(
                                               weather,
                                               style: TextStyle(
                                                 color: isSelected ? Colors.white : Colors.black87,
                                                 fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                               ),
                                             ),
                                           ),
                                         ),
                                       );
                                     }).toList(),
                                   ),
                                 ],
                               ),
                             ),
                      
                      const SizedBox(height: 24),
                      
                      // Bouton de création
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _createSession,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.golfGreen,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('Commencer la Session', 
                                   style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      
                      const SizedBox(height: 12),
                      
                      TextButton(
                        onPressed: () => context.go('/'),
                        child: const Text('Annuler'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  void _createSession() async {
    if (_formKey.currentState!.validate()) {
      // Animation de loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Center(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: AppTheme.golfGreen),
                  const SizedBox(height: 16),
                  const Text('Création de la session...'),
                ],
              ),
            ),
          ),
        ),
      );
      
      // Simulation création
      await Future.delayed(const Duration(milliseconds: 1500));
      
      // Générer automatiquement tous les coups avec des positions aléatoires
      final List<Shot> allShots = [];
      final random = Random();
      
      for (int i = 0; i < _numberOfBalls; i++) {
        // Position aléatoire sur le green (-0.8 à 0.8 pour éviter les bords)
        final x = (random.nextDouble() - 0.5) * 1.6; // -0.8 à 0.8
        final y = (random.nextDouble() - 0.5) * 1.6; // -0.8 à 0.8
        
        // Distance aléatoire autour de la cible (±5m)
        final actualDistance = _targetDistance + (random.nextDouble() - 0.5) * 10;
        
        final shot = Shot(
          id: 'shot-${DateTime.now().millisecondsSinceEpoch}-$i',
          shotNumber: i + 1,
          targetDistance: _targetDistance,
          actualDistance: actualDistance,
          ballPosition: Position(x: x, y: y),
          notes: 'Coup automatique ${i + 1}',
          timestamp: DateTime.now().subtract(Duration(minutes: _numberOfBalls - i)),
        );
        
        allShots.add(shot);
      }
      
             // Calculer les statistiques de la session
       final totalShots = allShots.length;
       
       // Calculer la distance moyenne entre les balles et le drapeau (centre)
       // Convertir les positions x,y en distances réelles (en mètres)
       final avgDistance = allShots.map((shot) {
         // Convertir les coordonnées normalisées (-1 à 1) en mètres
         // Supposons que le green fait 20m x 20m
         final greenSize = 20.0; // mètres
         final distanceX = shot.ballPosition.x * (greenSize / 2); // -10 à 10 mètres
         final distanceY = shot.ballPosition.y * (greenSize / 2); // -10 à 10 mètres
         
         // Distance euclidienne depuis le centre (drapeau)
         return sqrt(distanceX * distanceX + distanceY * distanceY);
       }).reduce((a, b) => a + b) / totalShots;
       
       // Calculer la précision basée sur la distance moyenne au drapeau
       // Plus la distance moyenne est faible, plus la précision est élevée
       // On considère qu'une distance de 0m = 100% de précision, et 10m = 0% de précision
       final maxDistance = 10.0; // Distance maximale considérée (bord du green)
       final accuracy = ((maxDistance - avgDistance) / maxDistance * 100).clamp(0, 100);
      
             final stats = SessionStats(
         totalShots: totalShots,
         avgDistance: avgDistance,
         accuracy: accuracy.toDouble().clamp(0, 100),
       );
      
      final newSession = GolfSession(
        id: 'session-${DateTime.now().millisecondsSinceEpoch}',
        userId: 'test-user',
        date: DateTime.now(),
        clubUsed: _selectedClub,
        targetDistance: _targetDistance,
        numberOfBalls: _numberOfBalls,
        weather: _weather,
        sessionStartTime: DateTime.now(),
        golfCourseName: _golfCourseName,
        shots: allShots,
        stats: stats,
      );
      
      // Ajouter à la liste
      ref.read(sessionsHistoryProvider.notifier).addSession(newSession);
      ref.read(currentSessionProvider.notifier).state = newSession;
      
      Navigator.of(context).pop(); // Fermer dialog
      
      // Navigation vers page d'ajout de coups
      context.go('/shot-input');
    }
  }
  
     Future<void> _findNearestGolfCourse() async {
     setState(() => _isLoadingLocation = true);
     
     try {
       final locationService = ref.read(locationServiceProvider);
       final golfCourse = await locationService.findNearestGolfCourse();
       
       if (golfCourse != null) {
         setState(() {
           _golfCourseName = golfCourse['name'] as String;
           _isLoadingLocation = false;
         });
       } else {
         setState(() => _isLoadingLocation = false);
       }
     } catch (e) {
       setState(() => _isLoadingLocation = false);
       ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content: Text('Erreur lors de la recherche du golf: $e')),
       );
     }
   }
   
   @override
   void dispose() {
     _animationController.dispose();
     super.dispose();
   }
} 