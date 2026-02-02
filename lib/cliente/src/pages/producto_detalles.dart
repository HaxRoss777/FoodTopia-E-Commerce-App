import 'package:flutter/material.dart';
import 'package:flutter2024_firebase/admin/src/models/producto_model.dart';
import 'package:flutter2024_firebase/cliente/src/providers/carrito_provider.dart';
import 'package:provider/provider.dart';

class ProductoDetalles extends StatelessWidget {
  const ProductoDetalles({super.key});

  @override
  Widget build(BuildContext context) {
    final producto = ModalRoute.of(context)!.settings.arguments as ProductoModel;

    return Scaffold(
      appBar: AppBar(
        title: Text('FoodTopia'),
        foregroundColor: Colors.white,
        backgroundColor: Colors.red,
        centerTitle: true,
        actions: [
          Consumer<CarritoProvider>(
            builder: (context, carrito, child) {
              return Stack(
                children: [
                  IconButton(
                    icon: Icon(Icons.shopping_cart),
                    onPressed: () {
                      Navigator.pushNamed(context, 'carrito');
                    },
                  ),
                  Positioned(
                    right: 6,
                    top: 6,
                    child: CircleAvatar(
                      radius: 8,
                      backgroundColor: Colors.white,
                      child: Text(
                        carrito.totalItems.toString(),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Hero(
              tag: producto.id,
              child: FadeInImage.assetNetwork(
                width: double.infinity,
                height: 300,
                fit: BoxFit.cover,
                placeholder: 'assets/images/jar-loading.gif',
                image: producto.fotoUrl,
                imageErrorBuilder: (_, __, ___) =>
                    Image.asset('assets/images/no-image.jpg', width: double.infinity, height: 300, fit: BoxFit.cover),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    producto.titulo,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    producto.descripcion,
                    style: TextStyle(fontSize: 16),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '${producto.valor} CUP',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: producto.disponible ? Colors.red : Colors.grey,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      if (!producto.disponible) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Producto no disponible')),
                        );
                        return;
                      }
                      final carrito = Provider.of<CarritoProvider>(context, listen: false);
                      carrito.agregar(producto);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${producto.titulo} agregado al carrito')),
                      );
                    },
                    child: SizedBox(
                      width: double.infinity,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [Icon(Icons.add_shopping_cart), SizedBox(width: 8), Text('Agregar al Carrito')],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}