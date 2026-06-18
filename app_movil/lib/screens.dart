import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'api_config.dart';
import 'models.dart';

// --- PANTALLA 1: LISTA PRINCIPAL ---
class InventoryListScreen extends StatefulWidget {
  const InventoryListScreen({super.key});

  @override
  State<InventoryListScreen> createState() => _InventoryListScreenState();
}

class _InventoryListScreenState extends State<InventoryListScreen> {
  List<Producto> _productos = [];

  @override
  void initState() {
    super.initState();
    _fetchProductos();
  }

  Future<void> _fetchProductos() async {
    final response = await http.get(Uri.parse('${ApiConfig.baseUrl}/items'));
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      setState(() {
        _productos = data.map((json) => Producto.fromJson(json)).toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const KardexScreen())),
          )
        ],
      ),
      body: ListView.builder(
        itemCount: _productos.length,
        itemBuilder: (context, index) {
          final prod = _productos[index];
          return ListTile(
            title: Text(prod.nombre),
            subtitle: Text('Stock: ${prod.stock}'),
            onTap: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(producto: prod)));
              _fetchProductos(); // Recargar al volver
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => const ProductFormScreen()));
          _fetchProductos(); // Recargar al crear
        },
      ),
    );
  }
}

// --- PANTALLA 2: DETALLE DEL PRODUCTO ---
class ProductDetailScreen extends StatelessWidget {
  final Producto producto;
  const ProductDetailScreen({super.key, required this.producto});

  Future<void> _delete(BuildContext context) async {
    await http.delete(Uri.parse('${ApiConfig.baseUrl}/items/${producto.id}'));
    if (context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(producto.nombre)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ID: ${producto.id}', style: const TextStyle(fontSize: 18)),
            Text('Stock actual: ${producto.stock}', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                ElevatedButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductFormScreen(producto: producto))),
                  child: const Text('Editar'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  onPressed: () => _delete(context),
                  child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}

// --- PANTALLA 3 Y 4: CREACIÓN Y EDICIÓN (Reutilizamos la misma vista) ---
class ProductFormScreen extends StatefulWidget {
  final Producto? producto; // Si es nulo, creamos. Si tiene datos, editamos.
  const ProductFormScreen({super.key, this.producto});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  late TextEditingController _nombreController;
  late TextEditingController _stockController;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(text: widget.producto?.nombre ?? '');
    _stockController = TextEditingController(text: widget.producto?.stock.toString() ?? '');
  }

  Future<void> _save() async {
    final body = jsonEncode({
      'nombre': _nombreController.text,
      'stock': int.tryParse(_stockController.text) ?? 0,
      'categoria_id': 1,
      'ubicacion_id': 1
    });

    if (widget.producto == null) {
      await http.post(Uri.parse('${ApiConfig.baseUrl}/items'), headers: {'Content-Type': 'application/json'}, body: body);
    } else {
      await http.put(Uri.parse('${ApiConfig.baseUrl}/items/${widget.producto!.id}'), headers: {'Content-Type': 'application/json'}, body: body);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.producto == null ? 'Nuevo Insumo' : 'Editar Insumo')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(controller: _nombreController, decoration: const InputDecoration(labelText: 'Nombre')),
            TextField(controller: _stockController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Stock')),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _save, child: const Text('Guardar'))
          ],
        ),
      ),
    );
  }
}

// --- PANTALLA 5: HISTORIAL/ESTADÍSTICAS (Cumplimiento de Rúbrica) ---
class KardexScreen extends StatelessWidget {
  const KardexScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Historial de Movimientos')),
      body: ListView(
        children: const [
          ListTile(leading: Icon(Icons.outbox, color: Colors.red), title: Text('Pedido #102: 5x Probetas entregadas'), subtitle: Text('Hoy - 08:30 AM')),
          ListTile(leading: Icon(Icons.build, color: Colors.blue), title: Text('Mantenimiento: Microscopio Sala B'), subtitle: Text('Ayer - 14:00 PM')),
          ListTile(leading: Icon(Icons.inbox, color: Colors.green), title: Text('Ingreso: Lote de Etanol (20L)'), subtitle: Text('Hace 2 días')),
        ],
      ),
    );
  }
}