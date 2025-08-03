import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/golf_card.dart';
import '../../../shared/widgets/stat_widget.dart';
import '../../../providers/session_provider.dart';
import '../../../models/golf_session.dart';

class SessionsHistoryPage extends ConsumerStatefulWidget {
  const SessionsHistoryPage({super.key});

  @override
  ConsumerState<SessionsHistoryPage> createState() => _SessionsHistoryPageState();
}

class _SessionsHistoryPageState extends ConsumerState<SessionsHistoryPage> with TickerProviderStateMixin {
  late AnimationController _animationController;
  String _selectedFilter = 'Toutes';
  final List<String> _filters = ['Toutes', 'Wedge 56°', 'Wedge 60°', 'Pitching Wedge', 'Sand Wedge'];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _animationController.forward();
  }

  @override
  Widget build(BuildContext context) {
    final sessions = ref.watch(sessionsHistoryProvider);
    final globalStats = ref.watch(globalStatsProvider);
    
    // Filtrer les sessions selon le filtre sélectionné
    final filteredSessions = _selectedFilter == 'Toutes' 
        ? sessions 
        : sessions.where((session) => session.clubUsed == _selectedFilter).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique des Sessions'),
        backgroundColor: AppTheme.golfGreen,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () => _showStatsDialog(context, globalStats),
            icon: const Icon(Icons.analytics),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filtres
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Filtrer par club',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _filters.map((filter) {
                      final isSelected = _selectedFilter == filter;
                      return Container(
                        margin: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(filter),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() => _selectedFilter = filter);
                            }
                          },
                          selectedColor: AppTheme.mintGreen,
                          backgroundColor: AppTheme.pearlGray,
                          checkmarkColor: AppTheme.golfGreen,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Stats globales
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: StatWidget(
                    icon: Icons.history,
                    label: 'Sessions',
                    value: filteredSessions.length.toString(),
                    color: AppTheme.golfGreen,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatWidget(
                    icon: Icons.golf_course,
                    label: 'Total Coups',
                    value: globalStats.totalShots.toString(),
                    color: AppTheme.azureBlue,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatWidget(
                    icon: Icons.center_focus_strong,
                    label: 'Précision',
                    value: '${globalStats.accuracy.toStringAsFixed(1)}%',
                    color: AppTheme.sunnyYellow,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Liste des sessions
          Expanded(
            child: filteredSessions.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredSessions.length,
                    itemBuilder: (context, index) {
                      final session = filteredSessions[index];
                      return _buildSessionCard(session, index);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/create-session'),
        backgroundColor: AppTheme.golfGreen,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'Aucune session trouvée',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
                         _selectedFilter == 'Toutes' 
                 ? 'Commencez par créer votre première session !'
                 : 'Aucune session avec $_selectedFilter',
            style: TextStyle(
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => context.go('/create-session'),
            icon: const Icon(Icons.add),
            label: const Text('Créer une Session'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.golfGreen,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionCard(GolfSession session, int index) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 600 + (index * 100)),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset((1 - value) * 50, 0),
          child: Opacity(
            opacity: value,
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              child: GolfCard(
                onTap: () => _showSessionDetails(context, session),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header avec date et club
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.golfGreen.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.golf_course,
                            color: AppTheme.golfGreen,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                session.clubUsed,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                                                             Text(
                                 'Distance: ${session.targetDistance.toInt()}m | Balles: ${session.numberOfBalls}',
                                 style: TextStyle(
                                   fontSize: 12,
                                   color: Colors.grey.shade600,
                                 ),
                               ),
                               if (session.golfCourseName != null)
                                 Text(
                                   '🏌️ ${session.golfCourseName}',
                                   style: TextStyle(
                                     fontSize: 12,
                                     color: Colors.grey.shade600,
                                   ),
                                 ),
                               if (session.sessionStartTime != null && session.sessionEndTime != null)
                                 Text(
                                   '⏱️ ${_formatDuration(session.sessionEndTime!.difference(session.sessionStartTime!))}',
                                   style: TextStyle(
                                     fontSize: 12,
                                     color: Colors.grey.shade600,
                                   ),
                                 ),
                               Text(
                                 'Météo: ${session.weather}',
                                 style: TextStyle(
                                   fontSize: 12,
                                   color: Colors.grey.shade600,
                                 ),
                               ),
                               Text(
                                 DateFormat('dd/MM/yyyy à HH:mm').format(session.date),
                                 style: TextStyle(
                                   fontSize: 12,
                                   color: Colors.grey.shade600,
                                 ),
                               ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.azureBlue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${session.shots.length} coups',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.azureBlue,
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 12),
                    
                    // Stats de la session
                    Row(
                      children: [
                        Expanded(
                          child: _buildMiniStat(
                            icon: Icons.straighten,
                            label: 'Distance',
                            value: '${session.stats.avgDistance.toStringAsFixed(1)}m',
                            color: AppTheme.azureBlue,
                          ),
                        ),
                        Expanded(
                          child: _buildMiniStat(
                            icon: Icons.center_focus_strong,
                            label: 'Précision',
                            value: '${session.stats.accuracy.toStringAsFixed(1)}%',
                            color: AppTheme.sunnyYellow,
                          ),
                        ),
                        Expanded(
                          child: _buildMiniStat(
                            icon: Icons.photo,
                            label: 'Photos',
                            value: session.shots.where((s) => s.photoUrl != null).length.toString(),
                            color: AppTheme.mintGreen,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Indicateur de performance
                    Container(
                      width: double.infinity,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: (session.stats.accuracy / 100).clamp(0.0, 1.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: _getPerformanceColor(session.stats.accuracy),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMiniStat({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Color _getPerformanceColor(double accuracy) {
    if (accuracy >= 80) return Colors.green;
    if (accuracy >= 60) return Colors.orange;
    return Colors.red;
  }

  void _showSessionDetails(BuildContext context, GolfSession session) {
    context.go('/session-summary/${session.id}');
  }

  void _showStatsDialog(BuildContext context, SessionStats globalStats) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Statistiques Globales'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildStatRow('Total Sessions', ref.read(sessionsHistoryProvider).length.toString()),
            _buildStatRow('Total Coups', globalStats.totalShots.toString()),
            _buildStatRow('Distance Moyenne', '${globalStats.avgDistance.toStringAsFixed(1)}m'),
            _buildStatRow('Précision Moyenne', '${globalStats.accuracy.toStringAsFixed(1)}%'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.golfGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.trending_up, color: AppTheme.golfGreen),
                  const SizedBox(width: 8),
                  const Text(
                    'Progression continue !',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ],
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

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

     String _formatDuration(Duration duration) {
     String twoDigits(int n) => n.toString().padLeft(2, '0');
     String hours = twoDigits(duration.inHours);
     String minutes = twoDigits(duration.inMinutes.remainder(60));
     String seconds = twoDigits(duration.inSeconds.remainder(60));
     return '$hours:$minutes:$seconds';
   }
   
   @override
   void dispose() {
     _animationController.dispose();
     super.dispose();
   }
} 