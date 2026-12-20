# Changelog

## 0.4.1 — 2026-12-20

### Fixed

- Asking for "a container" by a name that does not exist, such as "levanta un contenedor hola mundo" or "start a hello-world container", now proposes creating a new container instead of starting one you already have. With only the local assistant, Doxito explains how to ask for it. Asking to start an existing container by name ("levanta web", "levanta un contenedor web") works as before.
- Doxito no longer opens a dialog to start, stop, restart or remove a container your request did not name or point to; the model is told why and asked to use the container you meant, or to create a new one. Requests that refer to the previous answer ("arráncalo", "restart it", "start it again") and requests that describe containers by state, image or Compose service ("stop the running containers", "restart the postgres container") work as before.
- When your request already gives what an action needs, the model proposes it directly, since the approval dialog is the confirmation, instead of asking you to confirm in the chat. If something is missing, such as the image, it asks only for that.
- Questions such as "which port will this container use when I start it?" are answered for stopped containers: Doxito reports the port bindings a container will request when it starts, separately from the bindings in use now.
- The model no longer states that a container was stopped with a given signal unless engine events show it.
- The notice for a name that is not in the engine now says so plainly (no container, image, volume or network has that name).

### Added

- The approval dialog shows the request that led to the proposal ("Your request"), with credentials hidden, so a proposal that does not match what you asked is easy to spot before you confirm.

## 0.4.0 — 2026-12-17

### Added

- Three new read tools for the model: `compose_projects` (your Compose projects and the state of each service's container), `inspect_image` (an image's tags, digests, size, declared volumes and the containers that run it, including containers created from a digest or from a tag that has since moved) and `list_ports` (which containers publish or expose a port). Questions such as "is my stack up?", "can I delete this image?" or "what is using port 5432?" are answered without a round per container. These tools only read; they never act.
- New `[llm]` settings `max_tool_rounds` (1–50, default 12) and `max_output_tokens` (256–128000, default 8192). Guided setup keeps them when it rewrites the file.

### Changed

- When the model is still calling tools after its last round, Doxito asks it once more for a final answer based on what it already checked, instead of switching to the local assistant. The turn switches only if that request also returns only tool calls, with a notice that names the round limit.
- More than eight tool calls in one round no longer fail the turn: the first eight run and the model is told why the rest did not.
- Model requests are retried up to twice on rate limits (HTTP 429), server errors (500, 502, 503, 529) and dropped connections, with backoff, honoring the server's `Retry-After` when it is 10 seconds or less. Timeouts, rejected requests, authentication failures, refused connections, unknown hosts and certificate errors are not retried, and a streamed answer is never retried once it has started.
- `timeout` now limits each model request in print mode (`-p`, `--resume`) and in TUI turns answered without streaming, instead of the whole turn. A diagnosis made of several quick rounds is no longer cut after one timeout and handed to the local assistant. A turn allows one timeout per request it may make (14 × `timeout` by default).
- The model reads what a question needs before answering, such as a failed container's logs when you share them, instead of asking whether it should. Reading never changes anything, and every action still needs your approval.

## 0.3.3 — 2026-12-08

### Fixed

- In English, answers that describe a state or a future ("Three containers are stopped", "The stopped containers are web and db", "web will be restarted once you confirm", "web is not stopped") are no longer cut and no longer end with a note saying that no action ran. A real report of an action result is still removed.
- A container whose start the engine refused is reported to the model as a failed start with its exit code, in diagnoses and in the container list, instead of a container that never started. The model sends you to `/diagnose` (or `doxito inspect` in print mode) for the engine's cause instead of the logs, which such a container does not have, and `/diagnose` suggests its details instead of its logs.
- Answers describe a container in the created state by its state instead of saying it "was created", which was cut as if it reported an action.
- The model knows that bringing up a Compose project or running a container pulls missing images and never builds.

## 0.3.2 — 2026-12-07

### Changed

- `doxito doctor` and the `Connection` field of guided setup say that the reachability check sends no key, so the key and the model are not verified yet.
- When a model request fails, the notice names the kind of failure: key rejected or no access to the model, rate limited, provider could not complete the request, could not connect, timed out, or request rejected. Provider text is never shown.
- `/model ollama <model>` uses the local Ollama preset and sends no key. A configured `ollama` provider keeps its own `base_url` and `api_key_env`.
- `/ayuda` opens the help like `/help`, and TUI commands work in any letter case with a single Enter.
- English requests to "bring up", "bring down" or "take down" a container or Compose project are understood.
- Saved conversations record whether they used demo data: `--resume` continues a demo conversation only with `--demo`, and a real one only without it. Older sessions load as real.
- `--resume` without `--share-logs` says that the saved conversation is not sent to the remote model.
- `doxito -p` recommends shell commands such as `doxito logs <name>` and `doxito inspect <name>` instead of TUI commands.
- `/model` always answers in the conversation, also when switching is unavailable or fails.

### Fixed

- The status bar shows whether the active model runs locally or remotely.
- A container that the engine refused to start is reported as a failed start with its exit code and cause, not as a container that never started. Starting it reports that the engine rejected the operation instead of an internal error.
- Bringing a Compose project up or down without its project folder is refused as an unmanaged project instead of "the project changed".
- After a model failure, the local answer to a question about running or stopped containers keeps that filter, and Compose or removal requests are no longer inspected as containers.
- Host names that appear in logs the model read are no longer flagged as unknown names.
- `doxito -p ""` no longer reads standard input, and an unknown option is reported as such instead of being taken as the question.
- `doxito logs --tail N` says the output was limited only when the size limit cut lines, not when the requested number of lines was reached.
- After the logs or details of a healthy container, Doxito suggests a diagnosis instead of asking why it crashed. A diagnosis that shows the logs no longer lists them as missing evidence, and the reason an action was refused appears as an observation, not a recommendation.
- The action recap lists an expired proposal at its expiry time.
- `--resume` restores saved history within the documented 24 KiB budget.
- Guided setup keeps a custom `llm.timeout`, ignores results from a setup that was abandoned and reopened, and explains in a full sentence how to keep the provider's default URL.
- Start, stop and restart proposals made after the model read data keep the activity lines of that turn.

### Security

- Log excerpts sent to the model pass through the redactor: recognized credentials arrive as `[REDACTED]`. Unknown formats and personal data can still reach the model.

### Documentation

- Ollama cloud models reached through the local Ollama daemon are treated as local: Doxito asks for neither `remote_allowed` nor consent, although the daemon forwards the requests to ollama.com.

## 0.3.1 — 2026-12-04

### Fixed

- Answers that name a container, image, volume or network whose name contains a word such as "stopped" or "started" (for example `api-started`, or a container named `restarted`) are no longer cut, and no longer end with a note saying that no action ran. A real report of an action result is still removed.
- Answers that offer to check when or why a container stopped or restarted are no longer cut.
- When a requested container or Compose project uses a bind mount that Doxito does not accept (an absolute host path such as `/etc`, or a bind without a read-only choice), or a wrong environment entry, the model now receives the reason and can explain it. The request is still refused before any confirmation dialog.
- When the variable named in `api_key_env` is unset or empty, `doxito doctor`, the start notice and `/model` name that variable. If `api_key_env` seems to contain a key instead of a variable name, Doxito says so without showing it, also in `doxito config`; guided setup clears a pasted key before it is shown.

## 0.3.0 — 2026-12-04

### Added

- Add `/exit` (also `/quit` and `/salir`) to quit the TUI.
- Ask for the interface language on the first interactive start, with English preselected, and save the choice in the configuration file.

### Changed

- Without `[ui] language`, use English; locale variables and the Windows UI language no longer select the language.
- `doxito update` failures name the cause: HTTP status, timeout, network, or the folder that lacks write permission.
- `doxito <command> --help` and `-h`, including after `--demo`, `-p` and `--resume`, print the general help and exit 0.
- After the first-start language picker, guided setup saves over the file Doxito has just written without asking to replace it or leaving a backup; a file you edited still needs `Replace` and gets a numbered backup. Written configuration files now say "written by Doxito".
- Local rules answer a plain request about one state, such as `Which containers are stopped?` or `¿Cuáles están detenidos?`, like `/ps` with that filter. A negation, both states or any other word still shows the complete list.
- In print and resume modes, "what can you do" and `/help` say that actions are proposed and approved only in the TUI and, without a model, which actions need one.
- Installer downloads allow 30 seconds to connect (Windows: 60 seconds to connect and receive the response), stop when slower than 1 KiB/s (Unix) or without data (Windows) for 60 seconds and give up on a file after 15 minutes, instead of a fixed 2-minute limit. `doxito update` keeps 2 minutes for release metadata, allows 15 minutes in total and stops a binary download that receives no data for 60 seconds.
- `doxito doctor` distinguishes a missing `api_key_env` from an empty key variable; `config init` without a resolvable path says how to fix it.
- `doxito logs` no longer waits for the Compose availability check.
- With a model configured, Spanish verbs such as `detenga` and `inicie` map to Compose up/down for projects.
- Release binaries are built with Go 1.27.2 and pass vet, race tests and the third-party notice check before publishing.

### Security

- Reject Compose files that use `env_file`, `extends` or `label_file`, which Compose resolves outside the reviewed configuration.
- Reject existing named volumes with a non-local driver or driver options (such as bind-backed volumes), and Compose volume names other than `<project>_<key>`.
- Reject binds and working directories that contain a blocked system path.
- Limit installer download sizes (1 MiB checksums, 256 MiB binary). The Unix installer enforces the limit during the transfer with curl 8.4 or later; older curl versions enforce it only when the server reports the file size.
- Installers reject credentials or `@` before the path in `DOXITO_INSTALL_BASE_URL`. The Unix installer now accepts plain HTTP for any `127.x.y.z` address, `localhost` or `[::1]`, like the Windows installer and `doxito update`.

### Fixed

- A Compose action rejected before reaching the engine is no longer reported as an unverified result.
- `doxito update` with `DOXITO_INSTALL_BASE_URL` set to the default releases URL.
- `/reconnect` completion is case-insensitive like other commands.
- The example from `doxito config init` explains `timeout` without referring to a document that is not distributed.
- README: English button names, and `--help` now lists `-a` and the `--tail` range.

## 0.2.2 — 2026-12-03

### Added

- Embed LICENSE and THIRD_PARTY_NOTICES in every binary, so third-party licenses now ship inside the installed executable.
- Add `doxito licenses` to print the embedded license and third-party notices offline, with English and Spanish help.
- Add a Spanish README (`README.es.md`) with Spanish interface screenshots, linked from the English README.
- State the absence of telemetry, analytics and crash reporting, and explain update requests, model consent and reachability probes in the README Privacy section.

### Changed

- Replace bespoke terms with a short LICENSE granting free use, allowing internal mirrors of unmodified official release files, and including the standard MIT warranty and liability disclaimer; an open-source license is planned later.
- Align the README License section with LICENSE and document third-party notices via `doxito licenses`.
- Check every release binary's dependency versions and Apache-2.0 NOTICE files against THIRD_PARTY_NOTICES before staging release assets.

## 0.2.1 — 2026-12-03

### Changed

- Demo mode uses the configured model with the usual remote consent, separate log permission and local fallbacks. Docker stays disconnected; approved TUI actions affect only the sample engine.
- Reorganize the README around AI setup, provider configuration and model-assisted demo screenshots.
- State that Podman is not supported; Docker is the supported engine.

## 0.2.0 — 2026-12-02

Doxito adds model-assisted Docker investigation, individual action approval and guided setup. Local rules remain available without a model.

### Added

- Three provider protocols: Anthropic Messages, OpenAI-compatible Chat Completions and Ollama chat. Five configuration kinds, remote consent per session/destination and separate log permission.
- Typed read tools for containers, diagnoses, images, volumes, networks, one-shot usage and bounded past events; code-rendered inventory tables and tool activity.
- Deterministic inventory reads before the model answers, with fresh queries across turns and one-use duplicate suppression within the first tool batch.
- Code-computed totals from complete inventory queries, including rows omitted from tables: container states and image repositories, image size sums, volume kinds/drivers and network drivers/internal counts.
- Local proposals for explicit start/stop/restart, pull, run, managed removal and resolved Compose down requests when the model produces no matching proposal; the same policy and approval dialog apply. Compose create/up remain model-only.
- English UI and local rules alongside Spanish, explicit language configuration, locale selection and Windows UI-language fallback.
- Suspended model turns with individual approval for start/stop/restart/pull, run, Compose create/up/down and stopped managed-container removal. Backend policy, complete scrollable review and observed verification apply before continuation.
- Generated Compose secrets, private `.env` creation, loopback port defaults and `[actions] allow_public_ports`.
- Streaming/Markdown, command/container completion, model/token status, `/model`, `/config`, `/setup` and `/clear`.
- Guided configuration with review, backup before replacement and activation without restarting.
- Print mode, opt-in redacted session storage/resume, provider/Compose diagnostics and configuration commands.
- Checksum-verifying Unix/Windows installers, self-update and a six-target release workflow.
- Stable request prefixes, intent-selected tool groups, bounded history, old-read-result elision and metadata-only provider tracing.
- Explicit opt-in sensitive model/guard content traces for the TUI, with best-effort redaction.
- Proprietary license and terms of use, third-party notices and a security reporting policy.

### Changed and fixed

- Closed-source distribution: private source and public binary releases with installers, user documentation, terms and bundled third-party licenses.

- Renamed the product to Doxito, including the command, configuration paths, environment variables and release assets.
- Print/resume offer reads only and reject unsolicited mutations; remote flags permit data sharing only.
- Code-rendered action recaps work in local sessions and survive `/setup`; `/clear` clears the shared action/name ledger.
- Model outcome narration is filtered heuristically across final, proposal and interrupted text and previews; explicit image tags/digests require matching references in the name guard.
- YAML/Compose secret scalar redaction handles complete values and legacy records; pattern matching remains best effort.
- Event count refresh and expected-exit handling, configured stop signals and bounded event windows support diagnosis without treating exit codes as proof of an initial signal.
- The system prompt and interface retain their selected language; model replies are requested in that language.
- `/reconnect` works in both languages alongside Spanish aliases; English help lists English command names. Setup preserves locale detection unless the language was explicitly configured.
- English noun-last action targets, event detail headings and health check terminology; UTF-8 BOM for Windows installer accents; specific update errors for invalid release metadata or prerelease tags.
