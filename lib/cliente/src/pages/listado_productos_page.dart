import 'package:flutter/material.dart';
import 'package:flutter2024_firebase/admin/src/models/producto_model.dart';
import 'package:flutter2024_firebase/admin/src/providers/productos_provider.dart';
import 'package:flutter2024_firebase/cliente/src/widgets/gridview_item_cliente.dart';

class ListadoProductosPageCliente extends StatefulWidget {
  final String tipo;

  const ListadoProductosPageCliente({super.key, required this.tipo});

  @override
  State<ListadoProductosPageCliente> createState() => _ListadoProductosPageClienteState();
}

class _ListadoProductosPageClienteState extends State<ListadoProductosPageCliente> {
  late Future<List<ProductoModel>> _productosFuture;
  List<ProductoModel> _productos = [];
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _productosFuture = ProductosProvider().cargarProductos();
    _productosFuture.then((value) => setState(() {
      _productos = value.where((p) => p.tipo == widget.tipo).toList();
      _isLoaded = true;
    }));
  }

  void _refresh() {
    setState(() {
      _productosFuture = ProductosProvider().cargarProductos();
      _productosFuture.then((value) => setState(() {
        _productos = value.where((p) => p.tipo == widget.tipo).toList();
        _isLoaded = true;
      }));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Productos: ${widget.tipo}'),
        foregroundColor: Colors.white,
        backgroundColor: Colors.red,
        centerTitle: true,
        actions: _isLoaded ? [
          IconButton(
            icon: Icon(Icons.search),
            onPressed: () => showSearch(
              context: context,
              delegate: ProductSearchDelegate(_productos, _refresh),
            ),
          ),
        ] : null,
      ),
      body: _crearListado(),
      floatingActionButton: _crearBoton(context),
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

  Widget _crearListado() {
    if (!_isLoaded) {
      return Center(child: CircularProgressIndicator());
    }
    return GridView.builder(
      shrinkWrap: true,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // Número de columnas
        crossAxisSpacing: 0,
        mainAxisSpacing: 5,
        childAspectRatio: 0.7,
      ),
      itemCount: _productos.length,
      itemBuilder: (context, i) {
        return GridviewItemCliente(
           producto: _productos[i],
           onDelete: () async{
             final productosProvider = ProductosProvider();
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
    productosProvider.borrarProducto(_productos[i].id);
    _refresh();
  }
           },
           onRefresh: _refresh,
        );
      },
    );
  }
}

class ProductSearchDelegate extends SearchDelegate<String> {
  final List<ProductoModel> productos;
  final VoidCallback refresh;
  

  ProductSearchDelegate(this.productos, this.refresh);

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
        title: Text(suggestions[i].titulo),
        subtitle: Text(suggestions[i].descripcion),
        onTap: () {
          Navigator.pushNamed(context, 'producto', arguments: suggestions[i]).then((_) => refresh());
        },
      ),
    );
  }
}
