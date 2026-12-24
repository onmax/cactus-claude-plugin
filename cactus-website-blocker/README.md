# Cactus Website Blocker

Check and change your [Cactus](https://usecactus.app/?utm_source=claude-plugin&utm_medium=plugin&utm_campaign=cactus-website-blocker) blocking schedule from Claude Code on your Mac. Ask whether a site is blocked right now, when access returns, or to add a site, a day or an hour to your schedule. Claude reads the current schedule first, shows you the new one, and saves it only after you say yes.

## What you need

- A Mac running macOS 14 or later.
- The Cactus app, a separate download. It has a 7-day free trial, then costs USD 7.99 once. Version 0.1.1 or later includes the `cactusctl` tool this plugin uses.
- Claude Code, or a Cowork session that runs on that Mac. The plugin can't reach your Mac from Claude chat on the web or phone.

## Install

In Claude Code on your Mac, run:

```
/plugin install cactus-website-blocker --marketplace onmax/cactus-claude-plugin
```

## Use it

Try prompts like these:

- "Is YouTube blocked right now in Cactus?"
- "Add reddit.com to my Cactus blocks."
- "Make my Cactus block run from 8:00 to 17:00 on weekdays only."

Changes that add protection apply at once. Changes that remove protection, such as dropping a site or ending earlier, are saved but wait until the current or next block ends. Cactus enforces that rule itself, and this plugin won't help you get around an active block.

## How it works

The plugin has one skill and no code of its own. Claude finds Cactus with Spotlight (`mdfind`) or in `/Applications`, then runs the app's own `cactusctl` tool: `status` to read the schedule, and `configure` with the new schedule as JSON to save it.

## Data

The plugin itself sends nothing to any server and stores nothing. It reads your Cactus schedule: the blocked sites, days and hours, and whether a block is active. To answer you, Claude puts that schedule into your Claude conversation, so Anthropic processes it like the rest of the conversation, under the terms of your Claude plan. A list of blocked sites can say something personal about you. If you don't want it in a conversation, don't use the plugin.

Cactus keeps your schedule on your Mac. See the [Cactus privacy policy](https://usecactus.app/privacy).

## Support

Email support@usecactus.app.

Cactus is made by Max García, an independent developer. This plugin is not made or endorsed by Anthropic.
