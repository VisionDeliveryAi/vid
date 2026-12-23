# seed/mistakes.md — faults that really happened

Each line is a fault a real project met, in plain words, with no name of a
project, a person or a tool. It is read **last** when criteria are reviewed
(`skills/vid-test-inventory/passes/counterexample-lens.md`): *could the same
kind of mistake happen here, and would a row catch it? Most may not apply.*
It proposes no row by itself, and nobody who writes criteria is sent here for
ideas: the order of work (`skills/vid-criteria/SKILL.md`) comes first.

It grows by what projects share (`templates/VID-FINDINGS.md`): a new kind of
fault is added in the same plain words, by a release.

## Outside services and old systems

- A product was built to ask an outside service for its result. The real
  service cannot be asked: it reports by itself.
- The stand-in for an outside service could be missing but never slow. The
  call that hung was found only by reading the finished code.
- A file was checked and found clean, and another took its place after the
  check. The clean result stood for the new one.
- The same call was repeated, and started the same work a second time.
- Data in the old system was missing, damaged or numbered differently.
- A change could land in the old system after the switch to the new one.

## Lists, numbers and words

- The product's own list was used to check the product. A page missing from
  that list was never tested.
- A check looked at a sample of the ways a thing can end, where there was a
  full list.
- A rule said "minutes" and gave no number.
- Nobody had said what counts as a minute down.
- Nobody had said whether an error page is a page.
- Every answer was to carry one status. An answer from something in front of
  the product did not.
- Nothing said which operation has the second version.

## Time and order

- A moved clock changed the dates and left the timers as they were.
- A moved clock could not make stored data expire.
- Two visits were put in order by a clock that can run backwards.
- Nobody had said how short a sleep of the machine counts.
- A cancel did not stop everything.

## Rights, versions and what is kept

- A withdrawn key went on working for ten minutes.
- An old pass let in a new version.
- A history copied what it must not.
- A protection could break the customer's own page, and the product would then
  have reported a working page as faulty.
- A person's log-in was used without that person's settings.

## Where the fault did not show

- An attack was refused, so nothing more was looked at.
- A check forgave every call made within fifty milliseconds.
- Five calls were made and four were recorded.
- A page that had opened was recorded as failed.
- A tool reported what it had spent only at the end.
- A criterion that needs a real account was placed where there are only
  stand-ins.
