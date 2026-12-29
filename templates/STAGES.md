# {{PROJECT_NAME}} — STAGES

> The stage cut, ratified by the owner in one sitting (vid-stage): the
> rung of the ladder the owner picked. The
> product is delivered in stages: each built stage is closed, tagged and
> can go to staging, and at each close the owner decides whether to go
> live or carry on. A project that keeps a single stage has no STAGES.md.
>
> The ```vid-stages block below is law (checks/lawfiles): a change to it is
> a standalone law commit, and a change to which stage anything is in — a
> `STAGE-` line, a `split:`, `row:`, `screen:` or `rules:` line, or this file created
> or deleted — cites the owner's answer (`A-NNN`) in its commit message.
> The cards are the owner's reading; nothing reads them mechanically: a
> screen's stage is read from its `screen:` line alone.

## The cut

<!-- One line per stage, numbered from 1, each pilot feature in exactly one:
       STAGE-<n> | <name> | features: FEAT-a FEAT-b …
     A stage whose requirements all come from split: lines (a second usable
     stage inside one feature) lists none:
       STAGE-<n> | <name> | features: -
     A split feature: its requirements that go to another stage, by id:
       split: REQ-x REQ-y -> STAGE-<n>
     A ROW whose requirements sit in different stages, placed (a census
     rule row is stage 1 unless placed later the same way):
       row: ROW-x -> STAGE-<n>
     A screen whose states' requirements fall in different stages, at the
     stage that first builds it: every row whose subject, or whose marker
     before /, names the screen waits for that stage (a row: line may place
     one later, or in stage 0, never earlier):
       screen: <screen id> -> STAGE-<n>
     Census rows by their origin, once (written only while no stage is
     closed or deployed; a later re-cut keeps it as it stands): each RULE,
     DIF, EXC and SUP row whose origin: names PRD items takes the earliest
     stage of them; one naming none, all of them later, or a Tier-0 rule
     row stays stage 1; a row: line still places any of them:
       rules: by-origin
     A technical stage 0, the walking skeleton (init's cut only; never
     released; it holds rows only, each placed by a row: line — its rows'
     requirements keep their own stages):
       STAGE-0 | <name> | technical
       row: ROW-x -> STAGE-0
     An ordering edge, with where it comes from (never to a later stage):
       needs: FEAT-a needs FEAT-b — <source: a requirement, a module or a seam>
     checks/stages.sh judges the block at every commit; `sh checks/stages.sh
     scope --upto N` lists what stages 1 to N (0 to N with stage 0) must hold. -->

```vid-stages
STAGE-1 | {{STAGE_NAME}} | features: {{FEAT_IDS}}
STAGE-2 | {{STAGE_NAME}} | features: {{FEAT_IDS}}
```

<!-- With stage 0 only (the owner took it at init's cut); otherwise delete this card. -->
## Stage 0 — {{STAGE_NAME}} (technical)

- **Technical:** never released; an exception to "usable".
- **The thin journey:** {{ONE_THIN_JOURNEY_THROUGH_THE_MAIN_MODULES_AND_THE_DATABASE}}
- **Rows proving it:** {{N}} rows
- **Setting staging up still needs from you:** {{THE_LOG_IN_AND_THE_ACCOUNTS_ONLY_THE_OWNER_CAN_CREATE_BY_NAME_COUNTED}}
- **What proves it done:** its rows pass and are graded, then staging runs it, and its journey runs once for real where your users run it (their kind of machine, or the hosted site), on the real outside services and a real sign-in, before stage 0 can close; when the dev side cannot make that run, it says why and you choose: fix it, a row, or a known limit
- **Effort (an estimate):** {{S_M_OR_L}}

## Stage 1 — {{STAGE_NAME}}

<!-- One card per stage, in plain language: no ids unless the owner asks. -->

- **Outcome:** {{WHO_CAN_DO_WHAT_AT_THE_END_AND_WHO_IT_IS_FOR}}
- **In:** {{WHAT_IS_IN}}
- **Out:** {{WHAT_WAITS_FOR_A_LATER_STAGE}}
- **Features:** {{WHOLE_FEATURES; A_SPLIT_FEATURE_SHOWS_ITS_EXACT_REQUIREMENTS}}
- **Walking skeleton (stage 1 only, and only without stage 0):** {{ONE_THIN_JOURNEY_THROUGH_THE_MAIN_MODULES_AND_SERVICES_BUILT_FIRST}}
- **Prerequisites:** {{EACH_WITH_ITS_SOURCE_IN_PLAIN_WORDS_NO_ID_NO_FILE_NAME_AND_WHETHER_PRODUCT_OR_TECHNICAL}}
- **Constraints:** {{DEADLINES_BUDGET_PROVIDERS_WHAT_MUST_NOT_BE_LIVE_EARLY}}
- **Risks and probes:** {{THE_ASSUMPTION_THAT_HURTS_MOST_IF_WRONG_AND_ITS_SMALLEST_PROBE}}
- **Why this order:** {{WHY}}
- **What proves it done:** {{THE_ROWS_AND_JOURNEYS_THAT_MUST_PASS}}
- **What to watch once live:** {{WHAT_TO_WATCH}}
- **Effort (an estimate):** {{S_M_OR_L}}
- **Counts:** {{N}} requirements, {{N}} tests{{, FIRST_PARTS_OF_A_LATER_TEST_AMONG_THEM_WHERE_THERE_ARE_SOME}}, {{N}} journeys, {{N}} new outside services

## Stage 2 — {{STAGE_NAME}}

- **Outcome:** {{…}}
