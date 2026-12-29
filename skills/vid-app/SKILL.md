---
name: vid-app
description: Open ViD as an app, in its own window on a Mac and else in the browser — the projects on this computer, the plan's page, and a chat beside it that drives Claude Code or Codex. Typed in a project's folder it opens that project, else the list of them. It changes nothing in a project and asks nothing. Use when the user types /vid:vid-app, or asks to open ViD's app or ViD in the browser.
---

# /vid:vid-app

**In a Codex conversation,** start nothing: the app would inherit Codex's limits. Give the person this line to type in a terminal, `<plugin>` being
the folder two above this file, written out in full, and end there: `python3 "<plugin>/app/vid-app.py"`

Run this one command, in the folder the conversation is in, and nothing else:

    python3 "${CLAUDE_PLUGIN_ROOT}/app/vid-app.py" --window

It starts the app, or asks the one that runs. On a Mac (macOS 13 or newer) it opens ViD's own window, and puts it into Applications first where it is
missing: `ViD.app`, from this plugin, in the person's own Applications where the common one may not be written. Where that fails, and everywhere else, it
opens the browser. Say what it printed, in one line. Where `python3` is missing,
say that ViD's app needs Python 3, which comes with the developer tools (macOS: `xcode-select --install`) or with the system's packages. Closing the page stops nothing;
"Quit ViD", under the person's initials, ends the app.
