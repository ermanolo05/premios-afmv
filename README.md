# Premios AFMV

Web de gala y votación para los 9 participantes y las 10 categorías.

## Estado actual
La interfaz ya está subida al repositorio. La votación seguirá desactivada hasta conectar Supabase y cargar la configuración privada.

## Base de datos
1. Crea un proyecto en Supabase.
2. En SQL Editor ejecuta `supabase/schema.sql`.
3. Ejecuta el archivo privado `supabase/afmv-private-setup.sql` que se entrega por separado. **No lo subas a GitHub ni lo compartas públicamente.**
4. Facilita al administrador la URL del proyecto y la clave pública `anon` (nunca `service_role`). Se integrarán en la web para que todos los participantes puedan votar sin configurar nada en sus móviles.

## Publicación
En GitHub: Settings → Pages → Build and deployment → Source → GitHub Actions. Guarda los cambios. El workflow de este repositorio publicará automáticamente la web en cada actualización de `main`.

## Privacidad
La tabla de papeletas no almacena el identificador del votante. La tabla de participaciones se mantiene separada para impedir votos duplicados. Esto no es anonimato criptográfico frente al administrador del proyecto o el proveedor de infraestructura.

## Seguridad
No publiques códigos de votación, claves privadas, archivos `.env` ni el SQL de configuración privada. La clave `anon` de Supabase es pública por diseño; la clave `service_role` nunca debe llegar al navegador.
