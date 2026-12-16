# House conventions for interfaces: the template

One set an ecosystem, decided once as a hub decision, its adopted text carried in every block, so each copy of a block holds every rule that governs it. A requirement or a decision that says otherwise
wins, and the block says so. The defaults come from public standards. An entry that names an HTTP method, status or header is for an HTTP interface; another
transport writes its own equivalent in the same place, and an entry about a thing no interface here has is left out.

1. **Errors** (after RFC 9457). Every refusal's body is `{error: {category, retryable, reason, message, field?}}`: `category` one of the ecosystem's closed list; `retryable` true or false; `reason` a fixed
   code, listed for each operation; `message` words for people, never parsed; `field` the request's field at fault, when one is. No reason reveals anything about a subject the caller may not see.
2. **The order of checks** (after Google AIP-211). Who is calling, then whether it may call this operation, then whether it may touch each subject named, then whether the request is valid, then the thing's state. The first check that fails is the answer.
3. **Absent, never null.** An optional field with no value is left out. A list with no items is `[]`.
4. **Units.** Sizes in bytes and durations in seconds, whole numbers, the unit in the field's name. Times in UTC, RFC 3339, with `Z`. Hashes in lowercase hexadecimal.
5. **Identifiers** are opaque: a consumer never takes one apart. Where an id is unique only within a scope, the block names every field that together names the record.
6. **Lists that may grow.** Every list of values is marked closed or "may grow"; a consumer accepts a value it does not know in one that may grow, and treats it as the block says.
7. **Paging.** A list that can exceed a page takes `limit`, its default and maximum stated, and an opaque `cursor`; the answer carries `nextCursor` only when there is more.
8. **Methods** (RFC 9110). Reads are GET, change nothing and never replay a stored answer. Writes are POST, PUT, PATCH or DELETE.
9. **Idempotency** (after the IETF Idempotency-Key draft). Every POST carries `Idempotency-Key`. Its scope is the caller's identity and the scope values the call states; the provider holds it for a stated time, 24 hours by default. The
   same key with the same request returns the same job or outcome, never nothing; with another request it is refused, reason `key-reused`; a POST without one is refused, reason `key-missing`. A retryable refusal holds no key: the same call may be sent again under it. An operation that differs says so.
10. **Jobs** (after Google AIP-151). A job answers `202 {jobId, state, discardAt}`. Each kind lists its states and which are final. A job no longer held answers one category, the same in every interface.
11. **Callbacks** (after Standard Webhooks). A consumer registers its address; the provider sends only to secure addresses on hosts registered for that consumer. Each state is sent until it is accepted, with back-off, to a stated end; duplicates share an id; the order is stated
   for each kind. Every callback is signed, and the block says what the receiver checks: the signature, the time window, where the key comes from. The read is the record of truth.
12. **Files.** A transfer states its size, media type and SHA-256. A verdict about a file holds for that hash, type and size alone. A download counts as delivered once every byte has come and the hash agrees; until then it may be repeated.
13. **Limits.** Each operation states its size, list and rate limits. Too many requests answers `429` with when to try again; unavailability answers a retryable category. A number an operator may tune is stated as a bound, not as an exact value.
14. **Test identities.** A named test identity has its own audience and reaches test data alone, whatever else allows it; elsewhere it is refused.
15. **Examples** may leave out what every call carries, said once; they show every field the shape requires.
