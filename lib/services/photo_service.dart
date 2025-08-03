import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PhotoService {
  final ImagePicker _picker = ImagePicker();
  final bool _isTestMode = true; // Mode test pour l'instant
  
  Future<bool> requestPermissions() async {
    if (_isTestMode) {
      print('MODE TEST: Simulation permissions caméra accordées');
      return true;
    }
    
    final status = await Permission.camera.request();
    return status.isGranted;
  }
  
  Future<String?> capturePhoto() async {
    try {
      if (_isTestMode) {
        print('MODE TEST: Simulation capture photo');
        await Future.delayed(Duration(milliseconds: 800));
        return 'assets/test_shot.jpg'; // Photo de test
      }
      
      final hasPermission = await requestPermissions();
      if (!hasPermission) return null;
      
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      
      return photo?.path;
    } catch (e) {
      print('Erreur capture photo: $e');
      return null;
    }
  }
  
  Future<String?> pickFromGallery() async {
    try {
      if (_isTestMode) {
        print('MODE TEST: Simulation sélection galerie');
        await Future.delayed(Duration(milliseconds: 500));
        return 'assets/test_gallery.jpg';
      }
      
      final XFile? photo = await _picker.pickImage(source: ImageSource.gallery);
      return photo?.path;
    } catch (e) {
      print('Erreur sélection galerie: $e');
      return null;
    }
  }
}

final photoServiceProvider = Provider<PhotoService>((ref) => PhotoService()); 