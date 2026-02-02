import 'dart:io';
import 'package:cloudinary_public/cloudinary_public.dart';

final cloudinary = CloudinaryPublic(
  'ddiruqtt5',        // ← pega aquí
  'totoMercado',     // ← pega aquí
  cache: false,
);

Future<String?> subirImagen(File imagen) async {
  try {
    final response = await cloudinary.uploadFile(
      CloudinaryFile.fromFile(imagen.path),
    );
    return response.secureUrl; // URL pública
  } catch (e) {
    print('Error subiendo imagen: $e');
    return null;
  }
}