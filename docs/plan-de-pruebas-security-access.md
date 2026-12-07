# Plan de pruebas de frontend: Security Access

Las historias `HU-01` a `HU-27` equivalen a `R1` a `R27` del documento de historias de usuario. Cada historia tiene tres pruebas: una unitaria, una de interfaz y una de integración.

## Índice

| Módulo | Historias |
|---|---|
| [Autenticación](#módulo-1-autenticación) | HU-01, HU-02, HU-03 |
| [Gestión de viviendas](#módulo-2-gestión-de-viviendas) | HU-04, HU-05, HU-06, HU-07 |
| [Gestión de usuarios](#módulo-3-gestión-de-usuarios) | HU-08, HU-09, HU-10, HU-11 |
| [Residente](#módulo-4-residente) | HU-12, HU-13, HU-14 |
| [Guardia](#módulo-5-guardia--seguridad) | HU-15, HU-16, HU-17, HU-18, HU-19, HU-20, HU-21, HU-22 |
| [Administración: reportes](#módulo-6-administración-reportes) | HU-23, HU-24, HU-25, HU-26, HU-27 |

---

## Módulo 1: Autenticación

### HU-01 · Iniciar sesión

| ID | Tipo | Qué comprueba | Criterio de aceptación |
|---|:---:|---|---|
| UT-HU01 | Unitaria | Correo y contraseña rechazan vacío. El correo rechaza formato inválido (`ana@`). | Campos marcados como obligatorios. |
| UI-HU01 | Interfaz | Iniciar sesión como residente, guardia y administrador. Ver el enlace "Recuperar contraseña". | Al ingresar se muestra el menú del rol. "Recuperar contraseña" visible en inicio. |
| IT-HU01 | Integración | Enviar el formulario con credenciales válidas, incorrectas y de cuenta inactiva. | Incorrectas: "Credenciales inválidas". Inactiva: "Su cuenta se encuentra desactivada". |

### HU-02 · Recuperar contraseña

| ID | Tipo | Qué comprueba | Criterio de aceptación |
|---|:---:|---|---|
| UT-HU02 | Unitaria | Nueva contraseña con mínimo 8 caracteres, una mayúscula y un número (`abc` falla, `Abcdefg1` pasa). | Regla de negocio: requisitos mínimos de contraseña. |
| UI-HU02 | Interfaz | Abrir "Recuperar contraseña", pedir el código y ver el formulario de la nueva contraseña. | Enlace válido: formulario de nueva contraseña. |
| IT-HU02 | Integración | Solicitar recuperación con un correo registrado y con uno no registrado. Guardar la nueva contraseña. | No registrado: mensaje sin confirmar existencia. Registrado: "Si está registrado, recibirás instrucciones". Al actualizar, regresa a inicio con mensaje de éxito. |

### HU-03 · Cambiar contraseña

| ID | Tipo | Qué comprueba | Criterio de aceptación |
|---|:---:|---|---|
| UT-HU03 | Unitaria | La nueva contraseña y su confirmación coinciden, cumple requisitos y es distinta de la actual. | Si no coinciden: "Las contraseñas no coinciden". |
| UI-HU03 | Interfaz | Desde la cuenta, tocar "Cambiar contraseña" y ver el formulario de 3 campos. | Opción disponible en el menú de la cuenta. |
| IT-HU03 | Integración | Enviar con la contraseña actual incorrecta y luego con la correcta. | Incorrecta: mensaje de error. Éxito: "Contraseña actualizada correctamente". |

---

## Módulo 2: Gestión de viviendas

*Solo Administrador.*

### HU-04 · Crear vivienda

| ID | Tipo | Qué comprueba | Criterio de aceptación |
|---|:---:|---|---|
| UT-HU04 | Unitaria | Identificador obligatorio. Un número repetido se rechaza. Se puede crear sin residente. | Número repetido: "La vivienda ya está registrada". |
| UI-HU04 | Interfaz | Tocar "Nueva vivienda", guardar y volver al listado. Ver la vivienda en el desplegable del registro de usuario. | Aparece en el listado con estado visible. Queda lista para los desplegables. |
| IT-HU04 | Integración | Guardar una vivienda sin residente. Repetir con número duplicado. | Sin residente queda "Disponible". Duplicado: "La vivienda ya está registrada". |

### HU-05 · Consultar viviendas

| ID | Tipo | Qué comprueba | Criterio de aceptación |
|---|:---:|---|---|
| UT-HU05 | Unitaria | Filtro por estado (Disponible, Asignada, Inactiva), búsqueda por número o residente y orden por número. | Filtros funcionan correctamente. Lista ordenada por número de vivienda. |
| UI-HU05 | Interfaz | Distinguir los 3 estados visualmente. Los botones "Editar" y "Ver historial" abren su pantalla. | Se distinguen visualmente los 3 estados. |
| IT-HU05 | Integración | Aplicar filtro y búsqueda. La lista muestra número, dirección, residente y estado. | Cada vivienda muestra claramente si tiene responsable. |

### HU-06 · Editar vivienda / Reasignar residente

| ID | Tipo | Qué comprueba | Criterio de aceptación |
|---|:---:|---|---|
| UT-HU06 | Unitaria | El número no se modifica. Cambiar residente sin confirmación se rechaza. El historial de visitas de la vivienda se conserva. | Campo número bloqueado para edición. Historial anterior intacto. |
| UI-HU06 | Interfaz | "Editar" abre el formulario con datos cargados y número deshabilitado. Cambiar residente pide confirmación. | Formulario con datos actuales cargados. Al cambiar residente solicita confirmación. |
| IT-HU06 | Integración | Guardar la dirección y reasignar el residente confirmando el cambio. | Mensaje "Vivienda actualizada correctamente". El residente anterior ya no crea invitaciones ahí. El nuevo obtiene acceso inmediato. |

### HU-07 · Desactivar vivienda

| ID | Tipo | Qué comprueba | Criterio de aceptación |
|---|:---:|---|---|
| UT-HU07 | Unitaria | El desplegable de viviendas excluye las "Inactiva". El historial de esa vivienda sigue consultable. | Ya no aparece en desplegables al crear usuarios. Historial sigue disponible. |
| UI-HU07 | Interfaz | "Desactivar" abre el diálogo. Cancelar no cambia nada. Confirmar actualiza el listado. "Reactivar" vuelve a dejarla disponible. | Solicita confirmación antes de proceder. |
| IT-HU07 | Integración | Confirmar la desactivación. El residente intenta crear una invitación. | Estado "Inactiva". Mensaje "Su vivienda no está activa". |

---

## Módulo 3: Gestión de usuarios

*Solo Administrador.*

### HU-08 · Crear usuario

| ID | Tipo | Qué comprueba | Criterio de aceptación |
|---|:---:|---|---|
| UT-HU08 | Unitaria | Validar nombre, correo, teléfono y rol. Con rol Residente, la vivienda es obligatoria. | Residente sin vivienda: "Debes asignar una vivienda". |
| UI-HU08 | Interfaz | Cambiar el rol: Residente muestra el desplegable de vivienda, Guardia y Administrador lo ocultan. El desplegable no lista viviendas inactivas. | Desplegable muestra solo viviendas existentes y activas. Con Guardia o Administrador no aparece el campo vivienda. |
| IT-HU08 | Integración | Crear un residente con vivienda. Repetir con correo duplicado. | Duplicado: "El correo ya está registrado". Usuario queda "Activo". Mensaje "Usuario registrado correctamente". La vivienda pasa a "Asignada". |

### HU-09 · Consultar usuarios

| ID | Tipo | Qué comprueba | Criterio de aceptación |
|---|:---:|---|---|
| UT-HU09 | Unitaria | Filtro por rol y estado, orden por nombre. El modelo de usuario no incluye contraseña. | Filtros reducen la lista correctamente. No se muestran contraseñas. |
| UI-HU09 | Interfaz | Activos e inactivos se ven distintos. "Editar" y "Cambiar estado" abren la pantalla o el diálogo correcto. | Se distinguen visualmente usuarios activos e inactivos. |
| IT-HU09 | Integración | Cargar la lista. Se muestran nombre, correo, rol, vivienda y estado. | Lista ordenada por nombre. Vivienda asignada aparece con su número. |

### HU-10 · Editar usuario

| ID | Tipo | Qué comprueba | Criterio de aceptación |
|---|:---:|---|---|
| UT-HU10 | Unitaria | El correo no cambia. Cambiar vivienda desvincula la anterior y asigna la nueva. | Campo correo bloqueado. Vivienda anterior vuelve a "Disponible". |
| UI-HU10 | Interfaz | "Editar" abre el formulario con datos cargados y correo deshabilitado. El diálogo permite cancelar o confirmar. | Formulario con datos cargados. Cambio de vivienda confirma la acción. |
| IT-HU10 | Integración | Cambiar la vivienda de un residente, confirmar y guardar. | Nueva asignación se refleja de inmediato. La vivienda anterior queda "Disponible". |

### HU-11 · Desactivar usuario

| ID | Tipo | Qué comprueba | Criterio de aceptación |
|---|:---:|---|---|
| UT-HU11 | Unitaria | Desactivar no borra al usuario. Si es residente, su vivienda pasa a "Disponible". | Vivienda liberada aparece como "Disponible". Historial intacto. |
| UI-HU11 | Interfaz | "Cambiar estado" abre el diálogo. Cancelar no cambia nada. Confirmar actualiza la lista. Reactivar vuelve a dejarlo activo. | Solicita confirmación antes de proceder. |
| IT-HU11 | Integración | Confirmar la desactivación de un residente e intentar iniciar sesión con esa cuenta. | Estado "Inactivo". Ingreso denegado: "Su cuenta se encuentra desactivada". |

---

## Módulo 4: Residente

### HU-12 · Crear invitación de visita

| ID | Tipo | Qué comprueba | Criterio de aceptación |
|---|:---:|---|---|
| UT-HU12 | Unitaria | Nombre del visitante obligatorio. Fecha de entrada no anterior a hoy. Hora de salida posterior a la entrada. El código QR no se repite. | Validación de fechas al ingresar. La invitación inicia "Activa". |
| UI-HU12 | Interfaz | Ver el QR, tocar compartir y ver la invitación en el listado como "Activa". | QR visible y compartible. Invitación en historial como "Activa". |
| IT-HU12 | Integración | Crear una invitación válida y recibir el QR. Repetir con la vivienda inactiva. | Vivienda inactiva: "Su vivienda no está activa". QR visible. |

### HU-13 · Consultar historial de visitas

| ID | Tipo | Qué comprueba | Criterio de aceptación |
|---|:---:|---|---|
| UT-HU13 | Unitaria | Orden por fecha, más reciente primero. Fecha inicial no mayor que la final. Solo visitas del residente actual. | Ordenada por fecha, más reciente primero. No aparecen datos de otras viviendas ni anteriores. |
| UI-HU13 | Interfaz | Abrir el historial desde el menú. La pantalla es de solo lectura, sin editar ni eliminar. | No se pueden eliminar ni modificar registros. |
| IT-HU13 | Integración | Filtrar por fechas. Se muestran visitante, fecha, hora de entrada y salida y estado. | Solo muestra sus propios registros. |

### HU-14 · Cancelar invitación

| ID | Tipo | Qué comprueba | Criterio de aceptación |
|---|:---:|---|---|
| UT-HU14 | Unitaria | Solo se cancela una invitación activa y sin entrada. Un QR cancelado no abre una entrada. | La invitación deja de estar disponible para acceso. Permanece en el historial. |
| UI-HU14 | Interfaz | Cancelar abre el diálogo. Cancelar el diálogo no cambia el estado. Confirmar muestra la invitación como "Cancelada". | Solicita confirmación antes de cancelar. El residente la consulta como "Cancelada". |
| IT-HU14 | Integración | El residente cancela una invitación activa. El guardia escanea ese QR. | Mensaje "Invitación cancelada". |

---

## Módulo 5: Guardia / Seguridad

### HU-15 · Registrar entrada por escaneo QR

| ID | Tipo | Qué comprueba | Criterio de aceptación |
|---|:---:|---|---|
| UT-HU15 | Unitaria | Tipo y número de identificación obligatorios. El QR se clasifica como válida, inválida o vencida. Sin coincidencia de identidad no se autoriza la entrada. | Campo vacío: botón Confirmar bloqueado. Confirmar deja la visita "Dentro". |
| UI-HU15 | Interfaz | "Registrar entrada" abre la cámara sola. Antes de escanear no hay campos. El tipo de identificación es un desplegable. | "Registrar entrada" abre cámara automáticamente. Tipo de identificación en lista desplegable. |
| IT-HU15 | Integración | Escanear un QR válido, cargar los datos, llenar la identificación y confirmar. Repetir con un QR inválido. | QR válido: datos cargados y campos habilitados. QR inválido: mensaje, no avanza. |

### HU-16 · Registrar salida por escaneo QR

| ID | Tipo | Qué comprueba | Criterio de aceptación |
|---|:---:|---|---|
| UT-HU16 | Unitaria | Solo se cierra un registro con entrada y sin salida. Al cerrar, el estado pasa a "Completada". | Sin entrada activa: "No hay registro de entrada". |
| UI-HU16 | Interfaz | "Registrar salida" abre la cámara sola. La pantalla no pide datos de identificación. | Se abre cámara automáticamente. No se piden datos de identificación de nuevo. |
| IT-HU16 | Integración | Escanear un QR con entrada activa, ver los datos y confirmar. | Con entrada: muestra datos y confirmar. Al confirmar, hora de salida registrada. |

### HU-17 · Registrar acceso rechazado

| ID | Tipo | Qué comprueba | Criterio de aceptación |
|---|:---:|---|---|
| UT-HU17 | Unitaria | El motivo es obligatorio. "Otro" exige descripción. El rechazo no crea una entrada ni deja la visita "Dentro". | Motivos: QR inválido, vencido, cancelado, identidad no coincidente, vivienda inactiva y otro. |
| UI-HU17 | Interfaz | Tras escanear, elegir un motivo predefinido. Al elegir "Otro", aparece el campo de descripción. | Se muestran los motivos predefinidos. "Otro" solicita una descripción. |
| IT-HU17 | Integración | Rechazar un QR válido por identidad no coincidente. | El rechazo queda asociado al guardia, fecha, hora y vivienda. La visita no pasa a "Dentro". |

### HU-18 · Gestionar salida manual

| ID | Tipo | Qué comprueba | Criterio de aceptación |
|---|:---:|---|---|
| UT-HU18 | Unitaria | Solo un guardia cierra una visita "Dentro". El motivo es obligatorio. Una visita completada no se cierra otra vez. | Una visita completada no puede cerrarse nuevamente. |
| UI-HU18 | Interfaz | Buscar la visita por vivienda, visitante o identificación. El diálogo pide motivo y confirmación. | Permite buscar la visita activa. Solicita confirmación antes de cerrar la visita. |
| IT-HU18 | Integración | Cerrar una visita dentro sin escanear el QR. | Registra guardia, fecha, hora y motivo. La visita queda "Completada" y la operación queda en auditoría. |

### HU-19 · Validar identidad del visitante

| ID | Tipo | Qué comprueba | Criterio de aceptación |
|---|:---:|---|---|
| UT-HU19 | Unitaria | Sin coincidencia de identidad, la entrada autorizada se rechaza. La identificación es obligatoria para autorizar. | Si no coincide, no se permite registrar la entrada como autorizada. |
| UI-HU19 | Interfaz | Después de un QR válido se ven los datos de la invitación y la pregunta de si la identidad coincide. | Los datos de la invitación se muestran antes de confirmar. El guardia puede indicar si la identidad coincide. |
| IT-HU19 | Integración | Confirmar con identidad coincidente y repetir marcando que no coincide. | Coincide: la entrada se registra. No coincide: se puede rechazar con motivo y no queda "Dentro". |

### HU-20 · Gestionar permisos de cámara y lectura del QR

| ID | Tipo | Qué comprueba | Criterio de aceptación |
|---|:---:|---|---|
| UT-HU20 | Unitaria | Un código vacío o ajeno al sistema no avanza. El mensaje no incluye detalle interno del fallo. | QR ilegible: "No se pudo leer el código". QR inválido: "Código QR inválido". |
| UI-HU20 | Interfaz | Sin permiso de cámara se muestra cómo habilitarlo. Con permiso, la cámara inicia el escaneo. | Solicita el permiso de cámara. Si se deniega, indica cómo habilitarlo. |
| IT-HU20 | Integración | Enviar una lectura ilegible y un código que no existe. | No se avanza al formulario. Los mensajes son "No se pudo leer el código" y "Código QR inválido". |

### HU-21 · Consultar visitas dentro de la residencial

| ID | Tipo | Qué comprueba | Criterio de aceptación |
|---|:---:|---|---|
| UT-HU21 | Unitaria | Solo entran visitas con entrada y sin salida. El orden es por hora de entrada. El filtro por vivienda deja fuera las demás. | Lista ordenada por hora de entrada. |
| UI-HU21 | Interfaz | Abrir "Visitas dentro" desde el menú del guardia y filtrar por vivienda. | Permite filtrar por vivienda. Se ven visitante, vivienda, identificación y hora de entrada. |
| IT-HU21 | Integración | Registrar una entrada y verla en la lista. Registrar su salida y volver a consultar. | Una visita desaparece de la lista al registrar su salida. |

### HU-22 · Notificar eventos de visita

| ID | Tipo | Qué comprueba | Criterio de aceptación |
|---|:---:|---|---|
| UT-HU22 | Unitaria | La notificación se dirige solo al residente actual. Un fallo al notificar no deshace la entrada, la salida ni el rechazo. | Solo se notifica al residente actual de la vivienda. |
| UI-HU22 | Interfaz | El residente abre "Notificaciones" y ve el texto del evento, sin datos de más. | La notificación queda disponible en el historial de la aplicación. |
| IT-HU22 | Integración | Registrar entrada, salida y rechazo de un visitante de su vivienda. | Entrada: visitante y hora. Salida: visitante y hora. Rechazo: visitante y motivo. |

---

## Módulo 6: Administración, reportes

### HU-23 · Consultar reporte general de accesos

| ID | Tipo | Qué comprueba | Criterio de aceptación |
|---|:---:|---|---|
| UT-HU23 | Unitaria | Combinar filtros de fechas, vivienda y estado. Ordenar por fecha y hora. Detectar registros sin hora de salida. | Lista ordenada por fecha y hora. Registros sin salida destacados. |
| UI-HU23 | Interfaz | Los registros sin salida se resaltan. El detalle es de solo lectura. El botón "Exportar" está disponible. | Registros sin salida destacados claramente. No se pueden modificar ni eliminar registros. |
| IT-HU23 | Integración | Aplicar filtros combinados, incluida una vivienda que cambió de residente. | Se ven todos los accesos de la vivienda a lo largo del tiempo. Datos de identificación visibles. |

### HU-24 · Registrar auditoría de operaciones

| ID | Tipo | Qué comprueba | Criterio de aceptación |
|---|:---:|---|---|
| UT-HU24 | Unitaria | Cada anotación conserva usuario, fecha, operación, vivienda y resultado. Un registro ya guardado no se edita ni se borra. | Los registros de auditoría no se pueden modificar ni eliminar. |
| UI-HU24 | Interfaz | Solo el administrador ve "Auditoría". Los filtros de usuario, rol, operación, vivienda y fechas reducen la lista. | Los filtros funcionan correctamente. |
| IT-HU24 | Integración | Iniciar sesión con error, crear una vivienda y registrar una entrada. Consultar la auditoría. | Cada operación muestra usuario, fecha, hora, acción y resultado. Las operaciones fallidas también quedan registradas. |

### HU-25 · Consultar invitaciones y visitas

| ID | Tipo | Qué comprueba | Criterio de aceptación |
|---|:---:|---|---|
| UT-HU25 | Unitaria | Solo se listan invitaciones de la vivienda del residente. Una invitación activa cuya vigencia ya pasó se marca vencida. | Permite consultar activas, usadas, vencidas y canceladas. |
| UI-HU25 | Interfaz | Filtrar por estado y abrir el detalle de una invitación. El detalle no permite modificar el acceso. | El residente puede abrir el detalle de cada invitación. |
| IT-HU25 | Integración | Crear, usar y cancelar invitaciones. Consultar la lista. | Muestra si la visita está sin entrada, dentro o completada. No aparecen invitaciones de otra vivienda. |

### HU-26 · Exportar reportes

| ID | Tipo | Qué comprueba | Criterio de aceptación |
|---|:---:|---|---|
| UT-HU26 | Unitaria | El CSV usa los mismos filtros del reporte. Sin filas, la exportación se rechaza. La exportación se anota en auditoría. | El archivo respeta los filtros. Un resultado sin registros no genera archivo. |
| UI-HU26 | Interfaz | En el reporte, tocar "Exportar". Con datos se confirma la descarga. Sin datos se muestra el aviso. | Permite exportar en CSV. "No hay datos para exportar" cuando la lista está vacía. |
| IT-HU26 | Integración | Filtrar el reporte y exportar. Abrir el archivo. | El archivo contiene encabezados y datos consistentes con el filtro. Mensaje "Se descargó el reporte". |

### HU-27 · Gestionar sesión y acceso seguro

| ID | Tipo | Qué comprueba | Criterio de aceptación |
|---|:---:|---|---|
| UT-HU27 | Unitaria | Cerrar sesión deja la sesión vacía. Pasado el tiempo de inactividad, la sesión deja de ser válida. | El cierre de sesión invalida la sesión actual. Una sesión inactiva expira. |
| UI-HU27 | Interfaz | En "Tu cuenta" está "Cerrar sesión". Tras cerrar, el botón atrás no vuelve al menú. | Opción "Cerrar sesión" disponible desde el menú de usuario. |
| IT-HU27 | Integración | Cerrar sesión y también dejar pasar el tiempo de inactividad. | Al cerrar no se regresa a pantallas protegidas. La sesión expirada muestra "Tu sesión expiró por inactividad" y pide iniciar sesión. |
