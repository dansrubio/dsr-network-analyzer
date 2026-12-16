# Verificación manual en una shell real

Las pruebas automáticas usan widgets simulados (`tests/stubs`) y salidas de comandos grabadas.
**No** prueban DMS, tu red real ni los permisos de tu sistema. Esta lista cubre eso.
Marca cada punto con ✅ o ❌ y anota la salida si falla.

- Plugin: ______  Commit: ______  DMS/Dux: ______  Distro: ______  Fecha: ______
- Tiempo estimado: 45–60 min. Algunos puntos necesitan otro dispositivo en la red o desconectar el Wi-Fi.

## 0. Antes de empezar
- [ ] `tests/run.sh` pasa en tu máquina (confirma que Qt y los stubs funcionan).
- [ ] DMS/Dux es **2.1.2 o superior**. Los botones usan `DButton.variant`, que no existe en 2.0.x
      y 2.1.0 aunque `plugin.json` diga `>=2.0.0`. Anota el resultado: ______
- [ ] Binarios: `command -v arp-scan curl ping ip ss getent` (los cuatro últimos son obligatorios;
      `traceroute`/`tracepath` y `nc` son opcionales).
- [ ] Copia o enlaza el plugin en `~/.config/DankMaterialShell/plugins/dsr-network-analyzer`,
      actívalo en Ajustes → Plugins y añade el widget a la barra. Reinicia la shell.
- [ ] Mira el registro de la shell (`journalctl --user -f` o el terminal donde corre) durante todo
      el proceso. Cualquier `TypeError`, `ReferenceError` o `is not a type` es un fallo.

## 1. Barra y popout
- [ ] El widget aparece en la barra con velocidad ↓/↑ y, si lo activas, el ping.
- [ ] Los tres estilos de barra (dos líneas, una línea, solo icono) se ven bien en barra horizontal
      **y vertical**.
- [ ] Al pulsar se abre el popout (580 px) con las pestañas Resumen, Red, Diagnóstico,
      Dispositivos, Uso y Alertas, cada una con su icono.
- [ ] Cambiar de pestaña no parpadea ni deja módulos vacíos.
- [ ] Con **dos barras** (varios monitores) el widget funciona en ambas y no hay avisos duplicados
      de latencia, IP o procesos (`claim`). Anota si se duplican caídas, dispositivos nuevos o límite
      de datos: es un caso conocido.
- [ ] Tema claro y oscuro: texto legible, sin colores fijos ilegibles.

## 2. Ping (lo que estaba roto)
Pestaña Diagnóstico → módulo Ping.
- [ ] Los 4 destinos por defecto (1.1.1.1, 8.8.8.8, google.com, cloudflare.com) pasan de
      "pendiente" a "en línea" en menos de un intervalo, con ms visibles.
- [ ] Añade cada una de estas entradas y comprueba que se aceptan y se ponen en línea:
  - [ ] `google.com`
  - [ ] `https://www.google.com`
  - [ ] `Google - https://www.google.com`
  - [ ] `8.8.8.8`
  - [ ] `2606:4700:4700::1111` (necesita IPv6; si no hay, debe decir un error claro, no quedarse en pendiente)
- [ ] Entrada inválida (`@@`, vacío, `a b c`): el formulario explica el motivo y no guarda.
- [ ] Un host inexistente (`no-existe.invalid`) muestra "DNS", no un simple "sin respuesta".
- [ ] Cambia intervalo, timeout y umbral de alerta de un destino: solo ese destino reinicia
      su temporizador; los demás siguen sin saltos.
- [ ] Edita y borra un destino. Cierra sesión o reinicia la shell: la lista se conserva.
- [ ] Desconecta la red unos 30 s: todos pasan a fuera de línea, con motivo; al volver, vuelven a
      "en línea" solos.
- [ ] El tiempo del ping coincide (±10 ms) con `ping -c 5 <host>` en un terminal.
- [ ] "Copiar CSV" deja datos pegables en una hoja de cálculo (`wl-paste`).

## 3. Diagnóstico
- [ ] **Traceroute** a `1.1.1.1`: salen saltos con ms (con `traceroute` y, si no está, con `tracepath`).
      Sin ninguno de los dos, mensaje claro. Anota cuál usó: ______
- [ ] **DNS lookup** de `google.com`: direcciones IPv4 e IPv6. De uno inexistente: error claro.
- [ ] **Port check** `example.com:443` → abierto; `example.com:81` → cerrado/tiempo agotado.
      (Con `nc` no distingue "rechazado" de "sin respuesta": esperado.)
- [ ] **Speed test** manual: completa, muestra ↓/↑, guarda una entrada en el historial.
      Con el botón pulsado no se puede lanzar otra prueba.
- [ ] Cancela la red a mitad: la prueba falla con mensaje y **no** se guarda en el historial.

## 4. Speed test programado y exportación
- [ ] Ajustes → "Speed test programado" → Cada hora. En ≤ 1 min debería lanzarse una prueba si no hay
      ninguna reciente; no más de una por periodo.
- [ ] Reinicia la shell: no lanza otra inmediatamente si la última fue reciente.
- [ ] Con dos barras solo corre una prueba (`claim`).
- [ ] La gráfica y la tendencia aparecen a partir de la 2.ª prueba.
- [ ] CSV y JSON del historial al portapapeles: se pegan bien, velocidades en Mbit/s.
- [ ] Vuelve a "Desactivado" cuando termines (cada prueba gasta datos).

## 5. Dispositivos
Necesita `arp-scan` con permisos: `sudo setcap cap_net_raw+ep $(command -v arp-scan)`.
- [ ] Sin permisos: aviso con el comando de arreglo y lista parcial por la tabla de vecinos.
- [ ] Con permisos: aparecen todos los dispositivos con IP, marca y nombre.
- [ ] Un dispositivo con IPv6 muestra su dirección junto a la IPv4 y se copia al pulsarla (o con Tab + Intro).
- [ ] Etiqueta un dispositivo: se conserva tras reiniciar. Cambia su IP (DHCP) y sigue con su etiqueta.
- [ ] Conecta un móvil nuevo: llega **una** notificación de dispositivo nuevo.
- [ ] Ping y traceroute desde el menú del dispositivo funcionan.
- [ ] Wake-on-LAN despierta un equipo apagado con WoL activo (o muestra un error claro).
- [ ] Con la lista sin cambios, el intervalo de escaneo se alarga (observa el uso de CPU o los
      procesos `arp-scan`: cada 30 s → cada 60/90/120 s) y vuelve a 30 s al cambiar algo.
- [ ] Con "Escanear menos si no hay cambios" desactivado, el ritmo no cambia.

## 6. Uso, procesos y puertos
- [ ] Consumo de hoy y del periodo coincide aproximadamente con `vnstat` o el contador del router.
- [ ] Límite mensual: baja el límite por debajo del consumo y comprueba el aviso (una sola vez).
- [ ] Barras Días/Meses: seleccionar una con ratón y con teclado muestra sus valores. "Copiar CSV" funciona.
- [ ] Top procesos: con una descarga grande (p. ej. `curl -o /dev/null <url grande>`) aparece `curl`
      con ↓ coherente. Solo ve tus procesos y solo TCP (esperado).
- [ ] Pestaña Alertas → Puertos y protocolos: abre `python3 -m http.server 8000` y aparece el puerto
      8000 como "Toda la red"; `python3 -m http.server --bind 127.0.0.1 8001` sale como
      "Solo este equipo". Abre un vídeo de YouTube en Chrome/Firefox y comprueba que aparece QUIC.

## 7. Alertas
- [ ] Latencia: pon el umbral de un destino muy bajo (p. ej. 1 ms) → llega un aviso y queda en el
      historial; con el umbral global en 0 y el del destino en 0 no hay aviso.
- [ ] Caída de Internet y recuperación: un aviso al caer y otro al volver; aparecen en "Registro de caídas".
- [ ] VPN desconectada (si usas VPN) e interfaz desconectada.
- [ ] Cambio de IP pública (cambia de VPN o de red): un solo aviso.
- [ ] Programa con mucho ancho de banda sobre el límite configurado: un aviso.
- [ ] "Cómo avisar" = notificación de escritorio y = toast: ambos funcionan.
- [ ] Historial de alertas: orden, "Borrar historial" y que persiste al reiniciar.

## 8. Diseño modular
- [ ] "Editar diseño": aparecen asas de arrastre, esquina de tamaño y menú ⋮.
- [ ] Arrastra un módulo a otra posición y a otra columna; el resto se recoloca sin solaparse.
- [ ] Redimensiona con la esquina (1/2 columnas, alto). Lo mismo desde el menú ⋮.
- [ ] Ocultar un módulo; volver a añadirlo desde "Añadir módulo" (búsqueda y categorías).
- [ ] Cierra y reabre el popout, y reinicia la shell: el diseño se conserva.
- [ ] La rueda del ratón desplaza el popout también cuando el puntero está sobre un módulo con scroll.
- [ ] "Restaurar diseño" en Ajustes vuelve al diseño por defecto (y trae los módulos nuevos).
- [ ] **Migración**: con una configuración de la 1.4.x (interruptores `show*` y órdenes), el primer
      arranque conserva lo que tenías oculto y su orden. Haz una copia de
      `~/.config/DankMaterialShell/` antes de probarlo.

## 9. Accesibilidad
- [ ] Con solo teclado: Tab llega a los botones, campos, IP copiables y barras; Intro/Espacio los activa.
- [ ] Todo lo de arrastrar tiene su equivalente en el menú ⋮ (subir, bajar, columnas, alto, ocultar).
- [ ] Con Orca (o el lector de tu entorno): pestañas, botones, destinos de ping ("Google: en línea, 12 ms")
      y errores se leen con sentido.
- [ ] Escala de fuente y tema de alto contraste de la shell: nada se corta ni se solapa.

## 10. Ajustes y casos límite
- [ ] Todos los ajustes se guardan y se aplican sin reiniciar (idioma incluido: es/en/auto).
- [ ] Sin Internet desde el arranque: no hay bucles de errores en el registro ni uso alto de CPU.
- [ ] Sin `arp-scan`, sin `ss` o sin `curl`: cada módulo afectado dice qué falta y los demás siguen.
- [ ] Reposo prolongado (suspender y reanudar): las mediciones se recuperan sin saltos absurdos.
- [ ] Rendimiento: con el popout **cerrado**, `top` no muestra al plugin por encima del ~1 % de CPU.
      Con el popout abierto en Dispositivos, tampoco un consumo sostenido alto.
- [ ] Desactiva y reactiva el plugin: no deja procesos huérfanos (`pgrep -a 'arp-scan|ping|ss'`).

## Cómo informar de un fallo
Abre un *issue* con la plantilla "Bug report" e incluye: punto de esta lista, versión de DMS, distro,
la salida del comando manual equivalente (`ping`, `arp-scan`, `ss`…) y las líneas del registro de la shell.
