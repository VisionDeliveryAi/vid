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
