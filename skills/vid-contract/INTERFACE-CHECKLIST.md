# Interface checklist

The questions an interface contract answers before anyone builds against it. Ask them of every operation and every message, then of
the set as a whole. Each family names the public practice it comes from. Answer from the requirements, the owner's answers and the decisions first; where they
are silent, a wire detail is a technical choice (decide it plainly, the same way everywhere, and list it), and a product behaviour is
a question for the owner, never invented. A question about a thing the interface does not have (no job, no file, no callback) is answered "none".

## 1. Coverage: the requirements, all of them, and nothing else

Practice: requirements traceability; design-first review (Zalando's guidelines, Google AIP-100).
1. For each requirement the version names, and each arm of its fail-if: which operation, message, field, refusal or example keeps it? Or is
   it kept inside the provider, and why?
2. Does any line contradict a requirement, an answer or a decision: a refusal's category, a field, a limit, a list the spec closes?
3. Is anything offered that no requirement asks for, above all where one says "only"?
4. Is every duty the requirements put on the consumer (what it checks, keeps, sends again, waits for) in the block?
5. Walk each use end to end (start, wait, result, follow-up, undo): is every step there, and a way to get each thing promised for later?

## 2. Identity and authorization: who may do what to which thing

Practice: OWASP API Security Top 10 (2023), API1 object level, API2 authentication, API3 property level, API5 function level; Google AIP-211.
1. Who may call, by identity? What is every other identity told?
2. Which subjects (a tenant, an account, a record, a region) does the call name, and what binds each to the caller? Is it bound on a
   read by id too (a job, a file, a result)?
3. Where a call needs an approval or a consent: is it checked to exist, and to cover this subject, this action and this scope, given by a party entitled to?
4. Where two parties each do one side of a thing, is each side bound to its party?
5. Which fields may each caller read and write? Does an answer carry more than the caller may see?
6. What does each refusal reveal about a subject the caller may not see: that it exists, its state, why it is hidden?
7. Test identities: which audience, which data, what refuses them elsewhere? None ever acts on real data, whatever else it is allowed.
8. What of the credential is checked (its form, claims, audience, lifetime, clock skew, key source), and what does a callback's receiver check of the provider's?

## 3. Reliability: retries, replays, jobs, callbacks, files

Practice: RFC 9110 §9.2 (safe and idempotent methods); the IETF Idempotency-Key draft; Standard Webhooks; CloudEvents; Google AIP-151 and AIP-155.
1. Is each operation safe, idempotent or neither? A read never replays a stored answer.
2. The idempotency key: its scope, how long it is held, what the same key returns with the same request and with another one, what a missing key returns, which operations differ.
3. Sent again after the outcome is known, does a call return that outcome, never nothing? After the key has gone, how does the caller tell? A refusal marked retryable: does sending the same call again really try again?
4. A job: its states, which are final, how long its result is kept, what a lost or expired one answers, how it is followed.
5. A callback or event: how a receiver registers, until when it is sent again, whether twice or out of order, the id that tells a duplicate, how the sender is verified, what happens when nobody answers. Which addresses may the
   provider call? Never any address a caller hands it.
6. A file: what its transfer carries and checks, what becomes of one never made or made wrong, when it counts as delivered, whether a broken one may be repeated. Is a verdict about a file bound to its exact content and declared type?
7. What must the consumer keep and send again until it sees an outcome?
8. Two writes to one thing: a revision check, the last one wins, or a refusal? Is a window in which calls behave differently as narrow as the requirement allows?

## 4. Data and state: every value defined

Practice: Google AIP-122, AIP-126, AIP-148; Microsoft's API guidelines (extensible enums).
1. Is every value a field may take listed, with its meaning, the list marked closed or "may grow"?
2. Every identifier: what it names, within what scope, and which fields together name one record.
3. Is every inner shape written out, or named exactly where it is defined, at a version the consumer can read? None is left as "the data".
4. Is every field required or optional, for each operation, and for each state where that differs?
5. Every thing with states: its states, what moves it from each to the next, no state without a way in and none without a way out but the final ones. What does each move wait on in another thing's state, and what can each party read before it and after it?
6. A feed or a cursor: where a first read starts, what order is promised, how long a cursor lives, what an expired one answers, how several sources' cursors relate.
7. How is a deleted, withheld, substituted or partial record served and marked?
8. Does a result that answers the caller's items carry the caller's own ids?
9. An update: does it replace the record or change only what it names, and how is a field cleared?
10. Data that already exists behind the interface: for each kind of record, its fields, the key that names it, how it is deleted, and which of its dates any window or order reads?

## 5. Examples and evolution: what a published example freezes

Practice: Pact's matching rules; the tolerant reader; Google AIP-180; Zalando's compatibility rules.
1. Is every value set by configuration, an administrator, a model's judgement, a clock, a counter or a generator on the example's `free:` line, with its kind or range?
2. Does a `free:` line free nothing the shape promises as fixed?
3. Is every example a full instance of its operation's shape?
4. Is each closed list truly closed, or will it grow (a new tenant, region, kind, language, category)?
5. A number an operator may tune (a retry delay, a batch size, a lifetime): is it promised as a bound the consumer can rely on, in the shape as in the examples, and never as an exact value?
6. Does it name another interface's version where any version would do?
7. What may be added later with no new version, and what may not?

## 6. Conventions and the error model: once for all interfaces

Practice: RFC 9457; Google AIP-142, AIP-158, AIP-193; Microsoft's and Zalando's guidelines; OWASP API4 (resource limits).
1. Are the house conventions adopted as written, carried in the block and followed, each departure listed?
2. Does every refusal give its category, whether to try again, the field at fault and a fixed reason code?
3. Which refusal wins when several apply, said once?
4. Is every status a consumer can meet covered, too many requests, unavailable and no answer in time among them, with what to do?
5. The limits of each operation: sizes, list lengths, page sizes, rates.
6. One shape for each shared idea across all blocks (an approval, a scope, a job, an error, a page), one form for each kind of value, one rule for a value that is absent.

## 7. The threat table: one line an operation and a message

Practice: STRIDE over each data flow; the OWASP API Security Top 10.
- **Who** may call it, and who is refused.
- **Which subjects** it names, and what binds them to the caller.
- **What it reveals,** in answers and refusals, to a caller who should not learn it.
- **What a replay does:** the same call twice, later, by another caller.
- **What untrusted input can do:** an address to call, a file, a declared type, a size, free text.
