import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LocationService {
  final bool _isTestMode = true;

  // Demander les permissions de localisation
  Future<bool> requestLocationPermission() async {
    if (_isTestMode) {
      print('MODE TEST: Simulation permission géolocalisation accordée');
      return true;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.whileInUse || 
           permission == LocationPermission.always;
  }

  // Obtenir la position actuelle
  Future<Position?> getCurrentPosition() async {
    try {
      if (_isTestMode) {
        print('MODE TEST: Simulation position actuelle');
        await Future.delayed(const Duration(milliseconds: 500));
        // Position de test (Paris)
        return Position(
          latitude: 48.8566,
          longitude: 2.3522,
          timestamp: DateTime.now(),
          accuracy: 10.0,
          altitude: 0.0,
          heading: 0.0,
          speed: 0.0,
          speedAccuracy: 0.0,
          altitudeAccuracy: 0.0,
          headingAccuracy: 0.0,
        );
      }

      final hasPermission = await requestLocationPermission();
      if (!hasPermission) return null;

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      print('Erreur géolocalisation: $e');
      return null;
    }
  }

  // Trouver le golf le plus proche (simulation)
  Future<Map<String, dynamic>?> findNearestGolfCourse() async {
    try {
      if (_isTestMode) {
        print('MODE TEST: Simulation recherche golf le plus proche');
        await Future.delayed(const Duration(milliseconds: 800));
        
        // Liste de golfs de test
        final golfCourses = [
          {
            'name': 'Golf de Saint-Cloud',
            'latitude': 48.8500,
            'longitude': 2.2000,
            'distance': 2.5,
          },
          {
            'name': 'Golf de Chantilly',
            'latitude': 49.2000,
            'longitude': 2.5000,
            'distance': 45.0,
          },
          {
            'name': 'Golf de Fontainebleau',
            'latitude': 48.4000,
            'longitude': 2.7000,
            'distance': 55.0,
          },
        ];

        // Retourner le plus proche (Saint-Cloud)
        return golfCourses[0];
      }

      final position = await getCurrentPosition();
      if (position == null) return null;

      // Ici, vous pourriez appeler une API pour trouver les golfs
      // Pour l'instant, on simule avec des données de test
      return {
        'name': 'Golf le plus proche',
        'latitude': position.latitude + 0.001,
        'longitude': position.longitude + 0.001,
        'distance': 1.2,
      };
    } catch (e) {
      print('Erreur recherche golf: $e');
      return null;
    }
  }

  // Calculer la distance entre deux points
  double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2) / 1000; // en km
  }
}

// Provider pour le service
final locationServiceProvider = Provider<LocationService>((ref) => LocationService()); 