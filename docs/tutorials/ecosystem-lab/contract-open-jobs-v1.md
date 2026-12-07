# PostDesk's contract: open jobs, version 1

The contract the tutorial asks ViD to keep to, at PostDesk's join. ViD writes it into PostDesk's `ARCHITECTURE.md`; if what ViD drafts differs, show it this one.

```vid-contract
interface: I-01 v1
operation open-jobs — the jobs open now that were posted since a time
  in: since, a time
  out: a list of jobs, each with id, title, employer, place, link, posted
example EX-1 | open-jobs
  in: since 2026-12-01T00:00Z
  out: two jobs
    id J-1, title "Night baker", employer "Crumb and Co", place "Harbourside", link https://postdesk.example/jobs/J-1, posted 2026-12-02T09:00Z
    id J-2, title "Line cook", employer "Crumb and Co", place "Old Town", link https://postdesk.example/jobs/J-2, posted 2026-12-03T14:30Z
  free: the ids, the last part of each link, the order of the jobs
example EX-2 | open-jobs
  in: since 2026-12-03T00:00Z
  out: one job, J-2 as in EX-1
  free: as in EX-1
```
