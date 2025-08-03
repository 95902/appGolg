import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/golf_session.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final bool _isTestMode = true; // Changer en false pour production
  
  // Test de connexion Firebase
  Future<bool> testConnection() async {
    try {
      await _firestore.enableNetwork();
      // Test d'écriture simple
      await _firestore.collection('test').doc('connection').set({
        'timestamp': FieldValue.serverTimestamp(),
        'status': 'connected',
        'testMode': _isTestMode,
      });
      return true;
    } catch (e) {
      print('Erreur connexion Firebase: $e');
      return false;
    }
  }
  
  // CRUD Sessions avec gestion d'erreurs
  Future<String?> createSession(GolfSession session) async {
    try {
      if (_isTestMode) {
        print('MODE TEST: Simulation création session ${session.id}');
        await Future.delayed(Duration(milliseconds: 500)); // Simuler latence
        return session.id;
      }
      
      final docRef = await _firestore.collection('sessions').add(session.toJson());
      return docRef.id;
    } catch (e) {
      print('Erreur création session: $e');
      return null;
    }
  }
  
  Future<List<GolfSession>> getUserSessions(String userId) async {
    try {
      if (_isTestMode) {
        print('MODE TEST: Simulation récupération sessions pour $userId');
        await Future.delayed(Duration(milliseconds: 300));
        // Retourner plusieurs sessions de test pour simuler un historique
        return List.generate(3, (i) => GolfSession(
          id: 'test-session-$i',
          userId: userId,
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
        ));
      }
      
      final querySnapshot = await _firestore
          .collection('sessions')
          .where('userId', isEqualTo: userId)
          .orderBy('date', descending: true)
          .get();
      
      return querySnapshot.docs
          .map((doc) => GolfSession.fromJson({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      print('Erreur récupération sessions: $e');
      return [];
    }
  }
  
  Future<bool> updateSession(GolfSession session) async {
    try {
      if (_isTestMode) {
        print('MODE TEST: Simulation mise à jour session ${session.id}');
        await Future.delayed(Duration(milliseconds: 400));
        return true;
      }
      
      await _firestore.collection('sessions').doc(session.id).update(session.toJson());
      return true;
    } catch (e) {
      print('Erreur mise à jour session: $e');
      return false;
    }
  }
}

// Provider pour le service
final databaseServiceProvider = Provider<DatabaseService>((ref) => DatabaseService()); 