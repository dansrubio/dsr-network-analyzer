# Formato de la configuración

El plugin guarda sus ajustes con `PluginService.savePluginData` (el archivo de ajustes
de la shell, bajo la clave del plugin). Solo se documentan las claves nuevas o cambiadas.

## `layout` (versión 2)

```json
{
  "version": 2,
  "tabs": {
    "summary":     [ { "id": "internet", "w": 1, "h": 0, "col": -1 } ],
    "network":     [],
    "diagnostics": [ { "id": "ping", "w": 2, "h": 0, "col": -1 } ],
    "devices":     [],
    "usage":       [],
    "alerts":      []
  }
}
```

| Campo | Valores | Significado |
|---|---|---|
| `version` | `2` | Cualquier otro valor (o ausente) dispara la migración desde v1 |
| `tabs.<clave>` | lista | Módulos de la pestaña, **en orden**. Una pestaña sin módulos se oculta salvo en modo edición |
| `id` | id del registro | Un módulo aparece como mucho una vez por pestaña, y solo en pestañas que acepten su categoría |
| `w` | `1` o `2` | Columnas que ocupa |
| `h` | `0`, `1` o `2` | `0` = alto del contenido; `1`/`2` = filas fijas de 180 px (la tarjeta desplaza su contenido) |
| `col` | `-1`, `0`, `1` | Columna fija para tarjetas de 1 columna; `-1` = donde quepa más arriba |

La colocación no se guarda: se calcula del orden, `w`, `h` y `col`. Por eso el layout
es válido a cualquier ancho.

**Saneado.** Al cargar se descartan ids desconocidos, duplicados o de otra categoría y
se corrigen valores fuera de rango, así que editar el archivo a mano no puede romper el popout.

**Categorías por pestaña** (`utils/ModuleRegistry.js`):

| Pestaña | Categorías |
|---|---|
| `summary` | todas |
| `network` | network, security |
| `diagnostics` | diagnostics |
| `devices` | devices |
| `usage` | usage |
| `alerts` | system, security |

## Migración desde v1

Si no hay `layout` válido, se construye con `LayoutModel.migrate`:

- Cada interruptor `showX` en `false` deja ese módulo fuera.
- `summaryOrder`, `networkOrder` y `activityOrder` se respetan; los módulos nuevos van al final.
- Ping y Speed test pasan a *Diagnóstico*; Dispositivos a *Dispositivos*; el registro de
  caídas a *Alertas*; Uso, Consumo y Procesos a *Consumo*.
- Las claves v1 no se borran: sirven de respaldo, y "Restaurar el diseño por defecto"
  (Ajustes) vuelve a generar el layout.
- El layout se guarda en cuanto el usuario cambia algo; hasta entonces se recalcula en cada carga.

`adaptiveScan` (booleano, `true`): alarga hasta 4 veces `scanInterval` mientras la lista no cambia.

## Speed test

`testEveryHours` (texto `"0"`, `"1"`, `"6"` o `"24"`; `"0"` = desactivado). El historial va en el
estado del plugin: `speedHistory`, hasta 200 `{ time, down, up, source }` (bytes/s;
`source` = `manual` o `scheduled`), la más reciente primero.

## Alertas

`alertIpChange` (bool, por defecto `true`) y `alertProcessMB` (número, MB/s, `0` = desactivado).
El estado va aparte, en el estado del plugin: `alertHistory` (hasta 100 `{ time, title, body }`)
y `lastIp`.

## `pingServers`

```json
[ { "name": "Google", "host": "www.google.com", "interval": 5, "timeout": 3 } ]
```

`interval` (segundos, 2/5/10/30), `timeout` (1/2/3/5) y `alertMs` (umbral de latencia propio, 0 = global) son opcionales; si faltan se usan
`pingInterval` y 2 s. `host` admite lo que acepta el formulario (host, IP, URL,
`Etiqueta - URL`); las entradas antiguas con URL se normalizan al cargar sin reescribirlas.
