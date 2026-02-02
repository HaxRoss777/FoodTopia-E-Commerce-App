import 'package:flutter/material.dart';
import 'package:flutter2024_firebase/admin/src/utils/colors.dart';
import 'package:flutter2024_firebase/cliente/src/providers/carrito_provider.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class CarritoPage extends StatefulWidget {
  const CarritoPage({super.key});

  @override
  State<CarritoPage> createState() => _CarritoPageState();
}

class _CarritoPageState extends State<CarritoPage> {
  @override
  Widget build(BuildContext context) {
    
  
    return Consumer<CarritoProvider>(
      builder: (context, carrito, child) {
        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                SizedBox(
                  child: Row(
                    children: [
                      Icon(Icons.shopping_cart, color: Colors.white),
                      SizedBox(width: 10),
                      Text(
                        'Carrito',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            elevation: 0,
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          body: Container(
            child: carrito.totalItems == 0
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'No hay productos en el carrito',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        SizedBox(height: 20),
                        TextButton(onPressed: () => Navigator.pop(context) ,style: TextButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: Colors.white,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                    child: Text(
                                      'Ir a la Tienda',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),)
                        
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        for (var item in carrito.items.toList())
                          Card(
                            margin: EdgeInsets.all(10),
                            child: Row(
                              children: [
                                Image.network(
                                  item.producto.fotoUrl,
                                  width: 100,
                                ),
                                Expanded(
                                  child: Container(
                                    padding: EdgeInsets.all(5),
                                    height: 100,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 3,
                                      ),
                                      child: Column(
                                        children: [
                                          Text(
                                            item.producto.titulo,
                                            style: TextStyle(
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                          SizedBox(height: 2),
                                          Text(
                                            '\$${item.producto.valor.toString()} x ${item.cantidad}',
                                            style: TextStyle(
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                          SizedBox(height: 2),
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Container(
                                                width: 40,
                                                height: 30,
                                                decoration: BoxDecoration(
                                                  color: AppColors.primary,
                                                  borderRadius:
                                                      BorderRadius.circular(30),
                                                ),
                                                child: IconButton(
                                                  onPressed: () {
                                                    carrito.decrementar(item.producto);
                                                  },
                                                  icon: Icon(
                                                    Icons.remove,
                                                    size: 13,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                              SizedBox(
                                                width: 30,
                                                child: Center(
                                                  child: Text(
                                                    '${item.cantidad}',
                                                    style: TextStyle(
                                                      color: AppColors.primary,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 22,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Container(
                                                width: 40,
                                                height: 30,
                                                decoration: BoxDecoration(
                                                  color: AppColors.primary,
                                                  borderRadius:
                                                      BorderRadius.circular(30),
                                                ),
                                                child: IconButton(
                                                  onPressed: () {
                                                    carrito.incrementar(item.producto);
                                                  },
                                                  icon: Icon(
                                                    Icons.add,
                                                    size: 13,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                Container(
                                  decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.only(topRight: Radius.circular(8), bottomRight: Radius.circular(8))),
                                  height: 100,
                                  width: 70,
                                  child: Center(
                                    child: Text(
                                      '\$${(item.producto.valor * item.cantidad).toStringAsFixed(2)}',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                'Total: \$${carrito.totalPrecio.toStringAsFixed(2)}',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                              SizedBox(width: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  TextButton.icon(
                                    onPressed: () {
                                      carrito.limpiar();
                                    },
                                    style: TextButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: Colors.white,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                    icon: Icon(Icons.delete, size: 22),
                                    label: Text(
                                      'Vaciar',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  TextButton(
                                    onPressed: () async {
                                      String pedido = '';
                                      carrito.items.forEach((item) {
                                        pedido =
                                            '${pedido}' +
                                            item.producto.titulo +
                                            "\n Tipo de Producto : " +
                                            (item.producto.tipo) +
                                            "\n CANTIDAD : " +
                                            item.cantidad.toStringAsFixed(2) +
                                            "\n PRECIO POR UNIDAD : " +
                                            item.producto.valor.toStringAsFixed(2) + ' cup' +
                                            "\n PRECIO TOTAL : " +
                                            (item.cantidad * item.producto.valor)
                                                .toStringAsFixed(2) + ' cup' +
                                            "\n************************************\n";
                                      });

                                      pedido =
                                          '${pedido} ' +
                                          "\n--------------------------------------------" +

                                          "\nSubTOTAL A PAGAR: " +
                                          carrito.totalPrecio.toStringAsFixed(
                                            2,
                                          ) + ' cup' +
                                          "\n--------------------------------------------" +
                                          "\n Precio por mensajería -> 100 cup " +
                                          "\n--------------------------------------------" +
                                          "\nTOTAL A PAGAR con mensajería incluida : " +
                                          (carrito.totalPrecio + 100)
                                              .toStringAsFixed(2) + ' cup' +
                                          "\n--------------------------------------------" +
                                          "\nGRACIAS POR SU COMPRA." +
                                          '\nFOODTOPIA su mejor opción.';

                                      String celular = '+5355259598'; // Added country code
                                      String mensaje = Uri.encodeComponent(
                                        pedido,
                                      );
                                      String url =
                                          'whatsapp://send?phone=$celular&text=$mensaje';

                                      if (await canLaunchUrl(Uri.parse(url))) {
                                        await launchUrl(
                                          Uri.parse(url),
                                          mode: LaunchMode.externalApplication,
                                        );
                                      } else {
                                        // Fallback to web URL
                                        String webUrl = 'https://api.whatsapp.com/send?phone=$celular&text=$mensaje';
                                        if (await canLaunchUrl(Uri.parse(webUrl))) {
                                          await launchUrl(
                                            Uri.parse(webUrl),
                                            mode: LaunchMode.externalApplication,
                                          );
                                        } else {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('No se pudo abrir WhatsApp. Asegúrate de que esté instalado.')),
                                          );
                                        }
                                      }
                                    },
                                    style: TextButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: Colors.white,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                    child: Text(
                                      'Comprar',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        );
      },
    );
  }
}
