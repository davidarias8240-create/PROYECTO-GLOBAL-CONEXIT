# PROYECTO-GLOBAL-CONEXIT

## Despliegue en Hostinger

El frontend se compila desde `mini-erp` con `npm run build`. Vite genera el sitio en `dist/` en la raíz del repositorio; el `.htaccess` raíz lo sirve en `/` y deja las rutas `/backend` para PHP. Si el despliegue de Git no ejecuta el build, incluye en el repositorio el contenido generado en `dist/`.

El frontend usa `/backend` en el mismo origen. Para desarrollo, ejecuta `npm run dev` desde `mini-erp`; Vite reenvía las solicitudes a XAMPP en `http://localhost/PROYECTO-GLOBAL-CONEXIT/backend`. Si la carpeta del proyecto bajo `htdocs` tiene otro nombre, configura `VITE_PHP_PROJECT_PATH` con su ruta URL, por ejemplo `/mi-proyecto`.

## Conexión a MySQL en producción

La conexión PHP se configura con las variables de entorno `DB_HOST`, `DB_NAME`, `DB_USER` y `DB_PASS`, o con un archivo privado `backend/config/database.local.php` basado en `backend/config/database.local.php.example`. En Hostinger, copia ese archivo directamente al servidor y completa los valores que aparecen en **Bases de datos MySQL** en hPanel; usa el nombre completo de base de datos y usuario que muestra Hostinger (incluido el prefijo). No subas el archivo privado al repositorio. Si se definen variables de entorno, tienen prioridad sobre el archivo.

Al instalar el esquema, selecciona primero la base de datos correcta en phpMyAdmin y luego importa `mini-erp/Database/datos_dashboard.sql`. El archivo crea las tablas en la base seleccionada; no crea ni cambia a una base llamada `global_conexit`, porque Hostinger asigna nombres con prefijo. Para las migraciones existentes, selecciona esa misma base en phpMyAdmin o sustituye `global_conexit` en los comandos CLI por su nombre completo.

Si la API devuelve un error de conexión, revisa el log de errores de PHP en Hostinger para ver la causa MySQL sin exponerla en la respuesta del navegador. La base instalada debe incluir `admin_bajas`, definida en `datos_dashboard.sql`, para consultar los registros archivados.

## Correo saliente con PHPMailer

Instala las dependencias desde la raíz del proyecto:

```powershell
composer install
```

En XAMPP, si Composer indica que falta ZIP, habilita `extension=zip` en `C:\xampp\php\php.ini` o ejecútalo temporalmente así:

```powershell
C:\xampp\php\php.exe -d extension=zip C:\ProgramData\ComposerSetup\bin\composer.phar install
```

Copia `backend\config\mail.local.php.example` como `backend\config\mail.local.php` y completa los datos SMTP del proveedor de correo. El archivo local está excluido de Git; no lo agregues al repositorio. También puedes definir `SMTP_HOST`, `SMTP_PORT`, `SMTP_USERNAME`, `SMTP_PASSWORD`, `SMTP_FROM_EMAIL`, `SMTP_FROM_NAME`, `SMTP_NOTIFICATION_EMAIL`, `SMTP_ENCRYPTION`, `SMTP_DEBUG` y `PASSWORD_RESET_BASE_URL` en el entorno del servidor; estas variables prevalecen sobre el archivo local. Usa `tls` con puerto 587 o `ssl` con puerto 465, según lo que indique tu proveedor. Para recibir las solicitudes en otro buzón, configura `notification_email` o `SMTP_NOTIFICATION_EMAIL`; si se omite, se usa el usuario SMTP. El solicitante también recibe una copia en el correo que registró. Para Gmail, usa una contraseña de aplicación con verificación en dos pasos, no la contraseña normal de la cuenta. El helper elimina los espacios de formato de las contraseñas de aplicación de Gmail.

Para diagnosticar temporalmente SMTP, configura `smtp_debug` como `true` en `backend\config\mail.local.php` o `SMTP_DEBUG=true` en el entorno PHP, genera una solicitud y revisa el log de errores de PHP. El diagnóstico registra las respuestas del servidor y no los comandos enviados por el cliente ni la contraseña. Desactiva esta opción después de la prueba.

El endpoint guarda la solicitud y luego intenta enviar por separado el aviso interno y la confirmación al cliente. Un problema de correo se registra en el log de PHP y no cambia el resultado del registro; la respuesta indica si se envió el correo al cliente y muestra la referencia para evitar solicitudes duplicadas. Revisa el log del servidor para corregir cualquier error SMTP.

Desde un endpoint PHP, carga `backend/config/mailer.php` y llama:

```php
enviarCorreo("destinatario@dominio.com", "Asunto", "<p>Mensaje</p>");
```

La función lanza una excepción si falta configuración o si PHPMailer no puede enviar el correo; captura ese error en el endpoint que la invoque.

## Recuperación de contraseña

Aplica una sola vez la migración de recuperación antes de habilitar los formularios:

```powershell
Get-Content -Raw .\mini-erp\Database\migracion_recuperacion_contrasena.sql | & C:\xampp\mysql\bin\mysql.exe -u root -p
```

Configura `password_reset_base_url` en `backend\config\mail.local.php` con el origen HTTPS canónico del sitio, por ejemplo `https://globalconexit.tech` (en desarrollo puede ser `http://localhost:5173`). También puedes configurar `PASSWORD_RESET_BASE_URL` en el entorno de PHP; si están definidas ambas opciones, prevalece la variable de entorno. En producción, sube `mail.local.php` al servidor Hostinger dentro de `backend/config/`; los archivos locales no se publican automáticamente. Esta URL es el dominio público de la aplicación que recibirán todos los usuarios en el enlace, no una URL individual. Los correos de recuperación reutilizan PHPMailer y las variables SMTP descritas arriba. Los enlaces vencen en 30 minutos, son de un solo uso y se invalidan al solicitar uno nuevo. Se limita cada IP a 10 solicitudes por hora; la respuesta no revela si el correo pertenece a una cuenta activa del rol solicitado.

Para capturar correos localmente, configura PHPMailer con `SMTP_HOST=127.0.0.1`, `SMTP_PORT=1025`, `SMTP_ENCRYPTION=none` y `SMTP_FROM_EMAIL=pruebas@example.test`. La opción `none` se acepta únicamente para SMTP local sin autenticación; puede usarse con Mailpit u otro servidor SMTP de pruebas. No uses esa opción en producción.

## Ciclos y facturación automática

Administra las reglas recurrentes desde **Ciclos de facturación**. Los períodos se crean automáticamente al generar una factura; no se deben insertar manualmente. Aplica `mini-erp\Database\migracion_ciclos_facturacion.sql` sobre una base existente antes de usar el módulo. La migración conserva la relación de `factura.id_periodo` y los períodos históricos; los registros históricos quedan sin ciclo asociado y las nuevas filas requieren ciclo, año y mes.

En una base que ya tenía ciclos instalados, aplica una sola vez `mini-erp\Database\migracion_fechas_servicio_factura.sql` y luego `mini-erp\Database\migracion_generacion_facturas.sql`. La segunda migración registra el indicador y los días prorrateados, el concepto de factura y la unicidad por contrato/período; completa las facturas existentes a partir de la fecha de activación (`contrato.fecha_inicio`) y conserva sus montos históricos. En **Generar Facturas**, selecciona ciclo y mes/año, revisa la vista previa y genera facturas individuales o masivas; el backend asigna el número automáticamente y omite contratos con una factura que ya cubra el período. La fecha de emisión no interviene en la elegibilidad ni en el prorrateo.

El proceso de facturación automática se ejecuta desde PHP CLI, no al abrir el panel. Primero valida el resultado sin escribir en la base de datos:

```powershell
C:\xampp\php\php.exe C:\xampp\htdocs\PROYECTO-GLOBAL-CONEXIT\backend\facturas\generar_automaticas.php --dry-run
```

Para registrar las facturas, ejecútalo con `--execute`. El proceso usa el ciclo activo y su precio actual de plan; crea el período técnico y la factura pendiente con vencimiento calculado desde la fecha de emisión. Si hay más de un ciclo activo, selecciona uno mediante `GLOBAL_CONEXIT_BILLING_CYCLE_ID`. Al activar el prorrateo, el primer período se cobra proporcionalmente a los días activos; si se desactiva, los contratos elegibles se cobran por el valor completo del ciclo.

Para automatizarlo en Windows, crea una tarea diaria en el Programador de tareas:

- **Programa:** `C:\xampp\php\php.exe`
- **Argumentos:** `C:\xampp\htdocs\PROYECTO-GLOBAL-CONEXIT\backend\facturas\generar_automaticas.php --execute`
- **Iniciar en:** `C:\xampp\htdocs\PROYECTO-GLOBAL-CONEXIT`

La tarea no se registra automáticamente. Antes de habilitarla, revisa la simulación y confirma el ciclo activo. El proceso puede repetirse con seguridad: bloquea el contrato durante la generación y no factura días ya facturados.

## Permisos de técnicos e historial del cliente

En bases existentes, aplica una sola vez la migración antes de desplegar estos cambios:

```powershell
Get-Content -Raw .\mini-erp\Database\migracion_historial_interacciones_cliente.sql | & C:\xampp\mysql\bin\mysql.exe -u root -p global_conexit
```

La migración conserva las interacciones actuales, las vincula con el cliente del ticket y permite registrar historial de cliente sin ticket. Asesores comerciales pueden crear órdenes de servicio; técnicos pueden consultar órdenes asignadas o sin asignar y avanzar sus estados siguiendo las validaciones de agenda y resultado. Los cambios de clientes, servicios, soporte y facturación se agregan al historial del cliente; las gestiones de órdenes y tickets requieren una observación.

## Idempotencia de pagos

Los pagos nuevos usan una clave de idempotencia para evitar duplicados si se reenvía la misma solicitud. En instalaciones existentes, aplica una sola vez la migración antes de registrar pagos desde el panel:

```powershell
Get-Content -Raw .\mini-erp\Database\migracion_pagos_idempotencia.sql | & C:\xampp\mysql\bin\mysql.exe -u root -p
```

La migración agrega la columna y el índice único a `global_conexit`; los pagos existentes se conservan sin cambios.

## Pagos de facturas con Wompi

El portal de clientes inicia los pagos con el Widget oficial de Wompi. La llave pública, la firma de integridad y el saldo en centavos los entrega el backend; la factura solo se marca pagada después de validar el webhook `transaction.updated` y consultar la transacción directamente en la API de Wompi. `backend/clientes/pagar_simulado.php` está deshabilitado y responde `410`.

Antes de habilitar los pagos en una base existente, aplica la migración que crea los intentos de pago (los intentos pendientes no se insertan en `pago`):

```powershell
Get-Content -Raw .\mini-erp\Database\migracion_pagos_wompi.sql | & C:\xampp\mysql\bin\mysql.exe -u root -p
```

En una instalación nueva, la tabla también está incluida en `mini-erp\Database\datos_dashboard.sql`. Habilita la extensión PHP `curl` para que el webhook pueda verificar cada ID de transacción con la API de Wompi.

Define estas variables en la configuración privada del servidor web o del sistema operativo; no las pongas en Vite, el frontend, `.htaccess` versionado ni en el repositorio. Reinicia Apache/PHP después de cambiarlas:

| Variable | Uso |
| --- | --- |
| `WOMPI_ENVIRONMENT` | `sandbox` o `production`; controla el ambiente en que el portal inicia pagos. Por defecto es `sandbox`. |
| `WOMPI_SANDBOX_PUBLIC_KEY` | Llave pública Sandbox (`pub_test_...`). |
| `WOMPI_SANDBOX_INTEGRITY_SECRET` | Secreto de integridad Sandbox. |
| `WOMPI_SANDBOX_EVENTS_SECRET` | Secreto de eventos Sandbox. |
| `WOMPI_PRODUCTION_PUBLIC_KEY` | Llave pública Producción (`pub_prod_...`). |
| `WOMPI_PRODUCTION_INTEGRITY_SECRET` | Secreto de integridad Producción. |
| `WOMPI_PRODUCTION_EVENTS_SECRET` | Secreto de eventos Producción. |

El servidor selecciona las llaves de inicio según `WOMPI_ENVIRONMENT`; los webhooks se validan con el secreto correspondiente al `environment` firmado en cada evento (`test` o `prod`). Se puede dejar la configuración de Producción definida sin activarla; no cambies `WOMPI_ENVIRONMENT` a `production` hasta que terminen las pruebas y el sitio use HTTPS.

### Registrar el webhook

1. Publica el backend en una URL HTTPS accesible desde internet.
2. En el Dashboard de Comercios de Wompi, selecciona el ambiente Sandbox y registra como URL de eventos `https://<tu-dominio>/backend/webhooks/wompi.php`.
3. Suscribe el evento `transaction.updated` y configura `WOMPI_SANDBOX_EVENTS_SECRET` con el secreto de eventos Sandbox del Dashboard.
4. Para Producción, registra por separado esa URL en el ambiente Producción y configura su secreto distinto en `WOMPI_PRODUCTION_EVENTS_SECRET`. Wompi mantiene URLs de eventos separadas por ambiente.

El webhook valida el checksum con las propiedades y el timestamp del evento, y contrasta el ID, referencia, estado, moneda y monto con la consulta servidor-a-servidor de la transacción. Los eventos repetidos no duplican el pago; si hay un intento pendiente, la factura no admite otro hasta que Wompi comunique un estado final.

### Prueba manual en Sandbox

1. Aplica la migración, configura las tres variables `WOMPI_SANDBOX_*`, verifica que `WOMPI_ENVIRONMENT=sandbox` y reinicia el servidor.
2. Configura la URL HTTPS del webhook en el ambiente Sandbox y confirma que PHP tenga cURL habilitado.
3. Crea o selecciona una factura real de prueba con saldo pendiente y entra al portal con su cuenta de cliente.
4. Pulsa **Pagar factura**. Comprueba que se abra el Widget modal y completa una transacción con los datos de prueba publicados por Wompi para Sandbox.
5. Al cerrar el Widget, el portal debe mostrar **Pago pendiente de confirmación**. No debe mostrar la factura pagada hasta que Wompi envíe el webhook válido.
6. Después de recibir `transaction.updated` con estado `APPROVED`, recarga el portal y verifica que el saldo sea cero, la factura esté pagada y exista un único pago `REGISTRADO`. Reenvía el mismo evento desde las herramientas Sandbox para comprobar que no se duplica.
7. Repite con una transacción rechazada o pendiente: no debe crearse un pago confirmado ni cambiar el saldo/estado de la factura. Los intentos pendientes bloquean un segundo cobro hasta recibir un estado final.

No se almacenan datos de tarjeta ni se crean cobros recurrentes. El cliente inicia cada pago individualmente desde su factura.
