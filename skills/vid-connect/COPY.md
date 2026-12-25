# Who is in charge of the spec, before ViD's records are saved

Until ViD's records have a place of their own, a project's spec may be on GitHub as its early private copy, and someone else may have
opened that copy to plan it. Each skill that commits what a person approved asks twice and sends once; all of it is silent with no copy,
and once ViD's records are saved.

**Before the work, and again right before the commit,** `sh "${CLAUDE_PLUGIN_ROOT}/checks/github.sh" copy held`:

- Nothing printed, exit 0: go on.
- `held <login> <time>`: commit nothing, and stop there. Say: "The spec is planned from another folder since <date>, <login> in charge.
  Nothing is approved here any more: make this change in an empty folder, with /vid:vid-fix <the copy>, and <login> is asked for the yes."
  It holds where <login> is the person here too. Then `copy push`: it sends nothing, and names what
  this folder holds and never sent: `ViD: approved here and not sent, so not in the spec: <commits>. <login> can make them a change`. Say it.
- Exit 1, GitHub could not be read: go on, and say once: "I could not check whether someone else is in charge now. This counts once it
  reaches <the copy>." The copy's name: `git config vid.copy`.

**After the commit,** `sh "${CLAUDE_PLUGIN_ROOT}/checks/github.sh" copy push`: say the line it prints. One not sent stops nothing: the next
approval tries again. One that says someone else is in charge: stop, as at `held`.
