import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ======================================================
// CONFIGURACIÓN DE SUPABASE
// ======================================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://eqxvpvmhhacerrniunjo.supabase.co',
    anonKey: 'sb_publishable_yd8QfIS1-QZeVU6GSSuG6g_5jmsXZML',
  );

  runApp(const RefaccionariaApp());
}

final supabase = Supabase.instance.client;

// ======================================================
// COLORES
// ======================================================

const Color navy = Color(0xFF101D35);
const Color blue = Color(0xFF176BCE);
const Color cyan = Color(0xFF35C5E8);
const Color background = Color(0xFFF3F6FA);
const Color green = Color(0xFF159B79);

// ======================================================
// APLICACIÓN
// ======================================================

class RefaccionariaApp extends StatelessWidget {
  const RefaccionariaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'REFACCIONARIA DEL CENTRO',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(seedColor: blue),
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: Colors.white,
        ),
      ),
      home: const MainShell(),
    );
  }
}

// ======================================================
// NAVEGACIÓN PRINCIPAL
// ======================================================

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int selectedIndex = 0;

  Future<void> openRegister() async {
    await openMaterialForm(context);
    if (mounted) setState(() => selectedIndex = 1);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(
        onOpenInventory: () => setState(() => selectedIndex = 1),
      ),
      const InventoryPage(),
      const Center(
        child: Text(''),
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: selectedIndex == 2 ? 1 : selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFDDF4FC),
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          if (index == 2) {
            openRegister();
          } else {
            setState(() => selectedIndex = index);
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            label: 'Inventario',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            label: 'Registrar',
          ),
        ],
      ),
    );
  }
}

// ======================================================
// DASHBOARD
// ======================================================

class DashboardPage extends StatelessWidget {
  final VoidCallback onOpenInventory;

  const DashboardPage({
    super.key,
    required this.onOpenInventory,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: supabase
          .from('materiales')
          .stream(primaryKey: ['id'])
          .order('id'),
      builder: (context, snapshot) {
        final materials = snapshot.data ?? [];

        final total = materials.length;

        final totalQuantity = materials.fold<int>(
          0,
          (sum, item) =>
              sum + ((item['cantidad'] as num?)?.toInt() ?? 0),
        );

        final lowStock = materials.where((item) {
          final quantity = (item['cantidad'] as num?)?.toInt() ?? 0;
          final minimum =
              (item['stock_minimo'] as num?)?.toInt() ?? 0;

          return quantity <= minimum;
        }).length;

        return SafeArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _dashboardHeader(),
                const SizedBox(height: 25),

                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PANEL DE CONTROL',
                        style: TextStyle(
                          color: blue,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                          letterSpacing: 2,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Controla tus refacciones.',
                        style: TextStyle(
                          color: navy,
                          fontSize: 25,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Administra tus refacciones desde un solo lugar.',
                        style: TextStyle(color: Colors.blueGrey),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                if (snapshot.hasError)
                  const ErrorMessage()
                else if (snapshot.connectionState ==
                        ConnectionState.waiting &&
                    !snapshot.hasData)
                  const Center(child: CircularProgressIndicator())
                else ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            title: 'REFACCIONES',
                            value: '$total',
                            subtitle: 'Registrados',
                            icon: Icons.inventory_2_outlined,
                            color: blue,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatCard(
                            title: 'EXISTENCIAS',
                            value: '$totalQuantity',
                            subtitle: 'Piezas y unidades disponibles',
                            icon: Icons.check_circle_outline,
                            color: green,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: StatCard(
                      title: 'STOCK BAJO',
                      value: '$lowStock',
                      subtitle: 'Refacciones en nivel mínimo o inferior',
                      icon: Icons.warning_amber_rounded,
                      color: Colors.orange,
                    ),
                  ),
                ],

                const SizedBox(height: 25),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [blue, Color(0xFF164B91)],
                      ),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'GESTIÓN DE REFACCIONES',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 10,
                                  letterSpacing: 1,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Organiza tus refacciones',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 5),
                              Text(
                                'Inventario conectado a Supabase.',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.car_repair,
                          color: Colors.white,
                          size: 45,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Refacciones recientes',
                        style: TextStyle(
                          color: navy,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      TextButton(
                        onPressed: onOpenInventory,
                        child: const Text('Ver inventario'),
                      ),
                    ],
                  ),
                ),

                if (snapshot.hasData)
                  ...materials.take(4).map(
                        (item) => MaterialCard(
                          material: item,
                          showActions: false,
                        ),
                      ),

                if (snapshot.hasData && materials.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(25),
                    child: Center(
                      child: Text(
                        'Todavía no hay refacciones registradas.',
                      ),
                    ),
                  ),

                const SizedBox(height: 30),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  color: navy,
                  child: const Column(
                    children: [
                      Icon(
                        Icons.car_repair,
                        color: cyan,
                        size: 28,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'REFACCIONARIA DEL CENTRO',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Sistema de control de refacciones automotrices',
                        style: TextStyle(
                          color: Colors.white60,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ======================================================
// ENCABEZADO DEL DASHBOARD
// ======================================================

Widget _dashboardHeader() {
  return Container(
    padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [navy, Color(0xFF173C68)],
      ),
      borderRadius: BorderRadius.only(
        bottomLeft: Radius.circular(30),
        bottomRight: Radius.circular(30),
      ),
    ),
    child: const Row(
      children: [
        Icon(
          Icons.car_repair,
          color: cyan,
          size: 43,
        ),
        SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'REFACCIONARIA DEL CENTRO',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
              Text(
                'REFACCIONES AUTOMOTRICES',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 9,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),
        Icon(Icons.cloud_done_outlined, color: cyan),
      ],
    ),
  );
}

// ======================================================
// TARJETA DE ESTADÍSTICAS
// ======================================================

class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: navy.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 25),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              color: Colors.blueGrey,
              fontSize: 9,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              color: navy,
              fontSize: 27,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            subtitle,
            style: const TextStyle(
              color: Colors.blueGrey,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// INVENTARIO
// ======================================================

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  final TextEditingController searchController =
      TextEditingController();

  String selectedCategory = 'Todos';

  final categories = [
    'Todos',
    'Filtros',
    'Aceites y lubricantes',
    'Frenos',
    'Motor y afinación',
    'Suspensión y dirección',
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> filterMaterials(
    List<Map<String, dynamic>> materials,
  ) {
    return materials.where((material) {
      final search = searchController.text.toLowerCase();

      final name =
          (material['nombre'] ?? '').toString().toLowerCase();

      final code =
          (material['codigo'] ?? '').toString().toLowerCase();

      final category =
          (material['categoria'] ?? '').toString();

      final matchesSearch =
          name.contains(search) || code.contains(search);

      final matchesCategory = selectedCategory == 'Todos' ||
          category == selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'Inventario',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 18),
            child: Icon(Icons.cloud_done_outlined, color: cyan),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: blue,
        foregroundColor: Colors.white,
        onPressed: () => openMaterialForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Nueva refacción'),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: const BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(25),
                bottomRight: Radius.circular(25),
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'REFACCIONARIA DEL CENTRO',
                  style: TextStyle(
                    color: cyan,
                    fontSize: 10,
                    letterSpacing: 2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Administra tus refacciones',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Consulta y administra tus existencias.',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
            child: TextField(
              controller: searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Buscar refacción por nombre o código...',
                prefixIcon: const Icon(Icons.search, color: blue),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              children: categories.map((category) {
                final selected = selectedCategory == category;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: selected,
                    selectedColor: blue,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : navy,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                    onSelected: (_) {
                      setState(() {
                        selectedCategory = category;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: supabase
                  .from('materiales')
                  .stream(primaryKey: ['id'])
                  .order('id'),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const ErrorMessage();
                }

                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final materials =
                    filterMaterials(snapshot.data!);

                if (materials.isEmpty) {
                  return const Center(
                    child: Text(
                      'No se encontraron refacciones.',
                      style: TextStyle(color: Colors.blueGrey),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                  itemCount: materials.length,
                  itemBuilder: (context, index) {
                    return MaterialCard(
                      material: materials[index],
                      showActions: true,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// TARJETA DE MATERIAL
// ======================================================

class MaterialCard extends StatelessWidget {
  final Map<String, dynamic> material;
  final bool showActions;

  const MaterialCard({
    super.key,
    required this.material,
    required this.showActions,
  });

  @override
  Widget build(BuildContext context) {
    final quantity =
        (material['cantidad'] as num?)?.toInt() ?? 0;

    final minimum =
        (material['stock_minimo'] as num?)?.toInt() ?? 0;

    final lowStock = quantity <= minimum;

    final statusColor = lowStock ? Colors.orange : green;

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        boxShadow: [
          BoxShadow(
            color: navy.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F2FC),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.car_repair_outlined,
                  color: blue,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      material['nombre']?.toString() ?? '',
                      style: const TextStyle(
                        color: navy,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      material['descripcion']?.toString() ?? '',
                      style: const TextStyle(
                        color: Colors.blueGrey,
                        fontSize: 10,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Código: ${material['codigo'] ?? ''}',
                      style: const TextStyle(
                        color: blue,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$quantity',
                    style: const TextStyle(
                      color: navy,
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    material['unidad']?.toString() ?? '',
                    style: const TextStyle(
                      color: Colors.blueGrey,
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const Divider(height: 25),

          Row(
            children: [
              Icon(Icons.circle, color: statusColor, size: 9),
              const SizedBox(width: 6),
              Text(
                lowStock ? 'Existencias bajas' : 'Disponible',
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
              ),
              const Spacer(),
              Text(
                material['categoria']?.toString() ?? '',
                style: const TextStyle(
                  color: blue,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
              ),
            ],
          ),

          if (showActions) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: () =>
                      openMaterialForm(context, material: material),
                  icon: const Icon(Icons.edit_outlined, size: 17),
                  label: const Text('Editar'),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () =>
                      deleteMaterial(context, material),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                  ),
                  icon: const Icon(Icons.delete_outline, size: 17),
                  label: const Text('Eliminar'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ======================================================
// FORMULARIO DE REGISTRO Y EDICIÓN
// ======================================================

Future<void> openMaterialForm(
  BuildContext context, {
  Map<String, dynamic>? material,
}) async {
  final result = await showDialog<Map<String, dynamic>>(
    context: context,
    barrierDismissible: false,
    builder: (context) => MaterialFormDialog(
      material: material,
    ),
  );

  if (result == null) return;

  try {
    if (material == null) {
      await supabase.from('materiales').insert(result);
    } else {
      await supabase
          .from('materiales')
          .update(result)
          .eq('id', material['id']);
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: green,
          content: Text(
            material == null
                ? 'Refacción registrada correctamente.'
                : 'Refacción actualizada correctamente.',
          ),
        ),
      );
    }
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text('Error al guardar: $error'),
        ),
      );
    }
  }
}

// ======================================================
// FORMULARIO VISUAL
// ======================================================

class MaterialFormDialog extends StatefulWidget {
  final Map<String, dynamic>? material;

  const MaterialFormDialog({
    super.key,
    this.material,
  });

  @override
  State<MaterialFormDialog> createState() =>
      _MaterialFormDialogState();
}

class _MaterialFormDialogState extends State<MaterialFormDialog> {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController codigo;
  late final TextEditingController nombre;
  late final TextEditingController categoria;
  late final TextEditingController descripcion;
  late final TextEditingController unidad;
  late final TextEditingController cantidad;
  late final TextEditingController stockMinimo;
  late final TextEditingController ubicacion;

  @override
  void initState() {
    super.initState();

    final item = widget.material;

    codigo = TextEditingController(
      text: item?['codigo']?.toString() ?? '',
    );

    nombre = TextEditingController(
      text: item?['nombre']?.toString() ?? '',
    );

    categoria = TextEditingController(
      text: item?['categoria']?.toString() ?? '',
    );

    descripcion = TextEditingController(
      text: item?['descripcion']?.toString() ?? '',
    );

    unidad = TextEditingController(
      text: item?['unidad']?.toString() ?? 'Piezas',
    );

    cantidad = TextEditingController(
      text: item?['cantidad']?.toString() ?? '0',
    );

    stockMinimo = TextEditingController(
      text: item?['stock_minimo']?.toString() ?? '0',
    );

    ubicacion = TextEditingController(
      text: item?['ubicacion']?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    codigo.dispose();
    nombre.dispose();
    categoria.dispose();
    descripcion.dispose();
    unidad.dispose();
    cantidad.dispose();
    stockMinimo.dispose();
    ubicacion.dispose();
    super.dispose();
  }

  Widget input(
    String label,
    TextEditingController controller, {
    bool requiredField = false,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: const Color(0xFFF5F7FA),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        validator: (value) {
          if (requiredField && (value == null || value.trim().isEmpty)) {
            return 'Este campo es obligatorio';
          }

          if (keyboardType == TextInputType.number &&
              value != null &&
              int.tryParse(value) == null) {
            return 'Ingresa un número válido';
          }

          if (keyboardType == TextInputType.number &&
              value != null &&
              int.tryParse(value)! < 0) {
            return 'No se permiten cantidades negativas';
          }

          return null;
        },
      ),
    );
  }

  void save() {
    if (!formKey.currentState!.validate()) return;

    final data = <String, dynamic>{
      'codigo': codigo.text.trim(),
      'nombre': nombre.text.trim(),
      'categoria': categoria.text.trim(),
      'descripcion': descripcion.text.trim(),
      'unidad': unidad.text.trim(),
      'cantidad': int.parse(cantidad.text),
      'stock_minimo': int.parse(stockMinimo.text),
      'ubicacion': ubicacion.text.trim(),
    };

    Navigator.pop(context, data);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.all(16),
      title: Text(
        widget.material == null
            ? 'Registrar refacción'
            : 'Editar refacción',
        style: const TextStyle(
          color: navy,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                input('Código de refacción', codigo,
                    requiredField: true),
                input('Nombre de la refacción', nombre,
                    requiredField: true),
                input('Categoría', categoria,
                    requiredField: true),
                input('Descripción', descripcion, maxLines: 2),
                input('Presentación / unidad', unidad,
                    requiredField: true),
                input(
                  'Cantidad disponible',
                  cantidad,
                  requiredField: true,
                  keyboardType: TextInputType.number,
                ),
                input(
                  'Stock mínimo',
                  stockMinimo,
                  requiredField: true,
                  keyboardType: TextInputType.number,
                ),
                input('Ubicación', ubicacion),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton.icon(
          onPressed: save,
          style: FilledButton.styleFrom(
            backgroundColor: blue,
            foregroundColor: Colors.white,
          ),
          icon: const Icon(Icons.save),
          label: const Text('Guardar'),
        ),
      ],
    );
  }
}

// ======================================================
// ELIMINAR MATERIAL
// ======================================================

Future<void> deleteMaterial(
  BuildContext context,
  Map<String, dynamic> material,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Eliminar refacción'),
        content: Text(
          '¿Estás seguro de eliminar la refacción "${material['nombre']}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Eliminar'),
          ),
        ],
      );
    },
  );

  if (confirmed != true) return;

  try {
    await supabase
        .from('materiales')
        .delete()
        .eq('id', material['id']);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: green,
          content: Text('Refacción eliminada correctamente.'),
        ),
      );
    }
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text('Error al eliminar: $error'),
        ),
      );
    }
  }
}

// ======================================================
// MENSAJE DE ERROR
// ======================================================

class ErrorMessage extends StatelessWidget {
  const ErrorMessage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              color: Colors.red,
              size: 45,
            ),
            SizedBox(height: 12),
            Text(
              'No fue posible conectar con Supabase.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: navy,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Comprueba tu conexión y los permisos de la base de datos.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.blueGrey),
            ),
          ],
        ),
      ),
    );
  }
}