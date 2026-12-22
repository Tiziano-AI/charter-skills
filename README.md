<img src="assets/charter-skills.png" width="72" height="72" alt="">

# Charter Skills

Specialist skills for product, design, engineering, research and creative work
in the Codex and Claude Code CLIs. Charter is an opinionated, Mac-first library: call
on the expertise a task needs while keeping your agent's native model,
permissions and settings.

**Version 1.0.0-rc.38**

> **Release candidate.**

This release is for **Codex CLI** and **Claude Code CLI** on macOS. The
Codex desktop app and Claude desktop (including local Code mode) are
**unverified** for this release.

## Choose a starting point

Describe the work in your own words; you don't have to name a skill. If you
want to choose one yourself, the [catalogue](plugins/charter-skills/CATALOGUE.md) shows what each
specialist does. **Work Discovery** is for the point when you know something
needs to change but can't yet explain what.

- “Improve this frontend; the first visit feels confusing.”
- “Explore a logo direction and produce something we can use.”
- “This setting does not take effect. Find the cause and fix it.”
- “We want an AI feature. Help us decide what it should actually do.”

A clear request should lead to work, not an intake interview. Within a skill,
the agent can follow the method your task calls for: making a game texture
needs an image that works on the model; changing how an existing surface
reflects light need not produce a new image. Work Discovery's seven use-case
guides suggest combinations, not mandatory stages.

## Install

Install **Charter Skills** from the shared
[Tiziano AI marketplace](https://github.com/Tiziano-AI/plugins). If you
already have Charter Skills, follow the [update instructions](#update-disable-or-remove).

Open Terminal from Applications → Utilities. Check `git --version` and either
`codex --version` or `claude --version`, depending on the CLI you use. If the
matching command is missing, follow the official
[Codex CLI setup](https://developers.openai.com/codex/cli) or
[Claude Code setup](https://code.claude.com/docs/en/setup) first. You do not
need both CLIs, a Charter account or Charter's deployment engine. Public
repository access needs no private token. Follow your organization's
installation and plugin policies.

### Codex CLI

Keep work outside the plugin cache: Codex can [replace it at startup](#update-disable-or-remove).
If **tiziano-ai** is already registered, skip the first command.

```bash
codex plugin marketplace add Tiziano-AI/plugins
codex plugin add charter-skills@tiziano-ai
codex plugin list --marketplace tiziano-ai --json
```

Check that `charter-skills` is enabled and shows **1.0.0-rc.38**. An existing
marketplace can still point to an older version. If it does, follow the
[update instructions](#update-disable-or-remove) before starting a fresh
conversation. Use the same `CODEX_HOME` for installation and use.

In a project, type `$charter-skills:charter-work-discovery`, select the
installed skill from the picker, and add your request. For example:

> I have an idea for improving our onboarding, but I am not sure what to build.
> Help me work it out and carry it through to a useful result.

See the [native Codex plugin commands](https://learn.chatgpt.com/docs/developer-commands#codex-plugin)
for current host support.

### Claude Code CLI

If **tiziano-ai** is already registered, skip the first command.

```bash
claude plugin marketplace add Tiziano-AI/plugins
claude plugin install charter-skills@tiziano-ai --scope user
claude plugin list
```

Check that `charter-skills@tiziano-ai` is enabled and shows **1.0.0-rc.38**.
If you see an older version, [update it](#update-disable-or-remove).
Start a fresh session and invoke the skill:

```text
/charter-skills:charter-work-discovery Help me work out what to do with this idea.
```

Keep the full namespace; other specialists follow the same pattern. See
[Claude Code plugin commands](https://code.claude.com/docs/en/plugins/cli-reference).

## What gets installed

The library contains on-demand guidance, linked examples, and small utility
scripts for specific skills. Adaptive Communication is **selectable**, not
always-on. It does not install Charter's standing or personal instructions,
runtime adapters, custom roles, Forge or deployment engine. There is no MCP
server, install hook, account setup, scheduled job or automatic cleanup.

Skills do not supply the tools or accounts your work needs: research access
for current facts, image tools, Xcode for native Apple development, or a 3D
editor and renderer. If a prerequisite is missing, the agent should say what
is missing rather than claim the work is complete.

### Privacy

This plugin runs no collection service and uploads nothing on installation.
When you use a skill, your agent and any tools it calls retain their own data
handling and permission boundaries. Do not treat local bundled examples as
a promise that the host runs offline.

## Update, disable or remove

Some formerly separate skills now share an entry in the [catalogue](plugins/charter-skills/CATALOGUE.md).
If you saved an explicit invocation, select the current skill and keep the
request that describes the work. Retired names are not aliases.

Release versions are immutable. Use the same host and configuration as for
installation.

**Codex upgrades the marketplace, not just Charter Skills.** When the
catalog changes, Codex can reinstall every configured **tiziano-ai**
plugin, even at the same version. This can happen at startup. Neither
disabling a plugin nor skipping a manual upgrade protects its cached files.
Check what's installed first:

```bash
codex plugin list --marketplace tiziano-ai --json
```

If you already have the intended release, skip the upgrade. Run it only
if you can allow every configured plugin in this marketplace to be reinstalled:

```bash
codex plugin marketplace upgrade tiziano-ai
codex plugin list --marketplace tiziano-ai --json
```

Check for errors and review each plugin's version and enabled state. If
Charter Skills still needs installing, run
`codex plugin add charter-skills@tiziano-ai` against the refreshed catalog.

**Claude Code:** refresh the marketplace and update Charter Skills in its
installation scope (here, user):

```bash
claude plugin marketplace update tiziano-ai
claude plugin update charter-skills@tiziano-ai --scope user
claude plugin list
```

After updating, check the installed version and start a fresh conversation.

In Codex CLI, `--disable` controls features, not a named plugin. To stop
using just Charter Skills, remove it as shown below. In Claude Code, use
`claude plugin disable charter-skills@tiziano-ai --scope user` or the
matching `enable` action; reload plugins or open a fresh session afterward.

To remove only this library:

```bash
codex plugin remove charter-skills@tiziano-ai
# Or, in Claude Code:
claude plugin uninstall charter-skills@tiziano-ai --scope user --keep-data
```

Removal does not undo completed work, remove tools you installed separately or
delete your artifacts. After disabling or removing the plugin, start a fresh
conversation: an open conversation may retain instructions it already loaded.
Do not remove the whole **tiziano-ai** marketplace just to remove Charter
Skills: it distributes other plugins too.

## If a skill does not appear or help

Check the native plugin list, selected origin and installed version in the
CLI configuration you actually use. Source changes do not update a cached
package. If it's out of date, follow the [update instructions](#update-disable-or-remove).
Resolve duplicates through the native plugin manager, not by deleting skill
directories or editing caches.

If public Git access fails, check the exact repository URL and your network
or organization's Git policy. Do not place credentials in a repository URL.
For a concrete missed result, [open an issue](https://github.com/Tiziano-AI/charter-skills/issues)
with what you asked, what happened, the host and installed release. Leave out
secrets and private transcripts.
Skills do not promise identical results across models.

Original teaching, helpers and other authored material use the [MIT License](LICENSE).
Bundled examples keep their separate [third-party credits and terms](plugins/charter-skills/THIRD_PARTY_NOTICES.md).
