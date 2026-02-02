import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter2024_firebase/admin/src/models/producto_model.dart';
import 'package:flutter2024_firebase/admin/src/providers/productos_provider.dart';
import 'package:flutter2024_firebase/admin/src/utils/utils.dart' as utils;
import 'package:image_picker/image_picker.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProductoPageAdmin extends StatefulWidget {
  const ProductoPageAdmin({super.key});

  @override
  State<ProductoPageAdmin> createState() => _ProductoPageAdminState();
}

class _ProductoPageAdminState extends State<ProductoPageAdmin> {
  final formKey = GlobalKey<FormState>();
  final productosProvider = ProductosProvider();

  var listaTipoProducto = <String>[];
  static const List<String> fixedTypes = ['Anuncios', 'Ofertas', 'Nuevos'];

  final TextEditingController _categoriaController = TextEditingController();
  final TextEditingController _tipoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadListaTipoProducto();
  }

  ProductoModel producto = ProductoModel(
    id: '',
    titulo: '',
    descripcion: '',
    valor: 0,
    disponible: true,
    fotoUrl: '',
    tipo: '', 
    valoraciones: [],
  );

  File? _foto;

  // Cloudinary config
  final cloudinary = CloudinaryPublic('ddiruqtt5', 'totoMercado', cache: false);

  Future<String?> subirImagen(File imagen) async {
    try {
      final response = await cloudinary.uploadFile(CloudinaryFile.fromFile(imagen.path));
      return response.secureUrl;
    } catch (e) {
      print('Error subiendo imagen: $e');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ProductoModel? prodData = ModalRoute.of(context)?.settings.arguments as ProductoModel?;
    if (prodData != null) {
      producto = prodData;
      _tipoController.text = producto.tipo;
    }
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        title: Text('Producto'),
        actions: [
          IconButton(
            onPressed: _selectorFoto,
            icon: Icon(Icons.camera_alt),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.all(15),
          child: Form(
            key: formKey,
            child: Column(
              children: [
                _mostrarFoto(),
                _crearNombre(),
                _crearDescripcion(),
                SizedBox(height:20),
                _agregarCategoria(),
                _seleccionarTipo(listaTipoProducto),
                _crearPrecio(),
                _crearDisponible(),
                SizedBox(height: 10),
                _crearBoton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _mostrarFoto() {
    return GestureDetector(
      onTap: _selectorFoto,
      child: Container(
        height: 180,
        width: double.infinity,
        color: Colors.grey[200],
        child: _foto != null
            ? Image.file(_foto!, fit: BoxFit.cover)
            : producto.fotoUrl.isNotEmpty
                ? Image.network(producto.fotoUrl, fit: BoxFit.cover)
                : const Icon(Icons.add_a_photo, size: 60),
      ),
    );
  }

  Future<void> _selectorFoto() async {
    final opcion = await showDialog<int>(
      context: context,
      builder: (_) => SimpleDialog(
        title: const Text('Elige imagen'),
        children: [
          ListTile(
            leading: const Icon(Icons.camera_alt),
            title: const Text('Cámara'),
            onTap: () => Navigator.pop(context, 1),
          ),
          ListTile(
            leading: const Icon(Icons.photo),
            title: const Text('Galería'),
            onTap: () => Navigator.pop(context, 2),
          ),
        ],
      ),
    );
    if (opcion == null) return;

    final picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(
      source: opcion == 1 ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 10,
    );

    if (pickedFile != null) {
      setState(() {
        _foto = File(pickedFile.path);
        producto.fotoUrl = pickedFile.path; // ruta local temporal
      });
    }
  }

  Widget _crearNombre() {
    return TextFormField(
      initialValue: producto.titulo,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(labelText: 'Producto'),
      onSaved: (value) => producto.titulo = value ?? '',
      validator: (value) {
        if (value!.length < 3) {
          return 'Ingrese el nombre del producto';
        }
        return null;
      },
    );
  }

  Widget _crearDescripcion() {
    return TextFormField(
      initialValue: producto.descripcion,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(labelText: 'Descripcion'),
      onSaved: (value) => producto.descripcion = value ?? '',
      validator: (value) {
        if (value!.length < 3) {
          return 'Ingrese la descripcion del producto';
        }
        return null;
      },
    );
  }

  Widget _agregarCategoria() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _categoriaController,
              decoration: InputDecoration(
                labelText: 'Nueva Categoría',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () async {
              final nuevaCategoria = _categoriaController.text.trim();
              if (nuevaCategoria.isNotEmpty && !listaTipoProducto.contains(nuevaCategoria)) {
                setState(() {
                  listaTipoProducto.add(nuevaCategoria);
                  _categoriaController.clear();
                });
                await _saveListaTipoProducto();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _seleccionarTipo(List<String> tipos) {
    return TextFormField(
      controller: _tipoController,
      readOnly: true,
      onTap: () => _showTypeDialog(context),
      decoration: InputDecoration(labelText: 'Tipo de Producto'),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Seleccione un tipo de producto';
        }
        return null;
      },
    );
  }

  Future<void> _showTypeDialog(BuildContext context) async {
    await showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          title: Text('Seleccionar Tipo'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView(
              shrinkWrap: true,
              children: listaTipoProducto.map((tipo) => ListTile(
                title: Text(tipo),
                trailing: !fixedTypes.contains(tipo) ? IconButton(
                  icon: Icon(Icons.delete),
                  onPressed: () async {
                    setStateDialog(() {
                      listaTipoProducto.remove(tipo);
                    });
                    await _saveListaTipoProducto();
                  },
                ) : null,
                onTap: () {
                  _tipoController.text = tipo;
                  setState(() {
                    producto.tipo = tipo;
                  });
                  Navigator.pop(context);
                },
              )).toList(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _crearPrecio() {
    return TextFormField(
      initialValue: producto.valor.toString(),
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: 'Precio'),
      onSaved: (value) => producto.valor = double.parse(value ?? '0.0'),
      validator: (value) {
        if (utils.isNumeric(value!)) {
          return null;
        } else {
          return 'Solo numeros';
        }
      },
    );
  }

  Widget _crearBoton() {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      onPressed: _submit,
      child: SizedBox(
        width: 80,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [Icon(Icons.save), SizedBox(width: 5), Text('Guardar')],
        ),
      ),
    );
  }

  Widget _crearDisponible() {
    return SwitchListTile(
      activeThumbColor: Colors.red,
      title: Text('Disponible'),
      value: producto.disponible,
      onChanged: (value) {
        setState(() {
          producto.disponible = value;
        });
      },
    );
  }

  void _submit() async {
    if (!formKey.currentState!.validate()) return;
    formKey.currentState?.save();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Center(child: Text('Guardando...'))),
    );

    try {
      // 1. Si hay imagen nueva, súbela y obtén URL
      if (_foto != null) {
        final url = await subirImagen(_foto!);
        if (url == null) throw 'No se pudo subir la imagen';
        producto.fotoUrl = url;
      }

      // 2. Guarda el producto
      if (producto.id.isNotEmpty) {
        await productosProvider.editarProducto(producto);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Center(child: Text('Producto actualizado'))),
        );
      } else {
        final id = await productosProvider.crearProducto(producto);
        if (id != null) {
          producto.id = id;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Center(child: Text('Producto creado'))),
          );
        }
      }
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }
  

  @override
  void dispose() {
    _categoriaController.dispose();
    _tipoController.dispose();
    super.dispose();
  }

  Future<void> _loadListaTipoProducto() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> savedList = prefs.getStringList('listaTipoProducto') ?? ['Anuncios', 'Nuevos', 'Ofertas'];
    setState(() {
      listaTipoProducto = savedList;
    });
  }

  Future<void> _saveListaTipoProducto() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('listaTipoProducto', listaTipoProducto);
  }
}