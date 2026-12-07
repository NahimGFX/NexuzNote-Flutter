# NexusNote Flutter

Aplicación Android Flutter para administrar productos, listas de compras y productos agregados a cada lista. El proyecto anterior era nativo Android y almacenaba la información en Room; esta versión migra el mismo flujo a Flutter y usa Supabase como servicio remoto para ajustarse a la rúbrica. No se guarda información de negocio sin conexión.

## Preparar Supabase

1. Crea un proyecto Supabase y activa Email/Password en Authentication.
2. En SQL Editor ejecuta `supabase/schema.sql`.
3. Inicia sesión y usa los emojis del catálogo para identificar los productos. No requiere Storage ni permisos de cámara/galería.
4. La configuración local está en `supabase.local.json`, excluido de Git. Inicia la app con:

```powershell
flutter pub get
flutter run --dart-define-from-file=supabase.local.json
```

La clave `sb_publishable` es apta para la app cliente. No uses una clave `sb_secret` o `service_role` en Flutter. La sesión se guarda con `flutter_secure_storage`.
## Modelo y rúbrica

- `products`: entidad maestra de productos compartidos.
- `shopping_lists`: entidad maestra de listas, propiedad del usuario autenticado.
- `shopping_list_items`: transacción que relaciona una lista con un producto, su cantidad y su estado de compra.
- `lib/features/auth`: registro, inicio de sesión y gestión de sesión.
- `lib/features/catalog`: consulta y filtros de productos/listas.
- `lib/features/lists`: listas, detalle, ViewModels y acciones de compra.
- `lib/features/products`: alta de productos e imágenes con su ViewModel.
- `lib/data`: `ApiService` con Dio, repositorio y traducción de errores.
- `lib/presentation`: archivos de exportación para imports existentes.
- `lib/domain`: modelos.
- `go_router` protege el inicio, las listas y los detalles con sesión autenticada.

La portada consulta las dos entidades maestras; el detalle consulta y registra transacciones reales. Los errores ofrecen reintento.
