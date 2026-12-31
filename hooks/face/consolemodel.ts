import type { ConsBoard, ConsCard, ConsEntry, ConsFields, ConsForm, ConsStage, ConsTicket, Console, Desk, VidPage, VidParts, Yes } from './types'
import { messages } from './list'
import { paceOf } from './pace'

// EW-6: the DevAgent console's model. It reads the file checks/watch.sh writes (.vid-watch/console.json, format 1), every
// field set so nothing undefined is drawn; it keeps the ranking the file gives (the cards come in rank order) and computes
// only what the panel's own presses change: the filters, the search, Today's cut by the hours, the page of 25, the ticks and
// the finding form's state. It writes nothing and sends nothing: register.tsx sends the lines this file words.

export const FAMILY: Record<string, string> = { P: 'product', B: 'build', T: 'test', A: 'acceptance', O: 'owner’s' }
export const FAMILIES = ['P', 'B', 'T', 'A', 'O']
export const SIZES = ['read', 'probe', 'real']
// EW-1: the cheapest check's size in hours, for Today's cut
export const HOURS: Record<string, number> = { read: 0.5, probe: 2, real: 4 }
export const PRESETS: [string, string][] = [['mine', 'This DevAgent'], ['unchecked', 'Not checked'], ['doubt', 'Doubts open'], ['new', 'New since I last checked'], ['all', 'All lanes']]
export const FLAG_WORDS: Record<number, string> = { 1: 'stand-in', 2: 'accepted short', 3: 'defaulted', 4: 'repeats', 5: 'wide', 6: 'no reason', 7: 'moved', 8: 'struggled', 9: 'too small', 10: 'costly to undo', 11: 'unrecorded' }
export const KINDS = ['defect', 'gap', 'rule', 'decision', 'question', 'evidence']
export const PAGE = 25
// EW-3: the finding's fields in the form's order, as the lines carry them, with the file's names
export const FIELDS: [keyof ConsFields, string][] = [['kind', 'kind'], ['stage', 'stage'], ['about', 'about'], ['promise', 'promise'], ['breaksIf', 'breaks-if'], ['saw', 'saw'], ['where', 'where'], ['evidence', 'evidence'], ['proposal', 'proposal'], ['sameAs', 'same-as'], ['hold', 'hold']]
// EW-8 DR-2: the four tests, in order; the first yes decides the route
export const TESTS = [
  'T1 Changes what the product promises, or what a test must show?',
  'T2 Contradicts a spec decision or an answer the owner gave?',
  'T3 About acceptance: a head’s decision, a known limit, a weak test?',
  'T4 Touches the architecture, or goes beyond your own DevAgent’s open tickets: another lane, merged work, the plan?',
]
const ROUTE = [
  'The owner decides (T1): this is a finding.',
  'The owner decides (T2): this is a finding.',
  'ViD’s rules decide, then the owner (T3): this is a finding.',
  'The owner decides, the team lead’s ruling first for the architecture (T4): this is a finding.',
]

const str = (x: unknown): string => (typeof x === 'string' ? x : typeof x === 'number' ? String(x) : '')
const num = (x: unknown): number => (typeof x === 'number' && Number.isFinite(x) ? x : 0)
const bool = (x: unknown): boolean => x === true
const arr = (x: unknown): any[] => (Array.isArray(x) ? x : [])
const strs = (x: unknown): string[] => arr(x).map(str)
const obj = (x: unknown): Record<string, any> => (x && typeof x === 'object' && !Array.isArray(x) ? (x as Record<string, any>) : {})
const entry = (x: any): ConsEntry => ({ day: str(x?.day), time: str(x?.time), text: str(x?.text) })
const numOrNull = (x: unknown): number | null => (typeof x === 'number' && Number.isFinite(x) ? x : null)

const ticketOf = (x: any): ConsTicket => ({
  step: str(x?.step), ticket: num(x?.ticket), pr: numOrNull(x?.pr), title: str(x?.title), state: str(x?.state), facts: str(x?.facts),
  rungs: arr(x?.rungs).map(r => ({ name: str(r?.name), done: bool(r?.done), now: bool(r?.now), note: str(r?.note) })),
})

const cardOf = (x: any): ConsCard => {
  const r = obj(x?.reach)
  return {
    id: str(x?.id), family: str(x?.family), what: str(x?.what), who: str(x?.who), why: str(x?.why), when: str(x?.when), binds: str(x?.binds), held: str(x?.held),
    undo: str(x?.undo), moved: str(x?.moved), overlaps: str(x?.overlaps), struggle: str(x?.struggle), checked: str(x?.checked),
    flags: arr(x?.flags).map(f => ({ n: num(f?.n), words: str(f?.words), agent: bool(f?.agent) })), module: str(x?.module), size: str(x?.size),
    isNew: bool(x?.isNew), mine: bool(x?.mine), thisDevAgent: bool(x?.thisDevAgent), allLanes: bool(x?.allLanes), checkedState: str(x?.checkedState) || 'none',
    decide: { ok: bool(x?.decide?.ok), why: str(x?.decide?.why) }, questions: arr(x?.questions).map(q => ({ q: str(q?.q), a: str(q?.a) })), trace: strs(x?.trace),
    reach: { rows: num(r.rows), onStandIn: num(r.onStandIn), merged: num(r.merged), toCome: num(r.toCome), modules: num(r.modules) },
    decisions: arr(x?.decisions).map(e => ({ key: str(e?.key), text: str(e?.text), by: str(e?.by), reply: str(e?.reply) })),
    probes: arr(x?.probes).map(p => ({ link: str(p?.link), attempt: num(p?.attempt), observed: str(p?.observed), on: str(p?.on) })),
    commit: str(x?.commit), k: str(x?.k),
  }
}

// a step's group, as the board gives it; a file without one: done (closed, merged), ongoing (building, asking), else not started
const groupOf = (st: string) => (st === 'closed' || st === 'merged' ? 'done' : st === 'building' || st === 'asking' ? 'ongoing' : 'not started')
// LIVE-PANELS §8: a stage whose name is no number has n null, never 0
const stageOf = (x: any): ConsStage => ({
  n: numOrNull(x?.n), name: str(x?.name), state: str(x?.state), steps: num(x?.steps), rung: num(x?.rung), facts: strs(x?.facts),
  waves: arr(x?.waves).map(w => ({ wave: num(w?.wave), steps: arr(w?.steps).map(s => ({ id: str(s?.id), name: str(s?.name), ticket: numOrNull(s?.ticket), state: str(s?.state), after: str(s?.after), group: ['done', 'ongoing', 'not started'].includes(str(s?.group)) ? str(s?.group) : groupOf(str(s?.state)), devagent: str(s?.devagent), waits: str(s?.waits) })) })),
})

const boardOf = (x: any): ConsBoard | null => {
  if (!x || typeof x !== 'object') return null
  const c = obj(x.counts)
  return {
    title: str(x.title), run: str(x.run), asOf: str(x.asOf),
    counts: { stage: str(c.stage), stageOf: str(c.stageOf), stagesClosed: num(c.stagesClosed), stages: num(c.stages), stepsClosed: num(c.stepsClosed), steps: num(c.steps), tickets: num(c.tickets), ticketsOpen: num(c.ticketsOpen), merged: num(c.merged), rowsAccepted: num(c.rowsAccepted), waiting: num(c.waiting), waitingFirst: str(c.waitingFirst), devagents: strs(c.devagents) },
    now: strs(x.now), next: strs(x.next), waitingWords: strs(x.waitingWords), stages: arr(x.stages).map(stageOf),
    questions: arr(x.questions).map(q => ({ q: str(q?.q), asked: str(q?.asked), ruling: str(q?.ruling), open: bool(q?.open) })), done: arr(x.done).map(entry), doneMore: num(x.doneMore),
  }
}

const fieldsOf = (x: any): ConsFields => ({
  kind: str(x?.kind), stage: str(x?.stage), hold: str(x?.hold) || 'no', about: strs(x?.about), saw: str(x?.saw), promise: str(x?.promise), breaksIf: str(x?.breaksIf),
  proposal: str(x?.proposal), evidence: str(x?.evidence), where: str(x?.where), sameAs: str(x?.sameAs) || 'none',
})

const formOf = (x: any): ConsForm | null => {
  if (!x || typeof x !== 'object' || !str(x.id)) return null
  const marks: ConsForm['marks'] = {}
  for (const [k, v] of Object.entries(obj(x.marks))) marks[k] = { ok: bool(v?.ok), why: str(v?.why) }
  return { id: str(x.id), state: str(x.state) || 'new', toFix: num(x.toFix), fields: fieldsOf(x.fields), marks }
}

// The file whole, or the one line that says why it cannot be drawn.
export function parseConsole(text: string): { value: Console | null; problem: string } {
  let x: any
  try {
    x = JSON.parse(text)
  } catch {
    return { value: null, problem: 'The console’s file could not be read.' }
  }
  if (!x || typeof x !== 'object' || Array.isArray(x)) return { value: null, problem: 'The console’s file could not be read.' }
  if (x.format !== 1) return { value: null, problem: `The console’s file is of format ${str(x.format) || 'none'}; this panel reads format 1.` }
  const n = obj(x.notes), c = obj(x.counts)
  return {
    problem: '',
    value: {
      format: 1, written: str(x.written), mode: str(x.mode) === 'manual' ? 'manual' : 'auto', name: str(x.name), login: str(x.login), lanes: strs(x.lanes), keeps: str(x.keeps),
      project: str(x.project), stage: str(x.stage), about: str(x.about), projectRight: bool(x.projectRight),
      notes: { saved: str(n.saved), behind: bool(n.behind), why: str(n.why) },
      counts: { held: num(c.held), open: num(c.open), merged: num(c.merged), mergedOf: num(c.mergedOf), agents: num(c.agents), runs: num(c.runs), testMinutes: num(c.testMinutes), questions: num(c.questions), answered: num(c.answered), lost: num(c.lost), newForYou: num(c.newForYou) },
      now: strs(x.now), next: strs(x.next), tickets: arr(x.tickets).map(ticketOf),
      agents: arr(x.agents).map(a => ({ agent: str(a?.agent), ticket: num(a?.ticket), job: str(a?.job), min: str(a?.min), outcome: str(a?.outcome) })),
      runs: arr(x.runs).map(r => ({ report: str(r?.report), kind: str(r?.kind), min: str(r?.min), result: str(r?.result) })),
      log: arr(x.log).map(entry), logMore: num(x.logMore),
      questions: arr(x.questions).map(q => ({ state: str(q?.state), ticket: num(q?.ticket), role: str(q?.role), text: str(q?.text) })), questionsMore: num(x.questionsMore),
      standIns: arr(x.standIns).map(s => ({ kind: str(s?.kind), text: str(s?.text) })),
      hours: num(x.hours) > 0 ? num(x.hours) : 2, cards: arr(x.cards).map(cardOf), board: boardOf(x.board), form: formOf(x.form), vid: vidOf(x), cardsDir: str(x.cardsDir), cardsMore: num(x.cardsMore),
    },
  }
}

// LIVE-PANELS §7: a card's trace and questions in a file of their own, `cards-<time>/<k>.json` beside the console's; "" for a card opened
// from a file of the earlier form, which holds both, for none opened, and for a name that is no plain file's
export function trailPath(d: Desk): string {
  const k = d.open && d.file ? d.file.cards.find(x => x.id === d.open) : undefined
  return k && /^cards-[A-Za-z0-9._:-]+$/.test(d.file!.cardsDir) && /^[A-Za-z0-9_-][A-Za-z0-9._-]*$/.test(k.k) ? `${d.file!.cardsDir}/${k.k}.json` : ''
}
export function parseTrail(text: string): { trace: string[]; questions: { q: string; a: string }[] } | null {
  const x = JSON.parse(text)
  return x && typeof x === 'object' && Array.isArray(x.trace) ? { trace: strs(x.trace), questions: arr(x.questions).map(q => ({ q: str(q?.q), a: str(q?.a) })) } : null
}
// the console with the opened card's trace and questions in it, or with why they are not
export function withTrail(c: Console, d: Desk): Console {
  const key = trailPath(d)
  if (!key) return c
  const t = d.trail?.key === key ? d.trail : null
  const more = t?.ok ? { trace: t.trace, questions: t.questions } : { trailWhy: t ? 'its trail could not be read: type watch refresh' : 'its trail is being read' }
  return { ...c, cards: c.cards.map(k => (k.id === d.open ? { ...k, ...more } : k)) }
}

export const blankDesk = (): Desk => ({
  file: null, problem: '', opened: '', tab: '', open: '', from: '', finding: false, preset: 'mine', family: '', flag: 0, module: '', size: '', search: '', page: 0,
  ticks: [], bulk: '', hours: 0, hoursOpen: false, hoursWrong: false, note: {}, decision: {}, who: {}, edits: {}, addOpen: false, said: {}, hint: '', parts: {},
})

const messagesTab = (open: number): string => (open ? `Messages (${open} open)` : 'Messages')
// The tabs the console draws, in the design's order: no DevAgent tab in GitHub manual, Project only with the project right.
export function tabsOf(c: Console): [string, string][] {
  const out: [string, string][] = []
  // BL-B5: ViD's console: Decisions and Project, with no DevAgent and no Today (one DevAgent's own), and its records' tab
  // PACE-TAB: the whole project's progress over time beside its Project tab, once the file holds its history
  // the owner's order: Project, Decisions, Findings and summaries, then DevAgents, one tab holding every registered DevAgent; then ViD's
  // messages to the dev side, only once one was sent, how many are open in the tab's name
  if (c.vid) return [...(c.projectRight ? [['project', 'Project'] as [string, string], ...(c.vid.pace ? [['progress', 'Progress'] as [string, string]] : [])] : []), ['decisions', 'Decisions'], ['records', 'Findings and summaries'], ...(c.vid.devagents.length ? [['devagents', 'DevAgents'] as [string, string]] : []), ...(c.vid.messages ? [['messages', messagesTab(c.vid.messages.all.filter(x => x.open).length)] as [string, string]] : [])]
  if (c.mode !== 'manual') out.push(['devagent', c.name ? `DevAgent ${c.name}` : 'DevAgent'])
  // LIVE-PANELS §6: no file of the reader's own yet: the posted view gives the DevAgent tab alone, and no right to another
  if (c.viewOnly) return out
  out.push(['today', 'Today'], ['decisions', 'Decisions'])
  if (c.projectRight) out.push(['project', 'Project'])
  return out
}
export function tabOf(c: Console, d: Desk): string {
  const tabs = tabsOf(c).map(t => t[0])
  return tabs.includes(d.tab) ? d.tab : tabs[0]
}
export const titleOf = (c: Console | null): string => (c && c.name ? `DevAgent ${c.name}` : 'Watch')

// Today's and Decisions' scope: this DevAgent's tickets, plus what reaches every lane (flags 1, 2 and 4).
// In GitHub manual there is no DevAgent (spec §11): the scope is the watcher's own modules, with what reaches every lane.
export const inScope = (k: ConsCard, c: Console): boolean => (c.mode === 'manual' ? k.mine : k.thisDevAgent) || k.allLanes
export const hoursOf = (c: Console, d: Desk): number => (d.hours > 0 ? d.hours : c.hours)

// Today: the scope in the file's rank, cut after the last card whose sizes, added up, fit the hours; then five more, dimmed.
export function today(c: Console, d: Desk): { fit: ConsCard[]; dim: ConsCard[] } {
  const all = c.cards.filter(k => inScope(k, c))
  const h = hoursOf(c, d)
  let used = 0
  let n = 0
  for (const k of all) {
    used += HOURS[k.size] ?? HOURS.read
    if (used > h) break
    n++
  }
  return { fit: all.slice(0, n), dim: all.slice(n, n + 5) }
}

// Decisions: a saved filter, the field filters and the search, together.
export function filtered(c: Console, d: Desk): ConsCard[] {
  const q = d.search.trim().toLowerCase()
  return c.cards.filter(k => {
    if (d.preset !== 'all' && !inScope(k, c)) return false
    if (d.preset === 'unchecked' && k.checkedState !== 'none') return false
    if (d.preset === 'doubt' && k.checkedState !== 'doubt') return false
    if (d.preset === 'new' && !k.isNew) return false
    if (d.family && k.family !== d.family) return false
    if (d.flag && !k.flags.some(f => f.n === d.flag)) return false
    if (d.module && k.module !== d.module) return false
    if (d.size && k.size !== d.size) return false
    if (q) {
      const said = [k.id, k.what, k.who, k.module, FAMILY[k.family] ?? '', k.size, k.checked, ...k.flags.map(f => `${f.n} ${f.words}`)].join('\n').toLowerCase()
      if (!said.includes(q)) return false
    }
    return true
  })
}
export const modulesOf = (c: Console): string[] => Array.from(new Set(c.cards.map(k => k.module).filter(Boolean)))
export function pageOf(c: Console, d: Desk): { rows: ConsCard[]; shown: number; page: number; pages: number } {
  const all = filtered(c, d)
  const pages = Math.max(1, Math.ceil(all.length / PAGE))
  const page = Math.max(0, Math.min(d.page, pages - 1))
  return { rows: all.slice(page * PAGE, (page + 1) * PAGE), shown: all.length, page, pages }
}

// A note's words on one line, as a line of the chat carries them.
const oneLine = (s: string): string => s.replace(/\s*\n\s*/g, ' ').trim()
// The lines a press that acts sends (lane C's skills act on them); an empty note leaves the line's tail out.
export const checkLine = (how: 'fine' | 'doubt', ids: string[], note: string): string => `watch ${how} ${ids.join(' ')}${oneLine(note) ? ` — ${oneLine(note)}` : ''}`
export const askLine = (id: string, q: string): string => `watch ask ${id} — ${oneLine(q)}`
export const probeLine = (id: string): string => `watch probe ${id}`
export const decideLine = (id: string, words: string): string => `watch decide ${id} — ${oneLine(words)}`
export const draftLine = (id: string): string => `watch draft ${id}`
// a decision's words hold its what and its why
export const decidable = (words: string): boolean => /\S.*\|\s*why:\s*\S/.test(oneLine(words))

// The finding form as the panel shows it: the file's draft for this card, under what was typed or picked since.
export function fieldsFor(c: Console, d: Desk, k: ConsCard): ConsFields {
  const f = c.form && c.form.id === k.id ? c.form.fields : null
  const base: ConsFields = f ?? { kind: '', stage: c.board?.counts.stage || c.stage, hold: 'no', about: [k.id], saw: '', promise: '', breaksIf: '', proposal: '', evidence: '', where: k.commit, sameAs: 'none' }
  return { ...base, ...(d.edits[k.id] ?? {}) }
}
export const formLines = (how: 'check' | 'open-issue', id: string, f: ConsFields): string =>
  [`watch ${how} ${id}`, ...FIELDS.map(([k, name]) => `${name}: ${k === 'about' ? f.about.join(', ') : oneLine(String(f[k]))}`)].join('\n')
// a field's mark from the file's last check, by its name in the file or in the form
export function markOf(c: Console, id: string, field: keyof ConsFields): { ok: boolean; why: string } | null {
  if (!c.form || c.form.id !== id) return null
  const name = FIELDS.find(x => x[0] === field)?.[1] ?? field
  return c.form.marks[field] ?? c.form.marks[name] ?? null
}
// Open the issue: only once the file's last check of these very fields passed every one
export function openable(c: Console, d: Desk, k: ConsCard): { ok: boolean; why: string } {
  const f = c.form && c.form.id === k.id ? c.form : null
  if (!f || f.state !== 'checked') return { ok: false, why: 'check it first' }
  if (JSON.stringify(fieldsFor(c, d, k)) !== JSON.stringify(f.fields)) return { ok: false, why: 'check it again' }
  const bad = Math.max(f.toFix, Object.values(f.marks).filter(m => !m.ok).length)
  return bad ? { ok: false, why: `${bad} field${bad === 1 ? '' : 's'} to fix` } : { ok: true, why: '' }
}

// The finding's evidence: a probe as the form carries it, and as the pick says it
export const probeValue = (p: ConsCard['probes'][number]): string => `${p.link} ${p.observed}`.trim()
export const probeWords = (p: ConsCard['probes'][number]): string => `probe on ${p.on || 'a log'}, attempt ${p.attempt}: ${p.observed}`
// the probe after the one the form holds, the first when it holds none of them
export function nextProbe(k: ConsCard, evidence: string): string {
  if (!k.probes.length) return evidence
  const at = k.probes.findIndex(p => probeValue(p) === evidence)
  return probeValue(k.probes[(at + 1) % k.probes.length])
}
// The pull request a card's decisions are posted on, from its when, else its own id
export function prOf(k: ConsCard): string {
  const m = /PR #(\d+)/.exec(k.when) ?? /^pr#(\d+)/.exec(k.id)
  return m ? m[1] : ''
}
// a line Decide sent stands until the file carries a decision of those words
export const carried = (k: ConsCard, sent: string): boolean => k.decisions.some(x => sent === decideLine(k.id, x.text))

// EW-8 DR-2: who decides, from the four picks: the first yes, or with four noes the dev side
export function routeOf(picks: Yes[]): { line: string; decide: boolean } {
  const yes = picks.findIndex(p => p === 'yes')
  if (yes >= 0) return { line: `${ROUTE[yes]} With "no" four times, this form offers Decide instead.`, decide: false }
  if ([0, 1, 2, 3].every(i => picks[i] === 'no')) return { line: 'None of the four: a technical matter on your own DevAgent’s open ticket is yours to decide (T5).', decide: true }
  return { line: 'Answer the four in order; the first yes decides. Unsure counts as yes.', decide: false }
}

// Times as the design says them: as of 28 Nov, 06:10 UTC; saved 06:02 the same day, else with its day.
const MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']
const two = (n: number) => String(n).padStart(2, '0')
export function asOf(iso: string): string {
  const t = new Date(iso)
  return Number.isNaN(t.getTime()) ? iso : `${t.getUTCDate()} ${MONTHS[t.getUTCMonth()]}, ${two(t.getUTCHours())}:${two(t.getUTCMinutes())} UTC`
}
export function savedAt(iso: string, written: string): string {
  const t = new Date(iso), w = new Date(written)
  if (Number.isNaN(t.getTime())) return iso
  const hm = `${two(t.getUTCHours())}:${two(t.getUTCMinutes())}`
  return !Number.isNaN(w.getTime()) && t.toISOString().slice(0, 10) === w.toISOString().slice(0, 10) ? hm : `${t.getUTCDate()} ${MONTHS[t.getUTCMonth()]} ${hm}`
}
export function notesChip(c: Console): { words: string; warm: boolean } {
  const saved = c.notes.saved ? `saved ${savedAt(c.notes.saved, c.written)}` : 'not saved yet'
  if (c.notes.behind) return { words: `notes on GitHub: ${saved} · not saved since${c.notes.why ? `: ${c.notes.why}` : ''}`, warm: true }
  return { words: `notes on GitHub: ${saved}${c.notes.saved ? ' ✓' : ''}`, warm: false }
}
// lanes said as the design says them: "notify and jobs"; "a, b and c"
export const andList = (xs: string[]): string => (xs.length < 2 ? xs.join('') : `${xs.slice(0, -1).join(', ')} and ${xs[xs.length - 1]}`)

// Entries grouped by day, in the file's order (newest first).
export function byDay(xs: ConsEntry[]): { day: string; items: ConsEntry[] }[] {
  const out: { day: string; items: ConsEntry[] }[] = []
  for (const x of xs) {
    const last = out[out.length - 1]
    if (last && last.day === x.day) last.items.push(x)
    else out.push({ day: x.day, items: [x] })
  }
  return out
}

// The DevAgent's ticket cards: the open ones first, then the newest merged, at most eight.
export function ticketCards(c: Console, most = 8): ConsTicket[] {
  const open = c.tickets.filter(t => t.state !== 'merged'), merged = c.tickets.filter(t => t.state === 'merged')
  return [...open, ...merged].slice(0, most)
}

// BL-B5: ViD's console, the file checks/next-page.sh console writes (.vid/face/console.json): the DevAgent console's own file, format 1,
// with kind vid and ViD's records beside it (its title, why the board is null, the findings page, the re-plans, each stage's summary
// from its newest candidate, the completion report with its outcome); a DevAgent's file has none of them, read as null
const pageOf_ = (x: any): VidPage | null => (x && typeof x === 'object' && !Array.isArray(x) ? { md: str(x.md), path: str(x.path) } : null)
function vidOf(x: any): VidParts | null {
  if (x.kind !== 'vid') return null
  const co = x.completion && typeof x.completion === 'object' ? x.completion : null
  return {
    title: str(x.title), repo: str(x.repo), boardWhy: str(x.boardWhy), findings: pageOf_(x.findings),
    replans: arr(x.replans).map(r => ({ at: str(r?.at), what: str(r?.what), why: str(r?.why) })),
    stages: arr(x.stages).map(g => ({ n: num(g?.n), name: str(g?.name), candidate: num(g?.candidate), md: str(g?.md), path: str(g?.path) })),
    messages: messages(x.messages),
    pace: paceOf(x.pace),
    completion: co ? { md: str(co.md), outcome: str(co.outcome) || 'unknown', path: str(co.path) } : null,
    ...(Array.isArray(x.where) ? { where: x.where.map(str) } : {}),
    // each registered DevAgent's view from GitHub, read by the same reader as a DevAgent's file; one of kind vid, or unreadable, is none;
    // BL2-1 D3.5: when DevAgent last posted it and when ViD read it
    devagents: arr(x.devagents).map(g => {
      const p = g && typeof g === 'object' && g.file && typeof g.file === 'object' && !Array.isArray(g.file) ? parseConsole(JSON.stringify(g.file)) : null
      const file = p && p.value && !p.value.vid ? p.value : null
      return { name: str(g?.name), file, why: str(g?.why) || (p && !file ? p.problem || 'its console file is not a DevAgent’s' : ''), posted: str(g?.posted), read: str(g?.read) }
    }).filter(g => g.name),
  }
}
// LIVE-PANELS §4: a record's path as the panel says it. The file writes it from the project's folder: the local copy's is said whole, the
// folder the panel reads it in before it; GitHub's copy has no folder here, so it is said to be where ViD runs. A path that is whole
// already (a file written before this release) is said as it stands
export function pathWords(path: string, folder?: string): string {
  if (!path || /^(\/|[A-Za-z]:[\\/])/.test(path)) return path
  return folder ? `${folder.replace(/\/+$/, '')}/${path}` : `${path} in the project's folder where ViD runs`
}
// LIVE-PANELS §8: the stages under way, building or closing, and how the panel names a stage: its number, or that it is not known
export const underWay = (xs: ConsStage[]): ConsStage[] => xs.filter(s => s.state === 'building' || s.state === 'closing')
export const stageNo = (s: ConsStage): string => (s.n === null ? 'not known' : String(s.n))
// BL2-1 D3.6: the line above a DevAgent's view in ViD's DevAgents tab: when DevAgent last posted it on GitHub and when ViD read it, each
// as the notes chip says a time (savedAt, against the console's own written)
export function postedLine(g: { name: string; posted: string; read: string }, written: string): string {
  if (!g.posted && !g.read) return `ViD has not looked yet at what is on GitHub for DevAgent ${g.name}`
  const read = g.read ? ` · read ${savedAt(g.read, written)}` : ''
  return g.posted ? `As DevAgent ${g.name} last posted it on GitHub, ${savedAt(g.posted, written)}${read}` : `DevAgent ${g.name} has posted nothing yet${read}`
}
// ViD's console starts at every decision, with no DevAgent's own filter
export const blankVidDesk = (): Desk => ({ ...blankDesk(), preset: 'all' })
export const vidTitle = (c: Console | null): string => `ViD · ${c && c.vid && c.vid.title ? c.vid.title : 'this project'}`

// V3.5: the Markdown the console draws, a small subset: headings # to ####, paragraphs, `- ` items nested by indent, `|` tables as rows
// of cells (the separator row skipped), **bold**, `code` and links [words](url) drawn as their words; any other line is plain text as
// it stands. A block a line of the record (a table row, an item, a heading, a line of text), each with the record's line it ends on,
// so a page cut at a block says how many lines are left. Blank lines make no block.
export type MdBlock = { kind: 'h' | 'p' | 'li' | 'th' | 'tr'; level: number; text: string; cells: string[]; last: number }
export type Span = { t: string; b: boolean; code: boolean }
const SEP = /^\s*\|?\s*:?-+:?\s*(\|\s*:?-+:?\s*)*\|?\s*$/
const cellsOf = (l: string): string[] => {
  let t = l.trim()
  if (t.startsWith('|')) t = t.slice(1)
  if (t.endsWith('|') && !t.endsWith('\\|')) t = t.slice(0, -1)
  return t.split(/(?<!\\)\|/).map(c => c.trim())
}
export function mdLines(md: string): string[] {
  const ls = md.split('\n')
  if (ls.length && ls[ls.length - 1] === '') ls.pop()
  return ls
}
export function mdBlocks(md: string): MdBlock[] {
  const ls = mdLines(md)
  const out: MdBlock[] = []
  for (let i = 0; i < ls.length; i++) {
    const l = ls[i].replace(/\r$/, '')
    if (!l.trim()) continue
    const h = /^(#{1,4}) +(.*)$/.exec(l)
    if (h) {
      out.push({ kind: 'h', level: h[1].length, text: h[2], cells: [], last: i })
      continue
    }
    const li = /^([ \t]*)- (.*)$/.exec(l)
    if (li) {
      out.push({ kind: 'li', level: Math.floor(li[1].replace(/\t/g, '  ').length / 2), text: li[2], cells: [], last: i })
      continue
    }
    if (l.trim().startsWith('|')) {
      if (SEP.test(l) && l.includes('-')) continue
      const head = i + 1 < ls.length && ls[i + 1].trim().startsWith('|') && SEP.test(ls[i + 1]) && ls[i + 1].includes('-')
      out.push({ kind: head ? 'th' : 'tr', level: 0, text: l, cells: cellsOf(l), last: i })
      continue
    }
    out.push({ kind: 'p', level: 0, text: l, cells: [], last: i })
  }
  return out
}
// the words of a line in their looks: **bold**, `code`, and a link's words alone
export function spans(s: string): Span[] {
  const out: Span[] = []
  const re = /\*\*([^*]+)\*\*|`([^`]+)`|\[([^\]]+)\]\(([^)\s]*)\)/g
  let at = 0
  for (let m = re.exec(s); m; m = re.exec(s)) {
    if (m.index > at) out.push({ t: s.slice(at, m.index), b: false, code: false })
    if (m[1] !== undefined) out.push({ t: m[1], b: true, code: false })
    else if (m[2] !== undefined) out.push({ t: m[2], b: false, code: true })
    else out.push({ t: m[3], b: false, code: false })
    at = m.index + m[0].length
  }
  if (at < s.length) out.push({ t: s.slice(at), b: false, code: false })
  return out
}
