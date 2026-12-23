# {{PROJECT_NAME}} — ARCHITECTURE

The seam table. One row per module. Updated in the same commit as any seam
change (law in CLAUDE.md). This table is EXECUTED, not descriptive: it is the
import court's rule source (checks/imports.sh reads it at every commit). A
module with no row cannot be imported; a row that lies fails the build.

Import court: enforce
<!-- "Import court: enforce" fails closed. For a retrofit onto an existing
     codebase write "Import court: report-only" instead: violations are
     listed at every commit but never fatal, until the owner picks the
     cutover commit and flips this line to enforce (run
     `sh checks/imports.sh --report` for the full tree-wide list). -->

## Column contract (machine-read — keep the shapes exact)

- **Module** — the module's repo path (`apps/web`, `packages/core/alerts`);
  `/src/` segments in real file paths are collapsed when matching, so
  `packages/core/alerts` also owns `packages/core/src/alerts/`. Django-style
  dotted labels (`apps.public`) are accepted and read as paths.
- **Public surface** — leads with the module's import specifier(s) in
  backticks (`` `@{{PKG}}/core/alerts` ``); prose may follow. Importing any
  path DEEPER than a declared specifier is a violation — declare an entry
  point per module, not one barrel for the world. A row with no backticked
  specifier can only be reached by its own files.
- **Dependents** — comma-separated Module paths that may import this module,
  or `all`, or `none`. Direction law is encoded here: app-layer rows say
  `none` (nothing imports the app), so core reaching into app is rejected as
  an undeclared dependent. Relative imports that cross module paths are
  always violations — enter a module through its specifier.

| Module | Responsibility | Owned tables/data | Public surface | Dependents |
|---|---|---|---|---|
| {{MODULE}} | {{RESPONSIBILITY}} | {{OWNED_DATA}} | `{{IMPORT_SPECIFIER}}` — {{PUBLIC_SURFACE}} | {{DEPENDENTS}} |

Laws:

- A module without a row here should not be committed to — add the row in the
  same commit.
- Cross-module access goes through the public-surface column only; reaching
  into another module's tables or internals is a defect — and, since v0.6, a
  rejected commit.
- The dependents column is the blast-radius map: a fix in module X re-grades
  X plus its declared dependents, not the whole product (/vid fix law).

<!-- For a member of an ecosystem (a vid-ecosystem block below): each interface
     version the system provides has its contract in a vid-contract block,
     beside that block, fenced as a vid-contract code block, one per version,
     in this form:

       interface: <id> v<n>
       operation <name> — <what it does>
         <its shape, in any notation>
       message <name> — <when it is sent>
         <its fields, in any notation>
       example EX-<n> | <name>
         <the input, then the answer>
         free: <the parts of this example that may take other values>

     A line starting with a space is free text; an example's indented
     free: line names what in it may take other values, and is part of
     its text. Each name once, each
     operation and message with an example, each example id once. A block of
     a version the system consumes is the hub's verbatim copy, landed with
     its pin. The block is law: a change is a standalone law commit. -->

<!-- What the tests need: written at init's architecture step, in the
     project's own words, for the modules and the external boundaries
     above. Each line opens with its fixed words: one line each for the
     first four, one "Test-only door:" line per door, one "Service:" line for
     each outside service (a seam row's id), one "Old data:" line for each
     old system or file the product takes over (none, no line), one "Kept
     by:" line for each must-never-break item. A test-only door is
     a setting or an entry of the running product that tests use to
     control it and that production must not offer; a test's own code (a
     helper, a fixture builder, a fake, a measuring tool) is no door.
     Every test-only door the tests use is listed here, and no other is
     built into the product, DevAgent's temporary set-up door apart (its
     test manager's, removed when the step that replaces it lands). The
     skeleton builds every door listed when it is built; a door added
     later is built by the step that holds its control row. Starting
     state is never a design door: it is made through the paths
     production uses (the fixture law), the test clock and the fakes; the
     line also says how a test lets something happen in between and
     brings a lasting state about; a state none of them reaches is said in words, as a gap. The time and
     outside services line says the product reads the time only through
     the one test clock and reaches each outside service only through its
     module, the one its provider seam row names; in tests the clock is
     set and moved, and a fake or a member system's stand-in takes each
     service's place and can answer as the service can fail, each through
     a door listed below: the fake can give every answer its "Service:"
     line names, and one it cannot give is said as a gap. What a "Service:"
     line says comes from the provider's own public description. No `|` line
     in this section: the module table's readers (checks/imports.sh,
     checks/decisions.sh, checks/brief.sh) read `|` lines as module rows.
     NEVER a credential. A change is made in the same commit as the
     change of design it follows, as for a module row. -->

## What the tests need

- Starting state: {{HOW_A_TEST_PUTS_EACH_KIND_OF_ROWS_STARTING_STATE_IN_PLACE_WITHOUT_THE_BEHAVIOUR_IT_TESTS_OR_THE_GAP_IN_WORDS}}
- Observed at: {{WHERE_TESTS_READ_EACH_KIND_OF_EFFECT_THE_PUBLIC_SURFACE_OR_A_FAKES_RECORD_OR_A_MEASURING_TOOL}}
- Faults planted in: {{THE_MODULES_ABOVE_THAT_CARRY_EVERY_PROMISE_AND_RULE_AND_WHAT_LIES_BEYOND_THEM_PROVED_WHERE_IT_RUNS}}
- Time and outside services: {{THE_ONE_TEST_CLOCK_AND_EACH_OUTSIDE_SERVICES_MODULE_AND_ITS_FAKE_OR_STAND_IN_AND_HOW_IT_CAN_FAIL}}
- Test-only door: {{ONE_LINE_PER_DOOR_ITS_NAME_WHAT_IT_CONTROLS_AND_HOW_THE_DEPLOYED_PRODUCT_IS_KEPT_FROM_OFFERING_IT}}
- Service: <its seam row's id> — asked, or reports by itself: … ; answers: yes, no, late, odd, none: … ; may be missing in an answer: … ; who else can write it: … ; waits on: … ; from: <the provider's page>
- Old data: <the file or system> — missing: … ; damaged: … ; doubled or numbered differently: … ; from: <what was looked at>
- Kept by: <T0 id> — <what in the design keeps it> ; in between: <what if something else happens between two of its steps>

## Where it runs

<!-- v0.26.10.8 (R4): the owner's answers at init (vid-staging-setup Part 1),
     one `key: value` line each — never a table, so the seam table's readers
     never see it, and NEVER a credential. access: and dns-access: take only
     `cli-login <platform>` (the word equal to platform:), `env <NAME>` (a
     variable the owner keeps outside the repository, by its name) or `none`;
     the pre-commit hook refuses any other shape. A later answer updates its
     key in place, in a commit citing the owner's answer. -->

```vid-hosting
platform: {{PLATFORM}}
region: {{REGION}}
staging: {{STAGING_ADDRESS_OR_THE_PLATFORMS_OWN}}
production: {{PRODUCTION_ADDRESS_OR_THE_PLATFORMS_OWN}}
sending: {{SENDING_ADDRESS_AND_DOMAIN_OR_NONE}}
spend-cap: {{AMOUNT_A_MONTH}}
access: {{CLI_LOGIN_PLATFORM_OR_ENV_NAME_OR_NONE}}
dns-access: {{CLI_LOGIN_PLATFORM_OR_ENV_NAME_OR_NONE}}
owner-only: {{EACH_STEP_LEFT_TO_THE_OWNERS_HANDS_OR_NONE}}
providers: {{EACH_OUTSIDE_SERVICE_LIVE_RESTRICTED_OR_FAKE_ON_STAGING}}
```

## The code repository (ticket mode only)

<!-- v0.26.10.9 (R8): only when the plan goes out as tickets (/vid plan): the
     code repository on GitHub, by name only — never a credential. repo: and
     labels-prefix: (empty, or e.g. `vid:`) are written by /vid plan.
     Committed alone. Delete this section in develop mode. -->

```vid-code
repo: {{OWNER}}/{{NAME}}
labels-prefix: {{EMPTY_OR_A_PREFIX}}
test-framework: {{THE_TEST_FRAMEWORK_THE_SKELETON_SET_UP}}
test-dir: tests/{{THE_ACCEPTANCE_TEST_FOLDER}}
run-one: {{THE_COMMAND_THAT_RUNS_NAMED_TESTS}}
ci-workflow: {{THE_CI_WORKFLOW_NAME}}
report: vid-junit-<run attempt>
run-full: {{HOW_THE_FULL_RUN_IS_STARTED}}
```
