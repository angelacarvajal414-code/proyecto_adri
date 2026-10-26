# Fase 3 — Mesero vinculado al backend

Copia sobre `frontend/lib/` (con Fase 1 y 2).

## Archivos

### services/
- mesero_service.dart
- pedido_estados.dart (si no lo tienes de Fase 1)

### components/
- mesa_tile.dart
- pedido_mesero_card.dart

### pantallas/
- mesas.dart          (home del mesero — sin mock)
- pedidos_mesero.dart (NUEVA — lista y avanza estados)
- perfil_mesero.dart

## Flujo mesero

1. Login con rol **mesero** → `nav_helper` abre `MesasScreen`
2. Ver mesas reales (`GET /api/mesas/`)
3. Tocar mesa → cambiar estado: Libre / Ocupada / Reservada (`PUT /api/mesas/:id`)
4. VER PEDIDOS → activos o todos
5. Avanzar estado: Preparando → En camino → Entregado (`PUT /api/pedidos/:id/estado`)

## Correcciones

- Eliminado mock de 8 mesas falsas
- Errores visibles con ErrorView
- Pantalla dedicada de pedidos para mesero
- Todos los archivos ≤ 200 líneas

## Nota

Si el backend restringe PUT de mesas/pedidos solo a admin, el mesero recibirá 403.
En ese caso hay que permitir rol `mesero` en el middleware del backend (arreglo final de las 4 fases).
