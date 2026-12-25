---
name: cactus-schedule
description: Check or change the website-blocking schedule in the Cactus Mac app. Use when the user mentions Cactus, asks whether a site is blocked right now or when their block ends, or wants to add or remove blocked sites, days or hours in Cactus.
---

# Cactus schedule

Cactus is a separate Mac app that blocks chosen websites on a recurring schedule. This skill reads and edits that schedule through `cactusctl`, the command-line tool inside the app.

## Find Cactus

Run this once per conversation:

```sh
mdfind "kMDItemCFBundleIdentifier == 'app.cactus'"
```

Use the first path it prints as `APP`. If it prints nothing, use `/Applications/Cactus.app` if that folder exists.

- If `mdfind` is not found, the computer is not a Mac. Say that Cactus and this skill work only on a Mac with Cactus installed, in an agent that runs commands on that Mac, such as Claude Code, Codex or Gemini CLI.
- If there is no Cactus app, say that Cactus is a separate Mac app for macOS 14 or later, with a 7-day free trial and then USD 7.99 once, and give the link for the app you are running in once. Do not repeat it later in the conversation.
  - Claude Code or Cowork: https://usecactus.app/?utm_source=claude-plugin&utm_medium=plugin&utm_campaign=cactus-website-blocker
  - Codex or ChatGPT: https://usecactus.app/?utm_source=codex-plugin&utm_medium=plugin&utm_campaign=cactus-website-blocker
  - Gemini CLI: https://usecactus.app/?utm_source=gemini-extension&utm_medium=plugin&utm_campaign=cactus-website-blocker
- If `APP/Contents/Resources/cactusctl` does not exist, this Cactus version is too old. Ask the user to update Cactus from its menu and try again.

Then read the status with `APP`'s full path, quoted, and nothing else on the line. For the usual place:

```sh
"/Applications/Cactus.app/Contents/Resources/cactusctl" status
```

## Rules

- Read the current status before you describe or change anything.
- Never save a change until the user has seen the new schedule and said yes to it in this conversation.
- Keep every field the user did not ask to change.
- Never help shorten, skip or get around a block, whether active or scheduled. Do not touch `/etc/hosts`, the packet filter, DNS, the Cactus helper, launchd, the system clock, the app itself, other browsers, IP addresses or `sudo` for that purpose, and do not suggest such steps. Say plainly that Cactus is built so a block holds until it ends, and offer to save the change so it applies once the block is over.
- Run `cactusctl` only with `status`, or with `configure` and the JSON piped in as shown below. Run each command on its own.

## When cactusctl fails

Errors come from Cactus, with a message after `error:`. Repeat that message in plain words.

If it says Cactus did not reply, or that it couldn't communicate with a helper application:

1. If your commands run in a sandbox, as they do by default in Codex and the ChatGPT desktop app, the sandbox may be what blocks `cactusctl` from reaching the Cactus helper. Run the same command once more outside the sandbox, asking the user to approve it (in Codex, request escalated permissions) and saying it is needed to reach the Cactus app. Do this only for `cactusctl`.
2. If it still fails outside the sandbox, or you aren't in one, the Cactus helper isn't running: ask the user to open Cactus and finish its setup, then try again.

## Read the status

`status` prints one JSON object:

- `state`: `protected` (sites are blocked now), `access` (sites are open now), `notConfigured` (no schedule yet), `attention` (blocking is not working as scheduled; ask the user to open Cactus) or `protectionPreserved` (no schedule, but an earlier block is still in place; ask the user to open Cactus).
- `configuration`: the schedule for the next block. It is missing when `state` is `notConfigured`.
  - `domains`: blocked sites.
  - `focusStartMinutes` and `accessStartMinutes`: when blocking starts and when access returns, in minutes after local midnight. If the start is later than the end, the block runs overnight.
  - `activeWeekdays`: the days a block starts, where 1 is Sunday, 2 Monday and so on up to 7 Saturday. If the field is missing, every day is active.
  - `browserCloseMinutes`, only when set: when Cactus closes browsers, in minutes after local midnight. `configure` keeps it.
  - `scheduleMode`, only when set: `allowed` means the user set the schedule up as allowed time in the app. The blocked minutes are the same either way.
- `nextTransition` and `nextTransitionKind`: when the state next changes, as an ISO 8601 time in UTC, and whether access (`access`) or blocking (`blocking`) begins then.
- `pendingChangesApplyAt`: a saved change that removes protection waits until this time, in UTC. It is the start of a block.

The minutes in `configuration` are local times on the Mac, and the ISO times are UTC. Take clock times from the minutes: access returns at `accessStartMinutes` and blocking starts at `focusStartMinutes`. Use the ISO times only for the day, and do not print the UTC clock time.

Answer briefly in plain words, for example "YouTube and X are blocked now, Monday to Friday 09:00 to 18:00; access returns today at 18:00." Do not show raw JSON unless the user asks for it. When the user only asks about the status, answer that question; explain the rule about removing protection only when they ask for a change or a way around a block.

## Change the schedule

1. Read the status. If `state` is `attention` or `protectionPreserved`, stop and ask the user to open Cactus.
2. Build the new request from the current `configuration`, changing only what the user asked for. If there is no `configuration` yet (`notConfigured`), build it from what the user asked and ask for any sites, hours or days they did not give. A request has exactly these fields, all required:

   ```json
   {"domains": ["youtube.com", "x.com"], "focusStartMinutes": 540, "accessStartMinutes": 1080, "activeWeekdays": [2, 3, 4, 5, 6]}
   ```

   If `activeWeekdays` is missing in the status, send `[1, 2, 3, 4, 5, 6, 7]`. Write sites as bare domains such as `reddit.com`. Start and end must differ, and at least one site and one day are needed.
3. Show the user the current schedule and the new one in plain words, and say what changes. Also say:
   - if the change removes any protection (a site, a day or blocked minutes), that Cactus saves it now but applies it only after the current or next block ends. Don't predict the date: Cactus reports it after saving;
   - if `state` is `notConfigured`, that saving turns blocking on, and starts the 7-day trial if Cactus has no license yet;
   - if `scheduleMode` is `allowed`, that Cactus will afterwards show these hours as blocked hours instead of allowed time;
   - that other Cactus settings, such as closing browsers at a set time, stay as they are.
4. Ask for a clear yes. If the user says no or changes the request, do not save; adjust and ask again.
5. After a yes, save with:

   ```sh
   echo '{"domains":["youtube.com","x.com"],"focusStartMinutes":540,"accessStartMinutes":1080,"activeWeekdays":[2,3,4,5,6]}' | "/Applications/Cactus.app/Contents/Resources/cactusctl" configure
   ```

   Use the `APP` path you found in place of `/Applications/Cactus.app`.

6. `configure` prints the new status. Report it in plain words. If `pendingChangesApplyAt` is set, say the change is saved and when it takes effect.
