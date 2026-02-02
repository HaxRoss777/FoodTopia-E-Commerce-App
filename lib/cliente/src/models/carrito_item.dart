import 'package:flutter2024_firebase/admin/src/models/producto_model.dart';

class CarritoItem {
  final ProductoModel producto;
  int cantidad;

  CarritoItem({required this.producto, this.cantidad = 1});

  double get subtotal => producto.valor * cantidad;
}