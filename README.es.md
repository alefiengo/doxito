[English](README.md) | **Español**

# Doxito

Doxito es un agente de IA para Docker en tu terminal: puedes preguntar en lenguaje natural, investiga con herramientas reales y cada cambio espera tu aprobación. Funciona con Anthropic, OpenAI, Google Gemini, Ollama (local) o cualquier endpoint compatible con OpenAI. Sin un modelo, las reglas locales en inglés y español siguen respondiendo a solicitudes comunes. Solo Docker; Podman todavía no está soportado.

![Diagnóstico con IA de un contenedor de ejemplo que se reinicia](docs/screenshots/es/ai-diagnosis.png)

*Salida real del modo demo con un modelo Claude (`claude-sonnet-5-5`) y datos de ejemplo.*

La versión actual es **0.4.0** (2026-12-17). La interfaz admite inglés y español; las respuestas del modelo se solicitan en el idioma seleccionado, pero siguen siendo generadas por el modelo. La documentación técnica está en inglés; este README también está disponible en [inglés](README.md).

## Inicio rápido

Instalar desde tu cuenta de usuario:

```sh
curl -fsSLO https://github.com/alefiengo/doxito/releases/latest/download/install.sh
sh ./install.sh
```

Windows PowerShell:

```powershell
Invoke-WebRequest https://github.com/alefiengo/doxito/releases/latest/download/install.ps1 -OutFile install.ps1 -UseBasicParsing
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
```

Ejecutar `doxito`. El primer inicio interactivo pregunta el idioma de la interfaz (con inglés preseleccionado) y lo guarda en el archivo de configuración. Sin un modelo configurado, a continuación se abre **Configurar modelo de IA**:

![Configuración guiada del modelo de IA](docs/screenshots/es/setup.png)

Elegir el proveedor ([captura de la selección de proveedor](docs/screenshots/es/setup-provider.png)), el modelo y el destino. Guardar la clave en una variable de entorno con el nombre que elijas; la configuración solo guarda el nombre de esa variable, nunca la clave en el archivo. Al guardar no se pide reemplazar el archivo que Doxito acaba de escribir. Luego preguntar `¿Hay algún problema?`.

## Conectar un modelo

Elegir un proveedor en la configuración guiada o configurar uno de estos ajustes predefinidos:

| Proveedor | Protocolo y URL base predeterminada |
|---|---|
| `anthropic` | Messages: `https://api.anthropic.com` |
| `openai` | Chat Completions: `https://api.openai.com/v1` |
| `gemini` | Chat Completions: `https://generativelanguage.googleapis.com/v1beta/openai` |
| `ollama` | Chat nativo: `http://localhost:11434` |
| `openai-compatible` | Chat Completions: se requiere una `base_url` personalizada, incluido cualquier prefijo de la API. |

Estos ejemplos mínimos usan las mismas claves y nombres ilustrativos de modelos que el ejemplo de configuración; no se ha verificado la disponibilidad actual de los modelos. Usar un solo bloque `[llm]`.

OpenAI alojado (definir `OPENAI_API_KEY` en el entorno):

```toml
[llm]
provider = "openai"
model = "gpt-4o"
api_key_env = "OPENAI_API_KEY"

[privacy]
remote_allowed = true
```

Ollama local (no requiere clave de API):

```toml
[llm]
provider = "ollama"
model = "llama3.1"
base_url = "http://localhost:11434"
```

Los destinos remotos requieren HTTPS, una clave, `[privacy] remote_allowed = true` y el consentimiento de la sesión antes de la primera solicitud (`--allow-remote` en modo de impresión). Los fragmentos de logs requieren un permiso aparte (`--share-logs` en modo de impresión) y pasan por el ocultamiento de datos sensibles antes de enviarse.

Usar `/model` para ver el modelo actual o `/model <provider> <model>` para cambiarlo durante la sesión. Usar `/setup` para abrir la configuración guiada; activa un modelo utilizable sin reiniciar.

## Probar sin tocar tu Docker

Ejecutar `doxito --demo` para probar Doxito con datos de ejemplo y tu modelo configurado, si lo hay. Nunca se conecta a Docker; las acciones aprobadas solo afectan al motor de ejemplo. Los modelos remotos requieren el ajuste de privacidad habitual y el consentimiento de la sesión (`--allow-remote` en modo de impresión); compartir logs sigue siendo una decisión aparte. Sin un modelo, responden las reglas locales y la configuración permanece cerrada; `/setup` no está disponible en el modo demo.

![Inventario de contenedores con un modelo configurado y datos de ejemplo](docs/screenshots/es/ai-inventory.png)

*Salida real del modo demo con un modelo configurado y datos de ejemplo.*

![Diálogo de aprobación para reiniciar un contenedor de ejemplo](docs/screenshots/es/approval.png)

*Cada cambio requiere tu confirmación en un diálogo que muestra el destino y el motor.*

## Instalar y actualizar

Este repositorio distribuye binarios, instaladores, documentación de usuario e informes de errores. El código fuente de Doxito es privado. Las versiones se publican en [alefiengo/doxito](https://github.com/alefiengo/doxito/releases).

Las versiones se generan para Linux, macOS (`darwin`) y Windows en amd64 y arm64. Consultar los comandos de instalación en [Inicio rápido](#inicio-rápido).

En Unix se instala en `~/.local/bin/doxito`; en Windows, en `%LOCALAPPDATA%\Programs\doxito\doxito.exe`. Agregar ese directorio al PATH si hace falta. Ambos verifican el binario con `checksums.txt`.

Los binarios de Windows no están firmados. Smart App Control los bloquea cuando está activado, incluidos los binarios descargados por el instalador o el actualizador. En esos equipos, ejecutar el binario de Linux dentro de WSL 2 con la integración de WSL de Docker Desktop; esa combinación se verificó en una ejecución real el 2026-12-02.

| Ajuste | Efecto |
|---|---|
| `DOXITO_VERSION` | Etiqueta de la versión del instalador, con el prefijo `v` (por ejemplo, `v0.4.0`); por defecto, `latest`. No fija la versión de `doxito update`. |
| `DOXITO_INSTALL_BASE_URL` | Espejo de versiones; por defecto, `https://github.com/alefiengo/doxito/releases`. Los archivos usan `latest/download/<asset>` o `download/<tag>/<asset>`. Un espejo propio también debe servir JSON en `<base>/latest` con un `tag_name` estable para `doxito update`; el valor por defecto usa la API de versiones de GitHub. La URL debe usar HTTPS, o HTTP sin cifrar solo para `localhost`, `[::1]` o una dirección `127.x.y.z`, y no debe contener credenciales ni `@` antes de la ruta. |
| `DOXITO_ALLOW_ROOT=1` | Permite ejecutar como root solo el instalador de Unix. |

Los archivos se llaman `doxito-<os>-<arch>`, con `.exe` en Windows.

Para instalar una versión concreta:

```sh
DOXITO_VERSION=v0.4.0 sh ./install.sh
```

```powershell
$env:DOXITO_VERSION = 'v0.4.0'
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
```

Los instaladores descargan como máximo 1 MiB para `checksums.txt` y 256 MiB para el binario (el instalador de Unix aplica este límite durante la transferencia con curl 8.4 o posterior). El instalador de Unix da 30 segundos para conectar y detiene una descarga que se mantiene por debajo de 1 KiB/s durante 60 segundos; el instalador de Windows da 60 segundos para conectar y recibir la respuesta, y 60 segundos sin datos. Ambos abandonan un archivo a los 15 minutos. `doxito update` da 2 minutos para los metadatos de la versión y 15 minutos en total, y detiene la descarga del binario si no recibe datos durante 60 segundos.

Ejecutar `doxito update` con el usuario propietario del ejecutable para instalar una versión estable más reciente. El actualizador rechaza la ejecución como root y requiere acceso de escritura al directorio del ejecutable. Las sumas de verificación proporcionan integridad, pero no autentican al publicador; consultar [integridad de las versiones](#privacidad) para conocer el comportamiento del reemplazo y los límites de verificación por plataforma.

Una sesión normal usa tu configuración de Docker. Si no se puede contactar al motor, la TUI sigue disponible para la ayuda, `/doctor` y `/reconnect`. Doxito no ejecuta `sudo` ni cambia los permisos del socket.

Ejecutar `doxito doctor` para comprobar Docker, la disponibilidad de Compose y el endpoint del modelo.

## Desinstalar

Cerrar Doxito y luego eliminar su ejecutable:

```sh
rm -- "$HOME/.local/bin/doxito"
```

En Windows, eliminar la carpeta de instalación completa; después de una actualización también puede contener `doxito.exe.old`:

```powershell
Remove-Item -LiteralPath "$env:LOCALAPPDATA\Programs\doxito" -Recurse
```

Estas son las ubicaciones predeterminadas del instalador; si moviste el ejecutable, eliminar esa copia. La configuración (con las copias de seguridad numeradas `config.toml.bak`, si las hay) y las sesiones guardadas permanecen. Por defecto están en `~/.config/doxito` y `~/.local/state/doxito` en Unix, y en `%USERPROFILE%\.config\doxito` y `%USERPROFILE%\.local\state\doxito` en Windows; `DOXITO_CONFIG`, `XDG_CONFIG_HOME`, `XDG_STATE_HOME` o `HOME` las cambian (consultar [Configuración](#configuración) y [sesiones guardadas](#modo-de-impresión-y-sesiones-guardadas)). Para descartar también tus ajustes y conversaciones guardadas de las ubicaciones predeterminadas:

```sh
rm -r -- "$HOME/.config/doxito" "$HOME/.local/state/doxito"
```

```powershell
Remove-Item -LiteralPath "$env:USERPROFILE\.config\doxito", "$env:USERPROFILE\.local\state\doxito" -Recurse
```

## Línea de comandos

```text
doxito                               Abre la TUI conectada a Docker
doxito --demo                        Abre la TUI con datos ficticios; usa tu modelo configurado si hay uno
doxito -p [pregunta]                 Responde una vez; lee de la entrada estándar si se omite la pregunta
  --allow-remote                     Permite usar el modelo remoto configurado
  --share-logs                       Permite también compartir logs con el modelo remoto
doxito --resume [id]                 Selecciona o continúa una conversación guardada
doxito update                        Verifica e instala la última versión estable
doxito ps [-a|--all] [--json]        Lista contenedores
doxito logs <contenedor> [--tail N]  Muestra los últimos logs (por defecto 100, 1–5000)
doxito inspect <contenedor> [--json] Muestra el detalle de un contenedor
doxito doctor                        Comprueba el motor y el proveedor de IA
doxito config                        Muestra la configuración actual
doxito config init [ruta]            Crea un archivo de configuración de ejemplo
doxito version                       Muestra la versión
doxito licenses                      Muestra la licencia y los avisos de terceros
doxito --help                        Muestra esta ayuda
```

Una referencia de contenedor es un nombre exacto que distingue mayúsculas y minúsculas, un ID completo o un prefijo de ID de al menos cuatro caracteres. Las coincidencias ambiguas se rechazan y se muestran los candidatos. Para `logs` e `inspect`, la referencia puede ir antes o después de las opciones. `--json` emite JSON saneado sin color ni adornos. `-h` o `--help` después de cualquier comando, incluidos `--demo`, `-p` y `--resume`, muestra esta ayuda. Los comandos de la CLI no tienen mascota.

| Código de salida | Significado |
|---|---|
| 0 | Éxito |
| 1 | Error |
| 2 | Error de uso |
| 3 | Motor no disponible o permiso denegado |
| 4 | Contenedor no encontrado o referencia ambigua |

Los errores usan stderr con el prefijo `doxito:`.

### Modo de impresión y sesiones guardadas

```sh
doxito -p 'What does a volume do?'
printf '%s\n' 'Which containers are stopped?' | doxito --demo -p
doxito -p 'Show my containers' --allow-remote
```

El modo de impresión escribe una respuesta, la actividad de las herramientas y los bloques de inventario en stdout; los diagnósticos van a stderr. La salida redirigida es texto plano; la salida en terminal puede mostrar Markdown y color. Las solicitudes remotas requieren tanto `privacy.remote_allowed` como `--allow-remote`; agregar `--share-logs` para permitir fragmentos de logs. Sin consentimiento remoto, responden las reglas locales. Los modos de impresión y reanudación solo ofrecen herramientas de lectura y rechazan las llamadas de modificación no solicitadas con un resultado que indica que se requiere la TUI. Nunca ejecutan acciones ni ofrecen configuración guiada.

El guardado está desactivado por defecto. Activarlo para los modos de impresión y reanudación:

```toml
[session]
save = true
max_sessions = 20
```

Las sesiones son archivos JSON en `$XDG_STATE_HOME/doxito/sessions`, cuya ubicación predeterminada es `~/.local/state/doxito/sessions`. La retención conserva las sesiones actualizadas más recientemente. `doxito --resume` ofrece elegir un número o un ID; `doxito --resume <id>` muestra la transcripción y acepta preguntas de seguimiento hasta una línea vacía o EOF. Para una sola pregunta de seguimiento, usar `doxito --resume <id> -p 'Dame un ejemplo'`. Compartir el contexto guardado de forma remota requiere **ambas** opciones de consentimiento porque las respuestas guardadas pueden contener logs; sin `--share-logs`, `--resume` avisa de que la conversación guardada no se envía. Una sesión guardada con `--demo` solo se reanuda con `--demo`, y una real, solo sin esa opción. La TUI no guarda sesiones. Consultar los [límites de almacenamiento y ocultamiento de datos sensibles](#privacidad).

## Chat

Probar `Muéstrame los contenedores`, `¿Cuáles están detenidos?`, `¿Por qué se cayó api-server?` o `Reinicia api-server` (o sus equivalentes en inglés). Las reglas locales usan un vocabulario fijo. Solo filtran por estado cuando la petición nombra un único estado y las demás palabras son relleno simple (palabras de pregunta, mostrar/listar, artículos, `mis`, `contenedores`, `solo`, `ahora`, `por favor`), como `¿Cuáles están detenidos?` o `Muestra solo los contenedores detenidos`; una negación, ambos estados o cualquier otra palabra muestran la lista completa con su columna de estado. Los comandos con barra siguen siendo locales cuando hay un modelo activo.

| Comando | Efecto |
|---|---|
| `/ps [-a]` | Contenedores en ejecución; `-a` incluye todos. |
| `/logs <name> [N]` | Líneas recientes de logs. |
| `/inspect <name>` | Detalles del contenedor. |
| `/diagnose [name]` | Diagnosticar un contenedor o todos. |
| `/doctor` | Diagnóstico de la conexión con el motor. |
| `/engine` | Estado del motor. |
| `/start <name>`, `/stop <name>`, `/restart <name>` | Proponer una acción de ciclo de vida. |
| `/explain <topic>` | Explicar un concepto o código de salida. |
| `/model [provider model]` | Mostrar o cambiar el modelo de la sesión. |
| `/config` | Ruta de configuración y proveedor/modelo activos. |
| `/setup` | Configuración guiada del modelo. |
| `/clear` | Borrar la transcripción, el historial del modelo y los registros de acciones y nombres; conservar el consentimiento. |
| `/help` | Ayuda. |
| `/reconnect` | Volver a conectar y reiniciar el monitoreo de eventos. |
| `/exit` | Salir de Doxito (también `/quit`). |

Los nombres de comandos en inglés funcionan en ambos idiomas de la interfaz. Los alias en español `/motor`, `/ayuda`, `/explica`, `/diagnostico`, `/reconectar` y `/salir` también funcionan en ambos; la ayuda y el autocompletado usan el idioma de la interfaz.

`Enter` envía; `Up`/`Down` recorren el historial de entrada; `PgUp`/`PgDn` desplazan la vista; `?` o `/help` abre la ayuda; `/exit` o `Ctrl+C` sale. Escribir `/` o `@` para autocompletar comandos o nombres de contenedores; `Tab`/`Enter` acepta y `Esc` descarta. `Esc` interrumpe una respuesta y puede conservar una parte saneada. El estado del modelo muestra si es local o remoto, el uso de tokens y una estimación cuando se conoce el precio del modelo.

### Acciones y aprobación

Cada acción propuesta tiene su propio diálogo «Confirmar acción» («Confirm action» en inglés), con el foco inicial en «Cancelar». Muestra el destino, el motor, el endpoint, el efecto esperado, la caducidad y, para las solicitudes del modelo, el motivo. Las propuestas son de un solo uso y caducan después de dos minutos. Desplazar las revisiones largas con las flechas o PgUp/PgDn: «Confirmar» solo se habilita después de que se hayan mostrado todas las líneas del cuerpo. Cambiar el tamaño de la terminal conserva la cobertura de las líneas lógicas ya vistas; End, pegar texto y las teclas de decisión mantenidas o pulsadas rápidamente no permiten omitir la revisión.

Las reglas locales proponen iniciar, detener o reiniciar. Con un modelo configurado, las acciones adicionales son descargar imágenes, ejecutar contenedores, crear, levantar o bajar proyectos de Compose y eliminar un contenedor administrado detenido que esté fuera de Compose. La creación usa especificaciones tipadas; los archivos de Compose se generan en una nueva subcarpeta del directorio de trabajo y crear los archivos por sí solo no inicia servicios. La eliminación se limita a contenedores administrados detenidos fuera de Compose; bajar un proyecto de Compose conserva los volúmenes. La creación usa especificaciones tipadas restringidas con puertos en loopback por defecto y controles sobre los montajes bind y los privilegios; estos controles no aíslan una imagen que no sea de confianza. Se rechazan los archivos de Compose que usan `include` en el nivel superior, `env_file`, `extends` o `label_file`, los volúmenes con nombre existentes con un driver distinto de `local` o con opciones de driver (como los respaldados por bind), y los montajes bind o directorios de trabajo que contienen una ruta bloqueada del sistema.

Solo la TUI ejecuta después de la aprobación y luego informa la verificación observada o el fallo. Un turno del modelo suspendido continúa con ese resultado, la denegación o la caducidad. Durante una ejecución aprobada, `Esc` deja de esperar mientras la acción continúa dentro de su plazo de ejecución; el resultado tardío se muestra sin otra solicitud al modelo.

Preguntar `¿Qué hiciste?` (`What did you do?` en inglés) para ver el resumen «Acciones de esta sesión», generado por el código, disponible con o sin modelo y conservado al usar `/setup`. Las tablas de inventario y los bloques de resultados provienen del código; las explicaciones del modelo siguen sin ser confiables. Consultar los [límites de confianza en las respuestas](#privacidad).

## Configuración

El asistente comprueba la conectividad sin clave ni pregunta, revisa la configuración y activa un modelo utilizable sin reiniciar. «Ahora no» o `Esc` conserva las reglas locales. Volver a abrirlo con `/setup`; reemplazar un archivo existente requiere «Reemplazar» y primero crea un respaldo numerado. La excepción es un archivo que guardó el selector de idioma y que no se ha editado desde entonces: la configuración guiada lo sobrescribe sin «Reemplazar» ni respaldo.

Usar `/setup` o `doxito config init [path]` y editar el ejemplo resultante. La búsqueda de configuración elige `$DOXITO_CONFIG`; en su defecto, una ruta absoluta `$XDG_CONFIG_HOME/doxito/config.toml`; en su defecto, `~/.config/doxito/config.toml`. Una ruta explícita de `config init` tiene prioridad sobre esa búsqueda; las rutas explícitas y `DOXITO_CONFIG` pueden ser relativas. Definir `[ui] language = "en"` o `"es"` para elegir inglés o español, incluidas las respuestas del modelo. Si no se define, el primer inicio interactivo pregunta el idioma (con inglés preseleccionado) y guarda la elección en ese archivo; si el archivo ya existía, antes crea una copia de seguridad numerada, y un archivo no válido nunca se reescribe. Los comandos no interactivos sin `[ui] language` usan inglés; las variables de locale no eligen el idioma. `/config` y `doxito config` muestran el idioma activo y su origen. La configuración guiada conserva el idioma.

El ejemplo generado por `doxito config init` documenta los valores predeterminados, ejemplos de proveedores, tiempos de espera, privacidad, política de acciones y retención de sesiones. Para configurar un proveedor manualmente, quitar los comentarios de `[llm]` y de exactamente un ejemplo de proveedor; consultar [Conectar un modelo](#conectar-un-modelo).

Las claves provienen de la variable de entorno indicada por `api_key_env`; se rechaza un campo literal `api_key`. Antes de la primera solicitud remota, la TUI ofrece «Permitir», «Permitir incluyendo logs» y «No permitir». La denegación o `Esc` usa las reglas locales. El consentimiento pertenece a la sesión y al destino; cambiar solo el modelo lo conserva, cambiar el endpoint o pasar de local a remoto o viceversa lo reinicia. Los destinos loopback no necesitan consentimiento y pueden recibir logs. Esto incluye los modelos en la nube de Ollama (nombres terminados en `-cloud`) a los que se accede mediante el daemon local de Ollama, que reenvía las solicitudes a ollama.com. Consultar los [flujos exactos de datos](#privacidad).

`/model <provider> <model>` cambia solo la sesión. El proveedor configurado conserva su URL base y el ajuste de la variable de la clave; los demás ajustes predefinidos usan sus valores predeterminados y las variables de clave convencionales (`ANTHROPIC_API_KEY`, `OPENAI_API_KEY`, `GEMINI_API_KEY`). El ajuste predefinido de Ollama es local y no envía clave; un proveedor `ollama` configurado conserva su propia `base_url` y su `api_key_env`. Para cambiar a `openai-compatible`, este debe ser el proveedor configurado. El cambio está disponible después de activar un modelo correctamente.

`doxito doctor` comprueba de forma independiente el motor y el endpoint del modelo. Su sondeo HEAD sin autenticación comprueba la conectividad, pero no la validez de las credenciales ni la disponibilidad del modelo; el sondeo remoto se omite salvo que el acceso remoto esté habilitado. `/doctor` es el comando del chat que comprueba solo el motor.

## Entorno

| Variable | Efecto |
|---|---|
| `DOCKER_HOST` | Endpoint del motor; tiene prioridad sobre `DOCKER_CONTEXT` en esta implementación. |
| `DOCKER_CONTEXT` | Contexto; en su defecto, se selecciona desde `config.json` de Docker. |
| `DOCKER_CONFIG` | Directorio de configuración de Docker; por defecto, `~/.docker`. |
| `DOCKER_TLS`, `DOCKER_TLS_VERIFY`, `DOCKER_CERT_PATH` | Habilitar TLS verificado para TCP; el directorio de certificados proporciona material opcional de CA y cliente. |
| `NO_COLOR` | Cualquier valor no vacío desactiva el color. |
| `DOXITO_REDUCED_MOTION=1` | Desactivar las animaciones. |
| `DOXITO_ASCII=1` | Mascota ASCII. Una configuración regional explícitamente distinta de UTF-8 también selecciona ASCII. |
| `TERM=dumb` | Presentación simple, ASCII, sin color ni animación. |
| `DOXITO_DEBUG_LOG` | Agregar trazas del proveedor que solo contienen metadatos; [campos y límites de privacidad](#privacidad). |
| `DOXITO_DEBUG_LOG_CONTENT` | Definir en `1` junto con `DOXITO_DEBUG_LOG` para registrar en la TUI trazas sensibles del contenido del modelo y de los controles, con ocultamiento de datos sensibles; [límites de privacidad](#privacidad). |

Las trazas de contenido están desactivadas por defecto. La activación explícita con `DOXITO_DEBUG_LOG_CONTENT=1` registra el texto de respuesta del modelo antes del filtrado de presentación y las oraciones eliminadas por los controles. Tratar la traza como información sensible incluso después del ocultamiento de secretos con el mejor esfuerzo posible; revisarla antes de compartirla. Las sesiones de impresión y reanudación no escriben trazas de contenido.

Las conexiones admiten `unix://`, `npipe://` de Windows y `tcp://` con TLS verificado. TCP sin cifrado se restringe a loopback. Se rechazan `ssh://` y los contextos que solicitan omitir la verificación TLS.

## Estado de verificación

Estado revisado el **2026-12-08**; verificación del modo demo agregada el **2026-12-03**. Los destinos de compilación y los datos de prueba no establecen compatibilidad de ejecución nativa.

| Área | Evidencia y límites |
|---|---|
| Linux amd64, TUI de Docker | Se verificaron en ejecuciones reales la aprobación, la ejecución (creación e inicio de contenedores), la detención y la eliminación de contenedores administrados con un modelo a través de una pasarela compatible con OpenAI y con el protocolo de Anthropic a través de una pasarela. También se ejecutaron y verificaron la creación, el levantamiento y la bajada de proyectos de Compose en ambos protocolos; las pruebas de Compose registraron fallos de presentación y de consulta, y la bajada con Anthropic requirió un reintento explícito. El 2026-12-04 se volvió a usar en vivo la versión 0.3.0 publicada, en ambos protocolos: el selector de idioma del primer inicio y la configuración guiada, las aprobaciones de reinicio e inicio y una detención cancelada, cada una comprobada contra Docker, la creación, el levantamiento y la bajada de Compose, y el modo de impresión. El 2026-12-07 se volvió a usar en vivo la versión 0.3.2 publicada, en ambos protocolos: `doctor` y la configuración guiada, los avisos de fallo del modelo, los comandos de la TUI, las aprobaciones de reinicio e inicio, un inicio que el motor rechazó, una detención cancelada y una propuesta caducada, cada una comprobada contra Docker, la creación, el levantamiento y la bajada de Compose (también pedidos en inglés), el modo de impresión y la reanudación. Estos resultados no validan todos los textos ni las solicitudes del modelo. |
| Modo demo con un modelo | Verificado en una ejecución real el 2026-12-03 usando el protocolo de Anthropic a través de una pasarela compatible con OpenAI. Las respuestas tardaron entre 30 y 200 segundos por la latencia de la pasarela. |
| Versión pública v0.3.2 | Se instaló en Linux amd64 con `install.sh` desde GitHub Releases sin autenticación; el binario coincidió con `checksums.txt`, los seis binarios de la versión se recompilaron idénticos byte a byte desde la etiqueta del código fuente y `doxito update` informó que v0.3.2 era la última versión estable (2026-12-07). |
| Instalador y actualizador de Linux | Se verificaron la descarga, la comprobación de sumas de verificación, el rechazo de archivos alterados y el reemplazo del ejecutable con espejos loopback. `doxito update` se verificó en Linux amd64 contra versiones reales de GitHub Releases, desde v0.2.0, v0.2.1 y una compilación v0.2.1 hasta v0.2.2 (2026-12-03), desde v0.2.2 hasta v0.3.0 y desde v0.3.0 hasta v0.3.1 (2026-12-04), y desde v0.3.1 hasta v0.3.2 (2026-12-07). El actualizador en Windows y macOS está **sin verificar**. |
| Instalador de Windows | El 2026-12-04 se verificó el script de 0.3.0 en Windows PowerShell 5.1 y PowerShell 7 contra GitHub Releases: la instalación, la reinstalación sobre un binario existente, el rechazo de un `checksums.txt` o un binario alterados desde un espejo loopback sin tocar el binario instalado, el rechazo de HTTP remoto y de credenciales en la URL, y los mensajes en español. No se ejercitó el plazo total de descarga. El script distribuido usa UTF-8 con BOM, por lo que los mensajes con tildes se emiten correctamente en la página de códigos de la consola. |
| Ejecución y TUI de Windows | **Sin verificar**: Smart App Control bloqueó el binario sin firma en el equipo de prueba antes de que pudiera ejecutarse. El actualizador de Windows y la ejecución de Compose también están **sin verificar**. |
| macOS nativo; Linux/Windows arm64 | Existen destinos de compilación para las versiones; el comportamiento de la ejecución nativa está **sin verificar**. |
| Proveedores de modelos | Las comprobaciones reales en Linux usaron una pasarela compatible con OpenAI y el protocolo de Anthropic a través de una pasarela. La API directa de Anthropic y los demás destinos reales están **sin verificar**. |
| Podman | **No compatible**. La detección del nombre del producto tiene cobertura con mocks a través del adaptador de Docker; no existe un adaptador dedicado. |

Limitaciones: el monitoreo de eventos requiere `/reconnect` después de una desconexión; el truncamiento de logs puede ocultar evidencia; las comprobaciones de vocabulario local y alcance pueden rechazar formulaciones desconocidas; el ancho de Unicode puede desalinear la mascota (usar ASCII). No hay prune, herramienta de shell/exec de propósito general, acción para eliminar volúmenes ni eliminación de contenedores no administrados. Los comandos tipados de contenedores siguen ejecutando programas de la imagen seleccionada; consultar [seguridad](#privacidad).

## Privacidad

Doxito no tiene telemetría, analítica ni informes de fallos. Solo contacta a GitHub cuando ejecutas `doxito update`; las solicitudes a un proveedor remoto de modelos requieren tu consentimiento, mientras que los proveedores loopback no necesitan un diálogo de consentimiento. La configuración guiada y `doctor` pueden enviar un sondeo de conectividad a un destino de modelo permitido, sin clave ni pregunta.

Sin un modelo configurado, la conversación habitual solo contacta al motor. Los sondeos de conectividad no comprueban las credenciales ni la disponibilidad del modelo.

Cuando hay un modelo activo, las solicitudes incluyen instrucciones del sistema y esquemas de herramientas, preguntas saneadas e historial reciente limitado, y resultados de herramientas limitados. Los resultados de herramientas pueden incluir nombres de contenedores, ID cortos, referencias, etiquetas y digests de imágenes, tamaños de imágenes y rutas de volúmenes declarados, nombres de proyectos y servicios de Compose, puertos publicados con sus direcciones de host, datos del ciclo de vida y de salud, diagnósticos, metadatos del motor, resúmenes de recursos, uso, eventos y decisiones u observaciones de acciones. Las preguntas de inventario reconocidas envían los mismos resultados de inventario que Doxito muestra antes de que el modelo responda.

Las solicitudes remotas requieren permiso en la configuración y consentimiento de la sesión para el destino. Los fragmentos de logs requieren un permiso aparte; el modo de impresión usa `--allow-remote` y `--share-logs`. Los proveedores loopback no necesitan diálogo de consentimiento y pueden recibir logs. Un servidor loopback puede reenviar datos a otro lugar; Doxito no puede verificar adónde van en última instancia. Los proveedores pueden conservar datos según políticas que Doxito no verifica.

Los resultados de inspección estructurados omiten los valores de entorno de los contenedores, los montajes y las líneas de comandos. Los resultados de creación omiten los valores de entorno, los valores secretos generados, las rutas absolutas del host y stderr sin procesar de Compose. Estas omisiones no eliminan el texto sensible de las preguntas, los nombres de recursos, los argumentos del modelo ni los logs compartidos. El saneamiento no equivale a eliminar secretos. Las claves se leen de la variable de entorno indicada y se envían como cabeceras de autenticación del proveedor.

Las sesiones guardadas y las trazas opcionales de contenido usan ocultamiento de datos sensibles con el mejor esfuerzo posible, sin cifrado. Pueden permanecer secretos desconocidos, datos personales y logs. Tratarlas como privadas y revisarlas antes de compartirlas. Compartir el contexto guardado de forma remota requiere ambas opciones de consentimiento porque las respuestas guardadas pueden contener logs. La TUI no guarda sesiones; los modos de impresión y reanudación no escriben trazas de contenido.

Los instaladores y el actualizador comprueban SHA-256 desde el mismo origen de la versión que el binario. Las sumas de verificación detectan corrupción, pero no autentican al publicador; un atacante que controle ambos archivos puede reemplazar los dos. Los instaladores y el actualizador no verifican firmas ni certificaciones de procedencia. Un instalador descargado no se autentica a sí mismo. El reemplazo en Unix renombra el binario verificado sobre el ejecutable; Windows mueve el ejecutable anterior a `.old` e intenta restaurarlo si falla el reemplazo. El comportamiento del actualizador nativo de Windows sigue sin verificarse.

Las explicaciones del modelo no son confiables y pueden ser incorrectas incluso cuando una tabla de inventario mostrada sea correcta. Las comprobaciones de vocabulario local, los controles de presentación y la política de acciones tipadas tienen límites; revisar cada propuesta y su destino. Los cambios parciales aprobados no se revierten automáticamente. Los comandos tipados de contenedores pueden ejecutar programas de la imagen seleccionada.

## Seguridad e incidencias

Informar errores comunes mediante [Issues](https://github.com/alefiengo/doxito/issues), sin claves, logs privados ni otros datos sensibles. Informar vulnerabilidades de forma privada mediante la [política de seguridad](SECURITY.md).

## Licencia

Doxito es de uso gratuito; se prohíben la modificación y la redistribución, salvo los espejos internos de archivos oficiales de versiones sin modificar, y se proporciona tal como está (ver [LICENSE](LICENSE)). Los avisos de terceros se incluyen en [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES) y están disponibles mediante `doxito licenses`.

Doxito no está afiliado a Docker ni cuenta con su respaldo.
