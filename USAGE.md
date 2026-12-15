# Guía de uso

## Pestañas

| Pestaña | Para qué | Módulos por defecto |
|---|---|---|
| Resumen | Estado general de un vistazo | Internet, Velocidad, Historial, Uso de datos |
| Red | Conexión y privacidad | Wi-Fi, Hotspot, Conexión (VPN/IP), Ubicación |
| Diagnóstico | Herramientas activas | Ping, Speed test |
| Dispositivos | Red local | Dispositivos conectados |
| Consumo | Tráfico y uso | Consumo, Procesos |
| Alertas | Historial | Registro de caídas |

Una pestaña sin módulos se oculta. Con **Editar diseño** se ven todas.

## Editar el dashboard

- **Editar diseño**: activa el modo edición. Las tarjetas se arrastran por la cabecera
  y se redimensionan desde la esquina inferior derecha. Un marco muestra dónde caerá la tarjeta.
- **⋮** en cada tarjeta: subir, bajar, 1 o 2 columnas, alto, configurar y ocultar.
  Subir y bajar sirven también sin ratón.
- **Agregar módulo**: catálogo filtrado por la pestaña activa, con buscador.
- Los cambios se guardan al momento. **Ajustes → Restaurar el diseño por defecto** lo deshace todo.

## Ping

- Botón **Agregar destino**: acepta `google.com`, `https://www.google.com/`,
  `Google - https://www.google.com`, IPv4 e IPv6. Si no es válido se explica por qué.
- Cada destino muestra latencia actual, mínimo, media, máximo, jitter, % perdido y gráfica
  de las últimas 60 mediciones. Lápiz y papelera editan y borran.
- Intervalo (2, 5, 10, 30 s) y espera (1, 2, 3, 5 s) por destino.
## Traceroute, DNS lookup y Port check
Escribe el destino y pulsa Ejecutar. Port check acepta `host:puerto`, `host puerto` o una URL
(`https` usa 443, `http` 80). Usan `traceroute`/`tracepath`, `getent` y `nc` (o `/dev/tcp` de bash).
Con `nc` no se distingue "rechazado" de "sin respuesta".

## Ping (errores)
- Rojo con motivo: *Timeout*, *Nombre no encontrado* (DNS), *Inalcanzable*, *ping falló*.
- La orden exacta se escribe en el registro de la shell (`PingService: env LC_ALL=C …`).

## Ver el registro de la shell
`journalctl --user -f | grep PingService` (o la salida de `dms run`).

## Roadmap
Estas peticiones **no están hechas** todavía y quedan como incrementos:
captura PCAP; escaneo de
vecinos IPv6; UDP/QUIC y puertos en escucha; alertas con umbral propio y cambio de IP;
mapa de red; speed test programado; exportación CSV/JSON de velocidad, latencia y consumo;
escaneo pasivo y adaptativo, caché de DNS inverso; `SystemProvider`; pestaña Ajustes dentro
del popout (hoy los ajustes siguen en la pantalla de ajustes de la shell).
