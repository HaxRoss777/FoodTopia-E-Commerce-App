
import 'package:flutter/material.dart';
import 'package:flutter2024_firebase/admin/src/blocs/provider.dart';
import 'package:flutter2024_firebase/admin/src/pages/home_page.dart';
import 'package:flutter2024_firebase/admin/src/pages/inicio_page.dart';
import 'package:flutter2024_firebase/admin/src/pages/login_page.dart';
import 'package:flutter2024_firebase/admin/src/pages/producto_page.dart';

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Provider(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Validation Forms BLoC',
        initialRoute: 'inicio',
        routes: {
          'login': (BuildContext context) => const LoginPage12(),
          'home': (BuildContext context) => const HomePageAdmin(),
          'producto': (BuildContext context) => const ProductoPageAdmin(),
          'inicio': (BuildContext context) => const InicioPageAdmin(),
        },
      ),
    );
  }
}
