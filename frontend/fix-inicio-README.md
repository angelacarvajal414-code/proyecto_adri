# Fix inicio.dart + app_theme

## Causa del error
`inicio.dart` usaba:
- `AppTheme.radiusCard`
- `AppColors.textMuted`
- `AppColors.textSecondary`

y el `app_theme.dart` de las fases no los definía.

## Cómo aplicar
Copia sobre `frontend/lib/`:
1. `theme/app_theme.dart`  (reemplazar)
2. `pantallas/inicio.dart`  (reemplazar)
3. `components/home_hero.dart`  (nuevo)
4. `components/home_destacados.dart`  (nuevo)

Si no tienes `menu_cliente_service.dart` (Fase 2), cópialo también o cambia las llamadas a tu `_cargarMenu` anterior.

Todos ≤ 200 líneas.
