import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class ImagenHelper {
  static final _picker = ImagePicker();

  /// Retorna null si el usuario cancela
  static Future<File?> tomarFoto() async {
    if (await _pedirPermisos()) {
      final XFile? foto = await _picker.pickImage(
          source: ImageSource.camera, imageQuality: 85);
      return foto == null ? null : File(foto.path);
    }
    return null;
  }

  static Future<File?> seleccionarGaleria() async {
    if (await _pedirPermisos()) {
      final XFile? foto = await _picker.pickImage(
          source: ImageSource.gallery, imageQuality: 85);
      return foto == null ? null : File(foto.path);
    }
    return null;
  }

  static Future<bool> _pedirPermisos() async {
    Map<Permission, PermissionStatus> estatus = await [
      Permission.camera,
      Permission.photos,
      Permission.storage,
    ].request();
    return estatus.values.every((s) => s.isGranted);
  }
}