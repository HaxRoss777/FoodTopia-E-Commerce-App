
import 'package:flutter/material.dart';
import 'package:flutter2024_firebase/admin/src/blocs/provider.dart';
import 'package:flutter2024_firebase/admin/src/pages/login_page.dart';
import 'package:flutter2024_firebase/cliente/src/pages/carrito_page.dart';
import 'package:flutter2024_firebase/cliente/src/pages/home_page.dart';
import 'package:flutter2024_firebase/cliente/src/pages/info_page.dart' ;
import 'package:flutter2024_firebase/cliente/src/pages/inicio_page.dart';
import 'package:flutter2024_firebase/cliente/src/pages/producto_detalles.dart';

class ClienteApp extends StatelessWidget {
  const ClienteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Provider(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Validation Forms BLoC',
        initialRoute: 'inicio',
        routes: {
          'login': (BuildContext context) => const LoginPage12(),
          'home': (BuildContext context) => const HomePageCliente(),
          'producto_detalles': (BuildContext context) => const ProductoDetalles(),
          'inicio': (BuildContext context) => const InicioPageCliente(),
          'info': (BuildContext context) => const InfoPage(),
          'carrito': (BuildContext context) => const CarritoPage(),
        },
      ),
    );
  }
}
