# The eleven patterns

<!-- The one home of this table: the texts that use it name this file and
     copy nothing of it. Read by the author of the requirements
     (vid-create-prd, "Item authoring"), by the reader of the whole set
     (its whole-set review) and by the writer of the test criteria. Never
     given to the readers whose work is to see what it misses: the
     counterexample lens, the experts, the graders. -->

Three guards:

1. **Notes come first.** The writer thinks freely about the whole batch and
   writes the notes down (NOTES.md) before opening this table. It may add
   to them; it takes nothing away.
2. **"No pattern" is a full answer.** The plain sentence stays, with its own
   answer to "how could this break?", and needs no reason. No reader counts
   it as a gap. When several patterns fit, all their recipes are used.
3. **The reader compares with the owner's words.** When a pattern lost or
   added something, the pattern goes and the words stay.

A requirement's pattern is chosen once, as it is written. Step 2, the review
of the requirements, asks the pattern's question; step 4, the writing of the
criteria, follows its recipe.

| Pattern | Example | Step 2 asks | Step 4: the recipe |
|---|---|---|---|
| **Always, never, only, every** | The shop never offers a deleted address again. | Over what, for how long, with which exceptions? | The whole list, not samples. Later and after a restart. For "only": something not on the list. The allowed case still works. |
| **When** something happens | When a customer deletes an address, it leaves the address book. | What if it happens twice, or something else happens in between? Who wins? | Once, twice, two at once. Something else in between. Work already under way. |
| **While** a state lasts | While an order is open, its address stays visible. | How long at most? What if the state is unknown? | During it, as it starts and as it ends. State unknown. |
| **If** something goes wrong, **then** | If the delivery service does not answer, then the order waits and the customer is told. | What else can go wrong, and what must the product do then? | Each way it can fail: no answer, slow, odd answer. What is left behind. It works again afterwards. |
| **Where** a feature exists | Where the shop sells to companies, an address has a company name. | What does the user see where it does not exist? | With it, without it, and switched off later. |
| **Who may** | Only the customer can delete their address. | What does everyone else see? | Each allowed person can, everyone else cannot, by every way in. Permission withdrawn. |
| **Within, before, after** | The address is gone within one minute. | When does the clock start? What if it is late? | Just in time, just too late, wrong order. When the clock starts. |
| **Several conditions** | Order open or closed, address deleted or not: what is shown? | Does every line have a result? | Each line of the table. |
| **The life of a thing** | Order: placed, sent, returned. | Is there a way out of each state? | Each allowed move, each forbidden move, no dead end. |
| **A measured limit** | 99.5% a month; a minute is down when no order can be placed. | What counts, and who measures it? | At the limit and just past it. What counts. |
| **The same result** | Sending the same order twice creates one order. | What counts as the same? | Repeating it has no second effect. Everything else stays unchanged. |
