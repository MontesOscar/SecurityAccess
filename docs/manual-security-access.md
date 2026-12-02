# Manual de Security Access

Este documento es para una persona que va a encender el sistema, usarlo y dejarlo instalado en un teléfono. No hace falta saber programar. Cada paso dice qué abrir, qué escribir y qué debe aparecer en pantalla.

Security Access controla quién entra y quién sale de una residencial. Hay tres roles:

| Rol | Quién es en la demostración | Qué puede hacer |
|---|---|---|
| Administrador | Ana | Viviendas, usuarios, auditoría y reporte de accesos |
| Residente | Luis | Invitaciones con código QR, historial de visitas y notificaciones |
| Guardia | Marta | Registrar entrada, registrar salida y ver quién sigue dentro |

El saludo de la app usa el primer nombre: «Hola, Ana», «Hola, Luis» o «Hola, Marta».

Hay una cuarta cuenta, de residente inactivo, solo para comprobar que una cuenta desactivada no puede entrar. Los correos y las contraseñas de demostración están en un archivo local, `docs/cuentas-demostracion.txt`. Ese archivo no se sube a GitHub y no se pega en este manual. En las fotos los campos de contraseña van vacíos.

## 1. Cómo está armado

El teléfono no abre MySQL. La aplicación habla con un programa intermedio, la API, y esa API es la única que escribe en la base.

1. **MySQL** guarda los datos. En esta computadora el servicio se llama `MySQL80` y escucha en `127.0.0.1`, puerto `3306`.
2. **La API** es un programa de Dart que vive en la carpeta `servidor`. Escucha en el puerto `8080`.
3. **La app** es la pantalla que usa la persona. Puede correr en Chrome, para probar, o instalarse en un teléfono Android.

Si se cierra la app, lo que ya se guardó sigue en MySQL mientras MySQL y la API sigan encendidos. Si la API está apagada, el inicio de sesión dice: «Sin conexión. Revisa tu red e intenta de nuevo.»

La contraseña de MySQL está en `servidor/config.json`. No se copia a este manual ni al repositorio. `servidor/config.example.json` trae una contraseña de ejemplo; la API la rechaza a propósito.

## 2. Encender el sistema

Hazlo en este orden.

### 2.1 MySQL

Abre Servicios de Windows y confirma que `MySQL80` está en ejecución. Si está detenido, inícialo.

### 2.2 La API

Abre PowerShell en la carpeta `servidor` y ejecuta:

```powershell
dart run bin/servidor.dart
```

Tiene que aparecer `API en http://0.0.0.0:8080`. Deja esa ventana abierta. Si el puerto ya está ocupado, cierra la API anterior y vuelve a lanzarla.

La primera vez, la API crea las tablas que falten y deja las cuatro cuentas de demostración si su correo todavía no existe. No borra una vivienda, una invitación o una visita que ya esté guardada.

### 2.3 La app en Chrome

Para recorrerla en la computadora, abre PowerShell en la carpeta `security_access` y ejecuta:

```powershell
flutter run -d chrome
```

Cuando la ventana de Chrome es ancha, la app dibuja sola su marco de teléfono. La foto debe incluir ese marco completo: título, campos y botones. No recortes el botón de abajo.

### 2.4 La app en el teléfono

El teléfono usa el archivo APK de la sección 12. El teléfono y la computadora de la API tienen que estar en la misma red. La dirección de la API queda grabada dentro del APK en el momento de generarlo.

## 3. Entrar

En la primera pantalla se escribe el correo y la contraseña, y se pulsa **Iniciar sesión**. El enlace **Recuperar contraseña** está en la misma pantalla.

**Figura 1. Inicio de sesión.** Los campos van vacíos. Se leen el título, el botón Iniciar sesión y el enlace Recuperar contraseña.

![Inicio de sesión](manual/capturas/01-inicio.png)

Qué puede responder la app:

| Situación | Mensaje |
|---|---|
| Correo o contraseña incorrectos | Credenciales inválidas |
| La cuenta está desactivada | Su cuenta se encuentra desactivada |
| La vivienda del residente no está activa | Su vivienda no está activa |
| La API está apagada o no hay red | Sin conexión. Revisa tu red e intenta de nuevo. |
| El servidor tardó demasiado | El tiempo de espera se agotó. Intenta de nuevo. |

Si todo está bien, se abre el menú del rol y el saludo con el primer nombre.

La sesión se cierra sola cuando la persona deja de usar la app. El mensaje es: «Tu sesión expiró por inactividad».

## 4. Recuperar la contraseña

1. En el inicio, pulsa **Recuperar contraseña**.
2. Escribe el correo y pulsa **Enviar instrucciones**.
3. La pantalla siempre responde: «Si está registrado, recibirás instrucciones». No dice si el correo existe, para no revelarlo.
4. Si el correo sí está registrado, llega un código al correo. Ese código dura **15 minutos** y se guarda en MySQL. Cerrar Chrome no lo borra antes de tiempo.
5. Escribe el código y la contraseña nueva dos veces.
6. Si el código está mal o ya venció: «El código no es válido o ya venció».
7. Si las dos contraseñas nuevas no son iguales: «Las contraseñas no coinciden».
8. Si sale bien: «Contraseña actualizada correctamente». El código se borra y no se puede usar otra vez.

**Figura 2. Recuperar contraseña.** El formulario está vacío: sin correo, sin código y sin contraseña nueva.

![Recuperar contraseña](manual/capturas/02-recuperar.png)

## 5. Tu cuenta

Arriba a la derecha del menú hay un icono de persona. Ábrelo. El recuadro se llama **Tu cuenta** y tiene dos acciones:

- **Cambiar contraseña.** Pide la contraseña actual y la nueva dos veces. Si las nuevas no coinciden: «Las contraseñas no coinciden». Si se guarda: «Contraseña actualizada correctamente».
- **Cerrar sesión.** Vuelve al inicio.

**Figura 3. Tu cuenta.** El recuadro muestra Cambiar contraseña y Cerrar sesión. No hay contraseñas a la vista.

![Tu cuenta](manual/capturas/03-cuenta.png)

## 6. Administrador

Ana entra y ve cuatro opciones.

**Figura 4. Menú del administrador.** Sesión abierta. Se lee Hola, Ana, y las cuatro opciones.

![Menú del administrador](manual/capturas/04-menu-administrador.png)

### 6.1 Viviendas

Aquí se dan de alta las casas o departamentos, se corrigen y se activan o desactivan. Desactivar no borra el registro.

Para crear una:

1. Pulsa **Nueva vivienda**.
2. Escribe el número y la dirección o referencia.
3. El residente se puede dejar en «Sin residente». Se asigna después, al crear o editar al usuario.
4. Pulsa **Guardar**.

Mensajes:

| Situación | Mensaje |
|---|---|
| Se guardó una nueva | Vivienda registrada correctamente |
| Se corrigió una existente | Vivienda actualizada correctamente |
| Ese número ya existe | La vivienda ya está registrada |
| Se desactivó | Vivienda desactivada correctamente |
| Se volvió a activar | Vivienda reactivada correctamente |

En la lista de cada vivienda están **Editar**, **Ver historial** y **Desactivar** (o reactivar, si ya está inactiva). El historial de esa vivienda muestra lo que pasó con ella.

**Figura 5. Viviendas.** Hay al menos una vivienda, con número, dirección y los botones Editar, Ver historial y Desactivar.

![Viviendas](manual/capturas/05-viviendas.png)

### 6.2 Usuarios

Aquí se crean las cuentas de residentes, guardias y administradores. La lista muestra nombre, correo y rol. No muestra contraseñas.

Para crear uno:

1. Pulsa **Nuevo usuario**.
2. Escribe nombre, correo y rol.
3. Si el rol es residente, hay que elegir una vivienda activa. Si no se elige: «Debes asignar una vivienda».
4. Guarda.

| Situación | Mensaje |
|---|---|
| Se creó | Usuario registrado correctamente |
| Ese correo ya existe | El correo ya está registrado |

La contraseña inicial de un usuario nuevo es la que queda definida en el sistema para las altas. No se imprime en este manual ni en la lista. Quien recibe la cuenta entra y la cambia desde **Tu cuenta**.

Una cuenta se desactiva o se reactiva desde su ficha. Desactivar no borra a la persona. Una cuenta desactivada ve «Su cuenta se encuentra desactivada» al intentar entrar.

**Figura 6. Usuarios.** La lista muestra nombre, correo y rol. No muestra contraseñas.

![Usuarios](manual/capturas/06-usuarios.png)

### 6.3 Auditoría

Cada operación que el sistema anota queda en la tabla `auditoria`. Esta pantalla la consulta. El resultado de una operación correcta se muestra como «Correcto». Los registros siguen ahí al cerrar la app y volver a entrar.

**Figura 7. Auditoría.** La lista tiene al menos un registro.

![Auditoría](manual/capturas/07-auditoria.png)

### 6.4 Reporte de accesos

El reporte reúne entradas, salidas y rechazos. Se puede exportar.

| Situación | Mensaje |
|---|---|
| El archivo se generó | Se descargó el reporte |
| No había nada que exportar | No hay datos para exportar |

**Figura 8. Reporte de accesos.** Se ve el reporte y, si está el botón de exportar, se lee completo.

![Reporte de accesos](manual/capturas/08-reporte-accesos.png)

## 7. Residente

Luis entra y ve tres opciones: **Invitaciones**, **Historial de visitas** y **Notificaciones**.

**Figura 9. Menú del residente.** Se lee Hola, Luis, y las tres opciones.

![Menú del residente](manual/capturas/09-menu-residente.png)

### 7.1 Invitaciones

Desde aquí el residente crea la invitación. El sistema genera un código, por ejemplo `SA-000001`, y el código QR. El código y la visita se guardan en MySQL.

Una invitación se puede cancelar. El mensaje es: «Invitación cancelada».

**Figura 10. Invitaciones.** Lista o detalle de una invitación de demostración. No hay contraseñas.

![Invitaciones](manual/capturas/10-invitaciones.png)

### 7.2 Historial de visitas

Muestra las visitas de la vivienda del residente: quién entró, a qué hora y si ya salió.

**Figura 11. Historial de visitas.**

![Historial de visitas](manual/capturas/11-historial-visitas.png)

### 7.3 Notificaciones

Aquí llegan los avisos de la vivienda, por ejemplo cuando la guardia registra un acceso.

**Figura 12. Notificaciones.**

![Notificaciones](manual/capturas/12-notificaciones.png)

## 8. Guardia

Marta entra y ve tres opciones: **Registrar entrada**, **Registrar salida** y **Visitas dentro**.

**Figura 13. Menú de la guardia.** Se lee Hola, Marta, y las tres opciones.

![Menú de la guardia](manual/capturas/13-menu-guardia.png)

### 8.1 Registrar entrada

La cámara lee el QR de la invitación. La guardia confirma la identificación y registra la entrada. La visita queda en MySQL.

| Situación | Mensaje |
|---|---|
| La cámara no leyó nada útil | No se pudo leer el código |
| El código no corresponde a una invitación válida | Código QR inválido |

**Figura 14. Registrar entrada.** Se lee el título. No hace falta que haya un QR a la vista.

![Registrar entrada](manual/capturas/14-registrar-entrada.png)

### 8.2 Registrar salida

Se busca la visita que está dentro y se registra la salida. Si esa persona no tiene una entrada abierta, el mensaje es: «No hay registro de entrada».

**Figura 15. Registrar salida.** Se leen el título y el campo o la lista.

![Registrar salida](manual/capturas/15-registrar-salida.png)

### 8.3 Visitas dentro

Lista a quienes entraron y todavía no salen. Desde aquí también se puede registrar una salida manual.

**Figura 16. Visitas dentro.**

![Visitas dentro](manual/capturas/16-visitas-dentro.png)

## 9. Qué se guarda y qué no

Se guarda en MySQL, y sigue ahí al cerrar la app:

- usuarios y el estado de cada cuenta
- viviendas
- invitaciones y su código QR
- visitas, rechazos y notificaciones
- auditoría
- el código de recuperación, solo durante 15 minutos, y se borra al usarse

La contraseña no se guarda en texto. Se guarda un resumen (un hash). La API nunca la devuelve en la lista de usuarios.

El código de recuperación también se guarda como resumen, no en claro. El código en claro solo viaja en el correo y en el momento de escribirlo.

## 10. Versiones

Una versión es el número del programa que se entrega. No significa «hasta que no tenga errores». Cada modificación que se entrega lleva un número nuevo. No se publica todo bajo un solo número.

El número vive en `security_access/pubspec.yaml`, en una línea como esta:

```yaml
version: 1.0.0+3
```

Lo que va antes del `+` es el nombre que ve quien instala (`versionName`). Lo que va después es el código interno de Android (`versionCode`). El teléfono y Play Store solo aceptan una actualización si ese código es mayor que el de la instalación anterior. No se reutiliza un código ya publicado.

La entrega de Security Access queda documentada en tres versiones. Solo se instala la última, y esa es la que está escrita en el archivo:

| Versión | Qué incluye |
|---|---|
| 0.1.0+1 | Inicio de sesión, viviendas y usuarios |
| 0.2.0+2 | Invitaciones, guardia, reportes y auditoría |
| 1.0.0+3 | Esos módulos guardados en MySQL, y la app instalable |

No hace falta tocar `versionCode` dentro de Gradle. `android/app/build.gradle.kts` ya toma los dos números del `pubspec.yaml`.

Si más adelante hay otra entrega, se sube el número de después del `+` y, según el cambio, también el de antes:

| Tipo de cambio | Ejemplo, si la última fuera 1.0.0+3 |
|---|---|
| Corrección | 1.0.1+4 |
| Función nueva, compatible con lo ya instalado | 1.1.0+4 |
| Cambio que obliga a revisar la instalación | 2.0.0+4 |

## 11. Firma del release

El keystore es el archivo privado con el que se firma la aplicación de entrega. Una actualización solo se instala encima si viene firmada con la misma clave. Si se pierde el archivo o su contraseña, esa instalación no se puede actualizar: habría que desinstalarla.

El keystore de esta entrega ya está creado en la máquina que publica: `security_access/android/app/security-access.jks`, con alias `security-access`. No se vuelve a crear. No se sube a GitHub.

Si en otra computadora hubiera que crearlo por primera vez, desde `security_access/android/app`:

```powershell
keytool -genkeypair -v -keystore security-access.jks -keyalg RSA -keysize 2048 -validity 10000 -alias security-access
```

`keytool` pregunta, en español, si los datos son correctos. La respuesta es `si`. La palabra `yes` no sirve: reinicia las preguntas. La contraseña del almacén y la de la clave se eligen ahí y no se escriben en este manual.

En la máquina que firma existe `security_access/android/key.properties`. No se sube. Su forma es:

```properties
storePassword=la-contraseña-del-almacén
keyPassword=la-contraseña-de-la-clave
keyAlias=security-access
storeFile=security-access.jks
```

`storeFile` es `security-access.jks`, sin carpeta `app/` delante. Gradle lo busca dentro de `android/app`. Las dos contraseñas son la misma que se eligió al crear el almacén. `SHA384withRSA` no es una contraseña: es el algoritmo que imprime `keytool`, y no se pone en este archivo.

`security_access/android/.gitignore` ya ignora `key.properties`, `*.jks` y `*.keystore`.

Gradle ya está preparado. Si `key.properties` existe, el release se firma con el keystore. Si no existe, se firma con la clave de depuración para que otra computadora pueda compilar, pero ese APK no sirve como entrega.

## 12. APK y AAB

Los dos son el release. Se generan desde la carpeta `security_access`.

El **APK** se copia al teléfono y se instala abriéndolo. Es el archivo de la entrega:

```powershell
flutter build apk --release --dart-define=API_URL=http://192.168.1.20:8080/
```

Cambia `192.168.1.20` por la IP de la computadora donde corre la API. El resultado queda en:

`security_access/build/app/outputs/flutter-apk/app-release.apk`

El **AAB** es el paquete que pide Play Store. Google arma los APK a partir de él. No se instala abriendo el archivo en el teléfono.

```powershell
flutter build appbundle --release --dart-define=API_URL=http://192.168.1.20:8080/
```

El resultado queda en:

`security_access/build/app/outputs/bundle/release/app-release.aab`

`API_URL` queda grabada dentro de ese build. Si el servidor cambia de IP, hay que generar el archivo otra vez. En el emulador de Android la dirección de la computadora es `http://10.0.2.2:8080/`.

El identificador de la app es `com.example.security_access`. En el cajón del teléfono el icono se llama `security_access`. Dentro, la pantalla dice Security Access.

## 13. Qué no se sube ni se fotografía

Esto no va a GitHub, no va en las fotos y no va en este manual:

- `security-access.jks`
- las dos contraseñas del keystore
- `security_access/android/key.properties`
- `servidor/config.json`
- `docs/cuentas-demostracion.txt`

Se guardan fuera del repositorio, en un lugar al que solo entra quien publica. El archivo `.jks` sin la contraseña no alcanza, y la contraseña sin el archivo tampoco.

La clave pública de EmailJS va en la app porque el envío del código sale del teléfono. La clave privada de EmailJS no se escribe en el repositorio.

## 14. Instalar en el teléfono

1. Arranca MySQL y la API, como en la sección 2. Confirma el texto `API en http://0.0.0.0:8080`.
2. Genera el APK con la IP real de esa computadora, como en la sección 12.
3. Copia `app-release.apk` al teléfono.
4. Ábrelo. Android pide permiso para instalar aplicaciones de ese origen. Acéptalo.
5. Abre `security_access`.
6. Entra con una cuenta de demostración y recorre el menú de su rol.

Si el inicio dice «Sin conexión. Revisa tu red e intenta de nuevo.», la API está apagada, el teléfono no está en la misma red, o el APK se generó con una IP distinta.

## 15. Cómo tomar las fotos

Las 16 capturas ya están en `docs/manual/capturas/` y cada figura de este manual apunta a su archivo. Para tomarlas:

1. Enciende MySQL y la API.
2. Desde `security_access`, ejecuta `flutter run -d chrome`.
3. Agranda la ventana hasta que se vea el marco completo del teléfono, de arriba abajo.
4. En el inicio y en recuperar contraseña, deja los campos vacíos.
5. Entra con cada rol solo para llegar a su menú. No dejes la contraseña escrita en la foto.
6. Captura el marco completo, con el botón de abajo visible.

Lista de las 16 figuras, en el orden de este manual:

| Figura | Pantalla | Archivo |
|---|---|---|
| 1 | Inicio de sesión | `manual/capturas/01-inicio.png` |
| 2 | Recuperar contraseña | `manual/capturas/02-recuperar.png` |
| 3 | Tu cuenta | `manual/capturas/03-cuenta.png` |
| 4 | Menú del administrador | `manual/capturas/04-menu-administrador.png` |
| 5 | Viviendas | `manual/capturas/05-viviendas.png` |
| 6 | Usuarios | `manual/capturas/06-usuarios.png` |
| 7 | Auditoría | `manual/capturas/07-auditoria.png` |
| 8 | Reporte de accesos | `manual/capturas/08-reporte-accesos.png` |
| 9 | Menú del residente | `manual/capturas/09-menu-residente.png` |
| 10 | Invitaciones | `manual/capturas/10-invitaciones.png` |
| 11 | Historial de visitas | `manual/capturas/11-historial-visitas.png` |
| 12 | Notificaciones | `manual/capturas/12-notificaciones.png` |
| 13 | Menú de la guardia | `manual/capturas/13-menu-guardia.png` |
| 14 | Registrar entrada | `manual/capturas/14-registrar-entrada.png` |
| 15 | Registrar salida | `manual/capturas/15-registrar-salida.png` |
| 16 | Visitas dentro | `manual/capturas/16-visitas-dentro.png` |
