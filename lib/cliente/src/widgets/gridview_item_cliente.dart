import 'package:flutter/material.dart';
import 'package:flutter2024_firebase/admin/src/models/producto_model.dart';
import 'package:flutter2024_firebase/admin/src/utils/colors.dart';
import 'package:flutter2024_firebase/cliente/src/providers/carrito_provider.dart';
import 'package:provider/provider.dart';

class GridviewItemCliente extends StatelessWidget {
  final ProductoModel producto;
  final VoidCallback? onDelete;
  final VoidCallback? onRefresh;

  const GridviewItemCliente({Key? key, required this.producto, this.onDelete, this.onRefresh}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // final cardWidth = constraints.maxWidth;
        // final imgHeight = (cardWidth * 0.55).clamp(100.0, 260.0);
        // final titleSize = (12 + (cardWidth / 30)).clamp(14.0, 20.0);
        // final descSize = (10 + (cardWidth / 60)).clamp(12.0, 16.0);
        // final padding = cardWidth > 300 ? 12.0 : 8.0;

        return Padding(
          padding: const EdgeInsets.only(top: 8, left: 10, right: 10, bottom: 10),
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => Navigator.pushNamed(context, 'producto_detalles', arguments: producto).then((_) => onRefresh?.call()),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                        child: Hero(
                          tag: producto.id,
                          child: FadeInImage.assetNetwork(
                            key: ValueKey(producto.fotoUrl),
                            width: double.infinity,
                            height: 100,
                            fit: BoxFit.cover,
                            placeholder: 'assets/images/jar-loading.gif',
                            image: producto.fotoUrl,
                            imageErrorBuilder: (_, __, ___) =>
                                Image.asset('assets/images/no-image.jpg', width: double.infinity, height: 100, fit: BoxFit.cover),
                          ),
                        ),
                      ),
                      
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              producto.titulo,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary),
                            ),
                            SizedBox(height: 4),
                            Text(
                              producto.descripcion,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                            ),
                            SizedBox(height: 4),
                            Text('${producto.valor} CUP', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                            SizedBox(height: 8),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(color: (producto.disponible ? Colors.green : Colors.red).withOpacity(.12), borderRadius: BorderRadius.circular(10)),
                              child: Text(producto.disponible ? 'Disponible' : 'No disponible', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: producto.disponible ? Colors.green[800] : Colors.red[800])),
                            ),
                            
SizedBox(height: 2),
                            ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: producto.disponible ? AppColors.primary : Colors.grey,
        foregroundColor: Colors.white,
      ),
      onPressed: () {
                                  if(producto.disponible == false) {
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
        width: 80,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [Icon(Icons.add_shopping_cart), SizedBox(width: 5), Text('Agregar')],
        ),
      ),
    )




                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  
  }
