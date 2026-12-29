# The layer of each skill

ViD's work is in three layers: the **spec** (what the product must do, and how we know it works), the **planner** (what is built when, and
whether it is accepted) and the **DevAgent's side** (it builds, tests and deploys). A piece is the spec's when it could do its work in a folder
that holds the spec, and no plan, no ticket and no lock. So a skill of the spec names the plan only where it builds in local develop; what
a change to the spec needs of the plan is the planner's text, `vid-plan/PLACING.md`, which the door in vid-fix sends to in GitHub auto. A new
skill gets its row here.

| Layer | Skills |
|---|---|
| Spec | vid-init, vid-create-prd, vid-test-inventory, vid-criteria, vid-design, vid-add, vid-fix, vid-stage, vid-incorporate, vid-ecosystem |
| Planner | vid-plan, vid-mode, vid-run, vid-next, vid-connect, vid-read, vid-tickets, vid-accept-step, vid-step-close, vid-stage-close, vid-answer, vid-sort, vid-decide, vid-replan, vid-triggers, vid-row-review, vid-placement-review, vid-spec-publish, vid-tell, vid-slack |
| Spec and planner | vid-tech-design, vid-spec-review, vid-contract |
| DevAgent's side | vid-devagent, vid-watch, vid-watch-act, vid-watch-trace |
| Local develop | vid-develop, vid-build, vid-skeleton, vid-test-manager, vid-test-writing, vid-verify, vid-staging-setup |
| Planner, and local develop | vid-deploy, vid-grade |
| No layer | vid-app, vid-help, vid-view, vid-share, vid-update |

vid-fix, vid-add and vid-incorporate also build, in local develop. vid-spec-review and vid-contract write for the spec, but run from the
delivery's folder, with its records and its lock.
