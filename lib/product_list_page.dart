import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'product_model.dart';

class ProductListPage extends StatelessWidget {
  const ProductListPage({super.key});

  CollectionReference get _productsRef =>
      FirebaseFirestore.instance.collection('Alumnos');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registro de Alumnos'),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: _productsRef.snapshots(),
        builder: (context, snapshot) {
          // ERROR
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
              ),
            );
          }

          // CARGANDO
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // DATOS
          final docs = snapshot.data?.docs ?? [];

          // VACIO
          if (docs.isEmpty) {
            return const Center(
              child: Text(
                'No hay alumnos registrados',
              ),
            );
          }

          // CONVERTIR
          final productos = docs.map((doc) {
            final data =
            doc.data() as Map<String, dynamic>;

            print(data);

            return Product.fromMap(
              doc.id,
              data,
            );
          }).toList();

          // ORDENAR EN FLUTTER
          productos.sort(
                (a, b) => a.nombre.compareTo(b.nombre),
          );

          // LISTA
          return ListView.separated(
            itemCount: productos.length,

            separatorBuilder: (_, __) =>
            const Divider(height: 1),

            itemBuilder: (context, index) {
              final product = productos[index];

              return ListTile(
                leading: CircleAvatar(
                  child: Text(
                    product.nombre.isNotEmpty
                        ? product.nombre[0]
                        .toUpperCase()
                        : '?',
                  ),
                ),

                title: Text(product.nombre),

                subtitle: Text(product.apellido),

                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // EDITAR
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () {
                        _showProductDialog(
                          context: context,
                          product: product,
                        );
                      },
                    ),

                    // ELIMINAR
                    IconButton(
                      icon: const Icon(
                        Icons.delete,
                        color: Colors.red,
                      ),
                      onPressed: () async {
                        final confirmar =
                        await showDialog<bool>(
                          context: context,
                          builder: (ctx) {
                            return AlertDialog(
                              title: const Text(
                                'Confirmar',
                              ),
                              content: const Text(
                                '¿Desea eliminar este alumno?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(
                                      ctx,
                                      false,
                                    );
                                  },
                                  child: const Text(
                                    'Cancelar',
                                  ),
                                ),
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(
                                      ctx,
                                      true,
                                    );
                                  },
                                  child: const Text(
                                    'Eliminar',
                                  ),
                                ),
                              ],
                            );
                          },
                        );

                        if (confirmar == true) {
                          await _productsRef
                              .doc(product.id)
                              .delete();
                        }
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),

      // BOTON AGREGAR
      floatingActionButton:
      FloatingActionButton(
        onPressed: () {
          _showProductDialog(
            context: context,
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  // DIALOGO
  void _showProductDialog({
    required BuildContext context,
    Product? product,
  }) {
    final nombreController =
    TextEditingController(
      text: product?.nombre ?? '',
    );

    final apellidoController =
    TextEditingController(
      text: product?.apellido ?? '',
    );

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(
            product == null
                ? 'Nuevo Alumno'
                : 'Editar Alumno',
          ),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // NOMBRE
              TextField(
                controller: nombreController,
                decoration:
                const InputDecoration(
                  labelText: 'Nombre',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 10),

              // APELLIDO
              TextField(
                controller:
                apellidoController,
                decoration:
                const InputDecoration(
                  labelText: 'Apellido',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),

          actions: [
            // CANCELAR
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
              },
              child: const Text('Cancelar'),
            ),

            // GUARDAR
            ElevatedButton(
              onPressed: () async {
                final nombre =
                nombreController.text.trim();

                final apellido =
                apellidoController.text.trim();

                // VALIDAR
                if (nombre.isEmpty ||
                    apellido.isEmpty) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Complete todos los campos',
                      ),
                    ),
                  );

                  return;
                }

                // CREAR OBJETO
                final nuevoProducto =
                Product(
                  id: '',
                  nombre: nombre,
                  apellido: apellido,
                );

                try {
                  // NUEVO
                  if (product == null) {
                    await _productsRef.add(
                      nuevoProducto.toMap(),
                    );
                  }

                  // EDITAR
                  else {
                    await _productsRef
                        .doc(product.id)
                        .update(
                      nuevoProducto.toMap(),
                    );
                  }

                  if (context.mounted) {
                    Navigator.pop(ctx);
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(
                    SnackBar(
                      content: Text(
                        'Error: $e',
                      ),
                    ),
                  );
                }
              },
              child: Text(
                product == null
                    ? 'Guardar'
                    : 'Actualizar',
              ),
            ),
          ],
        );
      },
    );
  }
}