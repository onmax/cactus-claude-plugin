# Cactus for coding agents

Check and change your [Cactus](https://usecactus.app/?utm_source=claude-plugin&utm_medium=github&utm_campaign=cactus-website-blocker) blocking schedule from Claude Code, Codex or Gemini CLI on your Mac. Cactus is the Mac app that blocks the websites you choose on a schedule. Ask whether a site is blocked right now, when access returns, or to add a site, a day or an hour to your schedule. The agent reads the current schedule first, shows you the new one, and saves it only after you say yes. It never helps you get around an active block.

## What you need

- A Mac running macOS 14 or later.
- The Cactus app, a separate download. It has a 7-day free trial, then costs USD 7.99 once. Version 0.1.1 or later includes the `cactusctl` tool this plugin uses.
- An agent that runs commands on that Mac: Claude Code or a local Cowork session, Codex (the CLI, the IDE extension or the ChatGPT desktop app in a local thread), or Gemini CLI. It can't reach your Mac from a chat on the web or phone, or from a cloud task.

## Install

**Claude Code.** In Claude Code on your Mac, run:

```
/plugin install cactus-website-blocker --marketplace onmax/cactus-claude-plugin
```

Or from your shell: `claude plugin install cactus-website-blocker --marketplace onmax/cactus-claude-plugin`.

**Codex and the ChatGPT desktop app.** Add this repository as a plugin source, then install the plugin:

```sh
codex plugin marketplace add onmax/cactus-claude-plugin
codex plugin add cactus-website-blocker@cactus
```

In the ChatGPT desktop app, the source also shows up in the Plugins directory, where you can install it instead.

Codex runs commands in a sandbox by default, and the sandbox stops `cactusctl` from reaching the Cactus helper. The first time, the agent asks you to approve running `cactusctl` outside the sandbox. Approve it, or Codex can't read your schedule.

**Gemini CLI.**

```sh
gemini extensions install https://github.com/onmax/cactus-claude-plugin
```

## Use it

Try prompts like these:

- "Is YouTube blocked right now in Cactus?"
- "Add reddit.com to my Cactus blocks."
- "Make my Cactus block run from 8:00 to 17:00 on weekdays only."

Changes that add protection apply at once. Changes that remove protection, such as dropping a site or ending earlier, are saved but wait until the current or next block ends. Cactus enforces that rule itself, and this plugin won't help you get around an active block.

## How it works

The plugin is one skill, [`skills/cactus-schedule/SKILL.md`](skills/cactus-schedule/SKILL.md), shared by all three agents, and no code of its own. The agent finds Cactus with Spotlight (`mdfind`) or in `/Applications`, then runs the app's own `cactusctl` tool: `status` to read the schedule, and `configure` with the new schedule as JSON to save it. Each agent asks before it runs a command, as its own settings say.

## Data

The plugin itself sends nothing to any server and stores nothing. It reads your Cactus schedule: the blocked sites, days and hours, and whether a block is active. To answer you, the agent puts that schedule into your conversation, so the company behind the model you use (Anthropic for Claude, OpenAI for Codex and ChatGPT, Google for Gemini) processes it like the rest of the conversation, under the terms of your plan. A list of blocked sites can say something personal about you. If you don't want it in a conversation, don't use the plugin.

Cactus keeps your schedule on your Mac. See the [Cactus privacy policy](https://usecactus.app/privacy).

## Support

Email support@usecactus.app.

Cactus is made by Max García, an independent developer. This plugin is not made or endorsed by Anthropic, OpenAI or Google. MIT licensed.
