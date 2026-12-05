# JOMI Joyería

Sitio web adaptable a teléfonos y computadores, inspirado en el logo de JOMI: verde esmeralda, negro y dorado.

## Abrir el sitio

Abre `index.html` en un navegador. La imagen de marca se encuentra en `assets/logo-jomi.png`.

## Administrar mercancía

El panel privado está al final de la página, en **Administrar catálogo**. Después de conectar Supabase, el administrador inicia sesión para agregar, editar o eliminar productos con nombre, categoría (incluida **Dijes**), precio opcional, unidades disponibles, descripción y una foto JPG, PNG o WebP de hasta 5 MB. En anillos puede marcar las tallas enteras disponibles de la 3 a la 14; en cadenas, los largos disponibles de 40 a 65 cm cada 5 cm. También puede indicar si el producto es **Oro 18K nacional** u **Oro italiano 750**. Si las unidades quedan en 0, la página muestra **Agotado** y desactiva la compra; si el campo se deja vacío, pide confirmar disponibilidad. Las categorías muestran el número de productos publicados. Las opciones de talla y largo se incluyen en el pedido de WhatsApp. Los cambios se guardan en la base de datos compartida y se reflejan en la vitrina pública.

La sección **Envíos** publica tarifas de $25.000 COP para Cali y su área metropolitana, y $35.000 COP para Bogotá y el resto de Colombia. El plazo estimado se confirma por WhatsApp antes de aceptar cada pedido.

En **Mi cuenta**, los clientes pueden crear una cuenta e iniciar sesión. Las cuentas nuevas tienen rol de cliente y no pueden modificar productos ni campañas. Las cuentas administradoras se validan en Supabase antes de mostrar el panel.

El panel también permite crear, editar y eliminar campañas promocionales, con descripción, imagen o video, fechas, publicación y unidades disponibles opcionales. Para agregar una promoción, inicia sesión en **Administrar catálogo**, carga la imagen o el video MP4/WebM, completa el título y la descripción, define las fechas y deja marcada **Publicar campaña**. Las campañas publicadas se muestran como activas, próximas o en el archivo según sus fechas. Las imágenes aceptadas son JPG, PNG o WebP de hasta 5 MB; los videos MP4 o WebM pueden pesar hasta 25 MB.

Para restablecer la contraseña, abre **Authentication > Users** en Supabase, selecciona el usuario y pulsa **Send password recovery**. El enlace abre el formulario de JOMI para ingresar y confirmar una contraseña nueva. No compartas el enlace de recuperación.

## Carrito de compra

Los clientes pueden agregar productos, cambiar cantidades y conservar el carrito en el mismo navegador. El subtotal suma solo los productos que tienen precio; si ninguno tiene precio, muestra que está pendiente de confirmar. El botón de finalizar abre WhatsApp con el pedido preparado para que el cliente lo revise y lo envíe. El sitio no procesa pagos en línea.

Para activar el catálogo compartido, las cuentas y las campañas:

1. Crea un proyecto en Supabase.
2. Crea o conserva las cuentas administradoras autorizadas de JOMI en **Authentication > Users**. El SQL asigna el rol de administrador a las dos cuentas predefinidas por sus identificadores; las demás cuentas reciben rol de cliente. No compartas contraseñas ni tokens.
3. En **SQL Editor**, ejecuta el contenido actualizado de `supabase-setup.sql`. Esto configura perfiles y roles, tablas de productos y campañas, opciones de tallas, largos, materiales y existencias, reglas de acceso e imágenes y videos públicos de campañas. Si ya usabas el catálogo, vuelve a ejecutar el SQL para aplicar la configuración; las columnas de opciones se agregan sin borrar los productos existentes y la etiqueta anterior genérica de oro se actualiza a Oro 18K nacional. Las existencias existentes quedan sin definir hasta que se ingresen desde el panel.
4. En la configuración de API del proyecto, copia la **Project URL** y la clave pública **publishable** (o la clave heredada **anon**) en `supabase-config.js`.
5. Habilita el registro de usuarios en **Authentication** para que los clientes puedan crear sus cuentas. Comprueba también el correo de confirmación y las URL de retorno permitidas para el dominio publicado.
6. Publica `index.html`, `supabase-config.js` y la carpeta `assets` juntas en un alojamiento HTTPS, por ejemplo GitHub Pages. Abre esa dirección para iniciar sesión y gestionar productos y campañas.

La URL y la clave pública `publishable`/`anon` están diseñadas para uso en el navegador; las reglas de acceso limitan los cambios a usuarios autenticados. La página envía la clave pública en `apikey` y, tras iniciar sesión, usa el token de sesión en `Authorization`. **Nunca pegues una clave `secret`/`service_role` en la página, en GitHub ni en el chat.** La cuenta de administración solo debe usarse en un dispositivo de confianza; cierra sesión al terminar.

## Antes de publicar

- El contacto de JOMI está configurado como **311 867 3261** para llamadas y WhatsApp. Este número se muestra públicamente.
- Las imágenes y nombres de ejemplo son referencias mientras Supabase no esté conectado; al activar el catálogo se reemplazan por la mercancía que agregues desde el panel.
- Instagram está enlazado como **@jomi.joyeria38**. Agrega el horario de atención cuando esté definido.
- Añade opiniones reales únicamente con autorización de sus autores.

No se procesan pagos en línea. PayU queda pendiente hasta que JOMI tenga una cuenta comercial y pueda configurar sus credenciales de forma segura.
