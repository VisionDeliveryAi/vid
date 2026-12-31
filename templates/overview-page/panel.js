// Purpose: the rules of ViD's panel (hooks/face/), for Delivery's pages in ViD's app. Made by panel-make.mjs, never edited by hand.
// The checksums (sha256) of what it was made from, and of its own text below them:
// cae023ec8727410a6884c5ad3a6722ae4e082bc0552d6b986dface972d59d9d4  hooks/face/pace.ts
// 857d820a60f11bc35b54020ff8f51d6b98bbd7914fff67168afd4274cd7ff6ef  hooks/face/list.ts
// 5bf7e86d7cd49fe36e515d375301d03d9c95a57cdf7948e94083a01f5d845898  hooks/face/consolemodel.ts
// 535b59a74ea3d00a19c9d50f382fb41dfaf9cb68b1e920a3672e3789055fdd4c  hooks/face/listdraw.tsx
// 65cc87a485dd65b64c6025fea8ed6f2a45ae2e5f4f9dc6719587ac765735d4b2  hooks/face/pacedraw.tsx
// fe1e145cb6117fd808f6972fcf84e4b040e8389553af049af8b5acbd52ec0908  this file's own text
{
const MODS = {}, have = {}, load = n => have[n] ??= MODS[n]();
MODS.pace = () => {
// PACE-TAB (docs/specs/PACE-TAB-SPEC.md): the progress over time and the finish date, as sums of the field `pace` ViD posts (checks/lib/pace.awk),
// the day it is, the period the owner pressed and the GitHub mode. Nothing here asks the engine, reads a clock or keeps anything: pacedraw.tsx
// draws what comes out. A day is a whole number, the days since 1 January 1970, UTC, as every day of the history is.

const DAY = 86400000
const dayOf = (ms        )         => Math.floor(ms / DAY)
const whole = (x         )              => typeof x === 'number' && Number.isInteger(x) && x >= 0
const dateOf = (x         )         => {
  if (typeof x !== 'string' || !/^\d{4}-\d\d-\d\d$/.test(x)) return NaN
  const t = Date.parse(`${x}T00:00:00Z`)
  return Number.isNaN(t) ? NaN : dayOf(t)
}
const daysOf = (x         , size        )                   => {
  if (!Array.isArray(x) || !x.length) return null
  const out            = []
  for (const r of x) {
    if (!Array.isArray(r) || r.length < size || !r.slice(1, size).every(whole)) return null
    const d = dateOf(r[0])
    if (Number.isNaN(d) || (out.length && d <= out[out.length - 1] .d)) return null
    const at = (i        )         => (i < size ? r[i] : 0)
    out.push({ d, done: at(1), plan: at(2), got: at(3), out: at(4), add: at(5), gone: at(6), back: at(7) })
  }
  return out
}

// the field as ViD writes it; absent, or not understood: none, and the tab with it
function paceOf(x         )              {
  if (x === null || typeof x !== 'object') return null
  const o = x
  const days = daysOf(o.days, 8), from = dateOf(o.from)
  if (!days || Number.isNaN(from) || !whole(o.noDay) || !whole(o.toPlace) || !Array.isArray(o.releases)) return null
  const releases                = []
  for (const r of o.releases         ) {
    const ds = daysOf(r?.days, 4)
    if (!whole(r?.n) || !ds) return null
    releases.push({ n: r.n, days: ds })
  }
  return { from, noDay: o.noDay, toPlace: o.toPlace, old: o.old === 1, days, releases }
}

// §6: the periods a mode offers; a number kept that it does not offer is off
const PERIODS                             = { manual: [7, 14, 28], auto: [3, 7, 14] }
const periodOf = (mode          , kept         )                => (typeof kept === 'number' && PERIODS[mode].includes(kept) ? kept : null)

// the last day at or before d, as the history stood by its end
const at = (days           , d        )                 => {
  let r                 = null
  for (const x of days) if (x.d <= d) r = x
  return r
}
const sum = (days           , a        , b        , k                                         )         => days.reduce((n, x) => (x.d >= a && x.d <= b ? n + x[k] : n), 0)
// the first day a period can be used: it has gone by in whole since the first accepted test; none accepted yet, none
const usableFrom = (p      , period        )                => {
  const f = p.days.find(x => x.got > 0)
  return f ? f.d + period : null
}
const usable = (p      , d        , period        )          => {
  const f = usableFrom(p, period)
  return f !== null && d >= f
}

// §5: people work on weekdays, DevAgents every day
const works = (d        , mode          )          => mode === 'auto' || ((d + 4) % 7 !== 0 && (d + 4) % 7 !== 6)
const perPeriod = (mode          , period        )         => (mode === 'auto' ? period : (period / 7) * 5)
// the days of work `left` tests take at `got` a period, rounded up in whole numbers alone
const need = (left        , got        , mode          , period        )         => (left <= 0 ? 0 : Math.ceil((left * perPeriod(mode, period)) / got))
// the m-th working day counted from d, d the first; nothing to do is done the day before
const end = (d        , m        , mode          )         => {
  let x = d - 1
  for (let i = m; i > 0; ) if (works(++x, mode)) i--
  return x
}
const FARTHEST = 365
// more days of work than a year holds is past the limit, and is not walked to
const dated = (d        , left        , got        , mode          , period        )                => {
  const m = need(left, got, mode, period)
  if (m > FARTHEST + 1) return null
  const x = end(d, m, mode)
  return x - d > FARTHEST ? null : x
}

// the last day a test was accepted, on record or recorded as accepted outside ViD. A release's days do not name the second: there it is a day
// that ends with more accepted and on which the whole has some recorded outside (more accepted with none is an accepted test back in the plan)
const lastOn = (days           , all            = [])                =>
  days.reduce               ((r, x, i) => (x.got + x.out > 0 || (i > 0 && x.done > days[i - 1] .done && all.some(y => y.d === x.d && y.out > 0)) ? x.d : r), null)

// The finish as it is on day t: its date, the tests left and the pace. What was accepted on t itself is in neither the pace nor the tests left; a
// change of the plan on t is (§5)
const finish = (p      , t        , period        , mode          )                                                                                                  => {
  const c = at(p.days, t)
  if (c && c.plan > 0 && c.done >= c.plan) return { kind: 'done', last: lastOn(p.days) }
  if (!c || !usable(p, t, period)) return { kind: 'young', from: usableFrom(p, period) }
  const got = sum(p.days, t - period, t - 1, 'got')
  if (!got) return { kind: 'still' }
  const left = c.plan - c.done + sum(p.days, t, t, 'got'), date = dated(t, left, got, mode, period)
  return date === null ? { kind: 'far' } : { kind: 'date', date, left, got }
}

function forecast(p      , t        , period        , mode          )           {
  const f = finish(p, t, period, mode)
  if (f.kind !== 'date') return f
  // the releases one after another, in their order, each with all that is left before it, at the whole's pace
  const releases                                = []
  let left = 0
  for (const r of p.releases) {
    const x = at(r.days, t)
    if (!x) continue
    left += x.plan - x.done + sum(r.days, t, t, 'got')
    if (x.done < x.plan) releases.push({ n: r.n, date: end(t, need(left, f.got, mode, period), mode) })
  }
  return { ...f, work: need(f.left, f.got, mode, period), split: splitOf(p, t, period, mode, f), releases }
}

// §4: the date a week ago is the one the tab gave that day. From it to the date now as if no test had been added, taken out, opened again or
// recorded as accepted outside since is the pace's part, and from there to the date now the tests'. None while that day had no date
function splitOf(p      , t        , period        , mode          , f                                             )               {
  const b = t - 7, w = finish(p, b, period, mode)
  if (w.kind !== 'date') return null
  const plain = end(t, need(w.left - sum(p.days, b, t - 1, 'got'), f.got, mode, period), mode)
  const n = (k                                 ) => sum(p.days, b + 1, t, k)
  return { then: w.date, moved: f.date - w.date, tests: f.date - plain, pace: plain - w.date, names: { add: n('add'), gone: n('gone'), back: n('back'), out: n('out') } }
}

// ---- the words ----

const MONTHS = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December']
const SHORT = ['Jan', 'Feb', 'March', 'April', 'May', 'June', 'July', 'Aug', 'Sept', 'Oct', 'Nov', 'Dec']
const parts = (d        ) => new Date(d * DAY)
// `29 March 2027`; `15 Feb`, with its year where it is most of a year from t
const longDay = (d        )         => `${parts(d).getUTCDate()} ${MONTHS[parts(d).getUTCMonth()]} ${parts(d).getUTCFullYear()}`
const shortDay = (d        , t        )         => `${parts(d).getUTCDate()} ${SHORT[parts(d).getUTCMonth()]}${Math.abs(d - t) > 300 ? ` ${parts(d).getUTCFullYear()}` : ''}`
const count = (n        , one        , more = `${one}s`)         => `${n} ${n === 1 ? one : more}`
const periodWords = (period        )         => (period % 7 ? count(period, 'day') : count(period / 7, 'week'))
const listed = (xs          )         => (xs.length < 2 ? xs.join('') : `${xs.slice(0, -1).join(', ')} and ${xs[xs.length - 1]}`)
const tenth = (x        )         => String(Math.round(x * 10) / 10)

// the tests' part, named by what happened and by all of it, with its number where it is one thing alone
function testsWords(n                )         {
  const did = ([[n.add, 'added'], [n.gone, 'taken out'], [n.back, 'opened again'], [n.out, 'recorded as accepted outside ViD']]                      ).filter(x => x[0] > 0)
  return did.length === 1 ? (did[0] [0] === 1 ? `the test ${did[0] [1]}` : `the ${did[0] [0]} tests ${did[0] [1]}`) : `the tests ${listed(did.map(x => x[1]))}`
}

// the finish date's lines, the period's presses apart: the first is the date or why there is none; each with a name, for the panel. `day` is how t
// is said, for the sum is without it (§5)
function finishLines(f          , p      , t        , period        , mode          , day = 'today')                     {
  const span = `the ${periodWords(period).replace(/^1 /, '')} before ${day}`
  if (f.kind === 'done') return []
  if (f.kind === 'young') return [['none', f.from === null ? 'No test is accepted yet, so there is no date.' : `This period can be used from ${shortDay(f.from, t)}, so there is no date yet.`]]
  if (f.kind === 'still') return [['none', `No test was accepted in ${span}, so there is no date.`]]
  if (f.kind === 'far') return [['none', 'At this pace the last test is more than a year away: no date is given.']]
  const a = mode === 'manual' ? 'a working day' : 'a day', unit = mode === 'manual' ? 'working day' : 'day'
  const out                     = [
    ['date', `About ${longDay(f.date)}, if the pace holds`],
    ['sum', `${count(f.got, 'test')} accepted in ${span}, ${tenth(f.got / perPeriod(mode, period))} ${a}; ${f.left} left${sum(p.days, t, t, 'got') ? ` when ${day} began` : ''}: ${count(f.work, unit)}.`],
  ]
  const s = f.split
  if (!s) return out
  const way = (n        ) => `${count(Math.abs(n), 'day')} ${n < 0 ? 'sooner' : 'later'}`
  // a part that went the way the whole did needs no word for it
  const part = (n        ) => (s.moved !== 0 && Math.sign(n) === Math.sign(s.moved) ? count(Math.abs(n), 'day') : way(n))
  out.push(['moved', `A week ${day === 'today' ? 'ago' : 'earlier'} it was ${s.moved ? `${shortDay(s.then, t)}. It is ${way(s.moved)}` : 'the same date'}${s.tests || s.pace ? ':' : '.'}`])
  if (s.tests) out.push(['tests', `  ${part(s.tests)} for ${testsWords(s.names)}`])
  if (s.pace) out.push(['pace', `  ${part(s.pace)} for the pace`])
  return out
}
return {DAY, dayOf, paceOf, PERIODS, periodOf, at, sum, usableFrom, perPeriod, FARTHEST, lastOn, forecast, longDay, shortDay, periodWords, testsWords, finishLines};
};
MODS.list = () => {
// FB-5 A1: the owner's list in the panel, its pure part: it reads .vid/face/list.json and words what is drawn and what a press
// says. No engine call here: register.tsx reads and sends, listdraw.tsx draws.

const { paceOf } = load('pace')

const LIST_FORMAT = 1

function blankList()            {
  return { sent: {}, asked: {}, picks: {}, refused: {}, open: '', shut: false, shown: {} }
}

const str = (v         )         => (typeof v === 'string' ? v : typeof v === 'number' ? String(v) : '')
const num = (v         )         => (typeof v === 'number' && Number.isFinite(v) ? v : 0)
const arr = (v         )            => (Array.isArray(v) ? v : [])
const strs = (v         )           => arr(v).map(str).filter(t => t !== '')
const obj = (v         )                          => (v !== null && typeof v === 'object' && !Array.isArray(v) ? (v                           ) : {})
const rows =    (v         , fn                                   )      => arr(v).map(x => fn(obj(x)))

const card = (c                         )           => ({
  id: str(c.id),
  name: str(c.name),
  flag: str(c.flag),
  state: str(c.state),
  ticket: num(c.ticket),
  url: str(c.url),
  done: num(c.done),
  pieces: num(c.pieces),
  who: str(c.who),
  ready: num(c.ready),
  drafts: num(c.drafts),
  pulls: rows(c.pulls, p => ({ n: num(p.n), url: str(p.url), draft: p.draft === true })),
  sent: str(c.sent),
  days: num(c.days),
  buildsOn: strs(c.buildsOn),
  holdsUp: num(c.holdsUp),
  tests: num(c.tests),
  testIds: strs(c.testIds),
  notes: strs(c.notes),
})

// The messages of ViD's, or null: no such key, or none sent; the list's and ViD's console's alike
const messages = (v         )                      => {
  const o = obj(v)
  const all = rows(o.all, x => ({ k: num(x.k), n: num(x.n), kind: str(x.kind), to: str(x.to), say: str(x.say), state: str(x.state), open: x.open === true, sent: str(x.sent), taken: str(x.taken), done: str(x.done), asked: str(x.asked), over: str(x.over), url: str(x.url) }))
  return all.length ? { manual: o.manual === true, all } : null
}

function parseList(text        )               {
  let raw
  try {
    raw = JSON.parse(text)
  } catch {
    return { value: null, problem: 'Your list could not be read: it is not whole JSON.' }
  }
  const o = obj(raw)
  if (typeof o.format !== 'number') return { value: null, problem: 'Your list is not in a form this panel reads.' }
  if (o.format > LIST_FORMAT) return { value: null, problem: 'Your list was written by a newer ViD than this panel can read.' }
  const rest = obj(o.rest), plan = obj(o.plan), hold = obj(plan.hold)
  const ask = (a                         )          => ({ ask: str(a.ask), about: str(a.about), choose: num(a.choose), why: str(a.why), choices: strs(a.choices), message: str(a.message) })
  return {
    problem: '',
    value: {
      format: o.format,
      written: str(o.written),
      messages: messages(o.messages),
      pace: paceOf(o.pace),
      title: str(o.title),
      state: str(o.state),
      sortedAt: str(o.sortedAt),
      unsorted: num(o.unsorted),
      todo: rows(o.todo, t => ({ n: str(t.n), ids: strs(t.ids), title: str(t.title), do: str(t.do), isNew: t.isNew === true, new: str(t.new), what: str(t.what), asks: rows(t.asks, ask), then: str(t.then), details: str(t.details) })),
      waiting: rows(o.waiting, w => ({ who: str(w.who), what: str(w.what), since: str(w.since), details: str(w.details) })),
      changed: strs(o.changed),
      asks: rows(o.asks, a => ({ what: str(a.what), command: str(a.command) })),
      pieceAsks: strs(o.pieceAsks),
      rest: {
        vid: strs(rest.vid),
        later: rows(rest.later, l => ({ when: str(l.when), what: str(l.what) })),
        team: strs(rest.team),
        suggested: strs(rest.suggested),
        leftOut: strs(rest.leftOut),
        holds: rows(rest.holds, h => ({ id: str(h.id), words: str(h.words), where: str(h.where) })),
        counts: rows(rest.counts, c => ({ n: num(c.n), words: str(c.words) })),
      },
      plan: {
        releases: rows(plan.releases, r => ({
          n: num(r.n),
          name: str(r.name),
          accepted: num(r.accepted),
          steps: rows(r.steps, s => ({ id: str(s.id), name: str(s.name), state: str(s.state), fill: num(s.fill), flag: str(s.flag) })),
          say: str(r.say),
          stuck: str(r.stuck),
          words: str(r.words),
        })),
        hold: {
          open: num(hold.open),
          others: num(hold.others),
          built: num(hold.built),
          rows: rows(hold.rows, h => ({ flag: str(h.flag), id: str(h.id), name: str(h.name), who: str(h.who), done: num(h.done), pieces: num(h.pieces), state: str(h.state), days: num(h.days), by: num(h.by) })),
        },
      },
      teams: rows(o.teams, t => ({
        name: str(t.name),
        kind: str(t.kind) === 'other' ? 'other' : 'team',
        area: str(t.area),
        words: str(t.words),
        releases: rows(t.releases, r => ({ n: num(r.n), name: str(r.name), words: str(r.words), tracks: rows(r.tracks, k => ({ name: str(k.name), cards: rows(k.cards, card) })) })),
      })),
    },
  }
}

// A line is the sort's: the same ids sorted again are a new line. Its number is never what names it.
const lineKey = (l      , t          )         => `${l.sortedAt}|${t.ids.join(',')}`
const keyPart = (t          )         => t.ids.join('-')
const ofSort = (l      , key        )          => key.startsWith(l.sortedAt + '|')

// What a press says, as the owner's words.
function sayLine(t          , answers          )         {
  return `${t.n} · ${t.title}: ${answers.join('; ')} (${t.ids.join(', ')})`
}

// A question's choices as drawn: ViD's own first; a message with none is answered as sent.
function choicesOf(a         )                                                {
  const all = (a.choices.length ? a.choices : ['Sent']).map((words, i) => ({ n: i + 1, words, pick: a.choices.length > 0 && a.choose === i + 1 }))
  return [...all.filter(c => c.pick), ...all.filter(c => !c.pick)]
}

// A press on a choice: the answers to send once every question of the line has one, else none yet.
function answersOf(t          , picks                        )                  {
  const out = t.asks.map((_, i) => picks[String(i)] ?? '')
  return out.length && out.every(x => x !== '') ? out : null
}

// The line drawn open: the one the owner opened, else the first not sent; none once they closed it.
function openKey(l      , m           )         {
  const left = l.todo.filter(t => !m.sent[lineKey(l, t)]).map(t => lineKey(l, t))
  if (m.open && left.includes(m.open)) return m.open
  return m.shut ? '' : (left[0] ?? '')
}

// The receipts the store holds of this sort, with those this panel is sending now.
function receipts(l      , stored                      , mine                      )                       {
  const out                       = {}
  for (const [k, s] of Object.entries(stored)) if (ofSort(l, k)) out[k] = s
  for (const [k, s] of Object.entries(mine)) if (ofSort(l, k) && s.how === 'sending') out[k] = s
  return out
}

const many = (n        , one        , more = one + 's')         => `${n} ${n === 1 ? one : more}`

const MONTHS = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December']
// '2026-11-20T15:03:00Z' as '20 November, 15:03 UTC'; '2026-11-17' as '17 Nov'; anything else as it stands
function dayTime(t        )         {
  const m = /^\d{4}-(\d\d)-(\d\d)T(\d\d:\d\d)/.exec(t)
  return m ? `${Number(m[2])} ${MONTHS[Number(m[1]) - 1] ?? ''}, ${m[3]} UTC` : t
}
function day(t        )         {
  const m = /^\d{4}-(\d\d)-(\d\d)/.exec(t)
  return m ? `${Number(m[2])} ${(MONTHS[Number(m[1]) - 1] ?? '').slice(0, 3)}` : t
}
const ago = (n        )         => (n < 1 ? 'today' : `${many(n, 'day')} ago`)

// The states in the order of the legend; what each is called there, on a card, and on a box.
const STATES                                                                 = [
  { state: 'accepted', legend: 'accepted', card: 'Accepted', box: 'accepted' },
  { state: 'building', legend: 'being built, filled by the pieces done', card: 'Being built', box: 'being built' },
  { state: 'taken', legend: 'taken, no pieces yet', card: 'Taken', box: 'taken' },
  { state: 'nobody', legend: 'sent to the team, nobody has it', card: 'Nobody has it', box: 'sent, nobody has it' },
  { state: 'unsent', legend: 'not sent yet', card: 'Not sent yet', box: 'not sent yet' },
]
const cardState = (s        )         => STATES.find(x => x.state === s)?.card ?? s
function boxAlt(s          )         {
  const w = STATES.find(x => x.state === s.state)?.box ?? s.state
  return `${s.name || s.id}: ${w}${s.state === 'building' ? `, ${s.fill}% of its pieces done` : ''}`
}

function holdLine(h                                                                   )         {
  const n = h.rows.length
  const these = n === 1 ? 'This 1 waits on nothing' : `These ${n} wait on nothing`
  const rest = h.others ? `; ${h.built} of the other ${h.others} ${h.built === 1 ? 'builds' : 'build'} on ${n === 1 ? 'it' : 'them'}, directly or through other steps` : ''
  return `${many(h.open, 'step is', 'steps are')} not accepted. ${these}${rest}.`
}
// Who has a step that holds others up, and where it stands; stuck where nobody has it.
function holdRow(h          )                                   {
  if (h.state === 'nobody') return { words: '', stuck: `Nobody has it, ${many(h.days, 'day')}.` }
  if (h.state === 'unsent') return { words: 'Not sent to the team yet', stuck: '' }
  const who = h.who || 'No name on it'
  return { words: h.pieces ? `${who}; ${h.done} of ${h.pieces} pieces done` : `${who}; no pieces yet`, stuck: '' }
}

// The Messages section (the DevAgent communication design §3.8): the open ones, oldest first, and those finished in the past day, newest
// first. MSG_PAGE, All messages' part on show
const MSG_PAGE = 25
const ms = (t        )         => Date.parse(t) || 0
function messageParts(all               , now        )                                               {
  return { open: all.filter(x => x.open).sort((a, b) => a.k - b.k), past: all.filter(x => !x.open && now - ms(x.over) < 86400000).sort((a, b) => ms(b.over) - ms(a.over) || b.k - a.k) }
}
// how long since, as checks/tell.sh says it
function span(t        , now        )         {
  const s = Math.max(0, Math.floor((now - ms(t)) / 1000))
  return s < 5400 ? `${Math.floor(s / 60)} min` : s < 172800 ? `${Math.round(s / 3600)} hours` : `${Math.round(s / 86400)} days`
}
// how many of the open ones, and of the past day's, are drawn at most before All messages
const MSG_MOST = 20
// what of those the time alone changes, as drawn: which are still of the past day, and each one's age
const messageAges = (all               , now        )           => {
  const p = messageParts(all, now)
  return [String(p.past.length), ...p.open.slice(0, MSG_MOST).map(x => span(x.sent, now)), ...p.past.slice(0, MSG_MOST).map(x => `${x.k} ${span(x.over, now)}`)]
}
const messageTimes = (x             )         =>
  [x.state, `sent ${dayTime(x.sent)}`, x.taken ? `taken ${dayTime(x.taken)}` : '', x.asked ? `asked ${dayTime(x.asked)}` : '', x.done ? `done ${dayTime(x.done)}` : ''].filter(Boolean).join(' · ')

const since = (t        )         => (!t ? '' : /^since\b/i.test(t) ? t : `since ${t}`)
// the web addresses in a line's numbers and links
const links = (t        )           => [...new Set((t.match(/https?:\/\/[^\s)>\]"”]+/g) ?? []).map(x => x.replace(/[.,;:]+$/, '')))]
return {LIST_FORMAT, blankList, messages, parseList, lineKey, keyPart, ofSort, sayLine, choicesOf, answersOf, openKey, receipts, many, dayTime, day, ago, STATES, cardState, boxAlt, holdLine, holdRow, MSG_PAGE, messageParts, span, MSG_MOST, messageAges, messageTimes, since, links};
};
MODS.consolemodel = () => {
const { messages } = load('list')
const { paceOf } = load('pace')

// EW-6: the DevAgent console's model. It reads the file checks/watch.sh writes (.vid-watch/console.json, format 1), every
// field set so nothing undefined is drawn; it keeps the ranking the file gives (the cards come in rank order) and computes
// only what the panel's own presses change: the filters, the search, Today's cut by the hours, the page of 25, the ticks and
// the finding form's state. It writes nothing and sends nothing: register.tsx sends the lines this file words.

const FAMILY                         = { P: 'product', B: 'build', T: 'test', A: 'acceptance', O: 'owner’s' }
const FAMILIES = ['P', 'B', 'T', 'A', 'O']
const SIZES = ['read', 'probe', 'real']
// EW-1: the cheapest check's size in hours, for Today's cut
const HOURS                         = { read: 0.5, probe: 2, real: 4 }
const PRESETS                     = [['mine', 'This DevAgent'], ['unchecked', 'Not checked'], ['doubt', 'Doubts open'], ['new', 'New since I last checked'], ['all', 'All lanes']]
const FLAG_WORDS                         = { 1: 'stand-in', 2: 'accepted short', 3: 'defaulted', 4: 'repeats', 5: 'wide', 6: 'no reason', 7: 'moved', 8: 'struggled', 9: 'too small', 10: 'costly to undo', 11: 'unrecorded' }
const KINDS = ['defect', 'gap', 'rule', 'decision', 'question', 'evidence']
const PAGE = 25
// EW-3: the finding's fields in the form's order, as the lines carry them, with the file's names
const FIELDS                               = [['kind', 'kind'], ['stage', 'stage'], ['about', 'about'], ['promise', 'promise'], ['breaksIf', 'breaks-if'], ['saw', 'saw'], ['where', 'where'], ['evidence', 'evidence'], ['proposal', 'proposal'], ['sameAs', 'same-as'], ['hold', 'hold']]
// EW-8 DR-2: the four tests, in order; the first yes decides the route
const TESTS = [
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

const str = (x         )         => (typeof x === 'string' ? x : typeof x === 'number' ? String(x) : '')
const num = (x         )         => (typeof x === 'number' && Number.isFinite(x) ? x : 0)
const bool = (x         )          => x === true
const arr = (x         )        => (Array.isArray(x) ? x : [])
const strs = (x         )           => arr(x).map(str)
const obj = (x         )                      => (x && typeof x === 'object' && !Array.isArray(x) ? (x                       ) : {})
const entry = (x     )            => ({ day: str(x?.day), time: str(x?.time), text: str(x?.text) })
const numOrNull = (x         )                => (typeof x === 'number' && Number.isFinite(x) ? x : null)

const ticketOf = (x     )             => ({
  step: str(x?.step), ticket: num(x?.ticket), pr: numOrNull(x?.pr), title: str(x?.title), state: str(x?.state), facts: str(x?.facts),
  rungs: arr(x?.rungs).map(r => ({ name: str(r?.name), done: bool(r?.done), now: bool(r?.now), note: str(r?.note) })),
})

const cardOf = (x     )           => {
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
const groupOf = (st        ) => (st === 'closed' || st === 'merged' ? 'done' : st === 'building' || st === 'asking' ? 'ongoing' : 'not started')
// LIVE-PANELS §8: a stage whose name is no number has n null, never 0
const stageOf = (x     )            => ({
  n: numOrNull(x?.n), name: str(x?.name), state: str(x?.state), steps: num(x?.steps), rung: num(x?.rung), facts: strs(x?.facts),
  waves: arr(x?.waves).map(w => ({ wave: num(w?.wave), steps: arr(w?.steps).map(s => ({ id: str(s?.id), name: str(s?.name), ticket: numOrNull(s?.ticket), state: str(s?.state), after: str(s?.after), group: ['done', 'ongoing', 'not started'].includes(str(s?.group)) ? str(s?.group) : groupOf(str(s?.state)), devagent: str(s?.devagent), waits: str(s?.waits) })) })),
})

const boardOf = (x     )                   => {
  if (!x || typeof x !== 'object') return null
  const c = obj(x.counts)
  return {
    title: str(x.title), run: str(x.run), asOf: str(x.asOf),
    counts: { stage: str(c.stage), stageOf: str(c.stageOf), stagesClosed: num(c.stagesClosed), stages: num(c.stages), stepsClosed: num(c.stepsClosed), steps: num(c.steps), tickets: num(c.tickets), ticketsOpen: num(c.ticketsOpen), merged: num(c.merged), rowsAccepted: num(c.rowsAccepted), waiting: num(c.waiting), waitingFirst: str(c.waitingFirst), devagents: strs(c.devagents) },
    now: strs(x.now), next: strs(x.next), waitingWords: strs(x.waitingWords), stages: arr(x.stages).map(stageOf),
    questions: arr(x.questions).map(q => ({ q: str(q?.q), asked: str(q?.asked), ruling: str(q?.ruling), open: bool(q?.open) })), done: arr(x.done).map(entry), doneMore: num(x.doneMore),
  }
}

const fieldsOf = (x     )             => ({
  kind: str(x?.kind), stage: str(x?.stage), hold: str(x?.hold) || 'no', about: strs(x?.about), saw: str(x?.saw), promise: str(x?.promise), breaksIf: str(x?.breaksIf),
  proposal: str(x?.proposal), evidence: str(x?.evidence), where: str(x?.where), sameAs: str(x?.sameAs) || 'none',
})

const formOf = (x     )                  => {
  if (!x || typeof x !== 'object' || !str(x.id)) return null
  const marks                    = {}
  for (const [k, v] of Object.entries(obj(x.marks))) marks[k] = { ok: bool(v?.ok), why: str(v?.why) }
  return { id: str(x.id), state: str(x.state) || 'new', toFix: num(x.toFix), fields: fieldsOf(x.fields), marks }
}

// The file whole, or the one line that says why it cannot be drawn.
function parseConsole(text        )                                             {
  let x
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
function trailPath(d      )         {
  const k = d.open && d.file ? d.file.cards.find(x => x.id === d.open) : undefined
  return k && /^cards-[A-Za-z0-9._:-]+$/.test(d.file .cardsDir) && /^[A-Za-z0-9_-][A-Za-z0-9._-]*$/.test(k.k) ? `${d.file .cardsDir}/${k.k}.json` : ''
}
function parseTrail(text        )                                                                    {
  const x = JSON.parse(text)
  return x && typeof x === 'object' && Array.isArray(x.trace) ? { trace: strs(x.trace), questions: arr(x.questions).map(q => ({ q: str(q?.q), a: str(q?.a) })) } : null
}
// the console with the opened card's trace and questions in it, or with why they are not
function withTrail(c         , d      )          {
  const key = trailPath(d)
  if (!key) return c
  const t = d.trail?.key === key ? d.trail : null
  const more = t?.ok ? { trace: t.trace, questions: t.questions } : { trailWhy: t ? 'its trail could not be read: type watch refresh' : 'its trail is being read' }
  return { ...c, cards: c.cards.map(k => (k.id === d.open ? { ...k, ...more } : k)) }
}

const blankDesk = ()       => ({
  file: null, problem: '', opened: '', tab: '', open: '', from: '', finding: false, preset: 'mine', family: '', flag: 0, module: '', size: '', search: '', page: 0,
  ticks: [], bulk: '', hours: 0, hoursOpen: false, hoursWrong: false, note: {}, decision: {}, who: {}, edits: {}, addOpen: false, said: {}, hint: '', parts: {},
})

const messagesTab = (open        )         => (open ? `Messages (${open} open)` : 'Messages')
// The tabs the console draws, in the design's order: no DevAgent tab in GitHub manual, Project only with the project right.
function tabsOf(c         )                     {
  const out                     = []
  // BL-B5: ViD's console: Decisions and Project, with no DevAgent and no Today (one DevAgent's own), and its records' tab
  // PACE-TAB: the whole project's progress over time beside its Project tab, once the file holds its history
  // the owner's order: Project, Decisions, Findings and summaries, then DevAgents, one tab holding every registered DevAgent; then ViD's
  // messages to the dev side, only once one was sent, how many are open in the tab's name
  if (c.vid) return [...(c.projectRight ? [['project', 'Project']                    , ...(c.vid.pace ? [['progress', 'Progress']                    ] : [])] : []), ['decisions', 'Decisions'], ['records', 'Findings and summaries'], ...(c.vid.devagents.length ? [['devagents', 'DevAgents']                    ] : []), ...(c.vid.messages ? [['messages', messagesTab(c.vid.messages.all.filter(x => x.open).length)]                    ] : [])]
  if (c.mode !== 'manual') out.push(['devagent', c.name ? `DevAgent ${c.name}` : 'DevAgent'])
  // LIVE-PANELS §6: no file of the reader's own yet: the posted view gives the DevAgent tab alone, and no right to another
  if (c.viewOnly) return out
  out.push(['today', 'Today'], ['decisions', 'Decisions'])
  if (c.projectRight) out.push(['project', 'Project'])
  return out
}
function tabOf(c         , d      )         {
  const tabs = tabsOf(c).map(t => t[0])
  return tabs.includes(d.tab) ? d.tab : tabs[0]
}
const titleOf = (c                )         => (c && c.name ? `DevAgent ${c.name}` : 'Watch')

// Today's and Decisions' scope: this DevAgent's tickets, plus what reaches every lane (flags 1, 2 and 4).
// In GitHub manual there is no DevAgent (spec §11): the scope is the watcher's own modules, with what reaches every lane.
const inScope = (k          , c         )          => (c.mode === 'manual' ? k.mine : k.thisDevAgent) || k.allLanes
const hoursOf = (c         , d      )         => (d.hours > 0 ? d.hours : c.hours)

// Today: the scope in the file's rank, cut after the last card whose sizes, added up, fit the hours; then five more, dimmed.
function today(c         , d      )                                       {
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
function filtered(c         , d      )             {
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
const modulesOf = (c         )           => Array.from(new Set(c.cards.map(k => k.module).filter(Boolean)))
function pageOf(c         , d      )                                                                   {
  const all = filtered(c, d)
  const pages = Math.max(1, Math.ceil(all.length / PAGE))
  const page = Math.max(0, Math.min(d.page, pages - 1))
  return { rows: all.slice(page * PAGE, (page + 1) * PAGE), shown: all.length, page, pages }
}

// A note's words on one line, as a line of the chat carries them.
const oneLine = (s        )         => s.replace(/\s*\n\s*/g, ' ').trim()
// The lines a press that acts sends (lane C's skills act on them); an empty note leaves the line's tail out.
const checkLine = (how                  , ids          , note        )         => `watch ${how} ${ids.join(' ')}${oneLine(note) ? ` — ${oneLine(note)}` : ''}`
const askLine = (id        , q        )         => `watch ask ${id} — ${oneLine(q)}`
const probeLine = (id        )         => `watch probe ${id}`
const decideLine = (id        , words        )         => `watch decide ${id} — ${oneLine(words)}`
const draftLine = (id        )         => `watch draft ${id}`
// a decision's words hold its what and its why
const decidable = (words        )          => /\S.*\|\s*why:\s*\S/.test(oneLine(words))

// The finding form as the panel shows it: the file's draft for this card, under what was typed or picked since.
function fieldsFor(c         , d      , k          )             {
  const f = c.form && c.form.id === k.id ? c.form.fields : null
  const base             = f ?? { kind: '', stage: c.board?.counts.stage || c.stage, hold: 'no', about: [k.id], saw: '', promise: '', breaksIf: '', proposal: '', evidence: '', where: k.commit, sameAs: 'none' }
  return { ...base, ...(d.edits[k.id] ?? {}) }
}
const formLines = (how                        , id        , f            )         =>
  [`watch ${how} ${id}`, ...FIELDS.map(([k, name]) => `${name}: ${k === 'about' ? f.about.join(', ') : oneLine(String(f[k]))}`)].join('\n')
// a field's mark from the file's last check, by its name in the file or in the form
function markOf(c         , id        , field                  )                                      {
  if (!c.form || c.form.id !== id) return null
  const name = FIELDS.find(x => x[0] === field)?.[1] ?? field
  return c.form.marks[field] ?? c.form.marks[name] ?? null
}
// Open the issue: only once the file's last check of these very fields passed every one
function openable(c         , d      , k          )                               {
  const f = c.form && c.form.id === k.id ? c.form : null
  if (!f || f.state !== 'checked') return { ok: false, why: 'check it first' }
  if (JSON.stringify(fieldsFor(c, d, k)) !== JSON.stringify(f.fields)) return { ok: false, why: 'check it again' }
  const bad = Math.max(f.toFix, Object.values(f.marks).filter(m => !m.ok).length)
  return bad ? { ok: false, why: `${bad} field${bad === 1 ? '' : 's'} to fix` } : { ok: true, why: '' }
}

// The finding's evidence: a probe as the form carries it, and as the pick says it
const probeValue = (p                            )         => `${p.link} ${p.observed}`.trim()
const probeWords = (p                            )         => `probe on ${p.on || 'a log'}, attempt ${p.attempt}: ${p.observed}`
// the probe after the one the form holds, the first when it holds none of them
function nextProbe(k          , evidence        )         {
  if (!k.probes.length) return evidence
  const at = k.probes.findIndex(p => probeValue(p) === evidence)
  return probeValue(k.probes[(at + 1) % k.probes.length])
}
// The pull request a card's decisions are posted on, from its when, else its own id
function prOf(k          )         {
  const m = /PR #(\d+)/.exec(k.when) ?? /^pr#(\d+)/.exec(k.id)
  return m ? m[1] : ''
}
// a line Decide sent stands until the file carries a decision of those words
const carried = (k          , sent        )          => k.decisions.some(x => sent === decideLine(k.id, x.text))

// EW-8 DR-2: who decides, from the four picks: the first yes, or with four noes the dev side
function routeOf(picks       )                                    {
  const yes = picks.findIndex(p => p === 'yes')
  if (yes >= 0) return { line: `${ROUTE[yes]} With "no" four times, this form offers Decide instead.`, decide: false }
  if ([0, 1, 2, 3].every(i => picks[i] === 'no')) return { line: 'None of the four: a technical matter on your own DevAgent’s open ticket is yours to decide (T5).', decide: true }
  return { line: 'Answer the four in order; the first yes decides. Unsure counts as yes.', decide: false }
}

// Times as the design says them: as of 28 Nov, 06:10 UTC; saved 06:02 the same day, else with its day.
const MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']
const two = (n        ) => String(n).padStart(2, '0')
function asOf(iso        )         {
  const t = new Date(iso)
  return Number.isNaN(t.getTime()) ? iso : `${t.getUTCDate()} ${MONTHS[t.getUTCMonth()]}, ${two(t.getUTCHours())}:${two(t.getUTCMinutes())} UTC`
}
function savedAt(iso        , written        )         {
  const t = new Date(iso), w = new Date(written)
  if (Number.isNaN(t.getTime())) return iso
  const hm = `${two(t.getUTCHours())}:${two(t.getUTCMinutes())}`
  return !Number.isNaN(w.getTime()) && t.toISOString().slice(0, 10) === w.toISOString().slice(0, 10) ? hm : `${t.getUTCDate()} ${MONTHS[t.getUTCMonth()]} ${hm}`
}
function notesChip(c         )                                   {
  const saved = c.notes.saved ? `saved ${savedAt(c.notes.saved, c.written)}` : 'not saved yet'
  if (c.notes.behind) return { words: `notes on GitHub: ${saved} · not saved since${c.notes.why ? `: ${c.notes.why}` : ''}`, warm: true }
  return { words: `notes on GitHub: ${saved}${c.notes.saved ? ' ✓' : ''}`, warm: false }
}
// lanes said as the design says them: "notify and jobs"; "a, b and c"
const andList = (xs          )         => (xs.length < 2 ? xs.join('') : `${xs.slice(0, -1).join(', ')} and ${xs[xs.length - 1]}`)

// Entries grouped by day, in the file's order (newest first).
function byDay(xs             )                                        {
  const out                                        = []
  for (const x of xs) {
    const last = out[out.length - 1]
    if (last && last.day === x.day) last.items.push(x)
    else out.push({ day: x.day, items: [x] })
  }
  return out
}

// The DevAgent's ticket cards: the open ones first, then the newest merged, at most eight.
function ticketCards(c         , most = 8)               {
  const open = c.tickets.filter(t => t.state !== 'merged'), merged = c.tickets.filter(t => t.state === 'merged')
  return [...open, ...merged].slice(0, most)
}

// BL-B5: ViD's console, the file checks/next-page.sh console writes (.vid/face/console.json): the DevAgent console's own file, format 1,
// with kind vid and ViD's records beside it (its title, why the board is null, the findings page, the re-plans, each stage's summary
// from its newest candidate, the completion report with its outcome); a DevAgent's file has none of them, read as null
const pageOf_ = (x     )                 => (x && typeof x === 'object' && !Array.isArray(x) ? { md: str(x.md), path: str(x.path) } : null)
function vidOf(x     )                  {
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
function pathWords(path        , folder         )         {
  if (!path || /^(\/|[A-Za-z]:[\\/])/.test(path)) return path
  return folder ? `${folder.replace(/\/+$/, '')}/${path}` : `${path} in the project's folder where ViD runs`
}
// LIVE-PANELS §8: the stages under way, building or closing, and how the panel names a stage: its number, or that it is not known
const underWay = (xs             )              => xs.filter(s => s.state === 'building' || s.state === 'closing')
const stageNo = (s           )         => (s.n === null ? 'not known' : String(s.n))
// BL2-1 D3.6: the line above a DevAgent's view in ViD's DevAgents tab: when DevAgent last posted it on GitHub and when ViD read it, each
// as the notes chip says a time (savedAt, against the console's own written)
function postedLine(g                                                , written        )         {
  if (!g.posted && !g.read) return `ViD has not looked yet at what is on GitHub for DevAgent ${g.name}`
  const read = g.read ? ` · read ${savedAt(g.read, written)}` : ''
  return g.posted ? `As DevAgent ${g.name} last posted it on GitHub, ${savedAt(g.posted, written)}${read}` : `DevAgent ${g.name} has posted nothing yet${read}`
}
// ViD's console starts at every decision, with no DevAgent's own filter
const blankVidDesk = ()       => ({ ...blankDesk(), preset: 'all' })
const vidTitle = (c                )         => `ViD · ${c && c.vid && c.vid.title ? c.vid.title : 'this project'}`

// V3.5: the Markdown the console draws, a small subset: headings # to ####, paragraphs, `- ` items nested by indent, `|` tables as rows
// of cells (the separator row skipped), **bold**, `code` and links [words](url) drawn as their words; any other line is plain text as
// it stands. A block a line of the record (a table row, an item, a heading, a line of text), each with the record's line it ends on,
// so a page cut at a block says how many lines are left. Blank lines make no block.

const SEP = /^\s*\|?\s*:?-+:?\s*(\|\s*:?-+:?\s*)*\|?\s*$/
const cellsOf = (l        )           => {
  let t = l.trim()
  if (t.startsWith('|')) t = t.slice(1)
  if (t.endsWith('|') && !t.endsWith('\\|')) t = t.slice(0, -1)
  return t.split('|').reduce((a, x) => (a.length && a[a.length - 1].endsWith('\\') ? a[a.length - 1] += '|' + x : a.push(x), a), []).map(c => c.trim())
}
function mdLines(md        )           {
  const ls = md.split('\n')
  if (ls.length && ls[ls.length - 1] === '') ls.pop()
  return ls
}
function mdBlocks(md        )            {
  const ls = mdLines(md)
  const out            = []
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
function spans(s        )         {
  const out         = []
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
return {FAMILY, FAMILIES, SIZES, HOURS, PRESETS, FLAG_WORDS, KINDS, PAGE, FIELDS, TESTS, parseConsole, trailPath, parseTrail, withTrail, blankDesk, tabsOf, tabOf, titleOf, inScope, hoursOf, today, filtered, modulesOf, pageOf, checkLine, askLine, probeLine, decideLine, draftLine, decidable, fieldsFor, formLines, markOf, openable, probeValue, probeWords, nextProbe, prOf, carried, routeOf, asOf, savedAt, notesChip, andList, byDay, ticketCards, pathWords, underWay, stageNo, postedLine, blankVidDesk, vidTitle, mdLines, mdBlocks, spans};
};
MODS.box = () => {
const { MSG_PAGE, STATES, ago, boxAlt, cardState, choicesOf, day, dayTime, holdLine, holdRow, keyPart, lineKey, links, many, messageParts, messageTimes, openKey, since, span } = load('list')

// FB-5 A1: the owner's list, drawn. The sections stand on par, all open, numbered; what is closed until pressed is My to do's lines
// but one, a line's numbers and links, what a wait holds, everything ViD holds and the counts, and a step's test ids. Words take
// the theme's named colours; lines and fills the either-theme ones, as the rest of the panel. No value in a drawing is named h: a
// tag is made by that name.

const LINE = '#8a887f33'
const FILL = '#8a887f12'
const TINT = { ask: '#3b82b01f', building: '#3b82b022', stuck: '#c08a3426', accepted: '#4f9c6c22' }
const INK = { accepted: '#4f9c6c', building: '#3b82b0', stuck: '#b5761f', none: '#8a887f' }
const FONT = 'font-family="-apple-system,system-ui,sans-serif"'

// register.tsx's own: the surface's elements, the two calls the list makes, the width, the time of the read (ms); PACE-TAB: kept, the days the
// finish date is taken over, as the panel's store holds them for the project, 0 for off

// A step's box: filled by its pieces done, its letter where it holds others up.
function boxSvg(s          , w = 26, h = 28)         {
  // the gap to the next box is in the picture
  const svg = (inner        ) => `<svg xmlns="http://www.w3.org/2000/svg" width="${w + 5}" height="${h + 5}" viewBox="0 0 ${w + 5} ${h + 5}">${inner}</svg>`
  const rect = (fill        , stroke        , more = '') => `<rect x="1" y="1" width="${w - 2}" height="${h - 2}" rx="4" fill="${fill}" stroke="${stroke}" stroke-width="1.5"${more}/>`
  const letter = (color        , more = '') =>
    s.flag ? `<text x="${w / 2}" y="${h / 2 + 4.2}" text-anchor="middle" ${FONT} font-size="12" font-weight="700" fill="${color}"${more}>${s.flag.replace(/[^A-Za-z0-9]/g, '')}</text>` : ''
  if (s.state === 'accepted') {
    const x = w / 2, y = h / 2
    return svg(rect(INK.accepted, INK.accepted) + `<path d="M${x - 5} ${y + 0.3} L${x - 1.5} ${y + 3.8} L${x + 5.2} ${y - 3.6}" fill="none" stroke="#ffffff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>`)
  }
  if (s.state === 'building') {
    const part = Math.max(14, Math.min(100, s.fill)), fh = Math.round(((h - 2) * part) / 100)
    return svg(rect(TINT.building, INK.building) + `<rect x="1" y="${h - 1 - fh}" width="${w - 2}" height="${fh}" rx="3" fill="${INK.building}"/>` + letter('#12324a', ' stroke="#ffffff" stroke-width="3" stroke-linejoin="round" paint-order="stroke"'))
  }
  if (s.state === 'taken') return svg(rect('none', INK.building, ' stroke-opacity="1"').replace('1.5', '2.2') + letter(INK.building))
  if (s.state === 'nobody') return svg(rect(TINT.stuck, INK.stuck) + letter(INK.stuck))
  return svg(rect('none', INK.none, ' stroke-dasharray="3 2.5" stroke-opacity="0.8"') + letter(INK.none))
}
return {boxSvg};
};
MODS.chart = () => {
const { PERIODS, at, dayOf, finishLines, forecast, lastOn, longDay, periodOf, periodWords, shortDay, sum, usableFrom } = load('pace')

// PACE-TAB (docs/specs/PACE-TAB-SPEC.md §2): the Progress tab, drawn once for ViD's console and the owner's list with the elements each hands it,
// as drawMessages (listdraw.tsx) is. The figures and the chart stand always; a finish date, in words or in the chart, only while a period is
// pressed. Words take the theme's named colours, the chart's lines ones that read on either theme.

const INK = { plan: '#8a887f', done: '#4f9c6c', axis: '#8a887f' }
const FONT = 'font-family="-apple-system,system-ui,sans-serif"'

// kept: the number of days the store holds for the project, or anything else for off; names: the releases' names by their number; upTo: the
// last day the history is known to, where that may be before the clock's (§5); none: the clock's

const r1 = (n        ) => Math.round(n * 10) / 10

// a step a day: along to the day, then up or down; a day that changes nothing here, and one on the same point of the picture, add none
const stepPath = (pts                    )         => {
  let [lx, ly] = pts[0] , out = `M${lx} ${ly}`
  pts.slice(1).forEach(([x, y], i) => {
    if (y === ly && i < pts.length - 2) return
    out += (x === lx ? '' : `H${x}`) + (y === ly ? '' : `V${y}`)
    lx = x
    ly = y
  })
  return out
}

// the chart: the tests in the plan, the line above, and the tests accepted, the one below, from the first ticket to today; with a finish, both go on
// to it, dashed. Its days stand under it
function chartSvg(p      , t        , finish               , px        )         {
  const W = Math.max(240, Math.min(900, Math.floor(px))), H = 190, L = 44, R = 12, T = 12, B = 26
  const first = p.days[0] .d, last = Math.max(t, finish ?? t, first + 1), most = Math.max(1, ...p.days.map(x => x.plan))
  const X = (d        ) => r1(L + ((d - first) * (W - L - R)) / (last - first)), Y = (n        ) => r1(H - B - (n * (H - T - B)) / most)
  const c = at(p.days, t) ?? p.days[p.days.length - 1]
  const line = (k                 ) => stepPath([...p.days.map(x => [Math.round(X(x.d)), Y(x[k])]                    ), [Math.round(X(t)), Y(c[k])]])
  const word = (x        , y        , s        , anchor        ) => `<text x="${r1(x)}" y="${r1(y)}" text-anchor="${anchor}" ${FONT} font-size="11" fill="${INK.axis}">${s}</text>`
  // the days said under it: the first, today and the finish always, one between where there is room
  const marks                     = [[first, shortDay(first, t)]]
  const put = (d        ) => {
    if (marks.every(m => Math.abs(X(m[0]) - X(d)) > 64)) marks.push([d, shortDay(d, t)])
  }
  if (finish !== null) put(finish)
  put(t)
  put(first + Math.round((t - first) / 2))
  const tall = Y(0) - Y(most)
  return (
    `<svg xmlns="http://www.w3.org/2000/svg" width="${W}" height="${H}" viewBox="0 0 ${W} ${H}">` +
    `<path d="M${L} ${T}V${H - B}H${W - R}" fill="none" stroke="${INK.axis}" stroke-opacity="0.4"/>` +
    `<path d="${line('plan')}" fill="none" stroke="${INK.plan}" stroke-width="1.6"/><path d="${line('done')}" fill="none" stroke="${INK.done}" stroke-width="2.2"/>` +
    (finish === null ? '' : `<path d="M${X(t)} ${Y(c.plan)}H${X(finish)}" fill="none" stroke="${INK.plan}" stroke-width="1.6" stroke-dasharray="4 4"/><path d="M${X(t)} ${Y(c.done)}L${X(finish)} ${Y(c.plan)}" fill="none" stroke="${INK.done}" stroke-width="2.2" stroke-dasharray="4 4"/>`) +
    word(L - 6, Y(0) + 4, '0', 'end') + (c.plan > 0 ? word(L - 6, Y(c.plan) + 4, String(c.plan), 'end') : '') +
    (c.done > 0 && Math.abs(Y(c.done) - Y(c.plan)) > 13 && Y(0) - Y(c.done) > 13 && tall > 0 ? word(L - 6, Y(c.done) + 4, String(c.done), 'end') : '') +
    marks.map(([d, s]) => word(X(d), H - 8, s, d === first ? 'start' : d === last ? 'end' : 'middle')).join('') +
    '</svg>'
  )
}
return {chartSvg};
};
window.PANEL = {load};
}
