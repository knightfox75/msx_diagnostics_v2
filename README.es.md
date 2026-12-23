# MSX Diagnostics v2

Suite completa de diagnóstico de hardware para ordenadores **MSX, MSX2, MSX2+ y MSX turbo R**, escrita íntegramente en ensamblador Z80 como cartucho ROM de 32 KB (`$4000–$BFFF`).

Diseñada para la localización de averías, reparación, restauración y verificación de equipos MSX clásicos y sus periféricos, empleando pruebas no destructivas siempre que es posible.

---

## Características

### Página 1 — Pruebas de Vídeo y VDP
* **1. SCREEN 0:** Visualización completa del juego de caracteres ASCII en modo texto de 40×24 con cambio interactivo de color de frente/fondo y restauración de valores por defecto.
* **2. SCREEN 1:** Visualización completa del juego de caracteres en modo 32×24 con control interactivo de color de texto, fondo y borde.
* **3. SCREEN 2:** Muestra 4 pantallas de prueba comprimidas con ZX0 (patrones de líneas blanco/negro, barras de color e imagen de test) con ajuste del color de borde.
* **4. SCREEN 3:** Muestra 7 patrones de bloques en modo multicolor (64×48) con ajuste del color de borde.
* **5. SPRITES:** Dibuja 32 sprites simultáneos de 16×16 con movimiento y rebote en pantalla, control de pausa/reanudación y reinicio de posiciones.
* **6. MONITOR COLOR:** Patrones a pantalla completa para comprobar pureza y calibración del monitor (blanco, negro, rojo, verde, azul y ciclo automático de colores con velocidad ajustable).
* **7. MIXED MODE:** Comprueba el modo mixto hardware del VDP configurando directamente los registros `R#3` y `R#4`.

### Página 2 — Entrada, Audio y Casete (CMT)
* **1. KEYBOARD:** Escáner en tiempo real de las 88 teclas de la matriz MSX (detección de flancos `DOWN` y `UP`), selección automática de layout QWERTY/AZERTY mediante `$002C` de la BIOS, cambio de color y avisos sonoros por PSG.
* **2. JOYSTICK:** Probador interactivo para los puertos de joystick 1 y 2 (4 direcciones y 2 botones de disparo por puerto).
* **3. PSG:** Consola interactiva para el chip de sonido AY-3-8910 / YM2149 con selección independiente de frecuencia en los 3 canales (`OFF`, `300 Hz`, `500 Hz`, `1 kHz`), volumen por canal (`0–15`) y generador de ruido asignable con frecuencia ajustable.
* **4. AZIMUTH MONITOR:** Monitor en tiempo real de la señal de entrada de casete en el bit 7 de `R14` del PSG (`CAS IN`) con barra de nivel de 16 segmentos, contador de transiciones, polaridad de onda (`LOW`/`HIGH`), monitorización de audio en directo de 1 bit por altavoz y control manual del relé del motor (`REM`). *(Deshabilitado automáticamente en MSX turbo R por carecer de puerto CMT).*
* **5. TAPE TEST:** Diagnóstico guiado de grabación y lectura en cinta vía BIOS a `1200` o `2400 bps` (`TAPOON`/`TAPOUT` y `TAPION`/`TAPIOF`) usando una trama de 1024 bytes (cabecera `"MSXD"`, hash aleatorio de sesión de 16 bits + complemento y 4 patrones). Guía paso a paso (`REC` → `REWIND` con activación de `REM` → `READY TO VERIFY?` → `PLAY`), muestra resultado `PASSED`/`FAILED` con detalle del primer error y soporta abortado mediante `CTRL+STOP`. *(Deshabilitado automáticamente en MSX turbo R).*

### Página 3 — Sistema, Memoria y Almacenamiento en Disco
* **1. SYSTEM INFO:** Muestra el modelo de MSX detectado, distribución de teclado, RAM total (BCD), VRAM física detectada (con aviso si discrepa de la BIOS), modelo de VDP (`TMS9918A/28A/29A`, `V9938`, `V9958`) y frecuencia real de refresco medida (`50/60 Hz` con aviso de discrepancia respecto a la BIOS), mapa visual de slots/subslots/expansiones y bancos de RAM, y fecha/hora del RTC en tiempo real (MSX2 y posteriores).
* **2. RAM LAYOUT:** Desglose detallado de los 4 slots × 4 subslots indicando los KB detectados por página (`PAGE 0–3`) o el número de segmentos de 16 KB en Memory Mappers.
* **3. RAM TEST (No destructivo):** Escáner visual estilo DEFRAG de hasta 256 celdas para cualquier slot/subslot con RAM plana o Memory Mapper (hasta 4 MB / 256 segmentos). Incluye modo **Quick** (`$55`/`$AA`) y **Exhaustive** (respaldo de bloque, 4 patrones de bytes + patrón de direcciones `L XOR H` y restauración sin pérdida de datos), detección automática del segmento activo en Página 3 y registro circular de los últimos 4 errores.
* **4. VRAM TEST (No destructivo):** Escáner visual estilo DEFRAG con escalado dinámico (`64 B/celda` en TMS9918A de 16 KB; `256 B`, `512 B` o `1 KB/celda` en V9938/V9958 de 64/128/192 KB incluyendo VRAM extendida). Soporta modos **Quick** y **Exhaustive** no destructivos con registro de los últimos 4 errores.
* **5. FLOPPY TEST:** Explora `DRVTBL` (`$FB21`) para listar las unidades lógicas (`A:`–`H:`) suprimiendo el aviso de unidad fantasma de la Disk-ROM mediante `H.PROM`. Incluye 3 pruebas: sensor de cambio de disco (`DSKCHG`), prueba no destructiva de búsqueda y lectura multipista (`Track 0 → Mid → Out → 0`) y escritura + verificación + restauración sobre el último sector lógico con decodificación de errores MSX-DOS.
* **6. DISK TEST (Sector SCANDISK):** Escáner completo de superficie de disquete (hasta 1,44 MB / 2880 sectores) sobre cuadrícula DEFRAG alineada por pistas. Ofrece modo **Surface Read** (lectura rápida en lotes de 3 sectores con aislamiento 1 a 1 si hay fallo) y **Full R/W Verify** (respaldo → escritura de patrón → verificación → restauración sector a sector), mostrando `Track/Side`, sector en hexadecimal y descripción del error MSX-DOS.
* **7. REBOOT:** Reinicio limpio del sistema mediante `CHKRAM` (`$0000`).

---

## Controles

| Acción | Teclado | Joystick 1 |
| :--- | :--- | :--- |
| **Navegar** | Cursores | Cruceta |
| **Aceptar** | `SPACE` | Botón 1 |
| **Cancelar / Volver** | `ESC` | Botón 2 |
| **Acceso directo en menús** | `1`–`7`, `9`, `0` | — |

*(Algunas pruebas concretas definen combinaciones específicas de salida, como `SHIFT + ESC` en el Test de Teclado o `ARRIBA + Botón 1` en el Test de Joystick, para permitir probar todas las teclas y botones libremente).*

---

## Notas Técnicas y de Hardware

* **Control de velocidad de CPU:** Las pruebas con temporización crítica (detección de refresco/VRAM del VDP, muestreo en R14 del Azimuth Monitor y E/S de casete por BIOS) conmutan temporalmente los equipos Panasonic MSX2+ y MSX turbo R a **Z80 a 3,58 MHz** y restauran el estado Turbo/R800 previo al salir.
* **Pruebas de memoria no destructivas:** Tanto el test de RAM como el de VRAM preservan y restauran el contenido original de cada bloque (incluyendo la Página 3 activa, la pila y las áreas de trabajo de la Disk-ROM).
* **Nota sobre el cable de casete:** El Tape Test requiere una pletina MSX estándar o un adaptador activo de niveles; un cable pasivo directo entre salida de auriculares y entrada de micrófono no funciona de forma fiable por desajuste de nivel e impedancia.
* **Aviso sobre pruebas de escritura en disco:** Aunque `WRITE + VERIFY` (Floppy) y `FULL R/W VERIFY` (Disk Test) respaldan y restauran el sector original, **utiliza siempre un disquete de pruebas sin datos importantes**.

---

## Compilación desde el código fuente

El proyecto está escrito para **asMSX** (v1.2 o superior):

```bash
asmsx msxdiag.asm
```

Esto genera la imagen **ROM de 32 KB** (`msxdiag.rom`) lista para grabar en flashcart/EPROM o ejecutar en emuladores (openMSX, BlueMSX, WebMSX).

---

## Estructura del Proyecto

* `msxdiag.asm` — Punto de entrada principal, mapeo de slots, trampolín de arranque `H.STKE` e includes.
* `formats/f_rom.asm` — Directivas de formato para cartucho ROM de 32 KB (variables en Página 3 desde `$C000`).
* `prog/` — Módulos de diagnóstico, rutinas de sistema/memoria/VDP e interfaz compartida.
* `ngn/` — Librería **N'gine** para MSX ASM Z80 (texto, pantallas, sprites, PSG, teclado, descompresión ZX0).
* `data/` — Fondos y sprites comprimidos con ZX0, tablas de teclas y textos de la interfaz.

---

## Autor

* **Cesar Rincon ("NightFox")** : [nightfoxandco.com](https://nightfoxandco.com)
* **Página del proyecto** : [msx-diagnostics-v2.nightfoxandco.com](https://msx-diagnostics-v2.nightfoxandco.com)