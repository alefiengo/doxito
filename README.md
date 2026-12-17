**English** | [Español](README.es.md)

# Doxito

Doxito is an AI agent for Docker in your terminal: ask in plain language, it investigates with real tools, and every change waits for your approval. It works with Anthropic, OpenAI, Google Gemini, Ollama (local), or any OpenAI-compatible endpoint. Without a model, local English and Spanish rules still answer common requests. Docker only; Podman is not supported yet.

![AI diagnosis of a restarting sample container](docs/screenshots/ai-diagnosis.png)

*Real demo-mode output with a Claude model (`claude-sonnet-5-5`) and sample data.*

The current version is **0.4.0** (2026-12-17). The interface supports English and Spanish; model replies are requested in the selected language but remain model-generated. Documentation is in English; this README is also available in [Spanish](README.es.md).

## Quick start

Install from your user account:

```sh
curl -fsSLO https://github.com/alefiengo/doxito/releases/latest/download/install.sh
sh ./install.sh
```

Windows PowerShell:

```powershell
Invoke-WebRequest https://github.com/alefiengo/doxito/releases/latest/download/install.ps1 -OutFile install.ps1 -UseBasicParsing
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
```

Run `doxito`. The first interactive start asks for the interface language (English preselected) and saves it in the configuration file. Without a configured model, **Set up an AI model** opens next:

![Guided AI model setup](docs/screenshots/setup.png)

Choose your provider ([provider selection screenshot](docs/screenshots/setup-provider.png)), model and destination. Put the key in an environment variable you name; setup stores only that variable's name, never the key in the file. Saving does not ask to replace the file Doxito has just written. Then ask `Are there any problems?`.

## Connect a model

Choose a provider in guided setup, or configure one of these presets:

| Provider | Protocol and default base URL |
|---|---|
| `anthropic` | Messages: `https://api.anthropic.com` |
| `openai` | Chat Completions: `https://api.openai.com/v1` |
| `gemini` | Chat Completions: `https://generativelanguage.googleapis.com/v1beta/openai` |
| `ollama` | Native chat: `http://localhost:11434` |
| `openai-compatible` | Chat Completions: required custom `base_url`, including any API prefix. |

These minimal examples use the same keys and illustrative model names as the configuration example; live model availability is not verified. Use one `[llm]` block.

Hosted OpenAI (set `OPENAI_API_KEY` in your environment):

```toml
[llm]
provider = "openai"
model = "gpt-4o"
api_key_env = "OPENAI_API_KEY"

[privacy]
remote_allowed = true
```

Local Ollama (no API key required):

```toml
[llm]
provider = "ollama"
model = "llama3.1"
base_url = "http://localhost:11434"
```

Remote destinations require HTTPS, a key, `[privacy] remote_allowed = true` and session consent before the first request (`--allow-remote` in print mode). Log excerpts require a separate log permission (`--share-logs` in print mode) and pass through the redactor before they are sent.

Use `/model` to see the current model or `/model <provider> <model>` to switch it for the session. Use `/setup` to open guided configuration; it activates a usable model without restarting.

## Try it without touching your Docker

Run `doxito --demo` to try Doxito with sample data and your configured model, if any. It never connects to Docker; approved actions affect only the sample engine. Remote models require the usual privacy setting and session consent (`--allow-remote` in print mode); log sharing remains a separate choice. Without a model, local rules answer and setup stays closed; `/setup` is unavailable in demo.

![Container inventory with a configured model and sample data](docs/screenshots/ai-inventory.png)

*Real demo-mode output with a configured model and sample data.*

![Approval dialog for restarting a sample container](docs/screenshots/approval.png)

*Every change needs your confirmation in a dialog that shows the target and the engine.*

## Install and update

This repository distributes binaries, installers, user documentation and issue reports. Doxito source code is private. Releases are published in [alefiengo/doxito](https://github.com/alefiengo/doxito/releases).

Releases target Linux, macOS (`darwin`) and Windows on amd64 and arm64. See [Quick start](#quick-start) for install commands.

Unix installs to `~/.local/bin/doxito`; Windows to `%LOCALAPPDATA%\Programs\doxito\doxito.exe`. Add that directory to PATH if needed. Both verify the binary against `checksums.txt`.

Windows binaries are unsigned. Smart App Control blocks them when it is on, including binaries downloaded by the installer or updater. On those machines, run the Linux binary inside WSL 2 with Docker Desktop's WSL integration instead; that combination was verified live on 2026-12-02.

| Setting | Effect |
|---|---|
| `DOXITO_VERSION` | Installer release tag, with the `v` prefix (for example `v0.4.0`); default `latest`. Does not pin `doxito update`. |
| `DOXITO_INSTALL_BASE_URL` | Release mirror; default `https://github.com/alefiengo/doxito/releases`. Assets use `latest/download/<asset>` or `download/<tag>/<asset>`. A custom mirror must also serve `<base>/latest` as JSON with a stable `tag_name` for `doxito update`; the default uses the GitHub releases API. The URL must use HTTPS, or plain HTTP only for `localhost`, `[::1]` or a `127.x.y.z` address, and must not contain credentials or `@` before the path. |
| `DOXITO_ALLOW_ROOT=1` | Unix installer-only root override. |

Assets are `doxito-<os>-<arch>`, with `.exe` on Windows.

To install a specific release:

```sh
DOXITO_VERSION=v0.4.0 sh ./install.sh
```

```powershell
$env:DOXITO_VERSION = 'v0.4.0'
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
```

Installers download at most 1 MiB for `checksums.txt` and 256 MiB for the binary (the Unix installer enforces this during the transfer with curl 8.4 or later). The Unix installer allows 30 seconds to connect and stops a download that stays below 1 KiB/s for 60 seconds; the Windows installer allows 60 seconds to connect and receive the response, and 60 seconds without data. Both give up on a file after 15 minutes. `doxito update` allows 2 minutes for release metadata and 15 minutes in total, and stops a binary download that receives no data for 60 seconds.

Run `doxito update` as the user owning the executable to install a newer stable version. The updater refuses root and requires write access to the executable's directory. Checksums provide integrity, not publisher authentication; see [release integrity](#privacy) for replacement behavior and platform verification limits.

A normal session uses your Docker configuration. If the engine cannot be reached, the TUI remains usable for help, `/doctor` and `/reconnect`. Doxito does not run `sudo` or change socket permissions.

Run `doxito doctor` to check Docker, Compose availability and the model endpoint.

## Uninstall

Close Doxito, then remove its executable:

```sh
rm -- "$HOME/.local/bin/doxito"
```

On Windows, remove the whole installation folder; after an update it can also contain `doxito.exe.old`:

```powershell
Remove-Item -LiteralPath "$env:LOCALAPPDATA\Programs\doxito" -Recurse
```

These are the default installer locations; if you moved the executable, remove that copy. Configuration (with any numbered `config.toml.bak` backups) and saved sessions remain. By default they are in `~/.config/doxito` and `~/.local/state/doxito` on Unix, and in `%USERPROFILE%\.config\doxito` and `%USERPROFILE%\.local\state\doxito` on Windows; `DOXITO_CONFIG`, `XDG_CONFIG_HOME`, `XDG_STATE_HOME` or `HOME` change them (see [Configuration](#configuration) and [saved sessions](#print-mode-and-saved-sessions)). To also discard your settings and saved conversations from the default locations:

```sh
rm -r -- "$HOME/.config/doxito" "$HOME/.local/state/doxito"
```

```powershell
Remove-Item -LiteralPath "$env:USERPROFILE\.config\doxito", "$env:USERPROFILE\.local\state\doxito" -Recurse
```

## Command line

```text
doxito                               Open the TUI connected to Docker
doxito --demo                        Open the TUI with sample data; uses your configured model if there is one
doxito -p [question]                 Answer once; read standard input if the question is omitted
  --allow-remote                     Allow the configured remote model
  --share-logs                       Also allow sharing logs with the remote model
doxito --resume [id]                 Select or resume a saved conversation
doxito update                        Check for and install the latest stable release
doxito ps [-a|--all] [--json]        List containers
doxito logs <container> [--tail N]   Show recent logs (default 100, 1–5000)
doxito inspect <container> [--json]  Show container details
doxito doctor                        Check the engine and AI provider
doxito config                        Show the current configuration
doxito config init [path]            Create an example configuration file
doxito version                       Show the version
doxito licenses                      Show the license and third-party notices
doxito --help                        Show this help
```

A container reference is an exact case-sensitive name, full ID or ID prefix of at least four characters. Ambiguous matches are rejected with candidates. For `logs` and `inspect`, the reference may precede or follow flags. `--json` emits sanitized JSON without color or decoration. `-h` or `--help` after any command, including `--demo`, `-p` and `--resume`, prints this help. CLI commands have no mascot.

| Exit code | Meaning |
|---|---|
| 0 | Success |
| 1 | Error |
| 2 | Usage error |
| 3 | Engine unavailable or permission denied |
| 4 | Container not found or ambiguous reference |

Errors use stderr with the prefix `doxito:`.

### Print mode and saved sessions

```sh
doxito -p 'What does a volume do?'
printf '%s\n' 'Which containers are stopped?' | doxito --demo -p
doxito -p 'Show my containers' --allow-remote
```

Print mode writes one reply, tool activity and inventory blocks to stdout; diagnostics go to stderr. Redirected output is plain text; terminal output can render Markdown and color. Remote requests require both `privacy.remote_allowed` and `--allow-remote`; add `--share-logs` to permit log excerpts. Without remote consent, local rules answer. Print/resume offer read tools only and reject unsolicited mutation calls with a TUI-required result. They never execute actions or offer guided setup.

Saving is off by default. Enable it for print/resume:

```toml
[session]
save = true
max_sessions = 20
```

Sessions are JSON under `$XDG_STATE_HOME/doxito/sessions`, defaulting to `~/.local/state/doxito/sessions`. Retention keeps the most recently updated sessions. `doxito --resume` offers a number or ID; `doxito --resume <id>` shows the transcript and accepts follow-ups until an empty line or EOF. For one follow-up, use `doxito --resume <id> -p 'Dame un ejemplo'`. Remote sharing of saved context requires **both** consent flags because saved answers may contain logs; without `--share-logs`, `--resume` says the saved conversation is not sent. A session saved with `--demo` resumes only with `--demo`, and a real one only without it. The TUI does not save sessions. See [storage and redaction limits](#privacy).

## Chat

Try `Show my containers`, `Which containers are stopped?`, `Why did api-server crash?`, or `Restart api-server` (or the Spanish equivalents, such as `¿Por qué se cayó api-server?`). Local rules use a fixed vocabulary. They filter by state only when a request names one state and every other word is simple filler (question words, show/list, articles, `my`, `containers`, `only`, `now`, `please`), such as `Which containers are stopped?` or `Show only the running containers`; a negation, both states or any other word shows the complete list with its state column. Slash commands stay local when a model is active.

| Command | Effect |
|---|---|
| `/ps [-a]` | Running containers; `-a` includes all. |
| `/logs <name> [N]` | Recent log lines. |
| `/inspect <name>` | Container details. |
| `/diagnose [name]` | Diagnose one container or all containers. |
| `/doctor` | Engine connection diagnostics. |
| `/engine` | Engine status. |
| `/start <name>`, `/stop <name>`, `/restart <name>` | Propose a lifecycle action. |
| `/explain <topic>` | Explain a concept or exit code. |
| `/model [provider model]` | Show or switch the session's model. |
| `/config` | Configuration path and active provider/model. |
| `/setup` | Guided model configuration. |
| `/clear` | Clear transcript, model history and action/name records; retain consent. |
| `/help` | Help. |
| `/reconnect` | Reconnect and restart event monitoring. |
| `/exit` | Quit Doxito (also `/quit`). |

English command names work in both UI languages. Spanish aliases `/motor`, `/ayuda`, `/explica`, `/diagnostico`, `/reconectar` and `/salir` also work in both; help and completion use the UI language.

`Enter` sends; `Up`/`Down` navigate input history; `PgUp`/`PgDn` scroll; `?` or `/help` opens help; `/exit` or `Ctrl+C` quits. Type `/` or `@` for command or container-name completion; `Tab`/`Enter` accepts and `Esc` dismisses. `Esc` interrupts a reply and can retain a sanitized partial. Model status shows locality, token usage and an estimate when a model price is known.

### Actions and approval

Every proposed action has its own `Confirm action` dialog (`Confirmar acción` in Spanish), initially focused on `Cancel`. It shows the target, engine, endpoint, expected effect, expiry and, for model requests, the reason. Proposals are single use and expire after two minutes. Scroll long reviews with arrows or PgUp/PgDn: `Confirm` (`Confirmar`) is enabled only after every body line has been displayed. Resizing preserves completed logical-line coverage; End, paste and held/rapid decision keys cannot bypass review.

Local rules propose start/stop/restart. With a model configured, the additional actions are image pull, container run, Compose project create/up/down and removal of a stopped managed container outside Compose. Creation uses typed specifications; Compose files are rendered in a new working-directory subfolder, and file creation alone starts no services. Removal is limited to stopped managed containers outside Compose; Compose down preserves volumes. Creation uses restricted typed specifications with loopback port defaults and checks on binds and privileges; these checks do not sandbox an untrusted image. Compose files that use `include` at the top level, `env_file`, `extends` or `label_file`, existing named volumes with a non-local driver or driver options (such as bind-backed volumes), and binds or working directories that contain a blocked system path are rejected.

Only the TUI executes after approval, then reports observed verification or failure. A suspended model turn continues with that result, denial or expiry. During approved execution, `Esc` stops waiting while the action continues within its execution deadline; its late result is displayed without another model request.

Ask `What did you do?` (`¿Qué hiciste?`) for the code-rendered `Actions in this session` recap, available with or without a model and preserved across `/setup`. Inventory tables and outcome blocks come from code; model explanations remain untrusted. See [answer-trust limits](#privacy).

## Configuration

The wizard probes reachability without a key or prompt, reviews the configuration, and activates a usable model without restarting. `Not now` (`Ahora no`) or `Esc` keeps local rules. Reopen with `/setup`; replacing an existing file requires `Replace` (`Reemplazar`) and first creates a numbered backup. The exception is a file saved by the language picker and not edited since: setup saves over it without `Replace` or a backup.

Use `/setup`, or `doxito config init [path]` and edit the resulting example. Discovery selects `$DOXITO_CONFIG`, otherwise an absolute `$XDG_CONFIG_HOME/doxito/config.toml`, otherwise `~/.config/doxito/config.toml`. An explicit `config init` path overrides discovery; explicit paths and `DOXITO_CONFIG` may be relative. Set `[ui] language = "en"` or `"es"` to choose English or Spanish, including model replies. When unset, the first interactive start asks for the language (English preselected) and saves the choice there, keeping a numbered backup of an existing file; an invalid file is never rewritten. Non-interactive commands without `[ui] language` use English; locale variables do not select the language. `/config` and `doxito config` show the active language and its source. Guided setup preserves the language.

The example generated by `doxito config init` documents defaults, provider examples, timeouts, privacy, action policy and session retention. To configure a provider manually, uncomment `[llm]` and exactly one provider example; see [Connect a model](#connect-a-model).

Keys come from the environment variable named by `api_key_env`; a literal `api_key` field is rejected. Before the first remote request, the TUI offers `Allow` (`Permitir`), `Allow including logs` (`Permitir incluyendo logs`) and `Deny` (`No permitir`). Denial or `Esc` uses local rules. Consent belongs to the session and destination; changing only the model preserves it, changing endpoint or locality resets it. Loopback destinations need no consent and can receive logs. This includes Ollama cloud models (names ending in `-cloud`) reached through the local Ollama daemon, which forwards the requests to ollama.com. See [exact data flows](#privacy).

`/model <provider> <model>` changes only the session. The configured provider retains its base URL/key-variable setting; other presets use their defaults and conventional key variables (`ANTHROPIC_API_KEY`, `OPENAI_API_KEY`, `GEMINI_API_KEY`). The Ollama preset is local and sends no key; a configured `ollama` provider keeps its own `base_url` and `api_key_env`. Switching to `openai-compatible` requires it to be the configured provider. Switching is available after successful model activation.

`doxito doctor` independently checks the engine and model endpoint. Its unauthenticated HEAD probe establishes reachability, not valid credentials or model availability; remote probing is skipped unless remote access is enabled. `/doctor` is the engine-only chat command.

## Environment

| Variable | Effect |
|---|---|
| `DOCKER_HOST` | Engine endpoint; takes precedence over `DOCKER_CONTEXT` in this implementation. |
| `DOCKER_CONTEXT` | Context, otherwise selected from Docker's `config.json`. |
| `DOCKER_CONFIG` | Docker configuration directory; default `~/.docker`. |
| `DOCKER_TLS`, `DOCKER_TLS_VERIFY`, `DOCKER_CERT_PATH` | Enable verified TLS for TCP; certificate directory supplies optional CA/client material. |
| `NO_COLOR` | Any nonempty value disables color. |
| `DOXITO_REDUCED_MOTION=1` | Disable animations. |
| `DOXITO_ASCII=1` | ASCII mascot. An explicitly non-UTF-8 locale also selects ASCII. |
| `TERM=dumb` | Plain rendering, ASCII, no color or animation. |
| `DOXITO_DEBUG_LOG` | Append metadata-only provider traces; [fields and privacy limits](#privacy). |
| `DOXITO_DEBUG_LOG_CONTENT` | Set to `1` with `DOXITO_DEBUG_LOG` for sensitive, redacted model/guard content traces in the TUI; [privacy limits](#privacy). |

Content tracing is off by default. The explicit `DOXITO_DEBUG_LOG_CONTENT=1` opt-in records model answer text before presentation filtering and sentences removed by the guards. Treat the trace as sensitive even after best-effort secret redaction; review it before sharing. Print/resume sessions do not write content traces.

Connections support `unix://`, Windows `npipe://` and `tcp://` with verified TLS. Plain TCP is restricted to loopback. `ssh://` and contexts requesting skipped TLS verification are rejected.

## Verification status

Status reviewed **2026-12-08**; demo verification added **2026-12-03**. Build targets and test fixtures do not establish native runtime support.

| Area | Evidence and limits |
|---|---|
| Linux amd64, Docker TUI | Live approval, run (container creation and start), stop and managed-container removal were verified with a model through an OpenAI-compatible gateway and with the Anthropic protocol through a gateway. Compose create, up and down also executed and were verified in both protocols; Compose testing recorded presentation and query failures, and the Anthropic down required an explicit retry. On 2026-12-04 the published 0.3.0 was used live again in both protocols: first-start language picker and guided setup, restart and start approvals and a canceled stop, each checked against Docker, Compose create, up and down, and print mode. On 2026-12-07 the published 0.3.2 was used live again in both protocols: doctor and guided setup, model failure notices, TUI commands, restart and start approvals, a start the engine refused, a canceled stop and an expired proposal, each checked against Docker, Compose create, up and down (also requested in English), print mode and resume. These results do not validate all model prose or requests. |
| Demo mode with a model | Verified live on 2026-12-03 using the Anthropic protocol through an OpenAI-compatible gateway. Responses took 30–200 seconds because of gateway latency. |
| Public release v0.3.2 | Installed on Linux amd64 with `install.sh` from GitHub Releases without authentication; the binary matched `checksums.txt`, the six release binaries rebuilt bit-for-bit from the source tag, and `doxito update` reported v0.3.2 as the latest stable version (2026-12-07). |
| Linux installer and updater | Download, checksum verification, tamper rejection and executable replacement were verified against loopback mirrors. `doxito update` was verified on Linux amd64 against real GitHub Releases from v0.2.0, v0.2.1 and a v0.2.1 build to v0.2.2 (2026-12-03), from v0.2.2 to v0.3.0 and from v0.3.0 to v0.3.1 (2026-12-04), and from v0.3.1 to v0.3.2 (2026-12-07). The updater on Windows and macOS is **not verified**. |
| Windows installer | On 2026-12-04 the 0.3.0 script was verified in Windows PowerShell 5.1 and PowerShell 7 against GitHub Releases: install, reinstall over an existing binary, rejection of an altered `checksums.txt` or binary from a loopback mirror with the installed binary left in place, refusal of remote plain HTTP and of credentials in the URL, and Spanish messages. The total download deadline was not exercised. The shipped script is UTF-8 with BOM, so accented messages are emitted correctly in the console code page. |
| Windows runtime and TUI | **Not verified**: Smart App Control blocked the unsigned binary on the test machine before it could run. The Windows updater and Compose runtime are also **not verified**. |
| Native macOS; Linux/Windows arm64 | Release targets exist; native runtime behavior is **not verified**. |
| Model providers | Live Linux checks used an OpenAI-compatible gateway and the Anthropic protocol through a gateway. The direct Anthropic API and other live destinations are **not verified**. |
| Podman | **Not supported**. Product-name detection has mock coverage through the Docker adapter; no dedicated adapter exists. |

Limitations: event monitoring requires `/reconnect` after disconnection; log truncation can hide evidence; local vocabulary/scope checks can reject unfamiliar phrasing; Unicode width can misalign the mascot (use ASCII). There is no prune, general-purpose shell/exec tool, volume-removal action or unmanaged-container removal. Typed container commands still run programs from the selected image; see [security](#privacy).

## Privacy

Doxito has no telemetry, analytics or crash reporting. It contacts GitHub only when you run `doxito update`; requests to a remote model provider require your consent, while loopback providers need no consent dialog. Guided setup and `doctor` may send a reachability probe to an allowed model destination with no key and no prompt.

With no model configured, ordinary conversation contacts the engine only. Reachability probes do not check credentials or model availability.

When a model is active, requests include system instructions and tool schemas, sanitized questions and bounded recent history, and bounded tool results. Tool results can include container names, short IDs, image references, tags and digests, image sizes and declared volume paths, Compose project and service names, port bindings with their host addresses, lifecycle and health facts, diagnoses, engine metadata, resource summaries, usage, events and action decisions or observations. Recognized inventory questions send the same inventory results Doxito displays before the model answers.

Remote requests require configuration permission and session consent for the destination. Log excerpts require separate log permission; print mode uses `--allow-remote` and `--share-logs`. Loopback providers need no consent dialog and can receive logs. A loopback server may forward data elsewhere; Doxito cannot verify where it ultimately goes. Providers may retain data under policies Doxito does not verify.

Structured inspection results omit container environment values, mounts and command lines. Creation results omit environment values, generated secret values, absolute host paths and raw Compose stderr. These omissions do not remove sensitive text from questions, resource names, model arguments or shared logs. Sanitization is not secret removal. Keys are read from the named environment variable and sent as provider authentication headers.

Saved sessions and optional content traces use best-effort redaction, not encryption. Unknown secrets, personal data and logs can remain. Treat them as private and review them before sharing. Remote sharing of saved context requires both consent flags because saved answers may contain logs. The TUI does not save sessions; print/resume do not write content traces.

Installers and the updater check SHA-256 from the same release origin as the binary. Checksums detect corruption but do not authenticate the publisher; an attacker controlling both assets can replace both. Installers and the updater do not verify signatures or provenance attestations. A downloaded installer does not authenticate itself. Unix replacement renames the verified binary over the executable; Windows moves the old executable to `.old` and attempts restoration if replacement fails. Native Windows updater behavior remains unverified.

Model explanations are untrusted and can be wrong even when a displayed inventory table is correct. Local vocabulary checks, presentation guards and typed action policy have limits; review every proposal and its target. Approved partial changes are not automatically rolled back. Typed container commands can run programs from the selected image.

## Security and issues

Report ordinary bugs through [Issues](https://github.com/alefiengo/doxito/issues), without keys, private logs or other sensitive data. Report vulnerabilities privately using the [security policy](SECURITY.md).

## License

Doxito is free to use; modification and redistribution are prohibited except for internal mirrors of unmodified official release files, and it is provided as-is (see [LICENSE](LICENSE)). Third-party notices are included in [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES) and available via `doxito licenses`.

Doxito is not affiliated with or endorsed by Docker.
