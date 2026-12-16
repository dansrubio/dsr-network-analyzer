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

## Speed test programado y exportación
- Ajustes → "Speed test programado". Cada prueba gasta unos 15 MB (según el tamaño elegido);
  corre solo con la shell abierta y, tras reiniciar, respeta la hora de la última prueba guardada.
  Las que fallan no se guardan. Se conservan las últimas 200.
- El módulo Speed test muestra la gráfica, la tendencia y copia el historial como CSV o JSON.
- Ping y Consumo tienen "Copiar CSV". Todo va al portapapeles (como el registro de caídas);
  las velocidades del CSV van en Mbit/s y el consumo en bytes.

## Alertas
- Umbral de latencia por destino: en el formulario del Ping, botón "Alerta" (global, 50, 100,
  200 o 500 ms). Sin valor propio se usa el global de los ajustes.
- Ajustes: aviso de cambio de IP pública y límite de MB/s por programa (0 = desactivado).
  El cambio de IP necesita la búsqueda de IP pública activada; la alerta por programa usa `ss`
  (solo TCP y tus propios programas, como el módulo de procesos).
- La pestaña Alertas muestra el historial de todo lo avisado, incluidas caídas, VPN y dispositivos nuevos.

## Ping (errores)
- Rojo con motivo: *Timeout*, *Nombre no encontrado* (DNS), *Inalcanzable*, *ping falló*.
- La orden exacta se escribe en el registro de la shell (`PingService: env LC_ALL=C …`).

## Ver el registro de la shell
`journalctl --user -f | grep PingService` (o la salida de `dms run`).

## Dispositivos: IPv6 y nombres
Cada dispositivo muestra, junto a su IPv4, una dirección IPv6 (pulsa para copiarla) si el vecino
aparece en `ip -6 neigh`; solo se ven los que han hablado hace poco. Los nombres se resuelven con
`getent` y se guardan 10 minutos para no repetir la consulta en cada escaneo.

## Puertos y protocolos
Pestaña Alertas. Muestra cuántas conexiones hay por protocolo (el puerto 443 en UDP se cuenta como
QUIC) y los puertos en escucha de tus programas; los abiertos a toda la red salen en naranja.
Cuenta sockets, no bytes: Linux no da contadores UDP por programa sin root.

## Teclado y lectores de pantalla
Todo lo que se hace arrastrando tiene su equivalente en el menú ⋮ de cada módulo (subir, bajar,
1 o 2 columnas, alto, ocultar). Las IP de Dispositivos y las barras de Consumo se activan con
Intro o Espacio. Los botones y campos de texto usan los nombres de los widgets de Dux.

## Roadmap
Estas peticiones **no están hechas** todavía y quedan como incrementos:
captura PCAP; mapa de red;
escaneo pasivo; `SystemProvider`; exportación a archivo; pestaña Ajustes dentro
del popout (hoy los ajustes siguen en la pantalla de ajustes de la shell).
