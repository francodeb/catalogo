class Product {
  String id;
  String nombre;
  String apellido;

  Product({
    required this.id,
    required this.nombre,
    required this.apellido,
  });

  factory Product.fromMap(
      String id,
      Map<String, dynamic> data,
      ) {
    return Product(
      id: id,
      nombre: data['nombre']?.toString() ?? '',
      apellido: data['apellido']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'apellido': apellido,
    };
  }
}