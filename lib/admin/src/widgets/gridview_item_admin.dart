import 'package:flutter/material.dart';
import 'package:flutter2024_firebase/admin/src/models/producto_model.dart';
import 'package:flutter2024_firebase/admin/src/utils/colors.dart';

class GridviewItemAdmin extends StatelessWidget {
  final ProductoModel producto;
  final VoidCallback? onDelete;
  final VoidCallback? onRefresh;

  const GridviewItemAdmin({Key? key, required this.producto, this.onDelete, this.onRefresh}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth;
        final imgHeight = (cardWidth * 0.55).clamp(100.0, 260.0);
        final titleSize = (12 + (cardWidth / 30)).clamp(14.0, 20.0);
        final descSize = (10 + (cardWidth / 60)).clamp(12.0, 16.0);
        final padding = cardWidth > 300 ? 12.0 : 8.0;

        return Padding(
          padding: const EdgeInsets.only(top: 8, left: 10, right: 10, bottom: 10),
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => Navigator.pushNamed(context, 'producto', arguments: producto).then((_) => onRefresh?.call()),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                        child: FadeInImage.assetNetwork(
                          key: ValueKey(producto.fotoUrl),
                          width: double.infinity,
                          height: imgHeight,
                          fit: BoxFit.cover,
                          placeholder: 'assets/images/jar-loading.gif',
                          image: producto.fotoUrl,
                          imageErrorBuilder: (_, __, ___) =>
                              Image.asset('assets/images/no-image.jpg', width: double.infinity, height: imgHeight, fit: BoxFit.cover),
                        ),
                      ),
                      SizedBox(height: padding),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: padding),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              producto.titulo,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: titleSize, fontWeight: FontWeight.bold, color: AppColors.primary),
                            ),
                            SizedBox(height: 6),
                            Text(
                              producto.descripcion,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: descSize, color: Colors.grey[700]),
                            ),
                            SizedBox(height: 6),
                            Text('${producto.valor} CUP', style: TextStyle(fontSize: (descSize + 2), fontWeight: FontWeight.w600)),
                            SizedBox(height: 8),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(color: (producto.disponible ? Colors.green : Colors.red).withOpacity(.12), borderRadius: BorderRadius.circular(10)),
                              child: Text(producto.disponible ? 'Disponible' : 'No disponible', style: TextStyle(fontSize: descSize, fontWeight: FontWeight.w500, color: producto.disponible ? Colors.green[800] : Colors.red[800])),
                            ),
                            SizedBox(height: 6),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (onDelete != null)
                  Positioned(top: 6, right: 6, child: IconButton(icon: const Icon(Icons.delete_rounded, color: Colors.redAccent, size: 26), onPressed: () => _showDeleteDialog(context))),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: Text('¿Estás seguro de que quieres eliminar "${producto.titulo}"?'),
        actions: [
          TextButton(onPressed: Navigator.of(context).pop, child: const Text('Cancelar')),
          TextButton(onPressed: () { Navigator.of(context).pop(); onDelete!(); }, child: const Text('Eliminar', style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
  }
}