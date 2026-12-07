# Manual de Security Access

Manual del proyecto integrador. Este documento es para una persona que va a encender el sistema, usarlo y dejarlo instalado en un teléfono. La Parte 1 explica el uso; la Parte 2 es el entregable de firma y empaquetado. No hace falta saber programar. Cada paso dice qué abrir, qué escribir y qué debe aparecer en pantalla.

Security Access controla quién entra y quién sale de una residencial. Hay tres roles:

| Rol | Quién es en la demostración | Qué puede hacer |
|---|---|---|
| Administrador | Ana | Viviendas, usuarios, auditoría y reporte de accesos |
| Residente | Luis | Invitaciones con código QR, historial de visitas y notificaciones |
| Guardia | Marta | Registrar entrada, registrar salida y ver quién sigue dentro |

El saludo de la app usa el primer nombre: «Hola, Ana», «Hola, Luis» o «Hola, Marta».

Hay una cuarta cuenta, de residente inactivo, solo para comprobar que una cuenta desactivada no puede entrar. Los correos y las contraseñas de demostración están en un archivo local, `docs/cuentas-demostracion.txt`. Ese archivo no se sube a GitHub y no se pega en este manual. En las fotos los campos de contraseña van vacíos.

# Parte 1. Uso del sistema

## 1. Cómo está armado

El teléfono no abre MySQL. La aplicación habla con un programa intermedio, la API, y esa API es la única que escribe en la base.

1. **MySQL** guarda los datos. En esta computadora el servicio se llama `MySQL80` y escucha en `127.0.0.1`, puerto `3306`.
2. **La API** es un programa de Dart que vive en la carpeta `servidor`. Escucha en el puerto `8080`.
3. **La app** es la pantalla que usa la persona. Puede correr en Chrome, para probar, o instalarse en un teléfono Android.

La API no entrega datos a cualquiera. Al iniciar sesión, la API revisa el correo y la contraseña y le da a la app un **token de sesión**. La app lo manda en cada petición; sin él, la API responde «Tu sesión terminó. Vuelve a iniciar sesión.». Además, cada persona solo puede cambiar su propia contraseña, solo el administrador da de alta usuarios y ve la lista completa y la auditoría, y después de 10 intentos fallidos en 15 minutos la API pide esperar. Si la API se reinicia, todos vuelven a iniciar sesión.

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
flutter run -d chrome --dart-define-from-file=ambientes/desarrollo.json
```

El archivo `ambientes/desarrollo.json` le dice a la app que la API está en esta misma computadora (sección 12). Sin él, la app busca la API del emulador de Android y en Chrome dice «Sin conexión». En desarrollo se ve una cinta con la palabra DESARROLLO en la esquina superior izquierda.

Cuando la ventana de Chrome es ancha, la app dibuja sola su marco de teléfono. La foto debe incluir ese marco completo: título, campos y botones. No recortes el botón de abajo.

### 2.4 La app en el teléfono

El teléfono usa el APK de la sección 14 y se instala como dice la sección 16. La dirección de la API queda grabada dentro del APK en el momento de generarlo. Por eso el APK de entrega apunta a la dirección fija de ngrok (sección 2.5) y no a la IP de la computadora: así funciona en cualquier Wi-Fi o con datos móviles, aunque el router le cambie la IP a la computadora.

### 2.5 Publicar la API con ngrok

ngrok le da a la API una dirección pública fija con HTTPS, por ejemplo `https://tu-dominio.ngrok-free.app`. La cuenta gratuita trae un dominio que no cambia.

1. Crea la cuenta en dashboard.ngrok.com y descarga ngrok para Windows.
2. Una sola vez, en PowerShell: `ngrok config add-authtoken <tu-token>`. El token es secreto: no va al repositorio ni a las fotos.
3. En **Domains** copia tu dominio gratuito.
4. Con la API encendida (sección 2.2), abre otra ventana de PowerShell y ejecuta:

   ```powershell
   ngrok http --url=tu-dominio.ngrok-free.app 8080
   ```

5. Deja esa ventana abierta. Mientras la computadora, MySQL, la API y ngrok estén encendidos, la app funciona desde cualquier red.

Si la computadora se apaga o se cierra ngrok, la app dice «Sin conexión». No hace falta generar el APK otra vez: basta con volver a lanzar la API y ngrok.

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
4. Si el correo sí está registrado, la API genera un código, lo guarda en MySQL y lo manda al correo con EmailJS. Ese código dura **15 minutos**. El teléfono nunca ve el código: solo lo escribe la persona que lo recibió.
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

# Parte 2. Firma y empaquetado

Esta parte es el entregable de firma y empaquetado del proyecto integrador. Cada tema tiene su sección:

| Tema | Sección |
|---|---|
| Versionamiento | 10 |
| Keystore y firma | 11 |
| Configuración de un ambiente además del de desarrollo | 12 |
| Modo de compilación para producción | 13 |
| APK vs AAB | 14 |
| Resguardo de credenciales | 15 |
| Instalación del release | 16 |

El orden para sacar una entrega es: subir la versión (10) → tener el keystore (11) → llenar el ambiente de producción (12) → compilar en modo release (13) → generar el APK o el AAB (14) → resguardar lo que no va al repositorio (15) → instalar y comprobar (16).

## 10. Versionamiento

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

## 11. Keystore y firma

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

Gradle ya está preparado. Si `key.properties` existe, el release se firma con el keystore. Si no existe, el build de release **se detiene** con este mensaje:

```text
Falta android/key.properties. El release no se firma con la clave de depuración. Revisa la sección 11 del manual.
```

Así no puede salir por error un APK firmado con la clave de depuración. `flutter run` y `flutter build apk --debug` siguen funcionando sin keystore en cualquier computadora.

Cómo comprobar con qué clave quedó firmado un APK está en la sección 14.3. Cómo respaldar el keystore está en la sección 15.

## 12. Configuración de ambientes

Un ambiente es el conjunto de valores con los que se compila la app: a qué API habla y si es una versión de pruebas o la de entrega. Security Access tiene dos ambientes, cada uno en un archivo de la carpeta `security_access/ambientes`:

| Ambiente | Archivo | `AMBIENTE` | `API_URL` | Se usa para | ¿Va a GitHub? |
|---|---|---|---|---|---|
| Desarrollo | `desarrollo.json` | `desarrollo` | `http://localhost:8080/` | Probar en Chrome en la misma computadora de la API | Sí |
| Producción | `produccion.json` | `produccion` | `https://<tu-dominio>.ngrok-free.app/` (o `http://<IPv4 de la API>:8080/` solo para la misma Wi-Fi) | El APK o AAB que se entrega e instala | No, solo `produccion.example.json` |

El archivo se pasa al compilar con `--dart-define-from-file`. Los valores quedan grabados dentro de la app; no se leen de un archivo en el teléfono.

### 12.1 Desarrollo

`desarrollo.json` ya viene en el repositorio:

```json
{
  "AMBIENTE": "desarrollo",
  "API_URL": "http://localhost:8080/"
}
```

Se usa así:

```powershell
flutter run -d chrome --dart-define-from-file=ambientes/desarrollo.json
```

En desarrollo la app muestra una cinta con la palabra **DESARROLLO** en la esquina superior izquierda. Así nadie confunde una versión de pruebas con la de entrega.

Si se ejecuta `flutter run` en el emulador de Android sin archivo de ambiente, la app queda en desarrollo y usa `http://10.0.2.2:8080/`, que es la dirección de la computadora vista desde el emulador.

### 12.2 Producción

`produccion.json` no está en el repositorio, porque la IP depende de la red donde se instala. Se crea una vez en la máquina que publica, a partir del ejemplo:

```powershell
Copy-Item ambientes\produccion.example.json ambientes\produccion.json
```

Abre `ambientes\produccion.json` y escribe la dirección fija de ngrok (sección 2.5). Así el mismo APK sirve en cualquier red:

```json
{
  "AMBIENTE": "produccion",
  "API_URL": "https://tu-dominio.ngrok-free.app/"
}
```

Si solo se va a usar dentro de una Wi-Fi, sin ngrok, se puede poner la IPv4 de la computadora donde corre la API:

```json
{
  "AMBIENTE": "produccion",
  "API_URL": "http://192.168.1.20:8080/"
}
```

Para saber esa IP, en la computadora de la API ejecuta `ipconfig` y copia la **Dirección IPv4** del adaptador de la Wi-Fi (o Ethernet) que está en la misma red que los teléfonos. No sirven `127.0.0.1`, `localhost`, `0.0.0.0` ni `10.0.2.2`: esas direcciones no llegan desde un teléfono.

El router puede cambiarle la IP a la computadora al reiniciarse. Si eso pasa, el APK deja de conectarse y hay que generarlo otra vez. Para una instalación que va a durar, reserva esa IP en el router (reserva DHCP) o ponle una IP fija en Windows.

En producción no aparece la cinta de DESARROLLO.

### 12.3 El servidor también tiene su ambiente

La API lee sus valores de `servidor/config.json`: host y puerto de MySQL, usuario, contraseña, nombre de la base y puerto de la API. En el repositorio solo está `servidor/config.example.json`. Cada computadora que corre la API tiene su propio `config.json`, con la contraseña real de su MySQL.

### 12.4 Qué revisa Gradle

Al compilar un release, Gradle se detiene si:

| Si pasa esto | Mensaje |
|---|---|
| No existe `key.properties` | Falta android/key.properties… |
| No se usó `produccion.json` (por ejemplo, se pasó `desarrollo.json` o ningún archivo) | El release se compila con el ambiente de producción… |
| `produccion.json` no tiene `API_URL` | Falta API_URL en ambientes/produccion.json… |
| `API_URL` todavía dice `IP-DE-LA-API`, o apunta a `10.0.2.2`, `localhost`, `127.0.0.1` o `0.0.0.0` | API_URL=… no funciona en un teléfono real… |

## 13. Modo de compilación para producción

Flutter compila de tres formas:

| Modo | Comando | Para qué | ¿Se entrega? |
|---|---|---|---|
| Debug | `flutter run` | Programar: recarga en caliente, revisiones internas, mensajes de error detallados. Es lento y pesado | No |
| Profile | `flutter run --profile` | Medir el rendimiento en un teléfono real | No |
| Release | `flutter build apk --release` | La app final: código compilado a nativo (AOT), sin herramientas de depuración, más rápida y más pequeña | **Sí** |

La entrega de producción se compila así, desde la carpeta `security_access`:

```powershell
flutter clean
flutter build apk --release --obfuscate --split-debug-info=simbolos/1.0.0+3 --dart-define-from-file=ambientes/produccion.json
```

Qué hace cada parte:

| Parte | Qué hace |
|---|---|
| `flutter clean` | Borra lo compilado antes, para que no se cuele nada de un build anterior |
| `--release` | Modo release: compilado a nativo, optimizado y firmado con el keystore de la sección 11. Android además reduce el código Java y Kotlin con R8 |
| `--obfuscate` | Cambia los nombres de clases y funciones de Dart dentro del APK por nombres sin sentido. Así es más difícil leer el código si alguien desarma el APK |
| `--split-debug-info=simbolos/1.0.0+3` | Saca los símbolos de depuración a esa carpeta. Hacen falta para leer un error de la app ofuscada. Usa la versión del `pubspec.yaml` en el nombre de la carpeta |
| `--dart-define-from-file=ambientes/produccion.json` | Usa el ambiente de producción de la sección 12.2 |

Si un día la app de producción falla y se tiene el texto del error, se traduce con los símbolos de esa misma versión:

```powershell
flutter symbolize -i error.txt -d simbolos\1.0.0+3\app.android-arm64.symbols
```

Sin la carpeta de símbolos de esa versión el error no se puede leer. Por eso la carpeta `simbolos/` se resguarda (sección 15) y no se sube a GitHub; `.gitignore` ya la ignora.

## 14. APK vs AAB

Los dos son la app en modo release, firmada con el keystore. Cambia para qué sirven:

| | APK | AAB |
|---|---|---|
| Qué es | Android Package: la app lista para instalar | Android App Bundle: un paquete para que Google arme los APK |
| Cómo llega al teléfono | Se copia y se abre en el teléfono | Se sube a Play Console; el teléfono lo instala desde Play Store |
| Tamaño | Más grande: trae el código para todos los tipos de procesador (unos 67 MB) | Play Store le manda a cada teléfono solo lo que necesita |
| Se puede abrir en el teléfono | Sí | No |
| Comando | `flutter build apk …` | `flutter build appbundle …` |
| Resultado | `build/app/outputs/flutter-apk/app-release.apk` | `build/app/outputs/bundle/release/app-release.aab` |
| En esta entrega | **Es el archivo que se instala** | Queda preparado para Play Store |

### 14.1 Generar el APK

Es el comando de la sección 13:

```powershell
flutter clean
flutter build apk --release --obfuscate --split-debug-info=simbolos/1.0.0+3 --dart-define-from-file=ambientes/produccion.json
```

### 14.2 Generar el AAB

```powershell
flutter build appbundle --release --obfuscate --split-debug-info=simbolos/1.0.0+3 --dart-define-from-file=ambientes/produccion.json
```

Antes de subirlo a Play Store hay que saber dos cosas:

- La app usa `http://` y una IP de red local. Desde Play Store se instalaría en teléfonos que no están en esa red, así que no funcionaría. Para publicarla ahí, la API tiene que estar en un servidor con dominio y `https://`, y `API_URL` en `produccion.json` tiene que apuntar a ese dominio.
- En Play Console conviene activar **Play App Signing**. Google guarda la clave final y `security-access.jks` queda como clave de subida.

### 14.3 Comprobar el APK antes de entregarlo

Confirma que el APK está firmado con el keystore de la entrega. Con el SDK de Android (cambia `36.0.0` por la versión que tengas en esa carpeta):

```powershell
& "$env:LOCALAPPDATA\Android\Sdk\build-tools\36.0.0\apksigner.bat" verify --print-certs build\app\outputs\flutter-apk\app-release.apk
```

La línea `Signer #1 certificate DN:` debe mostrar los datos que se escribieron al crear `security-access.jks`. Si dice `CN=Android Debug`, ese APK no se entrega.

`keytool -printcert -jarfile` no sirve para esto: responde «Not a signed jar file» aunque el APK sí esté firmado, porque Android ya no usa la firma de tipo JAR.

### 14.4 Identificador y nombre

El identificador de la app es `mx.edu.utez.securityaccess`. Es fijo: si se cambia después de instalar, Android lo trata como otra app y no la actualiza. En el cajón del teléfono el icono se llama **Security Access**.

## 15. Resguardo de credenciales

Esto no va a GitHub, no va en las fotos y no va en este manual:

| Qué | Dónde vive | Por qué importa | Qué pasa si se pierde |
|---|---|---|---|
| `security-access.jks` | `security_access/android/app/` | Firma la app | Ningún teléfono que ya tenga la app puede recibir una actualización |
| Contraseñas del keystore | Solo en `key.properties` y en el respaldo | Abren el keystore | Igual que perder el `.jks` |
| `key.properties` | `security_access/android/` | Le dice a Gradle dónde está el keystore y sus contraseñas | Se vuelve a escribir, si se tienen las contraseñas |
| `servidor/config.json` | `servidor/` | Tiene la contraseña de MySQL | Se vuelve a escribir con la contraseña de MySQL |
| `docs/cuentas-demostracion.txt` | `docs/` | Correos y contraseñas de las cuentas de demostración | Se cambian las contraseñas desde la app |
| `ambientes/produccion.json` | `security_access/ambientes/` | IP de la API de producción. No es secreta, pero es de esa instalación | Se vuelve a crear desde el ejemplo |
| Carpeta `simbolos/<versión>` | `security_access/simbolos/` | Traduce los errores de la app ofuscada | Los errores de esa versión ya no se pueden leer |

Los `.gitignore` del proyecto ya ignoran todos estos archivos. Antes de cada commit, `git status` no debe mostrar ninguno.

**Cómo se resguardan.**

1. Al terminar cada entrega, copia a una carpeta con la versión en el nombre (por ejemplo `SecurityAccess-1.0.0+3`): el `.jks`, `key.properties`, `produccion.json`, la carpeta `simbolos/1.0.0+3` y el `app-release.apk` entregado.
2. Guarda esa carpeta en dos lugares fuera del repositorio, a los que solo entra quien publica. Por ejemplo, una memoria USB guardada aparte y una carpeta privada en la nube.
3. Las contraseñas del keystore van en un gestor de contraseñas o en un papel guardado aparte, no en un archivo de texto junto al `.jks`. El `.jks` sin la contraseña no alcanza, y la contraseña sin el `.jks` tampoco.
4. No mandes el `.jks` ni las contraseñas por WhatsApp, correo o chat del equipo.
5. Si alguien que tenía acceso sale del equipo, cambia la contraseña de MySQL y la de las cuentas de demostración. El keystore no se puede cambiar sin perder las actualizaciones; por eso se cuida desde el principio.

**EmailJS.** El código de recuperación lo envía la API, no el teléfono. Los datos de EmailJS (servicio, plantilla y clave pública) ya vienen como valor por defecto en la API y se pueden cambiar en `servidor/config.json` con `emailjsServicio`, `emailjsPlantilla` y `emailjsClavePublica`. La clave privada (**Account › API keys › Private Key**) va solo en `config.json` como `emailjsClavePrivada`; no se escribe en el repositorio.

EmailJS bloquea por defecto los envíos que no vienen de un navegador, y la API no es un navegador. Si no se activa, el código no llega ni desde Chrome ni desde el teléfono, aunque la pantalla diga «Si está registrado, recibirás instrucciones», y la ventana de la API muestra `EmailJS respondió 403`. Antes de entregar, entra a la cuenta de EmailJS, abre **Account › Security** y activa **Allow EmailJS API for non-browser applications**. Después prueba la recuperación (sección 16.4).

Para probar sin EmailJS, agrega `"mostrarCodigoSiFallaCorreo": true` a `config.json`: si el correo no sale, la ventana de la API muestra el código. Quítalo antes de entregar.

**Seguridad de la red.** Con ngrok la app habla con la API por `https://`, cifrado, y el puerto `8080` no se abre a internet: ngrok sale desde la computadora. Si se usa la IP directa (`http://`), la conexión no va cifrada y solo sirve dentro de la red de la residencial; en ese caso no se debe usar la app en una Wi-Fi pública.

## 16. Instalación del release

### 16.1 Preparar la computadora de la API

1. Arranca MySQL, la API y ngrok, como en las secciones 2.2 y 2.5. Confirma el texto `API en http://0.0.0.0:8080`. Con ngrok no hacen falta los pasos 2 y 3: solo prueba en Chrome del teléfono, con datos móviles, `https://tu-dominio.ngrok-free.app/salud`. Debe responder `{"estado":"ok"}`.
2. Abre el puerto 8080 en el Firewall de Windows. Si no se abre, el teléfono no llega a la API aunque esté en la misma Wi-Fi. En PowerShell **como administrador**, una sola vez:

   ```powershell
   New-NetFirewallRule -DisplayName "Security Access API" -Direction Inbound -Protocol TCP -LocalPort 8080 -Action Allow -Profile Private
   ```

   Si la primera vez que se lanzó la API Windows mostró un aviso del firewall para `dart.exe`, marca **Redes privadas** y pulsa **Permitir**.
3. En Windows, la red Wi-Fi debe estar marcada como **Privada** (Configuración › Red e Internet › Wi-Fi › la red › Tipo de perfil de red). En una red **Pública** la regla anterior no aplica.
4. Prueba desde el teléfono, antes de instalar: abre Chrome en el teléfono y entra a `http://192.168.1.20:8080/` (con tu IP). Si la página responde, aunque sea con un error o un texto corto, el teléfono llega a la API. Si se queda cargando, revisa la red y el firewall.

### 16.2 Generar y copiar el APK

1. Revisa que `ambientes/produccion.json` tenga la IP de la sección 16.1 (sección 12.2).
2. Genera el APK como en la sección 13.
3. Comprueba la firma, como en la sección 14.3.
4. Copia `app-release.apk` al teléfono por cable USB, Google Drive o correo. Ponle un nombre con la versión, por ejemplo `security-access-1.0.0.apk`, para no confundirlo con uno anterior.
5. Resguarda la entrega, como en la sección 15.

### 16.3 Instalar

1. **Si el teléfono ya tiene Security Access instalada desde `flutter run`, desinstálala primero.** Está firmada con otra clave y Android diría «App no instalada» o «El paquete entra en conflicto con un paquete existente». Si quedó una versión de prueba que se llama `security_access` (el identificador anterior, `com.example.security_access`), desinstálala también: no estorba la instalación, pero quedarían dos iconos.
2. En el teléfono, abre el APK desde **Archivos** o **Descargas**.
3. Android pide permiso para **instalar apps desconocidas** desde esa app (Archivos, Chrome, Drive…). Pulsa **Configuración**, activa **Permitir de esta fuente** y regresa.
4. Pulsa **Instalar**.
5. Si aparece **Play Protect** («App no segura» o «Play Protect no reconoce esta app»), pulsa **Más detalles › Instalar de todas formas**. Sale porque la app no viene de Play Store. No pulses «Enviar app para análisis» si no quieres que se suba el APK a Google.
6. Pulsa **Abrir**, o busca **Security Access** en el cajón de aplicaciones.

### 16.4 Comprobar la instalación

1. En **Ajustes › Aplicaciones › Security Access** la versión debe ser la del `pubspec.yaml`, por ejemplo `1.0.0`.
2. La app **no** debe mostrar la cinta de DESARROLLO. Si la muestra, se compiló con el ambiente equivocado.
3. Entra con la cuenta del administrador y abre **Viviendas**. Si carga la lista, la app habla con la API.
4. Entra con la cuenta de la guardia y abre **Registrar entrada**. Android pide permiso para usar la **cámara**: pulsa **Mientras la app está en uso**. Si se niega, el QR no se puede leer. Para corregirlo: Ajustes › Aplicaciones › Security Access › Permisos › Cámara › Permitir.
5. Entra con la cuenta del residente y crea una invitación. Lee su QR con el teléfono de la guardia.
6. Prueba **Recuperar contraseña** con un correo real y confirma que el código llega (EmailJS, sección 15).
7. Desde el administrador exporta el reporte de accesos. El CSV queda en la carpeta **Descargas** del teléfono.

### 16.5 Actualizar a una versión nueva

1. Sube la versión en `pubspec.yaml`, como dice la sección 10. El número después del `+` tiene que ser mayor que el instalado.
2. Genera el APK en la computadora que tiene `security-access.jks`, con la carpeta de símbolos de la versión nueva (`--split-debug-info=simbolos/<versión nueva>`).
3. Ábrelo en el teléfono y pulsa **Actualizar**. **No desinstales** la versión anterior: los datos viven en MySQL, pero desinstalar no hace falta y borra los permisos ya dados.

Si Android dice «App no instalada» al actualizar, el APK se firmó con otra clave o tiene un número de versión menor o igual al instalado.

## 17. Si algo falla

| Qué se ve | Causa probable | Qué hacer |
|---|---|---|
| «Sin conexión. Revisa tu red e intenta de nuevo.» | La API está apagada, el teléfono está en otra red, el firewall bloquea el 8080 o el APK tiene otra IP | Revisa la sección 16.1, paso 4. Si la IP cambió, corrige `produccion.json` y genera el APK otra vez |
| «Sin conexión» en Chrome | Se lanzó `flutter run -d chrome` sin el archivo de ambiente | Usa `--dart-define-from-file=ambientes/desarrollo.json` (sección 12.1) |
| «Sin conexión» con el APK de ngrok | La computadora, la API o ngrok están apagados | Sección 2.5 |
| «Tu sesión terminó. Vuelve a iniciar sesión.» | Se reinició la API o pasaron 12 horas sin usar la app | Vuelve a iniciar sesión |
| «Demasiados intentos. Espera unos minutos» | 10 contraseñas o códigos equivocados en 15 minutos | Espera 15 minutos |
| «El tiempo de espera se agotó» | La red es lenta o la computadora está suspendida | Desactiva la suspensión de la computadora de la API |
| La app instalada muestra la cinta DESARROLLO | No se usó `produccion.json` | Sección 13 |
| «App no instalada» | Hay otra versión firmada con otra clave, o el número de versión no subió | Sección 16.3 paso 1, o sección 16.5 |
| El build dice «Falta android/key.properties» | Esa computadora no tiene el keystore | Compila en la máquina que publica (sección 11) |
| El build dice «El release se compila con el ambiente de producción» | Faltó `--dart-define-from-file=ambientes/produccion.json` | Sección 13 |
| El build dice «no funciona en un teléfono real» | `produccion.json` no tiene la IP real | Sección 12.2 |
| El AAB dice «failed to strip debug symbols from native libraries» | Al SDK de Android le faltan las Command-line Tools | Android Studio › SDK Manager › SDK Tools › marca **Android SDK Command-line Tools** › Apply |
| El código de recuperación no llega y la API muestra `EmailJS respondió 403` | EmailJS bloquea los envíos que no vienen de un navegador | Sección 15, EmailJS |
| El guardia no puede leer el QR | Se negó el permiso de cámara | Sección 16.4, paso 4 |
| `JAVA_HOME is not set` al compilar | Flutter no encuentra Java | Instala Android Studio. Luego `flutter doctor` hasta que la línea de Android salga en verde |

# Parte 3. Fotos del manual

## 18. Cómo tomar las fotos

Las 16 capturas ya están en `docs/manual/capturas/` y cada figura de este manual apunta a su archivo. Para tomarlas:

1. Enciende MySQL y la API.
2. Desde `security_access`, ejecuta `flutter run -d chrome --dart-define-from-file=ambientes/desarrollo.json`. Las 16 capturas actuales se tomaron antes de que existiera la cinta DESARROLLO; las nuevas la mostrarán en la esquina.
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
