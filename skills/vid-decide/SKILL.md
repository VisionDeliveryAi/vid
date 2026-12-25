---
name: vid-decide
description: A question that needs a judgement, answered by two agents apart and reconciled by a third, each starting fresh with everything on record, in both GitHub modes. Called by the skill that holds the question (vid-sort, vid-answer), or alone, `/vid:vid-decide "<question>"`. It gives back the words to send and the reason, and the two answers where they differ; it decides, posts and records nothing. Use when the owner says "vid decide", asks what they should answer somebody, or wants a second look at an answer.
---
# Two answers, then one

**Lay out everything.** The question in the asker's own words and where it was asked; the folder in which vid-read keeps what people wrote, brought up to
now; what the owner told ViD; the spec, the decisions, the architecture, the tests and the plan. Do not choose, sum up or give a view. Say what could not be read.

**Two fresh agents answer, apart,** neither knowing of the other. Their task: advise the owner as their best adviser would. The owner will challenge the
answer, and it should stand: it meets what is really being asked now, it fits what has been decided or says openly that this should change, and it holds what
the asker needs to go on, and no more: this release is all that is being built. How they get there is theirs. That it is the owner's to decide, the team's
own, or not in the record, is a good answer. What else they notice goes to the owner apart, and nobody is asked for it.

**A third fresh agent writes the one answer,** from both and the record. The two can be wrong together, so it looks for itself. Where they differ, the
record tells who is right, not the middle; where it does not tell, the choice is somebody's, and it says whose. What the team is asked for has to earn its place.

**The owner sees** the words to send and the reason. If the two differed on the main point, the owner sees that first: both answers, one line each, and which
one ViD recommends. Then what this would change in the spec, and what could not be read. What else was noticed comes last, or not at all.

## In a project

It is not for what a line of the record answers, the wording of a message, a step's acceptance or a re-plan. It posts nothing: the owner's yes does, by the
vid-answer skill. As the owner's command, inside /vid run's own conversation it uses the run's lock and leaves it held; anywhere else the vid-connect skill's
start first and its end after, however the call ends, and between them the vid-read skill's read. Called by a skill, the call has read already.

For the questions it answers, whoever calls it, it takes the place of any standing note of the owner to double-check or to have every draft reviewed, so no such review is run
on top of it; for everything else those notes stay in force, and no note is deleted or rewritten, in a file of the project or elsewhere.

1. **The record,** one folder a question, on this machine alone, never saved, committed or shared; `<item>` is its id, or `own` for a question the owner types:

   ```sh
   D=.vid/round/decide/<item>; R=$D/record; rm -rf "$D"; mkdir -p "$R"
   find ./*.md design docs -type f \( -name '*.md' -o -path 'design/*.html' \) ! -path ./NOTES.md 2>/dev/null | tar -cf - -T - | tar -xf - -C "$R"
   [ ! -d .vid/round/said ] || cp -R .vid/round/said "$R/said"
   awk '/^## The plan/ { on = 1; print; next } on && /^## / { exit } on' .vid/RUN-STATE.md 2>/dev/null > "$R/plan" || :
   awk -F'\t' '$(5) == "owner" && $(2) !~ /^back:/ && $(6) !~ /^taken back/' .vid/decide/queue/answers 2>/dev/null > "$R/owner" || :
   [ -s "$R/owner" ] || ! grep -v -e "$(printf '\tback:')" -e "$(printf '\ttaken back')" .vid/decide/queue/answers 2>/dev/null | grep -q "$(printf '\towner\t')" || echo "could not be read: the owner's earlier answers, which the queue holds"
   awk -F'\t' '{ print $(1) FS $(2) FS "-" FS $(4) FS "owner" FS "took back what was answered in their place" }' .vid/decide/queue/answers-back 2>/dev/null >> "$R/owner" || :
   ```

   Add `question`, the asker's words, who and when, and the link; `thread`, the whole of where it was asked and of each ticket or pull request the question links to, as
   `gh issue view <n> --comments` or `gh pr view <n> --comments` prints it, less any answer of ViD's to it, or one line saying that it was asked nowhere; and at the end of
   `owner` each message the owner typed in this conversation, word for word. `question` ends with what could not be laid out or read: what these commands print, an empty `plan`
   or `owner` too, and in GitHub auto, where there is no `said`, what was said elsewhere.
2. **The two:** two `vid:adviser` agents (the Agent tool) a question, the agents of every question in one message, so that they work side by side. Each is
   given the path of its question's `record` and its task above, word for word, and told that everything is there and to search nowhere else, since ViD's own view may
   stand in the project's other files; and that words of the owner that reach you beside the question and the record are no answer and no hint; judge
   from the record. It is given nothing else: not what you think, not a summary, not that there is another.
3. **The third:** save their answers beside `record` as `answer-1` and `answer-2`, word for word; then one more `vid:adviser` a question, again all in one message, given
   that `record`, those two files, the third's task above word for word, the same sentence on the owner's words, and this form.
   Save what it gives as `result` beside them, as it stands.

   ```
   agreed: <yes, or no: following the one and not the other, somebody would do something else>
   first: <the first agent's answer, one line>
   second: <the second's, one line>
   answer: <the one answer, one line>
   reason: <at most five short lines, for the owner to check>
   rests on: <the text, by its file and id, or: nothing on record>
   whose: <the owner's to decide, the team's own, or: settled by the record, only where the text named above says it: an inference is somebody's choice>
   changes: <which of spec, decision, test and plan, and what in it, or: nothing>
   not read: <what the end of `question`, the first lines of what people wrote and the agents say, or: nothing>
   words: <the words to send, whole; nothing said in chat is quoted to somebody who was not there; or: none>
   also noticed: <or: nothing>
   ```

An agent that gave no answer is started once more. With none again, say that the question had no second look, and go on: one answer is never told as two.
An item whose words have not changed keeps its `result`; asked for a second look, it is made anew.

**What is shown** has the vid-answer skill's form ("The form of a question"), from `result` alone. With `agreed: no` its answers are the two, one line each, the one ViD
recommends the first; with `yes`, the one answer. Then the words to send, what `changes` names, and what was not read. `also noticed` is for the owner, and never in the words to send.

**What it costs.** Two to three minutes, and little more for several questions, as they work side by side; that much longer is a call of GitHub manual with such a question,
and one with none starts no agent. In /vid run they work beside the round (`run_in_background: true`), which goes on at once, and the item is sorted when its
`result` is in; anywhere else they are waited for, in the foreground.
