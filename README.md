# Andrómeda 4 · Landing del Equipo 4

## Publicar en GitHub Pages
1. Crea un repositorio nuevo en GitHub (por ejemplo `equipo4`).
2. Sube TODO el contenido de esta carpeta (no la carpeta contenedora): `index.html`, `css/`, `js/`, `assets/`.
3. Ve a **Settings → Pages**, en *Source* elige **Deploy from a branch**, rama **main** y carpeta **/ (root)**. Guarda.
4. En 1 o 2 minutos tu sitio estará en `https://TU-USUARIO.github.io/equipo4/`.

## Qué editar
En `index.html` busca los comentarios `EDITA AQUÍ`: descripción del proyecto, nombres de integrantes y enlaces de entrega.
La fecha del cronómetro está en `js/main.js` (30 de noviembre, 23:59:59).

## Ventanas de lanzamiento
La sección *Ventanas de lanzamiento* lee `config.js` directamente de https://echucuan.github.io/rocketTecSinaloa2026/ , así que se actualiza sola cuando esa página cambie sus ventanas. Si esa página no responde, usa una copia de respaldo en `js/launch.js`.

## Secciones pendientes
Los espacios con borde punteado y la etiqueta "Pendiente" (clase `slot` en `index.html`) son los contenidos que faltan.
Cuando tengas el material, sustituye ese bloque por tu imagen, video o texto. Las métricas de la sección 09 muestran "—" hasta que haya datos reales.

## Archivos
- `assets/`: imágenes (logo, fotos, gráficas de RPL, diseño del cohete).
- `assets/datos/`: script de MATLAB y CSV de la simulación (descargables desde la sección 06).
- Las gráficas del vuelo se cambian entre "Vuelo completo" y "Ascenso" con `js/graficas.js`.

## Visor 3D, videos y fotos
- Los modelos STL están en `assets/modelos/` (ojiva.stl, aletas.stl); el visor usa three.js incluido en `js/vendor/` (no necesita internet) y se controla en `js/visor3d.js`.
- Para añadir otra pieza: copia el .stl a `assets/modelos/`, añade un botón con `data-pieza` en `index.html` y una entrada en `piezas` de `js/visor3d.js`.
- Videos (MP4 H.264) y portadas en `assets/video/`.
