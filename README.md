# JOMI Joyería

Sitio web adaptable a teléfonos y computadores, inspirado en el logo de JOMI: verde esmeralda, negro y dorado.

## Abrir el sitio

Abre `index.html` en un navegador. La imagen de marca se encuentra en `assets/logo-jomi.png`.

## Administrar mercancía

El panel privado está al final de la página, en **Administrar catálogo**. Después de conectar Supabase, el administrador inicia sesión para agregar, editar o eliminar productos con nombre, categoría, precio opcional, descripción y una foto JPG, PNG o WebP de hasta 5 MB. Los cambios se guardan en la base de datos compartida y se reflejan en la vitrina pública.

Para restablecer la contraseña, abre **Authentication > Users** en Supabase, selecciona el usuario y pulsa **Send password recovery**. El enlace abre el formulario de JOMI para ingresar y confirmar una contraseña nueva. No compartas el enlace de recuperación.

## Carrito de compra

Los clientes pueden agregar productos, cambiar cantidades y conservar el carrito en el mismo navegador. El botón de finalizar prepara el pedido y lo envía por WhatsApp. Cuando un producto no tiene precio, se marca para confirmar con JOMI. El sitio no procesa pagos en línea.

Para activar el catálogo compartido:

1. Crea un proyecto en Supabase.
2. En **SQL Editor**, ejecuta el contenido de `supabase-setup.sql`. Esto crea la tabla de productos, las reglas de acceso y el espacio público para fotos. Si ya tenías Supabase configurado, ejecútalo de nuevo para habilitar las categorías nuevas.
3. En **Authentication**, crea la cuenta del administrador de JOMI. Después desactiva el registro público de usuarios; así, visitantes no podrán crear cuentas para administrar la tienda. Si necesitas más administradores, crea sus cuentas desde Supabase.
4. En la configuración de API del proyecto, copia la **Project URL** y la clave pública **publishable** (o la clave heredada **anon**) en `supabase-config.js`.
5. Publica `index.html`, `supabase-config.js` y la carpeta `assets` juntas en un alojamiento HTTPS, por ejemplo GitHub Pages. Abre esa dirección para iniciar sesión y gestionar el catálogo.

La URL y la clave pública `publishable`/`anon` están diseñadas para uso en el navegador; las reglas de acceso limitan los cambios a usuarios autenticados. La página envía la clave pública en `apikey` y, tras iniciar sesión, usa el token de sesión en `Authorization`. **Nunca pegues una clave `secret`/`service_role` en la página, en GitHub ni en el chat.** La cuenta de administración solo debe usarse en un dispositivo de confianza; cierra sesión al terminar.

## Antes de publicar

- El contacto de JOMI está configurado como **311 867 3261** para llamadas y WhatsApp. Este número se muestra públicamente.
- Las imágenes y nombres de ejemplo son referencias mientras Supabase no esté conectado; al activar el catálogo se reemplazan por la mercancía que agregues desde el panel.
- Agrega el horario de atención y las redes sociales cuando estén definidos.
- Añade opiniones reales únicamente con autorización de sus autores.

No se procesan pagos en línea.
