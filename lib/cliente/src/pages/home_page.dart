import 'package:flutter/material.dart';
import 'package:flutter2024_firebase/admin/src/models/producto_model.dart';
import 'package:flutter2024_firebase/admin/src/providers/productos_provider.dart';
import 'package:flutter2024_firebase/admin/src/utils/colors.dart';
import 'package:flutter2024_firebase/cliente/src/providers/carrito_provider.dart';
import 'package:flutter2024_firebase/cliente/src/widgets/gridview_item_cliente.dart';
import 'package:provider/provider.dart';

class HomePageCliente extends StatefulWidget {
  const HomePageCliente({super.key});

  @override
  State<HomePageCliente> createState() => _HomePageClienteState();
}

class _HomePageClienteState extends State<HomePageCliente> {
  late Future<List<ProductoModel>> _productosFuture;
  ValueNotifier<List<ProductoModel>> _productosNotifier = ValueNotifier([]);
  List<String> _tipos = [];
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _productosFuture = ProductosProvider().cargarProductos();
    _productosFuture.then((value) => setState(() {
      _productosNotifier.value = value;
      _tipos = _productosNotifier.value.map((p) => p.tipo).toSet().toList();
      _tipos = _sortTipos(_tipos);
      _isLoaded = true;
    }));
  }

  void _refresh() {
    setState(() {
      _productosFuture = ProductosProvider().cargarProductos();
      _productosFuture.then((value) => setState(() {
        _productosNotifier.value = value;
        _tipos = _productosNotifier.value.map((p) => p.tipo).toSet().toList();
        _tipos = _sortTipos(_tipos);
        _isLoaded = true;
      }));
    });
  }

  List<String> _sortTipos(List<String> tipos) {
    const fixed = ['Anuncios', 'Nuevos', 'Ofertas'];
    List<String> result = [];
    for (String f in fixed) {
      if (tipos.contains(f)) {
        result.add(f);
      }
    }
    List<String> others = tipos.where((t) => !fixed.contains(t)).toList()..sort();
    result.addAll(others);
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _tipos.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text('FoodTopia'),
          foregroundColor: Colors.white,
          backgroundColor: Colors.red,
          bottom: _isLoaded ? TabBar(
            tabs: _tipos.map((t) => Tab(text: t)).toList(),
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
          ) : null,
          actions: _isLoaded ? [
             IconButton(
              icon: Icon(Icons.refresh),
              onPressed: _refresh,
            ),
            IconButton(
              icon: Icon(Icons.search),
              onPressed: () => showSearch(
                context: context,
                delegate: ProductSearchDelegate(_productosNotifier, _refresh),
              ),
            ),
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
                             color: AppColors.primary,
                           ),
                         ),
                       ),
                     ),
                   ],
                 );
               },
             ),
           
          ] : null,
        ),
        body: _isLoaded ? TabBarView(
          children: _tipos.map((tipo) => _crearGridParaTipo(tipo)).toList(),
        ) : Center(child: CircularProgressIndicator()),
        floatingActionButton: _crearBoton(context),
      ),
    );
  }

  Widget _crearBoton(BuildContext context,) {
    return FloatingActionButton(
      backgroundColor: Colors.red,
      foregroundColor: Colors.white,
      onPressed: () {
        Navigator.pushNamed(context, 'info' ,).then((_) => _refresh());
      } ,
      child: Icon(Icons.contact_support),
    );
  }

  Widget _crearGridParaTipo(String tipo) {
    if (tipo == 'Anuncios') {
      return _crearAnunciosView(tipo);
    }
    List<ProductoModel> productosTipo = _productosNotifier.value.where((p) => p.tipo == tipo).toList();
    return GridView.builder(
      shrinkWrap: true,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 10,
        childAspectRatio: 0.65,
      ),
      itemCount: productosTipo.length,
      itemBuilder: (context, i) {
        return GridviewItemCliente(
          producto: productosTipo[i],
          onRefresh: _refresh,
        );
      },
    );
  }

  Widget _crearAnunciosView(String tipo) {
    List<ProductoModel> productosTipo = _productosNotifier.value.where((p) => p.tipo == tipo).toList();
    // mostrar más recientes arriba
    productosTipo = productosTipo.reversed.toList();
    return SingleChildScrollView(
      child: Column(
        children: productosTipo.map((producto) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
            child: Material(
              elevation: 4,
              borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            producto.titulo,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.red,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            producto.descripcion,
                            style: const TextStyle(fontSize: 16),
                          ),
                          SizedBox(height: 10),
                        ],
                      ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }


}

class ProductSearchDelegate extends SearchDelegate<String> {
  final ValueNotifier<List<ProductoModel>> productosNotifier;
  final VoidCallback refresh;
  

  ProductSearchDelegate(this.productosNotifier, this.refresh);

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.arrow_back),
      onPressed: () {
        close(context, '');
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return Container();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return ValueListenableBuilder<List<ProductoModel>>(
      valueListenable: productosNotifier,
      builder: (context, productos, child) {
        ProductosProvider productosProvider = ProductosProvider();
        final suggestions = productos
            .where((p) => p.titulo.toLowerCase().contains(query.toLowerCase()))
            .toList();

        return ListView.builder(
          itemCount: suggestions.length,
          itemBuilder: (context, i) => ListTile(
            leading: suggestions[i].fotoUrl.isNotEmpty
                ? Image.network(
                    suggestions[i].fotoUrl,
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Icon(Icons.broken_image, size: 50),
                  )
                : Icon(Icons.image, size: 50),
            title: Text(suggestions[i].titulo, maxLines: 1,
                      overflow: TextOverflow.ellipsis,),
            subtitle: Text('${suggestions[i].valor} cup',maxLines: 1,
                      overflow: TextOverflow.ellipsis,),
                      trailing: Icon(Icons.arrow_forward),
            onTap: () {
              Navigator.pushNamed(context, 'producto_detalles', arguments: suggestions[i]).then((_) => refresh());
            },
          ),
        );
      },
    );
  }
}
