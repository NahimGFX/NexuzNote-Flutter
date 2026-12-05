# NexusNote Flutter

Aplicación Android Flutter para administrar productos, listas de compras y productos agregados a cada lista. El proyecto anterior era nativo Android y almacenaba la información en Room; esta versión migra el mismo flujo a Flutter y usa Supabase como servicio remoto para ajustarse a la rúbrica. No se guarda información de negocio sin conexión.

## Preparar Supabase

1. Crea un proyecto Supabase y activa Email/Password en Authentication.
2. Abre el SQL Editor y ejecuta `supabase/schema.sql`.
3. En la app registra una cuenta. Si está activada la confirmación por correo, confirma el email y luego inicia sesión.
4. Ejecuta Flutter con la URL del proyecto y la clave `anon` (publicable), nunca con la `service_role`:

```powershell
flutter pub get
flutter run --dart-define=SUPABASE_URL=https://TU-PROYECTO.supabase.co --dart-define=SUPABASE_ANON_KEY=TU-CLAVE-ANON
```

El token de sesión se guarda con `flutter_secure_storage`. No se deben subir claves privadas al repositorio. Las credenciales del proyecto remoto no estaban disponibles al crear esta app, por lo que deben configurarse antes de la demostración.

## Modelo y rúbrica

- `products`: entidad maestra de productos compartidos.
- `shopping_lists`: entidad maestra de listas, propiedad del usuario autenticado.
- `shopping_list_items`: transacción que relaciona una lista con un producto, su cantidad y su estado de compra.
- `lib/presentation`: pantallas y ViewModels `ChangeNotifier`.
- `lib/data`: `ApiService` con Dio y repositorio.
- `lib/domain`: modelos.
- `go_router` protege el inicio, las listas y los detalles con sesión autenticada.

La portada consulta las dos entidades maestras; el detalle consulta y registra transacciones reales. Los errores ofrecen reintento.
