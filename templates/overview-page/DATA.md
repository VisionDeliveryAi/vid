# The form of the overview page's data

`data.js` sets `window.OVERVIEW` to one object. `sh checks/overview.sh page` writes it, and `app.js` beside this file draws it. Another
viewer can draw the same object. `stamp.js` sets `window.OVERVIEW_STAMP = {version, stamp}`: when its `stamp` is higher than
`made.stamp`, there is a newer `data.js`. Everything is plain text, never markup. A field marked `?` is left out when nothing is known.

| Field | Holds |
|---|---|
| `format` | 1. It goes up when a field changes its meaning or goes away, not when one is added |
| `product` | `name`, `line`: what it does for whom |
| `made` | `at` (day and time, UTC), `stamp` (seconds, always higher than the one before), `from` (`HEAD` or `working tree`), `commit?` and `date?` of that commit, `team?` and `teamDate?`: the older commit the team works from |
| `parts` | a list; each has a `kind`. A viewer leaves out a kind it does not know. Today there is one, `spec` |

## The part `spec`

| Field | Holds |
|---|---|
| `version` | the latest described version; 0 before the final wording is approved |
| `phases` | six states, in the order decisions, features, design, architecture, final, stages: `done`, `asks` (a question waits), `work`, `coming` |
| `ask?` | what is asked now: `title`, `count` of its points (not shown: figures and settled ones are among them), `phase` 1 to 6. While one of the design's two rulings waits (`design-gaps`, `design-lines`), which stand on no other page, also `points`: the sitting's `sections`, as `sitting.json` has them. Left out while the phase `stages` is `asks` for a later cut: that question is in the chat |
| `decisions` | `id`, `q`, `short`, `now` (what is planned), `gives` (what that gives up), `other` (another way), `better` (what that is better at), `shapes` (what hangs on it), `from?`, `was?` (`text`, `date?`, `by?`), `answers` |
| `features` | `name`, `says`, `trade`, `clear`, `again`, `screen?`, `note?` or `noteAgain: 1`; `loose: 1` for the requirements in no feature, `stale: 1` when its text is out of date |
| `features[].trade` | `req`, `q`, `now`, `gives`, `other`, `better`, `wrong`, `harm` (`serious`, `annoying`, `small`), `undo` (`no`, `hard`, `easy`), `often` (`daily`, `monthly`, `yearly`, `rarely`), `readers?`; the worst first |
| `features[].clear` | `req`, `harm` |
| `features[].again` | ids whose text is missing or out of date: show the requirement's own sentence, never the old text |
| `req` | by id: `plain`, `rule`, `fail?`, `table?`, word for word as the spec has them |
| `later` | ids written down for later, in no feature's list |
| `walk` | parts: `name`, `says`, `list` of `name`, `text`, `screen`, `press?` |
| `screen` | `name` (screen / state), `path?` of its drawing, `img?`, `at?`: left, top, width, height of what is pressed, in hundredths of the picture |
| `screens` | how many views are drawn |
| `system?` | `layers` (`name`, `flow`, `boxes`) and `outside`; a box has `name`, `does`, `mark?` (ids of `technical`), `rows?` |
| `technical` | `id`, `q`, `now`, `other`, `why` |
| `tests?` | `total`, and one count for each kind: rows, rules, attacks |
| `stages?` | a plan of one stage is one entry, `name` "The whole product", its numbers and nothing else; `n` (0 is what is built before stage 1), `name`, `requirements`, `tests`, `journeys`, `can?`, `show?`, `not?`, `why?`, `needs?`, `size?`; of stage 0, `can` is its thin journey and `needs` what it needs from the person |
| `unread?` | 1 when the plan of the stages is there and its numbers could not be read, so `stages` is empty |
| `groups?`, `order?`, `others?` | stages under one name (`stages`, their numbers); decisions about the order (`q`, `now`, `other`, `why`, or `again: 1`); plans not chosen, or not recommended while one is being chosen (`name`, `lead?`, `gains`, `loses`, `why`, `stages`) |
| `steps` | `state`: `known`, `elsewhere` (planned, not in this folder), `none`; with `known` also `date?` and `list` of `stage`, `n`, `name`, `tests`, `needs` |
| `first?` | version 1: `date`, `requirements` |
| `versions?` | those after it, oldest first: `n`, `date`, `name`, `says`, `came?`, `yes`, `steps?`, `phases`, `answers`, `changes`; or `undescribed` (the append no text describes yet), `date`, `changes` |
| `versions[].changes` | `req`, `new?`, `later?` (new, and written down for later only), `gone?`, `before?` and `after?`, each `rule`, `fail?`, `table?` |
| `answers` | `id`, `q`, `a`, `date`, `by`: `you`, `for` (answered in the person's place), `vid` |
| `sure` | `read?` (the last full reading: `date`, `found?`, `after`: how many of `versions` it covered, `day?`: 1 when only the day before it is known to be covered), `open` (questions), `gaps` (`text`: what the tests will not prove, or `again: 1`), `replaced` (`what`, `test`, `real`), `own` (the choices ViD made and marked as its own, as many as `readings.sh open` counts: `q?` and `a`, or `test`, a test's words) |

An entry of `decisions`, `technical`, `walk` or a box with `again: 1` has a text that is out of date: say so, and show what the spec says.

## The pages of Delivery, in ViD's app alone

They are not in `window.OVERVIEW`. Inside the app `app.js` also loads three files: `delivery.js`, which the app makes at each request from
the files ViD keeps in the project (`app/delivery.py`; nothing is added to them), `panel.js`, the panel's own rules, made by
`panel-make.mjs` from `hooks/face/`, and `delivery-pages.js`, which draws. `window.DELIVERY` holds:

| Field | Holds |
|---|---|
| `reader` | whose pages: `auto`, `manual`, `engineer`; `spec` for a folder that holds a change to the spec; empty when there are none |
| `run` | who last took the building from this folder: `none`, `here`, `elsewhere` |
| `copy` | true when the chat's program takes no answer of delivery: a press always copies |
| `console`, `list`, `asked` | `console.json`, `list.json`, `asked.json` as ViD wrote them; left out when not there |
| `unread` | which of the three are there and cannot be read |
| `failed` | the lines of what could not be posted |
| `devagents?`, `repo?` | the registered DevAgents (`name`, `first`, `model`, `state`, `due`) and the code repository |
| `stamps` | the time and size of each file it is made of |
