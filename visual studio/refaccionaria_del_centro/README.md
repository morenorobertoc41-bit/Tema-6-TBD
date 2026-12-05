# Refaccionaria del Centro

Aplicación Flutter para administrar el inventario de refacciones automotrices.

## Abrir el proyecto
1. Extrae este ZIP.
2. En Android Studio selecciona **Open** y abre la carpeta `refaccionaria_del_centro`.
3. Ejecuta `flutter pub get`.
4. Selecciona un emulador o dispositivo Android y ejecuta la aplicación.

## Funciones adaptadas
- Panel con total de refacciones, existencias y alertas de stock bajo.
- Búsqueda por nombre o código.
- Filtros por categorías automotrices.
- Alta, edición y eliminación de refacciones.
- Sincronización en tiempo real con Supabase.

## Compatibilidad con Supabase
Para no romper la base de datos existente, la aplicación conserva la tabla `materiales` y sus columnas: `id`, `codigo`, `nombre`, `categoria`, `descripcion`, `unidad`, `cantidad`, `stock_minimo` y `ubicacion`. En la aplicación estos registros se presentan como refacciones. Si tu base de datos usa otro esquema, habrá que ajustar las consultas.

La aplicación utiliza las credenciales Supabase que ya estaban incluidas en el código original. La clave configurada es una clave publicable/anon, no una clave `service_role`. Mantén las políticas RLS activas y configura permisos de lectura/escritura adecuados en Supabase.

## Nota de prueba
La adaptación del código y las referencias visuales se realizó sobre el proyecto recibido. No se pudo validar una conexión real con tu instancia ni ejecutar una compilación Android en este entorno. Antes de usarla en producción, prueba lectura, altas, edición y eliminación con tu proyecto Supabase.
