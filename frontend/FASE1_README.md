# Fase 1 — Admin vinculado al backend

## Cómo aplicar

Copia estos archivos sobre `frontend/lib/` de tu proyecto (reemplaza los existentes):

### services/
- api_service.dart
- session_service.dart
- pedido_estados.dart
- admin_service.dart          (NUEVO)
- menu_admin_service.dart     (NUEVO)
- producto_admin_service.dart (NUEVO)
- usuario_admin_service.dart  (NUEVO)
- pedido_admin_service.dart   (NUEVO)

### components/
- gestion_menu_item_card.dart (NUEVO)
- usuario_admin_tile.dart     (NUEVO)
- inventario_item_tile.dart   (NUEVO)
- empty_view / error_view / loading_view / screen_header
- admin_menu_tile / admin_stat_card / primary_button / mensaje_app
- producto_imagen.dart

### pantallas/
- panel_admin.dart
- gestion_menu.dart
- producto_editar.dart
- inventario_resumen.dart
- stock_actualizar.dart
- usuarios_admin.dart
- usuario_editar.dart
- pedidos_resumen.dart
- historial_ventas.dart

`mesas.dart` y `perfil_admin.dart` del repo se pueden dejar como están (ya usan API / sesión).

## Probar

1. Backend: `cd backend && npm run dev` → http://localhost:3000
2. Flutter web: `flutter run -d chrome` (usa localhost:3000)
3. Flutter Android emulador: usa 10.0.2.2:3000 automáticamente
4. Login admin:
   - correo: cesarwhi.ter220@gmail.com
   - contraseña: 152436aa
5. Debe abrir Panel Administrador

## Correcciones incluidas

- Errores de API visibles (ErrorView + reintentar), no listas vacías silenciosas
- Roles: `administrador` (también acepta `admin` y lo normaliza)
- Estados de pedido: Preparando → En camino → Entregado
- gestion_menu partido: pantalla ≤200 líneas + service + component
- Todos los archivos de esta fase ≤ 200 líneas

## Web (Chrome)

Si falla por CORS, el backend ya tiene `app.use(cors())`. Reinicia el backend.
Si usas IP distinta, en main.dart antes de runApp:

```dart
ApiService.overrideBaseUrl = 'http://localhost:3000';
```
