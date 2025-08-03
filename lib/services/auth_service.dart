import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final bool _isTestMode = true;
  
  // Test connexion auth
  Future<bool> testAuth() async {
    try {
      if (_isTestMode) {
        print('MODE TEST: Simulation auth anonyme');
        await Future.delayed(Duration(milliseconds: 300));
        return true;
      }
      
      final userCredential = await _auth.signInAnonymously();
      return userCredential.user != null;
    } catch (e) {
      print('Erreur test auth: $e');
      return false;
    }
  }
  
  User? get currentUser => _isTestMode ? 
    _createTestUser() : 
    _auth.currentUser;
  
  Stream<User?> get authStateChanges => _isTestMode ?
    Stream.value(_createTestUser()) :
    _auth.authStateChanges();
    
  // Créer un utilisateur de test - retourner null en mode test
  User? _createTestUser() {
    // En mode test, on retourne null pour éviter les problèmes de constructeur
    // Le service fonctionnera quand même car on simule tout
    return null;
  }
}

final authServiceProvider = Provider<AuthService>((ref) => AuthService()); 