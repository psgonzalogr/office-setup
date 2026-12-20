# Instalador de Office · SafeTech

[![Validar instalador](https://github.com/psgonzalogr/office-setup/actions/workflows/validar.yml/badge.svg)](https://github.com/psgonzalogr/office-setup/actions/workflows/validar.yml)

Aplicación para que los clientes de SafeTech instalen **Office 2024**, **Office 2021** o **Microsoft 365** con un solo comando, sin tocar la consola después. Se abre maximizada, con el diseño claro estilo Apple de safe-tech.cl, y SafeBOT guía cada paso. Está pensada para personas con poca experiencia en computadores: letra grande, una sola acción principal por pantalla y ayuda por WhatsApp siempre visible.

## Cómo se usa (cliente)

1. Clic derecho en el botón Inicio → **Terminal** o **Windows PowerShell**.
2. Pegar este comando y presionar Enter:

```powershell
irm https://raw.githubusercontent.com/psgonzalogr/office-setup/main/office.ps1 | iex
```

3. Windows pregunta si se permiten cambios: responder **Sí**. El instalador se abre en una ventana nueva y la consola ya se puede cerrar.

Alternativa sin consola: descargar [`Instalar-Office-SafeTech.cmd`](https://github.com/psgonzalogr/office-setup/releases/latest/download/Instalar-Office-SafeTech.cmd) y abrirlo con doble clic. Muestra lo que está haciendo y, si algo falla (por ejemplo, sin Internet), deja el mensaje en pantalla.

> **¿Windows dice «Windows protegió su PC» o tu antivirus avisa?** Es normal: el archivo no tiene una firma digital de pago. Pulsa **Más información → Ejecutar de todas formas**. [Aquí explicamos por qué pasa y cómo comprobar que el archivo es el original](docs/SI-WINDOWS-TE-AVISA.md) (huella SHA-256 en cada release y VirusTotal).

Al abrirse aparece la bienvenida «Así funciona este instalador» (4 mensajes cortos: Office original, nada pirata, se activa con tu código, tus archivos no se tocan).

## Qué hace

| Producto | Instalación (ODT) | Activación |
|---|---|---|
| Office 2024 | `ProPlus2024Volume`, canal `PerpetualVL2024`, 64 bits, español | Automática con la clave y el código `ST-XXXXXX` |
| Office 2021 | `ProPlus2021Retail`, canal `Current`, 64 bits, español | Automática con la clave y el código `ST-XXXXXX` |
| Microsoft 365 | `O365ProPlusRetail`, canal `Current`, 64 bits, español | Tutorial integrado paso a paso con la cuenta que compró el cliente |

Los productos, canales y exclusiones (Lync; en 365 también Groove y OneDrive) se tomaron de los asistentes Inno Setup anteriores (2024 v1.2.9, 2021 v1.0.0, 365 v1.0.5). En Windows de 32 bits instala la edición de 32 bits.

### Instalación

1. Revisa Windows 10/11, al menos 10 GB libres y conexión con Microsoft.
2. Crea un punto de restauración (si Windows lo permite; si no, sigue igual).
3. Descarga la Herramienta de implementación de Office desde `officecdn.microsoft.com` y **verifica su firma digital de Microsoft**.
4. Cierra Word, Excel, etc., retira claves anteriores y servidores KMS (`ospp.vbs /unpkey`, `/remhst`) y quita los restos de activadores no oficiales (ver «Office pirateado» más abajo).
5. Si hay otro Office Click-to-Run, lo desinstala en silencio (`Remove All`) y lo verifica; las versiones MSI antiguas se quitan con `RemoveMSI`.
6. Instala el producto con la ventana de progreso de Microsoft y verifica que quedó instalado.

Microsoft 365: si ya está instalado (cualquier edición) y no hay activadores no oficiales, no se toca nada y se pasa directo al tutorial. Si está activado con un activador, se reinstala desde cero y se limpia. Mientras se instala, el cliente puede avanzar en la parte del tutorial que no necesita Word (portal, contraseña, Authenticator).

### Activación asistida (2021/2024)

Todo ocurre con ventanas emergentes; el cliente no escribe comandos ni copia números:

1. Registra la clave (`/inpkey`). Si la clave no corresponde al tipo de licencia instalada (error `0xC004F069`), instala las licencias de esa familia desde `Licenses16` y reintenta.
2. Prueba la activación en línea (`/act`). Si Microsoft informa que la clave está bloqueada (`0xC004C060`, `0xC004C003`, `0xC004C004`), se detiene sin gastar créditos.
3. Obtiene el ID de instalación (`/dinstid`) de la licencia de esa clave.
4. Pide el ID de confirmación a `getcid.safe-tech.cl/generate` con el código `ST-XXXXXX` del cliente (el mismo portal que ya usan).
5. Confirma con `/actcid` y verifica en `/dstatus` que la licencia quedó activada.

Si el código falla, se puede ingresar otro código, reintentar o **activar manualmente**: la ventana muestra el ID de instalación con botón para copiarlo, abre el portal y recibe el ID de confirmación.

El código se valida mientras se escribe con `getcid.safe-tech.cl/check-code` y muestra los créditos disponibles.

### Tutorial de Microsoft 365

Once pasos con voz de SafeBOT e imágenes de cada pantalla (se amplían con un clic): avisos y garantía, portal de Microsoft 365 en ventana privada, cambio de la contraseña temporal, Microsoft Authenticator (instalar, código QR y aprobación de prueba), inicio de sesión en Word con «No, solo esta aplicación» y comprobación de la licencia. Si la cuenta ya se configuró en otro computador, «Ya configuré mi cuenta» va directo a Word. Los pasos que no necesitan Word se pueden hacer mientras Office se instala.

### Office pirateado (activadores no oficiales)

Desinstalar Office no quita los activadores: el hook Ohook (`sppc.dll` en `Microsoft Office\root\vfs\System`) queda en la carpeta y haría pasar por activado al Office nuevo, y los activadores KMS dejan tareas, servicios y el servidor KMS configurado. Antes de instalar, y en la desinstalación profunda, el instalador busca y quita solo estas piezas conocidas:

- Ohook: `sppc.dll` y `sppcs.dll` en `root\vfs\System` y `root\vfs\SystemX86` de Office.
- Servidor KMS de Office (`KeyManagementServiceName` en `OfficeSoftwareProtectionPlatform`).
- KMS_VL_ALL: `SppExtComObjHook.dll`, el enganche en *Image File Execution Options* (`SppExtComObj.exe`, `osppsvc.exe`, solo si `VerifierDlls` lo nombra) y la tarea `\Microsoft\Windows\SoftwareProtectionPlatform\SvcTrigger`.
- KMSpico, KMSAuto y el KMS en línea de MAS: sus carpetas, tareas programadas y servicios.

Si encuentra algo, la pantalla de confirmación lo dice. Si el activador era de los que también activan Windows, avisa que Windows podría dejar de estar activado más adelante. En Microsoft 365 ya instalado con activador, en vez de ir directo al tutorial ofrece «Limpiar y reinstalar». Cada pieza quitada aparece en «Ver detalle».

### Desinstalación profunda

Botón «Desinstalar Office por completo» en la pantalla de inicio (franja «¿Ya tienes Office?»). Pide confirmación con lo que se borra y lo que no, y luego:

1. Crea un punto de restauración.
2. Cierra Word, Excel, etc.
3. Retira claves y activaciones (`ospp.vbs /unpkey`, `/remhst`) y las cuentas de Office guardadas en el Administrador de credenciales (`MicrosoftOffice1x*`).
4. Desinstala todas las versiones: Click-to-Run con la Herramienta de implementación (`Remove All`; si falla, con el desinstalador propio de cada producto), MSI 2007–2016 con `msiexec /x` y Office de escritorio de la Microsoft Store.
5. Borra los restos: servicio `ClickToRunSvc`, tareas `\Microsoft\Office\`, accesos directos que apuntan a Office, carpetas (`Microsoft Office`, `microsoft shared\ClickToRun`, `OFFICE15/16`, `ProgramData\Microsoft\ClickToRun` y `\Office`), registro de máquina (`Office\ClickToRun`, `Office\15.0/16.0`, `AppVISV`, `OfficeSoftwareProtectionPlatform`) y, por usuario, solo licencias, identidad y registro de Office.
6. Comprueba que no quedó nada. Si algo estaba en uso, pide reiniciar.

En la pantalla de avance, «Ver detalle de lo que se está quitando» muestra en vivo cada carpeta, clave, tarea y servicio que se borra.

**No toca nunca:** documentos, correos (`.pst`/`.ost`), la configuración personal de Office (plantillas, firmas, diccionario, autocorrección, perfiles de Outlook), OneDrive, Teams ni OneNote de la Tienda.

## Seguridad

- **No contiene secretos.** No usa el token de getcid.dev; solo llama a los endpoints públicos de `getcid.safe-tech.cl` con el código del cliente.
- Los registros nunca guardan la clave completa (solo los últimos 5 caracteres) ni el código completo.
- Office se descarga siempre desde Microsoft y se comprueba la firma del instalador.
- Los navegadores y Word se abren **sin** permisos de administrador.

## Registros y soporte

- Registros: `C:\ProgramData\SafeTech\Office\registros\<AAAAMMDD-hhmmss>\proceso.log`
- Si algo falla, la pantalla de error tiene **Guardar informe para soporte en el Escritorio**: un ZIP con el registro, información del equipo, estado de licencias y los registros de Microsoft (ODT), listo para enviar por WhatsApp. Antes de crearlo, el cliente ve qué incluye. El informe se **anonimiza**: además de la clave y el código ST, reemplaza el usuario de Windows, el nombre del equipo y los correos por `<usuario>`, `<equipo>` y `<correo>`.
- **Cierres inesperados:** mientras la app está abierta deja una marca en `C:\ProgramData\SafeTech\Office\sesion-abierta.json`. Si al abrirla de nuevo la marca sigue ahí, distingue si se reinició el PC o se cerró el instalador, lo anota en el registro y en el informe y, si estaba trabajando, le explica al cliente cómo retomar.
- **Pasos largos:** si un paso pasa más de un minuto sin cambios, la pantalla explica que sigue trabajando y que es normal; a los 5 minutos lo anota en el registro como paso lento.

## Desarrollo

Todo está en un solo archivo, [`office.ps1`](office.ps1) (Windows PowerShell 5.1 + WPF):

- **Arranque**: si no es administrador o no es la ventana propia, se relanza elevado (`-Verb RunAs`), oculto y en STA, descargando el script de nuevo en UTF-8.
- **Motor** (`$StEngine`): detección, ODT, OSPP, API. Se carga en la interfaz y en cada tarea en segundo plano (runspaces), así la ventana nunca se congela.
- **Interfaz**: XAML con la paleta clara estilo Apple de safe-tech.cl (fondo `#F5F5F7`, tarjetas `#FFFFFF`, texto `#1D1D1F`/`#424245`/`#6E6E73`, rojo `#D70015` solo para la acción principal). Detalle en [`DESIGN.md`](DESIGN.md).
- **Recursos** en [`assets/`](assets/): logo e ícono, imágenes del tutorial (`tutorial/v2`, ilustraciones con una cuenta de ejemplo), sonidos de aviso (`sonidos`) y voces de SafeBOT (`voz/v6`, voz «Zabra» de ElevenLabs, niveladas a −14,5 LUFS). Se descargan del repositorio al abrir la app y quedan en caché; al regrabar voces o rehacer imágenes se sube la carpeta (`v6` → `v7`) para que los equipos no usen las antiguas.

### Estructura del repositorio

| Ruta | Contenido |
|---|---|
| [`office.ps1`](office.ps1) | La aplicación completa (arranque, motor e interfaz) |
| [`Instalar-Office-SafeTech.cmd`](Instalar-Office-SafeTech.cmd) | Lanzador con doble clic; descarga `office.ps1` de `main` y lo ejecuta |
| [`assets/`](assets/) | Logo, imágenes del tutorial, sonidos y voces |
| [`tests/`](tests/) | Pruebas Pester del motor |
| [`.github/workflows/`](.github/workflows/) | Validación en Windows y publicación de releases |
| [`docs/`](docs/) | Para clientes: [qué hacer si Windows o el antivirus avisan](docs/SI-WINDOWS-TE-AVISA.md) |
| [`CHANGELOG.md`](CHANGELOG.md) | Historial de versiones |
| [`CLAUDE.md`](CLAUDE.md) | Instrucciones para Claude Code (commits y versiones) |
| [`PRODUCT.md`](PRODUCT.md), [`DESIGN.md`](DESIGN.md), [`.impeccable/`](.impeccable/) | Contexto de producto y sistema de diseño (colores, tipografía, componentes) |

Para abrir el **modo demostración** en cualquier Windows:

```powershell
$env:SAFETECH_OFFICE_MODE = 'demo'; irm https://raw.githubusercontent.com/psgonzalogr/office-setup/main/office.ps1 | iex
```

En equipos modestos (menos de 6 GB de RAM, 2 núcleos o disco mecánico) y cuando Windows tiene las animaciones apagadas, la app se usa sin animaciones.

Variables de entorno útiles:

| Variable | Uso |
|---|---|
| `SAFETECH_OFFICE_BRANCH` | Probar otra rama por nombre (descarga script y recursos de esa rama) |
| `SAFETECH_OFFICE_URL` | Probar una URL raw distinta de `office.ps1` |
| `SAFETECH_OFFICE_ASSETS` | Usar los recursos de una carpeta local en vez de descargarlos |
| `SAFETECH_OFFICE_MODE=lib` | Solo carga funciones (pruebas) |
| `SAFETECH_OFFICE_MODE=selftest` | Dibuja cada pantalla en PNG sin instalar nada (en `SAFETECH_OFFICE_OUT`) |
| `SAFETECH_OFFICE_MODE=demo` | **Modo demostración**: la app completa con pasos simulados (instalar, activar, tutorial, desinstalar). No pide administrador ni cambia nada; sirve para probar cambios, grabar videos o mostrarla |

GitHub Actions ([`validar.yml`](.github/workflows/validar.yml)) corre en Windows en cada push: sintaxis en PowerShell 5.1, PSScriptAnalyzer, pruebas Pester ([`tests/`](tests/)) y la autoprueba de la interfaz, que sube las capturas como artefacto.

Para publicar una versión: subir `Version` en `office.ps1` y anotarla en `CHANGELOG.md` y en la sección «Versión» de este README. Cuando el CI pasa en `main`, [`release.yml`](.github/workflows/release.yml) crea la etiqueta `vX.Y.Z` y la release, con las notas del CHANGELOG y el `.cmd` adjunto.

## Versión

Versión actual: **1.9.0**. El historial completo está en [`CHANGELOG.md`](CHANGELOG.md).

---

SafeTech SpA · Antofagasta, Chile · [safe-tech.cl](https://safe-tech.cl) · Revendedor independiente, no afiliado a Microsoft. Microsoft y Office son marcas de Microsoft Corporation.
