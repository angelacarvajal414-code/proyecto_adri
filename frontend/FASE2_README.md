# Fase 2 — Cliente vinculado al backend

Copia estos archivos sobre `frontend/lib/` (junto a los de la Fase 1).

## services/ (nuevos o reemplazo)
- menu_cliente_service.dart
- mesa_cliente_service.dart
- pedido_cliente_service.dart
- adicional_service.dart
- resena_cliente_service.dart
- carrito_service.dart

## pantallas/
- menu.dart
- carrito.dart
- pedidos.dart
- adicionales.dart
- producto_detalle.dart
- producto_resenas.dart
- resena_editar.dart
- estado_pedido.dart
- perfilcliente.dart

## components/
- timeline_estado.dart  (estados: Preparando → En camino → Entregado)

Auth (login/registro) de la Fase 1 / repo se mantiene; ya usa ApiService.

## Flujo a probar

1. Login como **cliente** (no admin)
2. Menú → productos de `GET /api/menu/disponibles`
3. Detalle → adicionales (`GET /api/adicionales/`) → carrito
4. Carrito → elegir mesa libre → CONFIRMAR → `POST /api/pedidos/` con `mesa_id`
5. Mis pedidos → `GET /api/pedidos/mis-pedidos`
6. Estado → refresca `GET /api/pedidos/:id`
7. Reseñas → `GET/POST /api/resenas/...`
8. Perfil → `PUT /api/usuarios/:id`

## Correcciones de esta fase

- Adicionales: **sin mock** si falla la API (ErrorView)
- Reseñas: error visible + ID de producto con `id_producto`
- Carrito: payload con `mesa_id` + `menu_id` + adicionales
- Timeline alineado a estados reales del backend
- Todos los archivos ≤ 200 líneas

## Nota mesas

Si no hay mesas en estado **libre/disponible**, el carrito no deja confirmar.
Crea mesas en el backend o cambia el estado de alguna a libre.
