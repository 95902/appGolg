import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/golf_session.dart';

// Provider pour la session courante
final currentSessionProvider = StateProvider<GolfSession?>((ref) => null);

// Provider pour l'historique des sessions (avec données de test)
final sessionsHistoryProvider = StateNotifierProvider<SessionsNotifier, List<GolfSession>>((ref) {
  return SessionsNotifier();
});

class SessionsNotifier extends StateNotifier<List<GolfSession>> {
  SessionsNotifier() : super([]) {
    _loadTestData();
  }
  
  void _loadTestData() {
    // Créer des sessions de test
    final testSessions = List.generate(3, (i) {
      return GolfSession(
        id: 'session-$i',
        userId: 'test-user',
        date: DateTime.now().subtract(Duration(days: i)),
        clubUsed: ['Wedge 56°', 'Wedge 60°', 'Pitching Wedge'][i],
        targetDistance: 25.0 + (i * 5),
        numberOfBalls: 10 + (i * 2),
        weather: ['Ensoleillé', 'Nuageux', 'Venteux'][i],
        sessionStartTime: DateTime.now().subtract(Duration(days: i, hours: 2)),
        sessionEndTime: DateTime.now().subtract(Duration(days: i, hours: 1)),
        golfCourseName: ['Golf de Saint-Cloud', 'Golf de Chantilly', 'Golf de Fontainebleau'][i],
        golfCourseLatitude: 48.8500 + (i * 0.1),
        golfCourseLongitude: 2.2000 + (i * 0.1),
        shots: Shot.testList(),
        stats: SessionStats(
          totalShots: 5,
          avgDistance: 25.0 + (i * 2),
          accuracy: 80.0 + (i * 3),
        ),
      );
    });
    state = testSessions;
  }
  
  void addSession(GolfSession session) {
    state = [...state, session];
  }
  
  void updateSession(GolfSession session) {
    final index = state.indexWhere((s) => s.id == session.id);
    if (index != -1) {
      final newState = List<GolfSession>.from(state);
      newState[index] = session;
      state = newState;
    }
  }
}

// Provider pour les stats globales
final globalStatsProvider = Provider<SessionStats>((ref) {
  final sessions = ref.watch(sessionsHistoryProvider);
  if (sessions.isEmpty) return SessionStats();
  
  final totalShots = sessions.fold(0, (sum, session) => sum + session.stats.totalShots);
  final avgDistance = sessions.fold(0.0, (sum, session) => sum + session.stats.avgDistance) / sessions.length;
  final avgAccuracy = sessions.fold(0.0, (sum, session) => sum + session.stats.accuracy) / sessions.length;
  
  return SessionStats(
    totalShots: totalShots,
    avgDistance: avgDistance,
    accuracy: avgAccuracy,
  );
}); 