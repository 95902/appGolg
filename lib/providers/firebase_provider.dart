import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';
import '../models/golf_session.dart';

// Provider pour status connexion Firebase
final firebaseConnectionProvider = FutureProvider<bool>((ref) async {
  final dbService = ref.read(databaseServiceProvider);
  return await dbService.testConnection();
});

// Provider pour sessions Firebase
final firebaseSessionsProvider = StateNotifierProvider<FirebaseSessionsNotifier, AsyncValue<List<GolfSession>>>((ref) {
  return FirebaseSessionsNotifier(ref.read(databaseServiceProvider), ref.read(authServiceProvider));
});

class FirebaseSessionsNotifier extends StateNotifier<AsyncValue<List<GolfSession>>> {
  final DatabaseService _dbService;
  final AuthService _authService;
  
  FirebaseSessionsNotifier(this._dbService, this._authService) : super(const AsyncValue.loading()) {
    loadSessions();
  }
  
  Future<void> loadSessions() async {
    try {
      state = const AsyncValue.loading();
      final user = _authService.currentUser;
      
      // En mode test, utiliser un userId par défaut
      final userId = user?.uid ?? 'test-user-123';
      
      final sessions = await _dbService.getUserSessions(userId);
      state = AsyncValue.data(sessions);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
  
  Future<void> addSession(GolfSession session) async {
    final user = _authService.currentUser;
    
    // En mode test, utiliser un userId par défaut
    final userId = user?.uid ?? 'test-user-123';
    
    final sessionWithUser = session.copyWith(userId: userId);
    final id = await _dbService.createSession(sessionWithUser);
    
    if (id != null) {
      await loadSessions(); // Recharger la liste
    }
  }
} 