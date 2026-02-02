import 'package:flutter2024_firebase/admin/src/models/producto_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProductosProvider {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<String?> crearProducto(ProductoModel producto) async {
    try {
      DocumentReference docRef = await _db.collection('productos').add(producto.toJson());
      print('Producto creado exitosamente con ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('!!!!!!!!!!!!!!!!!!!!!!!!!!!Error al crear producto: $e');
      return null;
    }
  }

  Future<void> editarProducto(ProductoModel producto) async {
    try {
      await _db.collection('productos').doc(producto.id).update(producto.toJson());
      print('Producto con ID: ${producto.id} actualizado exitosamente.');
    } catch (e) {
      print('Error al actualizar producto: $e');
    }
  }

  Future<List<ProductoModel>> cargarProductos() async {
    try {
      QuerySnapshot snapshot = await _db.collection('productos').get();
      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return ProductoModel.fromJson(data);
      }).toList();
    } catch (e) {
      print('Error al obtener productos: $e');
      return [];
    }
  }
  Future<void> borrarProducto(String id) async {
    try {
      await _db.collection('productos').doc(id).delete();
      print('Producto con ID: $id eliminado exitosamente.');
    } catch (e) {
      print('Error al eliminar producto: $e');
    }
  }

}
