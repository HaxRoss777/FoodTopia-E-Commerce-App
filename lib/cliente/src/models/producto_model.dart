

import 'dart:convert';

ProductoModel productoModelFromJson(String str) =>
    ProductoModel.fromJson(json.decode(str));

String productoModelToJson(ProductoModel data) => json.encode(data.toJson());

class ProductoModel {
  String id;

  String titulo = '';
  String tipo;
  String descripcion;
  double valor = 0.0;
  bool disponible = true;
  String fotoUrl;
  List<int> valoraciones = [];

  ProductoModel({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.valor,
    required this.disponible,
    required this.fotoUrl,
    required this.tipo,
    required this.valoraciones
  });

  factory ProductoModel.fromJson(Map<String, dynamic> json) => ProductoModel(
      id: json['id'] ?? '',
      titulo: json['titulo'] ?? '',
      descripcion: json['descripcion'] ?? '',
      valor: (json['valor'] as num?)?.toDouble() ?? 0.0,
      disponible: json['disponible'] ?? true,
      fotoUrl: json['fotoUrl'] ?? '',
      tipo: json['tipo'] ?? '', 
      valoraciones: List<int>.from(json['valoraciones'] ?? []),
    );

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) "id": id,
    "titulo": titulo,
    "descripcion": descripcion,
    "valor": valor,
    "disponible": disponible,
    "fotoUrl": fotoUrl,
    "tipo": tipo,
    // "valoraciones": valoraciones,
  };
}
