# SoloTerrenos

Marketplace de terrenos en México. Los vendedores (colaboradores) pagan una suscripción con Stripe para publicar; un panel de administración modera las publicaciones. Todo el código, comentarios, commits y textos de la UI están en **español**.

## Estructura

| Carpeta | Stack | Producción |
|---|---|---|
| `backend/` | Node + Express 5 (CommonJS), `pg` sin ORM, JWT en cookie `token`, Multer, Socket.IO, Stripe | Render (`soloterrenos-api.onrender.com`) |
| `frontend/` | Next.js 16 (App Router), React 19, TypeScript, Tailwind 4, Leaflet | Vercel (`solo-terrenos-web-proyect.vercel.app`) |
| Base de datos | PostgreSQL 17 en Supabase (Session pooler, SSL) | — |

- Backend: `routes/*.routes.js` → `controllers/*.controller.js`; lógica de suscripciones en `services/suscripciones.service.js`. SQL escrito a mano con `pool.query` (`db.js`).
- Middlewares: `auth.middleware.js` (JWT), `roleMiddleware.js` (`roleMiddleware("admin", "colaborador")`), `suscripcion.middleware.js`, `upload*.js` (Multer).
- Frontend: llamadas al API con `apiFetch` de `frontend/src/lib/api.ts` (envía cookies; un 401 redirige a `/login`). Imágenes con `getImageUrl()`. Sesión en `context/AuthContext.tsx`.
- Roles en `usuarios.rol`: `admin`, `colaborador`, `usuario`. Áreas del frontend: `app/admin`, `app/colaborador`, `app/usuario`.
- Estados de `terrenos.estado`: `pendiente`, `aprobado`, `rechazado`, `pausado`, `oculto_suscripcion`, `eliminado` (borrado lógico).

## Desarrollo local

Requisitos: Node 24, PostgreSQL local con la base `soloterrenos`.

```powershell
npm --prefix backend install
npm --prefix frontend install
npm --prefix backend run dev                 # http://localhost:5000
npm --prefix frontend run dev -- -p 3001     # http://localhost:3001
```

- El puerto 3000 suele estar ocupado por otro proyecto; el frontend local usa **3001**. CORS acepta el origen de `FRONTEND_URL`, así que debe coincidir.
- No hay tests. Lint del frontend: `npm --prefix frontend run lint`.

### Variables de entorno (no se versionan)

`backend/.env`: `PORT`, `NODE_ENV`, `FRONTEND_URL`, `BACKEND_URL`, `DATABASE_URL`, `DB_SSL` (`false` local, `true` Supabase), `JWT_SECRET`, `STRIPE_SECRET_KEY`, `STRIPE_WEBHOOK_SECRET`; opcionales `SEED_ADMIN_*` para `npm run seed:admin`.
`frontend/.env.local`: `NEXT_PUBLIC_API_URL`, opcional `NEXT_PUBLIC_MAPBOX_ACCESS_TOKEN`.

El backend no arranca sin `DATABASE_URL` ni `STRIPE_SECRET_KEY` (pueden ser de relleno en local si no se prueban pagos).

## Base de datos

- `backend/database/schema.sql`: esquema completo de `public` (19 tablas, sin datos). Fuente de verdad para recrear la base.
- `backend/database/migrations/`: cambios incrementales. **Todo cambio de esquema** (tabla, columna, índice) se agrega como migración nueva numerada y se refleja en `schema.sql`.
- `backend/database/habilitar_rls.sql`: activa RLS en todas las tablas de `public`. **Ejecutarlo en Supabase después de crear cualquier tabla nueva**; sin RLS la Data API de Supabase expone la tabla con la clave anon. El backend no se ve afectado (el rol `postgres` tiene `BYPASSRLS`).
- `sepomex_completo` (~158 mil filas) es el catálogo de códigos postales; lo usa `/api/sepomex/:cp`.
- Los respaldos con datos contienen información personal: nunca dentro del repositorio.

## Producción y despliegue

- Push a `main` despliega automáticamente (Render instala con `npm install`; `node_modules` no se versiona).
- Stripe: el webhook (`/api/stripe/webhook`) va registrado **antes** de `express.json()` en `server.js` porque necesita el body sin parsear. No mover.
- La cookie de sesión `token` usa `sameSite: "none"` + `secure: true` porque frontend y API están en dominios distintos.
- **Imágenes subidas** se guardan en `backend/uploads/` del servidor de Render, cuyo disco se borra en cada despliegue: las subidas en producción se pierden. Pendiente migrarlas a Supabase Storage.
- `next.config.ts` lista los hosts permitidos para `next/image`; si cambia el dominio del API, actualizarlo.

## Pendientes conocidos

- Páginas enlazadas en `components/admin/adminSidebar.tsx` que aún no existen (404): blog, configuracion, conversaciones, documentos-legales, leads, notificaciones, perfil, suscripciones/historial, suscripciones/trials, tipos, users/clientes, users/etiquetas, zonas.
- 11 imágenes de terrenos referenciadas en `terreno_imagenes` ya no existen en ningún lado.
- `backend/uploads/` y `.DS_Store` siguen versionados.
