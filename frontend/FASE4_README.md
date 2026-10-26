# Fase 4 — Cocina vinculada al backend

Copia sobre `frontend/lib/` (con Fases 1–3).

## Archivos

### services/
- cocina_service.dart
- pedido_estados.dart (misma lógica que mesero/admin)

### components/
- pedido_card.dart (si aún no lo tienes con `actions`)

### pantallas/
- cocina_pedidos.dart  (home cocina)
- perfil_cocina.dart

## Flujo

1. Login con rol **cocina** → `nav_helper` abre `CocinaPedidos`
2. Cola: pedidos que no están entregados ni cancelados (`GET /api/pedidos/`)
3. Botón avanza estado: Preparando → En camino → Entregado
4. Pull-to-refresh para actualizar
5. Perfil + cerrar sesión

## Límite

Todos los archivos ≤ 200 líneas.

## Nota backend

Si `PUT /api/pedidos/:id/estado` solo acepta admin, cocina verá 403.
Ajustar middleware para roles `cocina` y `mesero` en la pasada final de arreglos.
