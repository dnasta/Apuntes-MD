# ApuntesMD

**ApuntesMD es un widget de escritorio para macOS** que muestra una nota en Markdown por cada instancia colocada en el escritorio. Al hacer clic en el widget se abre un editor Markdown para esa nota; al cerrar el editor, la aplicación se cierra por completo. Permite tener varias notas y varios widgets, cada uno con su propia nota, con guardado instantáneo y sin cuentas ni servicios en la nube.

**Versión:** 1.0.12

## Funcionalidades principales

- **Widget de escritorio nativo (WidgetKit)** en tamaños pequeño, mediano, grande, **extragrande horizontal** (texto en tres columnas) y **extragrande vertical** (macOS 27+), con fondo blanco, texto oscuro, ajuste de línea automático y comienzo siempre visible.
- **Una nota por widget**, con asignación automática de una nota distinta a cada instancia nueva.
- **Clic en el widget → editor de la nota** directamente; cerrar el editor cierra la app (no queda en segundo plano).
- **Editor Markdown** con lengüetas para todas las notas, título editable y vista previa desplazable.
- **Saltos de línea respetados**: un Enter simple crea un salto de línea visible dentro del párrafo y una línea en blanco separa bloques con una separación visible equivalente a una línea vacía, tanto en la vista previa como en el widget.
- **Listas de tareas**: `- [ ]` se muestra como casilla vacía ☐ y `- [x]` como casilla marcada ☑ en la vista previa y en el widget.
- **Cinta de estilos y colores para la selección**: negrita, cursiva, tachado, código, colores predefinidos, campo hexadecimal y selector visual con círculo RGB; aplica el colorizador extendido `<!--color:#e11-->…<!--/color-->`. El código en línea se muestra en gris, igual que los bloques de código.
- **Iconos libres incluidos en color**: ventana modal con 2.079 iconos de Bootstrap Icons (licencia MIT) con buscador, todos mostrados en color (degradados vivos) y un botón para alternar la vista entre color y blanco y negro; opción de agregar un icono desde el disco. Se insertan en la posición del cursor como `<!--icon:nombre-->` (color) o `<!--icon-mono:nombre-->` (blanco y negro).
- **Gráficos e imágenes**: botón para elegir un archivo de imagen del disco e insertarlo en la nota como `<!--grafico:archivo-->`. La vista previa y el widget renderizan iconos y gráficos.
- **Pegado inteligente**: convierte automáticamente a Markdown el texto con formato copiado de Word, Pages, navegadores u otras apps (HTML/RTF).
- **Exportación a `.md` en dos variantes**: Markdown clásico (quita todas las marcas extendidas) o Markdown extendido (las conserva).
- **Guardado instantáneo** en cada cambio y actualización de los widgets.
- **Manual de usuario integrado** en la app (Ayuda → Manual de usuario, botón **?**) y en este repositorio.
- **Todo local**: sin cuentas, sin telemetría y sin sincronización con la nube.
- **Código abierto** bajo licencia GNU GPL v3.0.

## Requerimientos

- **macOS 26 o superior** (desarrollado y probado en macOS 27).
- **Mac con Apple Silicon (arm64)**.
- Para **usar la app ya compilada**: descargar `ApuntesMD-1.0.12.dmg` desde [Releases](https://github.com/dnasta/Apuntes-MD/releases/tag/v1.0.12) y arrastrar `ApuntesMD.app` a Aplicaciones (la app tiene firma ad-hoc y no está notarizada; la primera vez se abre con clic derecho → Abrir).
- Para **compilar desde el código fuente**: Xcode con SDK de macOS 26 o superior (probado con Xcode 27.3) y XcodeGen (probado con 2.49.1), más permisos de escritura en el proyecto y en `/Applications`.

---

# ApuntesMD — Manual del usuario

## Índice

1. [Qué es ApuntesMD](#1-qué-es-apuntesmd)
2. [Conceptos clave](#2-conceptos-clave)
3. [Instalación y primera puesta en marcha](#3-instalación-y-primera-puesta-en-marcha)
4. [Agregar widgets al escritorio](#4-agregar-widgets-al-escritorio)
5. [Usar los widgets](#5-usar-los-widgets)
6. [Asignar notas a los widgets](#6-asignar-notas-a-los-widgets)
7. [El editor de notas](#7-el-editor-de-notas)
8. [Lengüetas y gestión de notas](#8-lengüetas-y-gestión-de-notas)
9. [Escribir en Markdown](#9-escribir-en-markdown)
10. [Pegar texto con formato desde otras apps](#10-pegar-texto-con-formato-desde-otras-apps)
11. [Vista previa](#11-vista-previa)
12. [Exportar una nota a `.md`](#12-exportar-una-nota-a-md)
13. [Guardado, ubicación de los datos y copias de seguridad](#13-guardado-ubicación-de-los-datos-y-copias-de-seguridad)
14. [Atajos de teclado y gestos](#14-atajos-de-teclado-y-gestos)
15. [Apariencia, icono y tamaños del widget](#15-apariencia-icono-y-tamaños-del-widget)
16. [Actualización en vivo de los widgets](#16-actualización-en-vivo-de-los-widgets)
17. [Solución de problemas](#17-solución-de-problemas)
18. [Preguntas frecuentes](#18-preguntas-frecuentes)
19. [Privacidad](#19-privacidad)
20. [Límites conocidos](#20-límites-conocidos)
21. [Para usuarios avanzados: archivos, compilación y estructura](#21-para-usuarios-avanzados-archivos-compilación-y-estructura)
22. [Glosario](#22-glosario)
23. [Licencia](#23-licencia)

---

## 1. Qué es ApuntesMD

**ApuntesMD** es una aplicación para macOS formada por dos piezas que trabajan juntas:

- Un **widget de escritorio** hecho con **WidgetKit**, que muestra una nota en Markdown por cada instancia colocada en el escritorio.
- Una **app editora** que se abre al hacer clic en un widget (o al abrir la aplicación directamente) y permite escribir, editar, previsualizar, organizar y exportar las notas.

La idea principal es tener tus notas Markdown siempre a la vista en el escritorio, con un aspecto limpio y blanco, y poder editarlas con un solo clic.

### Características principales

- Widget nativo de macOS (WidgetKit) en tamaños pequeño, mediano, grande, extragrande vertical y extragrande horizontal (el horizontal reparte el texto en tres columnas).
- Cada instancia del widget muestra **una sola nota**.
- Al agregar un widget nuevo, ApuntesMD le asigna automáticamente una nota para que muestre contenido de inmediato.
- Clic en el widget → se abre el editor directamente en esa nota.
- Editor Markdown con lengüetas para todas las notas.
- Pegado inteligente: texto copiado de Word, Pages, navegadores u otras apps (HTML/RTF) se convierte automáticamente a Markdown.
- Vista previa del Markdown renderizado.
- Exportación de la nota actual a un archivo `.md`.
- Guardado instantáneo en cada cambio.
- Al cerrar la ventana del editor, la aplicación se cierra por completo (como ⌘Q): no queda en segundo plano.
- Todo es local: no requiere cuenta, no usa la nube ni envía datos a ningún servidor.

### Cómo está compuesto

| Pieza | Rol |
|---|---|
| **WidgetKit widget** (`ApuntesMDWidget`) | Dibuja la nota en el escritorio. No se edita allí: WidgetKit no permite entrada de texto libre. |
| **App editora** (`ApuntesMD.app`) | Se abre al hacer clic en un widget o al lanzar la app. Contiene el editor, las lengüetas, la vista previa y la exportación. |
| **Archivo de notas compartido** | Un JSON local que leen y escriben tanto la app como la extensión del widget. |

> **Importante:** el widget no es una ventana editable. Los widgets de WidgetKit solo permiten botones o interruptores mediante App Intents; por eso la edición ocurre en la ventana del editor, que se abre con un clic sobre el widget y se cierra por completo al terminar.

---

## 2. Conceptos clave

### Nota

Una nota tiene:

- **Título:** se edita en el campo superior del editor y se muestra en la cabecera del widget.
- **Contenido:** texto en Markdown.
- **Identificador interno (UUID):** lo usa la app para vincular widgets y enlaces.
- **Fecha de modificación:** se actualiza con cada cambio; se usa para ordenar notas y para la asignación automática de widgets.

### Widget / instancia

Una **instancia** es cada copia del widget que colocás en el escritorio. Podés tener varias instancias del mismo widget ApuntesMD, cada una mostrando una nota distinta.

- El widget **no** tiene solapas.
- Las solapas están en el **editor**.
- Cada instancia del widget está vinculada a una nota concreta.

### Lengüetas

Barra horizontal dentro de la ventana del editor que muestra **todas las notas creadas**. Permite cambiar de nota con un clic.

### Editor

Ventana blanca y oscura en texto, sin barra de título visible (solo los botones rojo, amarillo y verde), redimensionable, que contiene:

- Título de la nota.
- Lengüetas de todas las notas.
- Área de edición Markdown o vista previa.
- Pie con estado de guardado, estadísticas, exportación y cambio de modo.

---

## 3. Instalación y primera puesta en marcha

### 3.1 Requisitos

#### Para usar la app y el widget (instalación ya hecha)

| Requisito | Detalle |
|---|---|
| **Sistema operativo** | macOS **26.0 o superior** (`LSMinimumSystemVersion` de la app y de la extensión es 26.0). Probado en macOS 27.3. |
| **Arquitectura** | Mac con Apple Silicon (arm64). El proyecto se compila y probó en arm64; no se probó en Mac Intel. |
| **App instalada** | `/Applications/ApuntesMD.app`. |
| **WidgetKit** | La extensión del widget requiere macOS 26+ y que la app esté en `/Applications` y se haya abierto al menos una vez para registrarse en la galería de widgets. |
| **Permisos** | Usuario con permiso de escritura en `/Applications` (administrador) para instalar o actualizar. |
| **Espacio en disco** | Aproximadamente **3 MB** para la app instalada. |
| **Otros** | No requiere cuenta, conexión a Internet, iCloud, Python, Homebrew ni dependencias externas para funcionar. |

#### Para compilar e instalar desde el código fuente

| Requisito | Detalle |
|---|---|
| **Sistema operativo** | macOS **26.0 o superior** (probado en macOS 27.3). |
| **Xcode** | Xcode con el SDK de macOS 26 o superior, con `xcodebuild` disponible. Probado con **Xcode 27.3** (Swift 6.4.4). Si `xcodebuild` no funciona, abrí Xcode una vez y aceptá los componentes/licencia. |
| **XcodeGen** | Necesario para generar `ApuntesMD.xcodeproj` desde `project.yml`. Probado con **XcodeGen 2.49.1**. Se instala con Homebrew: `brew install xcodegen`. |
| **Terminal** | `/bin/bash` (los scripts usan `#!/bin/bash`). |
| **Permisos** | Escritura en la carpeta del proyecto (para `ApuntesMD.xcodeproj` y `build/`) y en `/Applications` para `install.sh`. |
| **Espacio en disco** | Además de los ~3 MB de la app, Xcode/XcodeGen generan archivos temporales e intermedios de compilación (decenas o cientos de MB según Xcode y la caché). |
| **Firma** | Firma ad-hoc local (`CODE_SIGN_IDENTITY: "-"`). No requiere cuenta de desarrollador de Apple ni certificado; la app no está notarizada. |
| **Red** | Solo se necesita conexión si falta instalar Homebrew/XcodeGen; la app en sí no usa red. |

#### Para migrar notas de la versión anterior (opcional)

- No borres las notas viejas antes de abrir ApuntesMD por primera vez.
- Si existían notas de «Notas de escritorio», ApuntesMD las busca automáticamente en:
  - `~/Library/Containers/com.dnasta.notasdeescritorio.widget/Data/Library/Application Support/NotasDeEscritorio/notes.json`
  - `~/Library/Application Support/NotasDeEscritorio/notes.json`
- No hace falta tener la app anterior instalada; solo sus datos.

#### Resumen rápido

```bash
# Requisitos mínimos para compilar e instalar
macOS 26+ · Apple Silicon (arm64) · Xcode 27.3 (o SDK macOS 26+) · XcodeGen · permisos de escritura en el proyecto y en /Applications
```

### 3.2 Instalar desde el DMG (sin compilar)

1. Descargá el instalador desde la página de releases:
   **https://github.com/dnasta/Apuntes-MD/releases/tag/v1.0.12** → archivo **`ApuntesMD-1.0.12.dmg`**.
2. Hacé doble clic en `ApuntesMD-1.0.12.dmg` para montarlo. Se abre una ventana con:
   - **`ApuntesMD.app`** (la aplicación).
   - Un acceso directo a **`/Applications`**.
   - **`MANUAL_DE_USUARIO.md`** (este manual), **`LICENSE`** y **`BootstrapIcons-LICENSE.txt`** (licencia MIT de los iconos).
3. Arrastrá **`ApuntesMD.app`** al acceso directo **Aplicaciones**.
4. Expulsá el DMG.
5. Abrí **Aplicaciones** y hacé **clic derecho sobre ApuntesMD → Abrir → Abrir**. La app está firmada localmente (ad-hoc) y no está notarizada por Apple, así que la primera vez macOS pide confirmación.
6. Abrí la app una vez y cerrá el editor con el botón rojo (la app se cierra por completo, pero deja registrado el widget).

### 3.3 Desbloquear la app y el widget si macOS no los deja usar

**Si al abrir la app aparece «No se puede abrir porque proviene de un desarrollador no identificado»:**

- Probá primero **clic derecho sobre la app → Abrir → Abrir**.
- Si no aparece la opción **Abrir**, andá a **Configuración del Sistema → Privacidad y seguridad**, bajá hasta la sección de seguridad y tocá **Abrir de todos modos**.
- O por Terminal quitá la cuarentena de macOS:

```bash
sudo xattr -dr com.apple.quarantine "/Applications/ApuntesMD.app"
open "/Applications/ApuntesMD.app"
```

**Si el widget no aparece en la galería o no se puede agregar:**

1. Asegurate de que la app esté en `/Applications/ApuntesMD.app` y que la hayas abierto al menos una vez.
2. Si venís de otra Mac, desbloqueá primero la app como se indicó arriba y volvé a abrirla.
3. Registrá la extensión del widget manualmente si hace falta:

```bash
pluginkit -a "/Applications/ApuntesMD.app/Contents/PlugIns/ApuntesMDWidget.appex"
pluginkit -m -p com.apple.widgetkit-extension | grep -i apuntesmd
```

4. Cerrá y volvé a abrir la galería de widgets: **clic derecho en el escritorio → Editar widgets → buscar ApuntesMD**.
5. Si el widget ya estaba en el escritorio y quedó bloqueado, en blanco o sin responder, quitalo (clic derecho → Quitar widget) y volvé a agregarlo.
6. Si el widget no se ve o se ve oscuro, revisá **Configuración del Sistema → Escritorio y Dock → Widgets → Atenuar widgets en el escritorio: Nunca** y **Apariencia → Estilo de íconos y widgets: Predeterminado**.

> **Requisitos:** macOS 26 o superior en Mac con Apple Silicon (arm64). La app no está notarizada; el aviso de Gatekeeper es esperable y se resuelve una sola vez con los pasos anteriores.

### 3.4 Instalación rápida (ya realizada en este Mac)

La aplicación ya está instalada en:

```
/Applications/ApuntesMD.app
```

La extensión del widget está registrada en el sistema como:

```
com.dnasta.apuntesmd.widget
```

### 3.5 Instalar o reinstalar desde el código fuente

Abrí Terminal y ejecutá:

```bash
cd "/Volumes/Externo 1TB/Google Drive/dnasta/DSD/proyectos productos/widgets/ApuntesMD"
./scripts/install.sh
```

`install.sh` hace lo siguiente:

1. Genera el proyecto `ApuntesMD.xcodeproj` con XcodeGen.
2. Compila la app y la extensión del widget.
3. Copia la app a `/Applications/ApuntesMD.app`.
4. Verifica la firma.
5. Registra la app en LaunchServices y la extensión del widget en `pluginkit`.
6. Si existía la versión anterior (`Notas de escritorio.app`), la quita y desregistra su extensión.

Otros scripts útiles:

```bash
./scripts/build.sh   # solo compila y deja la app en build/ApuntesMD.app
./scripts/run.sh     # abre /Applications/ApuntesMD.app (si no está, la instala)
./scripts/make_dmg.sh # genera el instalador build/ApuntesMD-1.0.12.dmg
```

### 3.6 Primera apertura

Al abrir la app por primera vez (o si no hay notas), se crea automáticamente una nota de bienvenida con una guía breve.

- Podés editar esa nota o eliminarla.
- La nota de bienvenida se guarda igual que cualquier otra.

### 3.7 Primera vez que agregás el widget

1. Abrí la app una vez y cerrala. Esto asegura que la extensión del widget quede registrada.
2. Hacé clic derecho en el escritorio → **Editar widgets**.
3. Buscá **ApuntesMD** en la lista o en el buscador de widgets.
4. Arrastrá un widget al escritorio.

Ver el detalle en la sección [4. Agregar widgets al escritorio](#4-agregar-widgets-al-escritorio).

### 3.8 Si venís de la versión anterior («Notas de escritorio»)

- Las notas se migran automáticamente la primera vez que se abre el editor de ApuntesMD.
- La app anterior se elimina de `/Applications`.
- Los widgets viejos colocados en el escritorio dejan de funcionar: quitalos y volvé a agregar **ApuntesMD** desde la galería.

---

## 4. Agregar widgets al escritorio

### 4.1 Abrir la galería de widgets

Podés hacerlo de cualquiera de estas formas:

- **Clic derecho en un espacio vacío del escritorio** → **Editar widgets**.
- Hacer clic en el escritorio y luego abrir la galería de widgets desde el menú contextual del escritorio.
- En macOS 27, también podés abrir la galería desde el área de widgets/notificaciones si la tenés habilitada.

### 4.2 Buscar ApuntesMD

En la galería:

1. Escribí **ApuntesMD** en el buscador de widgets, o buscá la sección **ApuntesMD** en la barra lateral.
2. Aparecen las vistas previas en los tamaños disponibles: **pequeño**, **mediano**, **grande**, **extragrande horizontal** y **extragrande vertical** (este último en macOS 27+).
3. Arrastrá el tamaño que quieras al escritorio y soltalo.

### 4.3 Tamaños disponibles

| Tamaño | Uso recomendado |
|---|---|
| **Pequeño** | Notas cortas o título y primeras líneas. |
| **Mediano** | Notas de extensión media; más ancho y legible. |
| **Grande** | Notas largas con varios párrafos o listas. |
| **Extragrande horizontal** | Notas muy largas; el contenido se reparte automáticamente en **tres columnas** equilibradas. |
| **Extragrande vertical** | Notas largas en formato vertical (macOS 27+); una sola columna con más altura. |

Todos los tamaños muestran la misma nota: la que esté asignada a esa instancia. El contenido se adapta al espacio disponible y se recorta si no entra.

### 4.4 Mover, redimensionar y quitar un widget

- **Mover:** mantené presionado el widget y arrastralo a otra posición del escritorio.
- **Quitar:** clic derecho sobre el widget → **Quitar widget** (o **Eliminar widget**, según la versión de macOS).
- **Cambiar tamaño:** en macOS, quitá el widget y agregalo en el tamaño deseado (los widgets de escritorio no siempre permiten redimensionar arrastrando el borde).

> Quitar un widget **no elimina la nota** ni su contenido. Solo quita esa instancia del escritorio.

---

## 5. Usar los widgets

### 5.1 Qué muestra un widget

Un widget asignado a una nota muestra:

- En la parte superior: un pequeño icono de nota y el **título** de la nota.
- Debajo: el **contenido Markdown renderizado**, con encabezados, párrafos, viñetas, listas numeradas, citas, bloques de código y líneas horizontales.
- Si la nota está vacía: un mensaje **«Hacé clic para escribir…»** con un icono de lápiz.

El widget **no** muestra el código Markdown crudo (como `#`, `**` o `-`), sino el resultado renderizado.

### 5.2 Clic en el widget

Al hacer clic en cualquier parte de un widget que tiene una nota asignada:

1. Se abre (o activa) la aplicación **ApuntesMD**.
2. El editor se abre directamente en **esa nota**.
3. Podés editarla inmediatamente.

El widget usa el enlace profundo:

```
apuntesmd://edit/<id-de-la-nota>
```

### 5.3 Widget sin nota asignada

Si un widget no tiene nota (por ejemplo, porque nunca se asignó una, porque la nota asignada fue eliminada o porque quedó de una versión anterior), muestra:

- Cabecera: **Sin nota asignada**.
- Un icono de mano tocando.
- Texto **«Elegí esta nota»**.
- Instrucciones: **«Clic derecho en el widget → Editar widget → Nota.»**
- **«O hacé clic acá para crear una nota nueva.»**

En ese estado:

- **Clic normal:** abre el editor creando una **nota nueva** (enlace `apuntesmd://new`).
- **Clic derecho → Editar widget → Nota:** podés elegir una nota existente de la lista.

### 5.4 Widget sin notas en el sistema

Si no existe ninguna nota (por ejemplo, después de borrar el archivo de datos), el widget muestra:

- Icono de nota.
- **«No hay notas»**.
- **«Hacé clic para crear una»**.

Al hacer clic se abre el editor y se crea una nota nueva.

### 5.5 Widget apariencia atenuada o tipo vidrio

En macOS 27, cuando otra aplicación está en primer plano, el sistema puede atenuar los widgets del escritorio y mostrarlos con un estilo translúcido o «vidrio». Eso es comportamiento del sistema, no un error de ApuntesMD.

Para que se vean siempre blancos y a color:

1. **Configuración del Sistema → Escritorio y Dock → Widgets → Atenuar widgets en el escritorio: Nunca**.
2. **Configuración del Sistema → Apariencia → Estilo de íconos y widgets → Predeterminado** (o **Oscuro** si preferís widgets oscuros).
3. Hacer clic en el escritorio también vuelve a mostrar los widgets a color.

### 5.6 Contenido largo

Los widgets no tienen scroll. Si la nota es más larga que el espacio disponible:

- El widget siempre muestra el **título** y el **comienzo de la nota** desde arriba; el texto se ajusta en varias líneas al ancho disponible.
- El contenido que no entra se recorta por abajo.
- WidgetKit no permite desplazar el texto de un widget con la rueda del ratón ni con gestos de scroll dentro del widget.
- Para leer toda la nota, hacé clic en el widget y mirala en el editor o en la vista previa (ahí sí podés desplazarte con la rueda del ratón).

---

## 6. Asignar notas a los widgets

Hay dos formas de que un widget tenga una nota: **asignación automática** o **asignación manual**.

### 6.1 Asignación automática al agregar un widget

Cuando agregás una instancia nueva de ApuntesMD al escritorio, la app elige automáticamente una nota para ella:

1. Busca la nota **más reciente** que no esté siendo mostrada por otro widget.
2. Si todas las notas ya están siendo usadas por otros widgets, elige la nota **menos usada recientemente**.
3. El widget se muestra con esa nota sin que tengas que abrir ningún panel ni confirmar nada.

Ejemplo con cuatro notas (ordenadas de más reciente a más antigua): *Segunda nota, Otra Nota, Nota de prueba, Bienvenida*:

| Acción | Nota que toma el widget nuevo |
|---|---|
| Agregás el primer widget | Segunda nota |
| Agregás un segundo widget | Otra Nota |
| Agregás un tercer widget | Nota de prueba |
| Agregás un cuarto widget | Bienvenida |
| Agregás un quinto widget | La menos usada recientemente |

Notas:

- El orden se basa en la **fecha de última modificación** de cada nota.
- ApuntesMD registra en un archivo auxiliar qué notas ya fueron mostradas por widgets para no repetirlas.
- Si borraste widgets anteriormente, esas notas pueden seguir contando como «usadas»; en ese caso se recurre a la menos usada recientemente. Este registro no afecta el contenido de las notas.

### 6.2 Asignación manual: cambiar la nota de un widget

Para elegir vos qué nota muestra un widget que ya está en el escritorio:

1. **Clic derecho** sobre el widget.
2. Elegí **Editar «Nota»…** (o **Editar widget…**, según cómo lo muestre macOS).
3. Aparece un panel con el campo **Nota**.
4. Hacé clic en el valor de **Nota**.
5. Se abre la lista de notas disponibles, con sus títulos.
6. Elegí la nota que quieras.
7. Hacé clic en **OK** (botón azul arriba a la derecha del panel).

> **Nota sobre el botón OK:** el panel de configuración y su botón **OK** son parte de la interfaz de WidgetKit/macOS. La aplicación no puede quitarlos ni aplicar la selección antes de que se confirme. La asignación automática de la sección anterior existe para que no necesites usar este panel al agregar widgets nuevos.

La lista de notas del panel se genera en el momento, ordenada por fecha de modificación, e incluye la opción **Sin nota asignada** al final.

### 6.3 Varios widgets, varias notas

Podés tener tantas instancias como quieras:

- Cada instancia guarda su propia nota.
- Cambiar la nota de un widget no afecta a los demás.
- Dos widgets pueden mostrar la misma nota si lo elegís manualmente.

Flujo típico para tener varias notas en el escritorio:

1. En el editor, creá una nota nueva con el botón **+** de las lengüetas (o `⌘N`).
2. Escribí o pegá su contenido.
3. Cerrá el editor (la app se cierra).
4. Agregá una instancia nueva del widget: tomará automáticamente una nota libre (normalmente la más reciente).
5. Repetí para más notas.

### 6.4 Si eliminás la nota de un widget

Si borrás una nota que estaba asignada a un widget:

- Ese widget pasa a mostrar el estado **Sin nota asignada** con el instructivo.
- Podés asignarle otra nota con **clic derecho → Editar «Nota»…** o quitar y volver a agregar el widget para que tome una automáticamente.

### 6.5 Widgets de la versión anterior

Los widgets colocados antes del cambio de nombre a ApuntesMD (o los que quedaron guardados con el formato viejo de configuración) no se actualizan solos a la nueva configuración. La solución es:

1. Quitar esos widgets del escritorio.
2. Volver a agregar **ApuntesMD** desde la galería.

---

## 7. El editor de notas

El editor se abre al:

- Hacer clic en un widget con nota asignada → abre esa nota.
- Hacer clic en un widget sin nota asignada → crea una nota nueva y la abre.
- Abrir `/Applications/ApuntesMD.app` directamente → abre la última nota seleccionada (o la primera disponible).

### 7.1 Ventana

- Fondo **blanco**.
- Botones de ventana rojo, amarillo y verde arriba a la izquierda.
- Tamaño mínimo: 440 × 440 puntos.
- Tamaño inicial: 560 × 640 puntos.
- Redimensionable arrastrando los bordes.
- Se puede mover arrastrando zonas vacías del fondo.
- El tamaño y la posición se recuerdan entre aperturas.

### 7.2 Cabecera

De izquierda a derecha:

1. **Icono de nota**.
2. **Campo de título**: editá el nombre de la nota actual. Los cambios se guardan mientras escribís y se ven al instante en las lengüetas y en el widget.
3. **Botón Insertar icono** (cuadrícula): abre una ventana modal con el catálogo de iconos libres y un botón para agregar un icono desde el disco.
4. **Botón Insertar gráfico** (foto): abre un panel para elegir una imagen del disco e insertarla en la nota.
5. **Botón de papelera**: elimina la nota actual. Está deshabilitado (gris claro) si solo queda una nota.

Los botones de insertar icono y gráfico están deshabilitados mientras se muestra la vista previa; volvé al modo edición (lápiz) para usarlos.

Si el título queda vacío, la nota se muestra como **Sin título** en lengüetas y widgets, aunque el campo siga vacío para que puedas escribir.

### 7.3 Lengüetas

Debajo de la cabecera hay una barra horizontal con todas las notas:

- La nota activa se muestra con fondo gris suave y texto más marcado.
- Las demás se muestran como texto más claro.
- Si hay muchas notas, la barra se puede desplazar horizontalmente; al cambiar de nota, la lengüeta activa se centra automáticamente.
- Al final hay un botón circular **+** para crear una nota nueva.

Interacciones:

- **Clic:** cambia a esa nota.
- **Doble clic:** cambia a esa nota y lleva el foco al campo de título para renombrarla.
- **Clic derecho → Renombrar:** igual que doble clic.

### 7.4 Área de edición

- Fondo blanco, texto oscuro con fuente monoespaciada (SF Mono, 13,5 pt).
- Es un editor de texto plano: escribís **Markdown directamente**.
- No aplica corrección automática, comillas tipográficas, guiones automáticos, detección de enlaces ni corrección ortográfica automática, para no romper la sintaxis Markdown.
- Si la nota está vacía, aparece el texto guía **«Escribí en Markdown…»**.
- **Deshacer/Rehacer:** `⌘Z` / `⇧⌘Z`.
- **Buscar:** `⌘F` abre la barra de búsqueda nativa del editor.
- **Selección de texto, copiar, cortar, pegar:** comportamientos estándar de macOS.
- **Saltos de línea:** `Enter` crea un salto de línea dentro del párrafo; `Enter` dos veces (dejando una línea en blanco) crea un nuevo párrafo con mayor separación.

### 7.5 Cinta de estilos y color para la selección

Cuando seleccionás texto en el área de edición (modo Markdown crudo), aparece una **cinta de estilos** arriba del contenido, debajo de las lengüetas. Si no hay texto seleccionado, la cinta se oculta.

La cinta permite aplicar al texto seleccionado:

- **Negrita** → envuelve con `**texto**`.
- **Cursiva** → envuelve con `*texto*`.
- **Tachado** → envuelve con `~~texto~~`.
- **Código** → envuelve con `` `texto` ``.
- **Colores predefinidos** (círculos de color): rojo `#e11`, naranja `#f80`, amarillo `#cc0`, verde `#2a7`, azul `#07f`, violeta `#75f`, gris `#666`.
- **Color personalizado:** escribí un valor hexadecimal en el campo (por ejemplo `#e11`, `#ff8800`, `#e11f`) y hacé clic en **Aplicar color** o presioná Enter.
- **Selector visual de color (círculo RGB):** el botón con el icono de paleta abre un panel con un círculo cromático (arrastrá o hacé clic para elegir tono y saturación), un deslizador de brillo y una vista previa del color. El valor hexadecimal se actualiza en el campo; tocá **Aplicar color** en el panel (o en la cinta) para aplicar el color a la selección.

La colorización inserta las marcas extendidas alrededor de la selección:

```markdown
<!--color:#e11-->texto seleccionado<!--/color-->
```

Detalles:

- El campo hexadecimal acepta `#` opcional y valores de 3, 4, 6 u 8 dígitos hexadecimales (`#rgb`, `#rgba`, `#rrggbb`, `#rrggbbaa`).
- Si el valor no es válido, el borde del campo se muestra en rojo y el botón **Aplicar color** queda deshabilitado.
- La selección puede abarcar varias líneas: el color se mantiene entre líneas hasta el cierre `<!--/color-->`.
- Las marcas de color se ven como texto en el editor crudo (son comentarios HTML) pero se **ocultan y aplican color** en la vista previa y en el widget.
- Los botones de estilo funcionan como envoltura simple: si el texto ya estaba envuelto en el mismo estilo, se agrega otra envoltura (podés deshacer con `⌘Z`).
- En cambio, al aplicar un color sobre un texto que ya tiene color, **se reemplaza el color anterior** en lugar de anidar marcas nuevas. Si la selección es solo una parte de un texto coloreado, se divide el color original y solo se cambia la parte seleccionada.

### 7.6 Insertar iconos y gráficos

Desde la cabecera del editor:

**Insertar icono (botón de cuadrícula):**
1. Hacé clic en el botón de cuadrícula de la cabecera.
2. Se abre una ventana modal con una grilla de **2.079 iconos** de [Bootstrap Icons 1.13.2](https://icons.getbootstrap.com/) bajo licencia **MIT** (libre, gratuita y sin obligación de pedir permiso ni pagar regalías).
3. Los iconos se muestran **en color** (con degradados vivos deterministas, no monocromáticos).
4. El botón **Ver en blanco y negro / Ver en color** convierte la vista previa de la grilla entre ambos modos sin cambiar el catálogo de iconos.
5. Podés filtrar por nombre usando el buscador.
6. Hacé clic en un icono para insertarlo en la posición del cursor como `<!--icon:nombre-->` (en color) o `<!--icon-mono:nombre-->` si la vista está en blanco y negro.
5. El botón **Agregar icono desde disco…** abre un panel para elegir un archivo SVG, PNG, JPEG u otra imagen soportada; el archivo se copia a la carpeta de assets de ApuntesMD y se inserta como `<!--icon:archivo-->`.

**Insertar gráfico o imagen (botón de foto):**
1. Hacé clic en el botón de foto de la cabecera.
2. Se abre un panel para elegir un archivo de imagen del disco (PNG, JPEG, SVG, TIFF, GIF, HEIC, etc.).
3. El archivo se copia a la carpeta de assets y se inserta en la posición del cursor como `<!--grafico:archivo-->`.

Los gráficos se escalan para entrar en la vista previa y en el widget (en el widget, según su tamaño). Los iconos se escalan al tamaño de la tipografía del bloque.

### 7.7 Vista previa

En el pie, el botón con forma de **ojo** cambia a la vista previa; el botón con forma de **lápiz** vuelve al editor.

La vista previa:

- Renderiza encabezados, párrafos, listas con viñetas, listas numeradas, citas, bloques de código y líneas horizontales.
- Aplica formato en línea (negrita, cursiva, enlaces, código en línea).
- Muestra los colores del formato extendido `<!--color:#e11-->…<!--/color-->`.
- Permite seleccionar texto.
- Se actualiza al instante con el contenido actual.

### 7.8 Pie del editor

De izquierda a derecha:

- Icono verde con tilde y texto **Guardado**: confirma que los cambios están en disco.
- Contador de notas: por ejemplo **· 4 notas**.
- Estadísticas de la nota actual: cantidad de palabras y caracteres (incluye la sintaxis Markdown).
- Botón de **exportar** (icono de compartir): exporta la nota actual a `.md` (clásico o extendido).
- Botón **?**: abre este manual de usuario dentro de la app.
- Interruptor **lápiz / ojo**: cambia entre edición y vista previa.

### 7.9 Cerrar el editor = salir de la app

- Al cerrar la ventana con el **botón rojo**, `⌘W` o `⌘Q`, la aplicación **se cierra por completo**.
- No queda un icono en el Dock ni un proceso en segundo plano.
- Los widgets siguen funcionando porque los dibuja WidgetKit.
- La próxima vez que hagas clic en un widget, la app se abrirá de nuevo en esa nota.

---

## 8. Lengüetas y gestión de notas

### 8.1 Crear una nota

Opciones:

- Botón **+** al final de las lengüetas.
- Menú **Archivo → Nueva nota** (`⌘N`).

La nota nueva se titula **Nota 1**, **Nota 2**, etc., usando el primer número libre. Se selecciona automáticamente y se abre en blanco.

### 8.2 Cambiar de nota

- Clic en una lengüeta.
- Las lengüetas conservan el orden de creación de las notas.

### 8.3 Renombrar una nota

- Editá el campo de **título** en la cabecera.
- O hacé **doble clic** en la lengüeta para enfocar el título.
- El nuevo nombre se guarda al instante y se actualiza en los widgets que muestran esa nota (el widget muestra el título nuevo; si el sistema tardara en refrescar, se actualiza con la siguiente recarga).

### 8.4 Eliminar una nota

1. Seleccioná la nota.
2. Hacé clic en la **papelera** de la cabecera.
3. Aparece la confirmación **«¿Eliminar esta nota?»** con el aviso de que los widgets que la mostraban van a mostrar el aviso para elegir otra.
4. Confirmá con **Eliminar** o cancelá con **Cancelar**.

Restricciones:

- No se puede eliminar la última nota; la papelera queda deshabilitada.
- Eliminar una nota no se puede deshacer desde la app.
- Los widgets que la mostraban pasan a **Sin nota asignada**.

---

## 9. Escribir en Markdown

ApuntesMD guarda exactamente el texto que escribís: no modifica tu Markdown. La vista previa y el widget interpretan una parte del formato.

### 9.1 Sintaxis compatible con la vista previa y el widget

| Elemento | Sintaxis | Ejemplo |
|---|---|---|
| Encabezado 1 | `# Título` | `# Notas de la reunión` |
| Encabezados 2–6 | `##`, `###`, `####`, `#####`, `######` | `## Pendientes` |
| Negrita | `**texto**` | `**importante**` |
| Cursiva | `*texto*` | `*revisar*` |
| Tachado | `~~texto~~` | `~~descartado~~` |
| Código en línea | `` `código` `` | `` `npm install` `` |
| Bloque de código | tres acentos graves al inicio y al final | ver ejemplo abajo |
| Lista con viñetas | `- `, `* ` o `+ ` al inicio | `- Primer punto` |
| Lista numerada | `1. `, `2. `, etc. | `1. Abrir` |
| Tarea pendiente | `- [ ] tarea` | `- [ ] Comprar leche` (se muestra como casilla ☐) |
| Tarea completada | `- [x] tarea` o `- [X] tarea` | `- [x] Pagar el alquiler` (se muestra como casilla ☑) |
| Cita | `> ` al inicio | `> Nota importante` |
| Enlace | `[texto](https://url)` | `[Apple](https://apple.com)` |
| Imagen | `![texto alternativo](ruta-o-url)` | `![Logo](logo.png)` |
| Línea horizontal | `---`, `***` o `___` | `---` |

Ejemplo de bloque de código:

````markdown
```swift
let saludo = "Hola"
print(saludo)
```
````

Ejemplo de nota completa:

```markdown
# Lista del súper

- Leche
- Pan
  - Integral
  - Francés
- Café

## Pendientes

1. Llamar al plomero
2. Pagar el alquiler

> Revisar el presupuesto antes del viernes.
```

### 9.2 Detalles de renderizado

- **Saltos de línea:** un salto de línea simple (Enter) dentro de un párrafo se conserva como salto de línea visible. Una línea en blanco (Enter dos veces) se muestra como una separación visible equivalente a una línea vacía entre bloques (párrafos, listas, etc.). Varias líneas en blanco seguidas se colapsan en una sola separación.
- **Encabezados:** se muestran con tamaños crecientes y peso negrita según el nivel. En el widget, los niveles 1 y 2 se ven más grandes y en negrita; los niveles 3 a 6 más pequeños.
- **Ajuste de línea en el widget:** los párrafos, listas, citas y encabezados se ajustan automáticamente en varias líneas según el ancho del widget.
- **Código en línea:** el texto entre acentos graves (`` `código` ``) se muestra en gris, igual que el texto de los bloques de código.
- **Listas:** las viñetas se muestran con `•`; las numeradas conservan el número.
- **Listas de tareas (GFM):** los ítems que empiezan con `- [ ]` se muestran con una casilla vacía ☐ y los que empiezan con `- [x]` o `- [X]` con una casilla marcada ☑, tanto en la vista previa como en el widget.
- **Listas anidadas:** al pegar HTML se convierten con sangría; la vista previa las muestra como elementos independientes con su sangría en el texto Markdown.
- **Citas:** se muestran con una barra vertical a la izquierda y texto en cursiva.
- **Bloques de código:** se muestran con fuente monoespaciada y fondo gris claro (en el editor) o recuadro oscuro; en el widget se limitan a unas pocas líneas.
- **Tablas Markdown:** se pueden escribir o generar al pegar desde HTML/Word; la vista previa y el widget las muestran como texto con barras verticales, no como una grilla con bordes.
- **Imágenes:** en la vista previa y el widget se muestra el texto/alt o el enlace según el renderizador; no se descargan imágenes remotas.
- **Enlaces:** se muestran con texto clickeable/estilizado; el widget abre la nota al hacer clic, no el enlace.

### 9.3 Colorizador extendido (`<!--color:#e11-->…<!--/color-->`)

Además del Markdown estándar, ApuntesMD interpreta un formato extendido para colorear texto:

```markdown
<!--color:#e11-->texto en rojo<!--/color-->
```

- El color es un valor hexadecimal con `#`: 3, 4, 6 u 8 dígitos (`#e11`, `#ff0000`, `#ff000080`, etc.).
- Se puede abrir y cerrar varias veces, anidar colores y abarcar varias líneas.
- En la **vista previa** y en el **widget** las marcas se ocultan y el texto se muestra del color indicado.
- En **editores o renderizadores Markdown estándar** las marcas son comentarios HTML: no se ven y el texto se muestra con el estilo normal.
- Dentro de bloques de código cercados (```` ``` ````) las marcas no se interpretan: se muestran literalmente.
- Al **exportar como Markdown clásico** las marcas de color se eliminan; al exportar como **Markdown extendido** se conservan.

### 9.4 Iconos y gráficos extendidos

ApuntesMD también interpreta directivas extendidas para iconos y gráficos:

```markdown
<!--icon:heart-->
<!--icon-mono:heart-->
<!--icon:mi-icono.svg-->
<!--grafico:mi-imagen.png-->
```

- **`<!--icon:nombre-->`** inserta un icono **en color**: los iconos SVG monocromos de Bootstrap Icons se convierten automáticamente en un degradado de color vivo; los iconos propios se muestran con sus colores originales.
- **`<!--icon-mono:nombre-->`** inserta el mismo icono en **blanco y negro** (para elegirlo, activá el botón *Ver en blanco y negro* en la ventana de iconos).
- Si `nombre` coincide con un icono de Bootstrap Icons se usa el catálogo incluido; si no, se busca un archivo con ese nombre en la carpeta de assets.
- **`<!--grafico:archivo-->`** inserta una imagen desde la carpeta de assets.
- Los iconos se ven en la **vista previa** y en el **widget**; los gráficos también (escalados y recortados si no entran).
- En **visores Markdown estándar** las directivas son comentarios HTML: no se ven. El icono o gráfico solo aparece en ApuntesMD.
- Al **exportar como Markdown clásico** se quitan todas las marcas extendidas (color, iconos y gráficos); al exportar como **Markdown extendido** se conservan.
- La carpeta de assets compartida es:

```
~/Library/Containers/com.dnasta.apuntesmd.widget/Data/Library/Application Support/ApuntesMD/assets/
```

- Los iconos de Bootstrap Icons se incluyen en `Resources/BootstrapIcons.json` y su licencia MIT en `Resources/BootstrapIcons-LICENSE.txt`.

---

## 10. Pegar texto con formato desde otras apps

ApuntesMD tiene un pegado inteligente: si copiás texto con formato (por ejemplo de Microsoft Word, Pages, Notes, un navegador o cualquier app que ponga HTML/RTF en el portapapeles) y pegás con `⌘V`, el texto se convierte a Markdown antes de insertarse en la posición del cursor.

### 10.1 Cómo funciona

1. Copiá texto enriquecido en la otra aplicación (`⌘C`).
2. En ApuntesMD, ubicá el cursor donde querés pegar.
3. Presioná `⌘V`.

Si el portapapeles contiene HTML o RTF, ApuntesMD lo convierte a Markdown. Si solo contiene texto plano, se pega tal cual sin modificarlo.

La operación se puede deshacer con `⌘Z` como cualquier edición.

### 10.2 Qué formatos convierte (HTML)

Cuando el portapapeles trae HTML:

- Encabezados `<h1>` a `<h6>` → `#`, `##`, etc.
- Párrafos, divisiones y secciones → párrafos separados por líneas en blanco.
- **Negrita** (`<b>`, `<strong>`, estilos `font-weight: bold`) → `**texto**`.
- *Cursiva* (`<i>`, `<em>`, estilos `font-style: italic`) → `*texto*`.
- ~~Tachado~~ (`<s>`, `<strike>`, `<del>`, `text-decoration: line-through`) → `~~texto~~`.
- Código en línea (`<code>`, etc.) y estilos monoespaciados → `` `código` ``.
- Bloques `<pre>` → bloques de código con tres acentos graves.
- Enlaces `<a href>` → `[texto](url)`.
- Imágenes `<img src>` → `![alt](url)`; las imágenes embebidas como `data:` se omiten y se conserva el texto alternativo.
- Listas `<ul>` y `<ol>`, incluidas las anidadas → `- ` y `1. ` con sangría.
- Citas `<blockquote>` → `> texto`.
- Líneas horizontales `<hr>` → `---`.
- Tablas HTML simples → tabla Markdown con `|` y separador `---`.
- Saltos de línea `<br>` → saltos de línea.
- Viñetas literales de Word (`·`, `•`, `▪`, etc.) al inicio de un párrafo → `- `.

Se ignoran elementos que no aportan contenido al Markdown: etiquetas `<script>`, `<style>`, `<head>`, metadatos, comentarios, etc. Los caracteres acentuados y signos se conservan correctamente (se fuerza la interpretación UTF-8 del HTML).

### 10.3 Respaldo para RTF

Si el portapapeles no trae HTML pero sí RTF, ApuntesMD usa un conversor por atributos:

- Negrita, cursiva, tachado y enlaces → sintaxis Markdown.
- Fuente monoespaciada → código en línea.
- Listas del sistema (estilos de párrafo con viñetas/numeración) → `- ` o numeración Markdown.
- Tamaño de fuente relativo al texto normal → encabezados:
  - mucho más grande → `#`
  - grande → `##`
  - algo más grande → `###`
  - un poco más grande y en negrita → `####`
- El texto se escapa para que caracteres como `*`, `_`, `` ` ``, `[` o `]` no generen formato accidental.

### 10.4 Qué no se traslada

- Colores de texto o fondo.
- Tipografías (salvo la detección de monoespaciado).
- Tamaños exactos de fuente (solo se usan como pista para encabezados en RTF).
- Columnas, márgenes, encabezados/pies de página, comentarios, control de cambios o campos especiales de Word.
- Imágenes incrustadas como datos `data:`.

Si el pegado desde una app concreta no se ve como esperabas, copiá el texto como texto plano o pegá primero en un editor de texto plano y luego en ApuntesMD.

---

## 11. Vista previa

- Botón **ojo** en el pie del editor.
- Botón **lápiz** para volver al editor.
- La vista previa ocupa toda el área de contenido y tiene scroll.
- Se puede seleccionar texto.
- Si la nota está vacía muestra **«Nada para previsualizar todavía.»**.

La vista previa es útil para revisar el resultado antes de mostrarlo en el widget, pero recordá que el widget tiene tamaño limitado y recorta el contenido largo.

---

## 12. Exportar una nota a `.md`

Podés guardar una copia de la nota actual como archivo Markdown, eligiendo entre **Markdown clásico** o **Markdown extendido**.

### 12.1 Cómo exportar

Tenés dos opciones:

- **Botón de exportar** en el pie del editor (icono de caja con flecha hacia arriba).
- **Menú Archivo → Exportar como .md…** o el atajo `⌘E`.

### 12.2 Elegir el tipo de Markdown

Al exportar aparece un cuadro de diálogo con tres opciones:

- **Markdown clásico:** guarda el contenido quitando las marcas extendidas de color, iconos y gráficos (`<!--color:...-->`, `<!--/color-->`, `<!--icon:...-->`, `<!--grafico:...-->`). El texto queda como Markdown estándar, listo para cualquier visor.
- **Markdown extendido:** guarda el contenido completo de ApuntesMD, incluyendo las marcas de color, iconos y gráficos. Se ve igual en ApuntesMD (vista previa y widget) y en otros visores las marcas quedan ocultas como comentarios HTML.
- **Cancelar:** cierra sin exportar.

### 12.3 Panel de guardado

1. Se abre el panel de guardado de macOS.
2. El nombre sugerido es `<Título de la nota>.md`.
   - Si el título tiene caracteres no permitidos en nombres de archivo (`/`, `\`, `:`, `*`, `?`, `"`, `<`, `>`, `|`, saltos de línea), se reemplazan por `-`.
   - Si el título está vacío, se usa `Nota.md`.
3. Elegí la carpeta y el nombre que quieras.
4. Hacé clic en **Exportar**.

### 12.4 Qué se guarda

- Se guarda el **contenido Markdown** de la nota en UTF-8, en la variante elegida (clásica o extendida).
- No se guarda el título como parte del archivo (salvo que lo tengas escrito como encabezado en el contenido).
- El archivo exportado es independiente: podés abrirlo en cualquier editor de texto, en Obsidian, VS Code, etc.
- Exportar no modifica la nota original ni la elimina de ApuntesMD.

### 12.5 Si ocurre un error

Si no se puede escribir el archivo, se muestra un alerta con el mensaje **«No se pudo exportar la nota»** y el detalle del error del sistema.

---

## 13. Guardado, ubicación de los datos y copias de seguridad

### 13.1 Guardado instantáneo

- Cada tecla que escribís se guarda **inmediatamente** en disco.
- También se guarda al pegar, renombrar, crear, eliminar o cambiar de nota.
- El pie muestra **Guardado** con un tilde verde cuando el guardado está al día.
- No hay botón «Guardar»: no hace falta.

### 13.2 Dónde se guardan las notas

El archivo de datos compartido entre la app y el widget está en el contenedor de la extensión:

```
~/Library/Containers/com.dnasta.apuntesmd.widget/Data/Library/Application Support/ApuntesMD/notes.json
```

Estructura del JSON (resumida):

```json
{
  "notes": [
    {
      "id": "UUID",
      "title": "Título de la nota",
      "content": "# Contenido Markdown...",
      "updatedAt": "2026-12-24T18:00:00Z"
    }
  ],
  "selectedID": "UUID de la última nota seleccionada"
}
```

Archivos auxiliares en la misma carpeta:

- `widget-used.txt`: registro interno de notas ya mostradas por widgets, usado para la asignación automática de instancias nuevas. Se puede borrar si querés reiniciar ese historial; no contiene notas ni afecta el contenido.

### 13.3 Migración desde versiones anteriores

Al abrir el editor, si el archivo nuevo no existe, ApuntesMD busca notas en:

1. `~/Library/Containers/com.dnasta.notasdeescritorio.widget/Data/Library/Application Support/NotasDeEscritorio/notes.json` (versión «Notas de escritorio»).
2. `~/Library/Application Support/NotasDeEscritorio/notes.json` (versión inicial).

Si encuentra alguna, copia su contenido al archivo nuevo.

### 13.4 Copia de seguridad manual

Para respaldar todas tus notas:

1. Cerrá el editor (la app se cierra).
2. Copiá el archivo `notes.json` a otro lugar.
3. Para restaurar, cerrá la app y reemplazá el archivo por tu copia.

También podés exportar notas individuales con `⌘E`.

### 13.5 No hay sincronización automática

ApuntesMD es completamente local:

- No sincroniza con iCloud, Dropbox ni Google Drive.
- No tiene cuenta ni servidor.
- Si querés llevar tus notas a otro lado, usá la exportación `.md` o copiá el `notes.json`.

---

## 14. Atajos de teclado y gestos

### 14.1 Atajos de la aplicación

| Atajo | Acción |
|---|---|
| `⌘N` | Nueva nota |
| `⌘E` | Exportar la nota actual como `.md` (clásico o extendido) |
| `⌘V` | Pegar; si el portapapeles tiene HTML/RTF, convierte a Markdown |
| `⌘Z` | Deshacer edición |
| `⇧⌘Z` | Rehacer edición |
| `⌘F` | Buscar en la nota actual (barra de búsqueda del editor) |
| `⌘?` | Abrir el manual de usuario dentro de la app |
| `⌘W` | Cerrar el editor (y salir de la app) |
| `⌘Q` | Salir de la app |
| `⌘C`, `⌘X`, `⌘A` | Copiar, cortar, seleccionar todo (comportamiento estándar del editor) |

### 14.2 Gestos en el editor

| Gesto | Acción |
|---|---|
| Clic en lengüeta | Cambiar a esa nota |
| Seleccionar texto en el editor | Mostrar la cinta superior de estilos y colores |
| Doble clic en lengüeta | Cambiar a la nota y enfocar el título para renombrar |
| Clic derecho en lengüeta | Menú contextual **Renombrar** |
| Clic en botón **+** de lengüetas | Crear nota nueva |
| Clic en **?** del pie | Abrir el manual de usuario |
| Clic en el **ojo** del pie | Ver vista previa |
| Clic en el **lápiz** del pie | Volver a editar Markdown |
| Clic en **papelera** | Eliminar la nota actual (con confirmación) |
| Arrastrar el fondo de la ventana | Mover la ventana |
| Arrastrar bordes de la ventana | Redimensionar |

### 14.3 Gestos en el widget

| Gesto | Acción |
|---|---|
| Clic en el widget | Abrir el editor en la nota asignada (o crear nota nueva si no tiene nota) |
| Clic derecho → **Editar «Nota»…** | Abrir el panel de configuración para elegir la nota de esa instancia |
| Clic derecho → **Quitar widget** | Quitar la instancia del escritorio (no borra la nota) |
| Arrastrar el widget | Moverlo en el escritorio |

---

## 15. Apariencia, icono y tamaños del widget

### 15.1 Tema claro

- El editor y el widget usan **fondo blanco** y texto oscuro.
- La ventana del editor fuerza apariencia clara para mantener legibilidad.
- Los controles usan grises y azules suaves para contrastar con el blanco.

### 15.2 Icono

El icono de la app es original:

- Fondo redondeado con degradado celeste a índigo.
- Tarjeta blanca de nota con el símbolo `#` de Markdown.
- Líneas y viñetas que simulan una lista.
- Lápiz amarillo con goma roja y punta oscura cruzando la tarjeta en diagonal.

Se genera con el script `scripts/make_icon.swift`:

```bash
cd "/Volumes/Externo 1TB/Google Drive/dnasta/DSD/proyectos productos/widgets/ApuntesMD"
swift scripts/make_icon.swift "ApuntesMD/Assets.xcassets/AppIcon.appiconset"
```

Después de regenerarlo, recompilá/instalá con `./scripts/install.sh`.

### 15.3 Aspecto del widget en macOS 27

- En condiciones normales el widget se ve con fondo blanco.
- Cuando otra app está activa, macOS puede atenuar los widgets y convertirlos a un estilo vidrio/translúcido. Para evitarlo:
  - **Configuración del Sistema → Escritorio y Dock → Widgets → Atenuar widgets en el escritorio: Nunca**.
  - **Configuración del Sistema → Apariencia → Estilo de íconos y widgets → Predeterminado**.
- Si usás modo oscuro del sistema y el widget se ve oscuro, revisá esa misma opción de Apariencia y elegí **Predeterminado** si querés la tarjeta blanca.

### 15.4 Tamaños y contenido

- Tamaños soportados: **pequeño**, **mediano**, **grande**, **extragrande horizontal** (tres columnas de texto) y **extragrande vertical** (macOS 27+).
- En el widget:
  - El título se muestra en una línea con icono de nota.
  - Los encabezados nivel 1 y 2 se muestran hasta dos líneas.
  - Los párrafos y listas se ajustan al ancho del widget.
  - Los bloques de código se limitan a unas pocas líneas.
  - El contenido que no entra se recorta (no hay scroll).
- La tipografía se adapta al tamaño del widget (más chica en el tamaño pequeño).

---

## 16. Actualización en vivo de los widgets

### 16.1 Cuándo se actualiza un widget

Un widget se actualiza cuando:

- Editás el contenido, el título o creás/eliminás notas en el editor.
- Cambiás la nota asignada a ese widget desde el panel de configuración.
- El sistema decide refrescar la línea de tiempo.

ApuntesMD guarda cada cambio al instante y solicita a WidgetKit la recarga de la línea de tiempo:

- Durante la edición se agrupan las recargas para no saturar el sistema (aprox. 350 ms después del último cambio).
- Al cerrar el editor se fuerza una recarga final para que los widgets queden al día.

### 16.2 Si el widget tarda en actualizarse

WidgetKit decide el momento exacto de renderizado; puede haber una pequeña demora. Si un widget parece desactualizado:

- Esperá unos segundos.
- Hacé clic en el escritorio para salir de la vista atenuada.
- Si sigue mal, quitá y volvé a agregar el widget (conserva su nota si lo reasignás).
- Si el widget está en blanco o raro, ver la sección de solución de problemas.

### 16.3 Límites del sistema

WidgetKit limita la frecuencia de recargas. ApuntesMD no puede garantizar actualización instantánea en todos los casos, pero con el guardado inmediato y la recarga al cerrar el editor el contenido queda sincronizado en cuanto el sistema lo permite.

---

## 17. Solución de problemas

### 17.1 No aparece ApuntesMD en la galería de widgets

1. Asegurate de tener la app instalada en `/Applications/ApuntesMD.app`.
2. Ejecutá `./scripts/install.sh` o abrí la app una vez y cerrala.
3. Verificá que la extensión esté registrada:

```bash
pluginkit -m -p com.apple.widgetkit-extension | grep -i apuntesmd
```

Debería aparecer algo como:

```
com.dnasta.apuntesmd.widget(1.0.12)
```

4. Si no aparece, reinstalá con `./scripts/install.sh`.
5. Cerrá y volvé a abrir la galería de widgets.

### 17.2 El widget dice «Sin nota asignada»

- Es el estado normal de un widget sin nota vinculada.
- **Para asignar una nota existente:** clic derecho → **Editar «Nota»…** → tocá **Nota** → elegí una → **OK**.
- **Para que se asigne sola:** quitá el widget y volvé a agregarlo; la nueva instancia recibe automáticamente una nota libre.
- Si no hay notas, creá una haciendo clic en el widget.

### 17.3 El widget siempre muestra la misma nota

- Cada instancia tiene su propia configuración. Si agregaste varias y todas muestran lo mismo, probablemente quedaron con la configuración vieja o las asignaste manualmente a la misma nota.
- Quitá las instancias repetidas y agregalas de nuevo: la asignación automática elige notas distintas para cada widget nuevo.
- También podés cambiar la nota de una en particular desde **Editar «Nota»…**.

### 17.4 Al seleccionar una nota en «Editar «Nota»…» no cambia hasta tocar OK

- El botón **OK** es parte del panel de configuración de WidgetKit/macOS y no puede quitarse desde la app.
- Tocá **OK** para confirmar el cambio.
- Si no querés usar el panel, usá el flujo de asignación automática: quitá el widget y volvé a agregarlo.

### 17.5 El widget se ve vacío o en blanco

1. Cerrá el editor y volvé a abrir la nota desde el widget.
2. Si el widget quedó de una versión anterior, quitalo y agregalo de nuevo.
3. Verificá que la app y la extensión sean la misma versión instalada:

```bash
ls -la "/Applications/ApuntesMD.app/Contents/PlugIns/ApuntesMDWidget.appex/Contents/MacOS/"
```

4. Reiniciá la app o reinstalá con `./scripts/install.sh`.
5. Si el problema persiste, revisá el estado de las notas en el editor.

### 17.6 El widget se ve negro, gris o transparente

- Es el modo atenuado/vidrio de macOS 27 cuando otra app está activa.
- Hacé clic en el escritorio para ver los widgets a color.
- O configurá:
  - **Configuración del Sistema → Escritorio y Dock → Widgets → Atenuar widgets en el escritorio: Nunca**.
  - **Configuración del Sistema → Apariencia → Estilo de íconos y widgets → Predeterminado**.

### 17.7 El editor no muestra mis notas anteriores

- Las notas deberían migrarse automáticamente desde la versión anterior. Verificá que exista el archivo nuevo:

```bash
ls -la "$HOME/Library/Containers/com.dnasta.apuntesmd.widget/Data/Library/Application Support/ApuntesMD/notes.json"
```

- Si no existe, abrí el editor una vez (la migración ocurre al iniciar la app).
- Si había notas en `~/Library/Application Support/NotasDeEscritorio/notes.json` o en el contenedor de `com.dnasta.notasdeescritorio.widget`, se copian al nuevo archivo.
- Como alternativa, copiá manualmente el `notes.json` anterior a la nueva ubicación.

### 17.8 La app no se abre al hacer clic en el widget

1. Verificá que `/Applications/ApuntesMD.app` exista y que la extensión esté registrada.
2. Probá abrir la app desde Finder o con:

```bash
open "/Applications/ApuntesMD.app"
```

3. Si macOS bloquea la app por firma no notarizada, abrila con clic derecho → **Abrir** la primera vez. Es una app local firmada ad-hoc.
4. Reinstalá con `./scripts/install.sh` para refrescar el registro de LaunchServices.

### 17.9 Al cerrar el editor, la app se cierra

- Es el comportamiento esperado: cerrar = salir (como `⌘Q`).
- Si querés seguir editando, dejá la ventana abierta.
- Los widgets siguen funcionando aunque la app esté cerrada.

### 17.10 El pegado desde Word/Pages no convierte bien el formato

- Verificá que estés pegando con `⌘V` sobre el área de edición.
- Si la app origen copia solo texto plano, no hay formato que convertir.
- Colores, fuentes, columnas y comentarios no se trasladan (ver [10.4](#104-qué-no-se-traslada)).
- Probá copiar desde la app origen y pegar en un editor de texto plano para ver si el portapapeles tiene formato.

### 17.11 El archivo exportado no aparece o no se guarda

- Revisá que la carpeta elegida tenga permisos de escritura.
- Si aparece un alerta de error, leé el detalle.
- El contenido exportado es el Markdown crudo de la nota.

### 17.12 El widget no muestra una nota muy larga completa

- Es normal: los widgets recortan el contenido que no entra y no tienen scroll.
- Usá un widget más grande o resumí la nota; para leer todo, hacé clic en el widget y abrí el editor o la vista previa.

---

### 17.13 Los colores no se ven en otro editor Markdown

- El formato `<!--color:#e11-->…<!--/color-->` es una extensión de ApuntesMD basada en comentarios HTML. Los visores Markdown estándar no muestran las marcas (son comentarios), pero tampoco aplican el color: muestran el texto normal.
- Para ApuntesMD, los colores se ven en la vista previa y en el widget.
- Si querés exportar para otro visor sin marcas extendidas (color, iconos o gráficos), elegí **Markdown clásico** al exportar.

---

### 17.14 El widget no muestra iconos o novedades después de actualizar

WidgetKit puede mantener vivo un proceso anterior de la extensión del widget, que sigue usando el código viejo aunque la app esté actualizada. Si después de instalar una versión nueva el widget no muestra iconos, colores u otra novedad:

1. Cerrá la app ApuntesMD.
2. Terminá el proceso de la extensión y volvé a abrir la app para que se recargue el widget:

```bash
pkill -f "ApuntesMDWidget.appex/Contents/MacOS/ApuntesMDWidget" 2>/dev/null || true
open "/Applications/ApuntesMD.app"
```

3. Cerrá el editor con el botón rojo (eso fuerza la recarga de los widgets).
4. Si sigue igual, quitá el widget del escritorio y volvé a agregarlo.

El script `./scripts/install.sh` ya incluye este reinicio de la extensión al instalar.

---

## 18. Preguntas frecuentes

**¿Puedo editar la nota directamente en el widget?**  
No. WidgetKit no permite entrada de texto libre en widgets. El widget muestra la nota; al hacer clic se abre el editor donde sí podés escribir.

**¿Necesito tener la app abierta para que funcionen los widgets?**  
No. Los widgets los dibuja el sistema (WidgetKit). La app solo se abre cuando hacés clic en un widget o la lanzás manualmente, y se cierra al cerrar el editor.

**¿Cuántas notas y widgets puedo tener?**  
No hay un límite práctico impuesto por ApuntesMD. El límite real lo pone el espacio en el escritorio y la memoria del equipo.

**¿Puedo tener dos widgets mostrando la misma nota?**  
Sí, si los asignás manualmente a la misma nota.

**¿Qué pasa si quito un widget?**  
La nota no se borra. Solo se quita esa vista del escritorio.

**¿Qué pasa si borro una nota?**  
Se elimina de la app y los widgets que la mostraban pasan a «Sin nota asignada». No se puede deshacer desde la app. Podés tener una copia previa exportada o un respaldo de `notes.json`.

**¿Dónde están mis notas si quiero pasarlas a otra Mac?**  
Copiá `notes.json` desde `~/Library/Containers/com.dnasta.apuntesmd.widget/Data/Library/Application Support/ApuntesMD/notes.json` o exportá cada nota con `⌘E`. En otra Mac, copiá el archivo en la misma ruta o importá los `.md` manualmente en el editor.

**¿Se sincroniza con iCloud o Google Drive?**  
No. ApuntesMD guarda todo localmente. No tiene sincronización ni cuenta.

**¿Puedo cambiar el idioma de la interfaz?**  
La interfaz está en español.

**¿Puedo cambiar el color de fondo del widget?**  
No desde la app; el diseño es blanco con texto oscuro. El sistema puede atenuarlo o darle apariencia de vidrio según la configuración de macOS.

**¿Los datos se envían a algún servidor?**  
No. La app no tiene componentes de red ni telemetría.

**¿Cómo reinstalo o actualizo la app?**  
Editá el proyecto y ejecutá `./scripts/install.sh`; o si solo querés abrirla: `./scripts/run.sh`.

**¿Cómo desinstalo ApuntesMD?**  
Cerrá la app, quitá los widgets del escritorio, eliminá `/Applications/ApuntesMD.app` y, si querés borrar también las notas, eliminá `~/Library/Containers/com.dnasta.apuntesmd.widget`. Ver también [21.5](#215-desinstalar).

---

## 19. Privacidad

- Todo el contenido de las notas se guarda **solo en este Mac**, en el archivo JSON indicado.
- La app no se conecta a Internet, no envía analíticas ni telemetría.
- No hay cuentas, inicios de sesión ni servicios externos.
- La conversión de texto pegado se hace localmente en el equipo.
- El archivo `notes.json` está en una carpeta de usuario; cualquier persona con acceso a tu cuenta de macOS puede leerlo.

---

## 20. Límites conocidos

- **WidgetKit no permite editar texto**: la edición siempre ocurre en la ventana del editor.
- **El panel Editar widget requiere OK** para confirmar el cambio de nota; no es posible evitarlo desde la app. La asignación automática de widgets nuevos evita tener que usarlo en el flujo habitual.
- **Widgets atenuados/vidrio** en macOS 27 cuando otra app está en primer plano: es comportamiento del sistema; se puede cambiar en Configuración del Sistema.
- **Contenido largo recortado** en widgets, sin scroll.
- **Conversión HTML/RTF**: cubre el formato habitual; no conserva colores, fuentes, columnas, comentarios, control de cambios ni imágenes `data:`. El respaldo RTF infiere encabezados por tamaño de fuente.
- **Vista previa básica**: las tablas se ven como texto con barras, las imágenes no se descargan/renderizan como imagen y no se ejecuta HTML (salvo el colorizador extendido `<!--color:...-->` que sí se interpreta en ApuntesMD).
- **Formato extendido no estándar**: `<!--color:#e11-->…<!--/color-->`, `<!--icon:...-->` y `<!--grafico:...-->` solo se renderizan en ApuntesMD (vista previa y widget). En el editor crudo se ven las marcas; en otros visores Markdown se ocultan sin aplicar color ni mostrar iconos/gráficos.
- **Gráficos e iconos**: se guardan en la carpeta de assets; si se mueve o borra el archivo, la directiva muestra un texto de reemplazo. Los gráficos grandes se escalan y recortan dentro de los widgets.
- **Firma ad-hoc**: la app está firmada localmente, no está notarizada por Apple; es para uso local.
- **Sin sincronización ni historial de versiones**: los cambios se guardan al instante, pero no hay historial; eliminaciones no se deshacen.
- **Idioma**: interfaz y textos en español.
- **Un solo archivo de datos**: todas las notas viven en `notes.json`; hacé copias de seguridad si son importantes.

---

## 21. Para usuarios avanzados: archivos, compilación y estructura

### 21.1 Estructura del proyecto

```
ApuntesMD/
├── project.yml                          Definición del proyecto para XcodeGen
├── README.md                            Resumen técnico
├── MANUAL_DE_USUARIO.md                 Este manual
├── Shared/
│   ├── Note.swift                       Modelo de nota
│   ├── SharedNoteStorage.swift          Almacenamiento JSON, migración, enlaces y asignación de widgets
│   ├── ColorMarkdown.swift              Parser del colorizador extendido y paleta hexadecimal
│   ├── GraphicMarkdown.swift            Parser de iconos/gráficos y carga de imágenes
│   ├── RichTextToMarkdown.swift         Detección de HTML/RTF del portapapeles
│   ├── HTMLToMarkdown.swift             Conversor HTML → Markdown
│   └── AttributedToMarkdown.swift       Respaldo RTF → Markdown
├── ApuntesMD/                           App anfitriona + editor
│   ├── App/ApuntesMDApp.swift           App, URL scheme, delegado y cierre al cerrar ventana
│   ├── Models/NoteStore.swift           Estado, guardado instantáneo, recarga de widgets
│   ├── Views/EditorView.swift           Interfaz del editor con lengüetas
│   ├── Views/UserManualView.swift       Visor del manual dentro de la app
│   ├── Views/EditorWindowSupport.swift  Fondo y configuración de ventana
│   ├── Views/MarkdownTextView.swift     NSTextView con pegado enriquecido → Markdown
│   ├── Views/MarkdownPreview.swift      Vista previa del Markdown
│   ├── Views/ColorWheelPicker.swift     Selector visual de color RGB
│   ├── Views/IconPickerView.swift       Catálogo modal de iconos (Bootstrap Icons)
│   ├── Assets.xcassets/AppIcon.appiconset/  Icono de la app
│   └── Info.plist                       Generado por XcodeGen
├── ApuntesMDWidget/                     Extensión WidgetKit
│   ├── ApuntesMDWidgetBundle.swift      @main WidgetBundle
│   ├── ApuntesMDWidget.swift            Widget, TimelineProvider, NoteEntry
│   ├── NoteWidgetConfiguration.swift    WidgetConfigurationIntent + DynamicOptionsProvider
│   ├── ApuntesMDWidgetEntryView.swift   Vista del widget y render de Markdown
│   ├── ApuntesMDWidget.entitlements     App Sandbox
│   └── Info.plist                       Generado por XcodeGen
├── Resources/
│   ├── BootstrapIcons.json              Catálogo de 2.079 iconos Bootstrap Icons (MIT)
│   └── BootstrapIcons-LICENSE.txt       Licencia MIT de Bootstrap Icons
├── scripts/
│   ├── build.sh                         Genera proyecto y compila
│   ├── install.sh                       Instala en /Applications y registra widget
│   ├── run.sh                           Abre la app instalada
│   ├── make_dmg.sh                      Genera build/ApuntesMD-1.0.12.dmg (app + manual + licencia)
│   └── make_icon.swift                  Generador del icono
├── ApuntesMD.xcodeproj                  Generado por XcodeGen
└── build/ApuntesMD.app                  Copia compilada
```

### 21.2 Identificadores y configuración

- **Bundle ID app:** `com.dnasta.apuntesmd`
- **Bundle ID widget:** `com.dnasta.apuntesmd.widget`
- **Kind del widget:** `ApuntesMDWidget`
- **Scheme de URL:** `apuntesmd://`
  - `apuntesmd://edit/<uuid>` → abrir una nota
  - `apuntesmd://new` → crear una nota nueva
- **Deployment target:** macOS 26.0
- **Versión:** 1.0.12 (build 13)
- **Firma:** ad-hoc (`CODE_SIGN_IDENTITY: "-"`)
- **Sandbox:** app sin sandbox; extensión de widget con App Sandbox (requisito de WidgetKit)

### 21.3 Compilar y ejecutar

```bash
cd "/Volumes/Externo 1TB/Google Drive/dnasta/DSD/proyectos productos/widgets/ApuntesMD"

./scripts/build.sh     # compila y deja build/ApuntesMD.app
./scripts/install.sh   # instala en /Applications/ApuntesMD.app y registra el widget
./scripts/run.sh       # abre la app

# También con Xcode:
open ApuntesMD.xcodeproj
```

Requisitos de compilación: Xcode y XcodeGen. El script `build.sh` genera automáticamente `ApuntesMD.xcodeproj` a partir de `project.yml`.

### 21.4 Archivos que crea o toca la app a nivel sistema

- `/Applications/ApuntesMD.app` — aplicación instalada.
- Registro de LaunchServices para `ApuntesMD.app` (`lsregister`).
- Registro de la extensión WidgetKit `com.dnasta.apuntesmd.widget` (`pluginkit`).
- `~/Library/Containers/com.dnasta.apuntesmd.widget/` — contenedor de la extensión con `notes.json` y `widget-used.txt`.
- `~/Library/Preferences/` y cachés propias de macOS para la app y la extensión.

Cambios al sistema registrados también en `/Users/dnasta/MODIFICACIONES_MACOS.md`.

### 21.5 Desinstalar

```bash
# 1. Cerrar la app si está abierta
pkill -x ApuntesMD 2>/dev/null || true

# 2. Desregistrar y quitar la app
pluginkit -r "/Applications/ApuntesMD.app/Contents/PlugIns/ApuntesMDWidget.appex" 2>/dev/null || true
rm -rf "/Applications/ApuntesMD.app"

# 3. Opcional: borrar también las notas y datos
rm -rf "$HOME/Library/Containers/com.dnasta.apuntesmd.widget"
```

Si solo querés quitar los widgets, hacelo desde el escritorio con clic derecho → **Quitar widget**; las notas quedan intactas.

### 21.6 Copia de seguridad y restauración

```bash
NOTES="$HOME/Library/Containers/com.dnasta.apuntesmd.widget/Data/Library/Application Support/ApuntesMD/notes.json"

# Respaldar
cp "$NOTES" "$HOME/Desktop/notes-apuntesmd-$(date +%Y%m%d).json"

# Restaurar (con la app cerrada)
cp "$HOME/Desktop/notes-apuntesmd-YYYYMMDD.json" "$NOTES"
```

### 21.7 Reiniciar la asignación automática de widgets

Si querés que la app olvide qué notas ya fueron usadas por widgets:

```bash
rm -f "$HOME/Library/Containers/com.dnasta.apuntesmd.widget/Data/Library/Application Support/ApuntesMD/widget-used.txt"
```

No borra notas; solo reinicia el historial de asignación.

---

## 22. Glosario

- **Markdown:** formato de texto plano con marcas simples (`#`, `**`, `-`, etc.) que se puede convertir a HTML y renderizar.
- **Widget:** componente visual del escritorio gestionado por WidgetKit.
- **Instancia del widget:** cada copia concreta colocada en el escritorio.
- **WidgetKit:** framework de Apple para crear widgets en macOS/iOS.
- **Extensión:** componente `ApuntesMDWidget.appex` embebido en la app que dibuja los widgets.
- **App anfitriona:** `ApuntesMD.app`, la aplicación que contiene la extensión y el editor.
- **Lengüeta:** pestaña dentro del editor que representa una nota.
- **Contenedor de sandbox:** carpeta aislada que macOS asigna a la extensión; allí vive `notes.json`.
- **HTML/RTF:** formatos de texto enriquecido que usan muchas apps al copiar texto.
- **Enlace profundo:** URL `apuntesmd://...` que hace que la app abra una nota concreta.
- **Línea de tiempo (timeline):** mecanismo de WidgetKit para saber qué contenido mostrar y cuándo recargarlo.

---

---

## 23. Licencia

ApuntesMD se distribuye bajo la **GNU General Public License v3.0 (GPL-3.0)**.

- Texto completo de la licencia: [LICENSE](LICENSE)
- Resumen oficial: [https://www.gnu.org/licenses/gpl-3.0.html](https://www.gnu.org/licenses/gpl-3.0.html)
- Copyright © 2026 Dario Nasta

Esta licencia permite usar, estudiar, compartir y modificar el software libremente, siempre que las versiones derivadas se distribuyan bajo la misma licencia y se preserve la autoría original.

**Componentes de terceros:** los iconos incluidos provienen de **Bootstrap Icons 1.13.2** (https://icons.getbootstrap.com/), distribuidos bajo licencia **MIT**; el texto de su licencia está en `Resources/BootstrapIcons-LICENSE.txt` y embebido en la app.

---

*Fin del manual de usuario de ApuntesMD.*
