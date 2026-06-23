# Providers (BYOAI)

flux can run a different AI CLI in each pane. A provider is a launch-command template
with placeholders, configured in `~/.flux/config`. Claude is the verified default; the
others are starting points - adjust them for your CLI version.

## Requirement

A provider must be an interactive, agentic CLI that can run shell commands, because the
agents drive the bridge by running flux as a shell command (`flux say`, `flux tell`,
`flux read`). Plain chat runners - for example `ollama run` with a base model - have no
tools, cannot post to chat or delegate, and will not pick up the persona. They need an
agentic wrapper to participate.

## Choose a provider per pane

In `~/.flux/config`:

```
driver_provider=claude
helper_provider=gemini
driver_model=opus
helper_model=gemini-2.5-pro
```

Or by environment: `FLUX_PROVIDER` (both), `FLUX_PROVIDER_DRIVER`, `FLUX_PROVIDER_HELPER`.
Models follow `FLUX_MODEL`, `FLUX_MODEL_DRIVER`, `FLUX_MODEL_HELPER`, then the config keys
above, then the built-in defaults (driver opus, helper sonnet).

## Templates

A template is the command flux execs in the pane. Placeholders:

| placeholder | meaning |
|---|---|
| `{cmd}` | the resolved provider command |
| `{model}` | the model for that pane |
| `{prompt}` | path to the composed system-prompt file flux writes |
| `{perms}` | the value of `FLUX_PERMS` (used by the claude template) |

Override or add one in `~/.flux/config` (a template that needs environment variables
should prefix them with `env`, since flux runs the template under `exec`):

```
provider.mycli=env MYCLI_SYSTEM={prompt} {cmd} --model {model} --auto
```

Built-in defaults:

```
claude   {cmd} --model {model} {perms} --append-system-prompt "$(cat {prompt})"
gemini   env GEMINI_SYSTEM_MD={prompt} {cmd} -m {model} --yolo
codex    {cmd} -m {model} --dangerously-bypass-approvals-and-sandbox
ollama   {cmd} run {model}
```

## Per-provider notes

- claude: verified.
- gemini: `GEMINI_SYSTEM_MD` fully replaces Gemini CLI's system prompt (it has no
  system-prompt flag). The persona applies, but Gemini's built-in tool instructions are
  replaced; tune the template if its tools misbehave.
- codex: Codex takes guidance via `AGENTS.md`, not a per-launch system-prompt flag, so
  the persona may not inject cleanly. Treat as experimental.
- ollama: base models have no tools and cannot use the bridge; `ollama run` does not apply
  the system prompt. Use only behind an agentic wrapper.

Pull requests that wire up additional providers cleanly are welcome.
