class Producto {
  final int id;
  final String nombre;
  final int stock;

  Producto({required this.id, required this.nombre, required this.stock});

  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      id: json['id'],
      nombre: json['nombre'],
      stock: json['stock'],
    );
  }
}