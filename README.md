# Ratewarma

*Tu ranking personal de shawarma. Sin vueltas.*

**App publicada:** https://ignaciolede.github.io/Ratewarma/ (GitHub Pages, rama `main`). Se instala en el teléfono desde el navegador: en iPhone, Safari → Compartir → *Agregar a inicio*; en Android, Chrome → menú → *Instalar app*.

Hermana de [Directo al grano](https://github.com/ignaciolede/DirectoAlGrano): mismo sistema (ranking, mapa, wishlist, diario, comunidad), pero para shawarma. HTML, CSS y JS sin build; Leaflet y Supabase JS por CDN.

## Supabase: compartido con Directo al grano

Usa **el mismo proyecto de Supabase** que Directo al grano (`js/config.js` tiene la misma URL y anon key). Eso da, sin configurar nada más:

- **La misma cuenta**: entrás con el mismo mail y contraseña, y tu @usuario es el mismo.
- **La clave de Google** (`GOOGLE_MAPS_KEY`) y la función `maps-link` que ya están deployadas: buscar en Google Places y leer links de Google Maps funciona igual.

Las reviews de shawarma van en tablas propias (`rw_spots`, `rw_visits`, `rw_wishlist`) y no se mezclan con las de café.

### Lo único que hay que hacer una vez

1. **Crear las tablas**: en Supabase → **SQL Editor** → New query → pegá todo `supabase/ratewarma.sql` → **Run**. Se puede correr de nuevo sin romper nada. (Hasta que se corra, la app avisa "Falta crear las tablas".) Si lo corriste antes de que las notas aceptaran decimales, corré también `supabase/decimales.sql`.
2. **Links de los mails** (opcional, para confirmar cuenta o recuperar contraseña desde Ratewarma): en **Authentication → URL Configuration → Redirect URLs**, agregá `https://ignaciolede.github.io/Ratewarma/`. Sin esto, esos links vuelven a Directo al grano (la cuenta sirve igual en las dos).

`supabase/functions/maps-link/index.ts` es una copia de referencia de la función que ya está deployada; no hace falta volver a deployarla.

## Abrirla en la compu

```bash
npx serve .
# o
python -m http.server 8000
```

y entrá a `http://localhost:3000/` (o `:8000`).

## Qué se puntúa

1. **Nota 1–10, con hasta dos decimales** (8,75; obligatoria): ordena el ranking. Bandas: 9–10 **De culto**, 7–8 **Vuelvo seguro**, 5–6 **Zafa**, 1–4 **No vuelvo**.
2. **Aspectos en fueguitos 1–5** (opcionales): Carne, Pan, Salsas, Tamaño, Precio/calidad. No suman a la nota: la explican.
3. **¿De qué?**: pollo, carne, cordero, mixto, falafel, kafta. **¿Cómo vino?**: pan árabe, lafa, al plato, box, baguette, durum.
4. **La review**: texto libre, solo lo ves vos.
5. **¿Pediste algo más?**: papas, hummus, baklava… con nota propia.
6. **Ubicación**: buscador (OpenStreetMap + Google), mapa y pin.

Cada vuelta a un lugar es una visita; la nota del ranking es el promedio.

## Marca

- **Logo**: el trompo (el cono de carne en su espada), en `design-system/assets/Logos/`. `mark.svg` en color, `mark-light.svg` sobre el color de marca o en oscuro, `app-icon.svg` el ícono de la app.
- **Temas**: **Pita** (claro) y **Brasa** (oscuro). Color de acción: brasa naranja. Cúrcuma para la banda 7–8. Verde perejil = pendiente (Wishlist).
- **Tipografía**: Bricolage Grotesque para títulos y puntajes, Instrument Sans para el resto.
- **Voz**: rioplatense, voseo, frases cortas, coma decimal (8,5), sin emoji.

## Archivos

- `index.html`, `app.css`: entrada, tab bar y layout.
- `design-system/`: tokens (`tokens.css`), componentes `rw-` (`components/bundle.css`) e íconos/logo (`components/bundle.js`, `window.Ratewarma`).
- `js/config.js`: Supabase. `js/store.js`: sesión, datos y ranking. `js/geo.js`: búsqueda (Photon + Google). `js/map.js`: Leaflet. `js/app.js`: router y pantallas.
- `manifest.webmanifest`, `sw.js`, `icons/`: app instalable que abre sin señal.
- `supabase/ratewarma.sql`: tablas, seguridad (RLS) y funciones de comunidad (`rw_search_users`, `rw_user_ranking`, `rw_global_ranking`).
