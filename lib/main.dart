import 'package:flutter/material.dart';


// para firebase
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter2024_firebase/admin/admin.dart';
import 'package:flutter2024_firebase/cliente/cliente.dart';
import 'package:flutter2024_firebase/cliente/src/providers/carrito_provider.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart'; // Archivo generado por FlutterFire

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print("Firebase inicializado correctamente");
  } catch (e) {
    print("!!!!!!!!!!!!!!!!!!!!!Error inicializando Firebase: $e");
  }

  // runApp(AdminApp());

   runApp(ChangeNotifierProvider(
       create: (_) => CarritoProvider(),
       child: const ClienteApp(),));
}
