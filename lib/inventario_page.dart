import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'dart:math';

class InventarioPage extends StatefulWidget {
  const InventarioPage({super.key});

  @override
  State<InventarioPage> createState() => _InventarioPageState();
}

class _InventarioPageState extends State<InventarioPage> {
  String _generarReferenciaAleatoria() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    return List.generate(
      5,
      (index) => chars[Random().nextInt(chars.length)],
    ).join();
  }

  // ESTRUCTURA DE DATOS: Mapa solicitado
  final Map<String, Map<String, dynamic>> _productos = {};

  // Controladores y estados
  int _indexVista = 0; // 0 para Inventario, 1 para Reportes
  final _formKey = GlobalKey<FormState>();
  final _nomCtrl = TextEditingController();
  final _preCtrl = TextEditingController();
  final _desCtrl = TextEditingController();
  String _categoria = 'Electrónicos';

  // Lógica: Agregar
  void _agregarProducto() {
    if (_formKey.currentState!.validate()) {
      String nuevaRef = _generarReferenciaAleatoria();

      while (_productos.containsKey(nuevaRef)) {
        nuevaRef = _generarReferenciaAleatoria();
      }

      setState(() {
        DateTime now = DateTime.now();
        String fechaFormateada =
            "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

        _productos[nuevaRef] = {
          'nombre': _nomCtrl.text,
          'precio': double.parse(_preCtrl.text),
          'categoria': _categoria,
          'descripcion': _desCtrl.text,
          'fecha': fechaFormateada,
        };
      });
      Navigator.pop(context); // Cerrar formulario
      _limpiarForm();
    }
  }

  // Lógica: Eliminar
  void _eliminarProducto(String ref) {
    setState(() => _productos.remove(ref));
  }

  void _limpiarForm() {
    _nomCtrl.clear();
    _preCtrl.clear();
    _desCtrl.clear();
  }

  // Cálculos de Resumen
  double get _totalAcumulado =>
      _productos.values.fold(0, (sum, p) => sum + p['precio']);
  final f = NumberFormat('#,###', 'es_CO');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _indexVista == 0 
      ? AppBar(
          title: const Text('Inventario Fácil'),
          actions: const [
            Padding(
              padding: EdgeInsets.only(right: 15),
              child: CircleAvatar(
                radius: 18,
                child: Icon(Icons.person, size: 20),
              ),
            ),
          ],
        )
      : null,
      body: _indexVista == 0 ? _buildViewInventario() : _buildViewReportes(),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddForm,
        backgroundColor: const Color(0xFF1F4D54), // Verde oscuro
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            15,
          ), 
        ),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _indexVista,
        onTap: (i) => setState(() => _indexVista = i),
        selectedItemColor: const Color(
          0xFF1F4D54,
        ), // Color para el botón activo
        unselectedItemColor: Colors.grey, // Color para el botón inactivo
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory),
            label: 'INVENTARIO',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics),
            label: 'REPORTES',
          ),
        ],
      ),
    );
  }

  // VISTA 1: INVENTARIO
  Widget _buildViewInventario() {
    int cantidad = _productos.length;
    String textoContador = cantidad == 1 ? "1 item" : "$cantidad items";
    return Column(
      children: [
        _buildResumenHeader(),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Catálogo Actual",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F4D54),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  textoContador,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: ListView.builder(
            itemCount: _productos.length,
            itemBuilder: (context, index) {
              String ref = _productos.keys.elementAt(index);
              var p = _productos[ref]!;
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 5,
                  ),
                  leading: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.image, color: Colors.grey),
                  ),
                  title: Text(
                    p['nombre'],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Ref: $ref"),
                      Text("${p['categoria']}"),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 14,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            p['fecha'] ?? "2026-04-20",
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "\$${f.format(p['precio'])}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F4D54),
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(width: 5),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.redAccent,
                        ),
                        onPressed: () => _eliminarProducto(ref),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // VISTA 2: REPORTES
  Widget _buildViewReportes() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "VISIÓN GENERAL",
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey,
              letterSpacing: 1.2,
            ),
          ),
          const Text(
            "Reportes de Inventario",
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F4D54),
            ),
          ),
          const SizedBox(height: 10),
          Container(height: 3, width: 40, color: const Color(0xFF1F4D54)),
          const SizedBox(height: 30),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Categorías",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "Distribución por volumen",
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: () {}, // Acción para exportar
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[200],
                  foregroundColor: Colors.black,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  "Exportar PDF",
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Mapeo de categorías con iconos y colores específicos
          ...{
            'Electrónicos': Icons.devices_other,
            'Mobiliario': Icons.chair_outlined,
            'Herramientas': Icons.build_outlined,
          }.entries.map((entry) {
            int count = _productos.values
                .where((p) => p['categoria'] == entry.key)
                .length;

            return _buildCategoryCard(entry.key, count, entry.value);
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(String title, int count, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F7F8),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: const Color(0xFF1F4D54), size: 30),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                f.format(count), // Usa tu formateador NumberFormat
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                "TOTAL PRODUCTOS",
                style: TextStyle(fontSize: 9, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResumenHeader() {
    return Padding(
      padding: const EdgeInsets.all(15),
      child: Row(
        children: [
          _resumenCard(
            "TOTAL PRODUCTOS",
            _productos.length.toString(),
            Icons.inventory_2,
          ),
          const SizedBox(width: 10),
          _resumenCard(
            "ACUMULADO",
            "\$${f.format(_totalAcumulado)}",
            Icons.payments,
          ),
        ],
      ),
    );
  }

  Widget _resumenCard(String label, String val, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.teal.withOpacity(0.1)),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(label, style: const TextStyle(fontSize: 12)),
                Icon(icon, size: 18, color: Colors.teal),
              ],
            ),
            Text(
              val,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddForm() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 25,
          right: 25,
          top: 25,
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Text(
                    "Nuevo Producto",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F4D54),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Campo Nombre
                TextFormField(
                  controller: _nomCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del Producto',
                    prefixIcon: Icon(Icons.shopping_bag_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      v!.isEmpty ? 'El nombre es obligatorio' : null,
                ),
                const SizedBox(height: 15),

                TextFormField(
                  controller: _preCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Precio de Venta',
                    prefixIcon: Icon(Icons.attach_money),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Ingrese el valor';
                    if (double.tryParse(v) == 0)
                      return 'El valor debe ser mayor a cero';
                    return null;
                  },
                ),
                const SizedBox(height: 15),

                // Selector de Categoría
                DropdownButtonFormField(
                  value: _categoria,
                  decoration: const InputDecoration(
                    labelText: 'Categoría',
                    prefixIcon: Icon(Icons.category_outlined),
                    border: OutlineInputBorder(),
                  ),
                  items: ['Electrónicos', 'Mobiliario', 'Herramientas']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => _categoria = v.toString()),
                ),
                const SizedBox(height: 15),

                // Campo Descripción
                TextFormField(
                  controller: _desCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Descripción (Opcional)',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 25),

                // Botón Principal
                ElevatedButton(
                  onPressed: _agregarProducto,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1F4D54),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 55),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    "GUARDAR PRODUCTO",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
