import 'package:flutter/material.dart';
import 'package:flutter2024_firebase/admin/src/models/producto_model.dart';
import 'package:flutter2024_firebase/admin/src/providers/productos_provider.dart';
import 'package:flutter2024_firebase/admin/src/utils/colors.dart';
import 'package:flutter2024_firebase/admin/src/widgets/gridview_item_admin.dart';

class HomePageAdmin extends StatefulWidget {
  const HomePageAdmin({super.key});

  @override
  State<HomePageAdmin> createState() => _HomePageAdminState();
}

class _HomePageAdminState extends State<HomePageAdmin> {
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
          title: Text('FoodTopia Inventario'),
          foregroundColor: Colors.white,
          backgroundColor: Colors.red,
          centerTitle: true,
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
          ] : null,
        ),
        body: _isLoaded ? TabBarView(
          children: _tipos.map((tipo) => _crearGridParaTipo(tipo)).toList(),
        ) : Center(child: CircularProgressIndicator()),
        floatingActionButton: _crearBoton(context),
      ),
    );
  }

  Widget _crearBoton(BuildContext context) {
    return FloatingActionButton(
      backgroundColor: Colors.red,
      foregroundColor: Colors.white,
      onPressed: () {
        Navigator.pushNamed(context, 'producto').then((_) => _refresh());
      } ,
      child: Icon(Icons.add),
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
        childAspectRatio: 0.7,
      ),
      itemCount: productosTipo.length,
      itemBuilder: (context, i) {
        return GridviewItemAdmin(
          producto: productosTipo[i],
          onDelete: () {
            final productosProvider = ProductosProvider();
            productosProvider.borrarProducto(productosTipo[i].id);
            _refresh();
          },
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
              child: Stack(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => Navigator.pushNamed(context, 'producto', arguments: producto).then((_) => _refresh()),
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
                  Positioned(
                    bottom: -5,
                    right: -10,
                    child: IconButton(
                      icon: const Icon(Icons.delete_rounded, color: Colors.redAccent, size: 26),
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Eliminar producto'),
                            content: Text('¿Estás seguro de que quieres eliminar "${producto.titulo}"?'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
                              TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Eliminar', style: TextStyle(color: Colors.redAccent))),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          final productosProvider = ProductosProvider();
                          await productosProvider.borrarProducto(producto.id);
                          _refresh();
                        }
                      },
                    ),
                  ),
                ],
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
            subtitle: Text('${suggestions[i].valor}',maxLines: 1,
                      overflow: TextOverflow.ellipsis,),
            trailing: IconButton(onPressed: () async {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('¿Eliminar producto?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Cancelar')),
        TextButton(onPressed: () => Navigator.pop(context, true), child: Text('Eliminar')),
      ],
    ),
  );
  if (confirm == true) {
    productosProvider.borrarProducto(suggestions[i].id);
    refresh();
  }
}, icon: Icon(Icons.delete, color: AppColors.primary,)),          
            onTap: () {
              Navigator.pushNamed(context, 'producto', arguments: suggestions[i]).then((_) => refresh());
            },
          ),
        );
      },
    );
  }
}
