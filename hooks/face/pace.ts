// PACE-TAB (docs/specs/PACE-TAB-SPEC.md): the progress over time and the finish date, as sums of the field `pace` ViD posts (checks/lib/pace.awk),
// the day it is, the period the owner pressed and the GitHub mode. Nothing here asks the engine, reads a clock or keeps anything: pacedraw.tsx
// draws what comes out. A day is a whole number, the days since 1 January 1970, UTC, as every day of the history is.

import type { Pace, PaceDay, PaceRelease } from './types'

export type PaceMode = 'auto' | 'manual'
export const DAY = 86400000
export const dayOf = (ms: number): number => Math.floor(ms / DAY)
const whole = (x: unknown): x is number => typeof x === 'number' && Number.isInteger(x) && x >= 0
const dateOf = (x: unknown): number => {
  if (typeof x !== 'string' || !/^\d{4}-\d\d-\d\d$/.test(x)) return NaN
  const t = Date.parse(`${x}T00:00:00Z`)
  return Number.isNaN(t) ? NaN : dayOf(t)
}
const daysOf = (x: unknown, size: number): PaceDay[] | null => {
  if (!Array.isArray(x) || !x.length) return null
  const out: PaceDay[] = []
  for (const r of x) {
    if (!Array.isArray(r) || r.length < size || !r.slice(1, size).every(whole)) return null
    const d = dateOf(r[0])
    if (Number.isNaN(d) || (out.length && d <= out[out.length - 1]!.d)) return null
    const at = (i: number): number => (i < size ? r[i] : 0)
    out.push({ d, done: at(1), plan: at(2), got: at(3), out: at(4), add: at(5), gone: at(6), back: at(7) })
  }
  return out
}

// the field as ViD writes it; absent, or not understood: none, and the tab with it
export function paceOf(x: unknown): Pace | null {
  if (x === null || typeof x !== 'object') return null
  const o = x as Record<string, unknown>
  const days = daysOf(o.days, 8), from = dateOf(o.from)
  if (!days || Number.isNaN(from) || !whole(o.noDay) || !whole(o.toPlace) || !Array.isArray(o.releases)) return null
  const releases: PaceRelease[] = []
  for (const r of o.releases as any[]) {
    const ds = daysOf(r?.days, 4)
    if (!whole(r?.n) || !ds) return null
    releases.push({ n: r.n, days: ds })
  }
  return { from, noDay: o.noDay, toPlace: o.toPlace, old: o.old === 1, days, releases }
}

// §6: the periods a mode offers; a number kept that it does not offer is off
export const PERIODS: Record<PaceMode, number[]> = { manual: [7, 14, 28], auto: [3, 7, 14] }
export const periodOf = (mode: PaceMode, kept: unknown): number | null => (typeof kept === 'number' && PERIODS[mode].includes(kept) ? kept : null)

// the last day at or before d, as the history stood by its end
export const at = (days: PaceDay[], d: number): PaceDay | null => {
  let r: PaceDay | null = null
  for (const x of days) if (x.d <= d) r = x
  return r
}
export const sum = (days: PaceDay[], a: number, b: number, k: 'got' | 'out' | 'add' | 'gone' | 'back'): number => days.reduce((n, x) => (x.d >= a && x.d <= b ? n + x[k] : n), 0)
// the first day a period can be used: it has gone by in whole since the first accepted test; none accepted yet, none
export const usableFrom = (p: Pace, period: number): number | null => {
  const f = p.days.find(x => x.got > 0)
  return f ? f.d + period : null
}
const usable = (p: Pace, d: number, period: number): boolean => {
  const f = usableFrom(p, period)
  return f !== null && d >= f
}

// §5: people work on weekdays, DevAgents every day
const works = (d: number, mode: PaceMode): boolean => mode === 'auto' || ((d + 4) % 7 !== 0 && (d + 4) % 7 !== 6)
export const perPeriod = (mode: PaceMode, period: number): number => (mode === 'auto' ? period : (period / 7) * 5)
// the days of work `left` tests take at `got` a period, rounded up in whole numbers alone
const need = (left: number, got: number, mode: PaceMode, period: number): number => (left <= 0 ? 0 : Math.ceil((left * perPeriod(mode, period)) / got))
// the m-th working day counted from d, d the first; nothing to do is done the day before
const end = (d: number, m: number, mode: PaceMode): number => {
  let x = d - 1
  for (let i = m; i > 0; ) if (works(++x, mode)) i--
  return x
}
export const FARTHEST = 365
// more days of work than a year holds is past the limit, and is not walked to
const dated = (d: number, left: number, got: number, mode: PaceMode, period: number): number | null => {
  const m = need(left, got, mode, period)
  if (m > FARTHEST + 1) return null
  const x = end(d, m, mode)
  return x - d > FARTHEST ? null : x
}

export type Split = { then: number; moved: number; tests: number; pace: number; names: { add: number; gone: number; back: number; out: number } }
export type Forecast =
  | { kind: 'done'; last: number | null } // nothing is left
  | { kind: 'young'; from: number | null } // the period has not gone by yet
  | { kind: 'still' } // nothing accepted in it
  | { kind: 'far' } // more than a year away
  | { kind: 'date'; date: number; left: number; got: number; work: number; split: Split | null; releases: { n: number; date: number }[] }

// the last day a test was accepted, on record or recorded as accepted outside ViD. A release's days do not name the second: there it is a day
// that ends with more accepted and on which the whole has some recorded outside (more accepted with none is an accepted test back in the plan)
export const lastOn = (days: PaceDay[], all: PaceDay[] = []): number | null =>
  days.reduce<number | null>((r, x, i) => (x.got + x.out > 0 || (i > 0 && x.done > days[i - 1]!.done && all.some(y => y.d === x.d && y.out > 0)) ? x.d : r), null)

// The finish as it is on day t: its date, the tests left and the pace. What was accepted on t itself is in neither the pace nor the tests left; a
// change of the plan on t is (§5)
const finish = (p: Pace, t: number, period: number, mode: PaceMode): Exclude<Forecast, { kind: 'date' }> | { kind: 'date'; date: number; left: number; got: number } => {
  const c = at(p.days, t)
  if (c && c.plan > 0 && c.done >= c.plan) return { kind: 'done', last: lastOn(p.days) }
  if (!c || !usable(p, t, period)) return { kind: 'young', from: usableFrom(p, period) }
  const got = sum(p.days, t - period, t - 1, 'got')
  if (!got) return { kind: 'still' }
  const left = c.plan - c.done + sum(p.days, t, t, 'got'), date = dated(t, left, got, mode, period)
  return date === null ? { kind: 'far' } : { kind: 'date', date, left, got }
}

export function forecast(p: Pace, t: number, period: number, mode: PaceMode): Forecast {
  const f = finish(p, t, period, mode)
  if (f.kind !== 'date') return f
  // the releases one after another, in their order, each with all that is left before it, at the whole's pace
  const releases: { n: number; date: number }[] = []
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
function splitOf(p: Pace, t: number, period: number, mode: PaceMode, f: { date: number; left: number; got: number }): Split | null {
  const b = t - 7, w = finish(p, b, period, mode)
  if (w.kind !== 'date') return null
  const plain = end(t, need(w.left - sum(p.days, b, t - 1, 'got'), f.got, mode, period), mode)
  const n = (k: 'add' | 'gone' | 'back' | 'out') => sum(p.days, b + 1, t, k)
  return { then: w.date, moved: f.date - w.date, tests: f.date - plain, pace: plain - w.date, names: { add: n('add'), gone: n('gone'), back: n('back'), out: n('out') } }
}

// ---- the words ----

const MONTHS = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December']
const SHORT = ['Jan', 'Feb', 'March', 'April', 'May', 'June', 'July', 'Aug', 'Sept', 'Oct', 'Nov', 'Dec']
const parts = (d: number) => new Date(d * DAY)
// `29 March 2027`; `15 Feb`, with its year where it is most of a year from t
export const longDay = (d: number): string => `${parts(d).getUTCDate()} ${MONTHS[parts(d).getUTCMonth()]} ${parts(d).getUTCFullYear()}`
export const shortDay = (d: number, t: number): string => `${parts(d).getUTCDate()} ${SHORT[parts(d).getUTCMonth()]}${Math.abs(d - t) > 300 ? ` ${parts(d).getUTCFullYear()}` : ''}`
const count = (n: number, one: string, more = `${one}s`): string => `${n} ${n === 1 ? one : more}`
export const periodWords = (period: number): string => (period % 7 ? count(period, 'day') : count(period / 7, 'week'))
const listed = (xs: string[]): string => (xs.length < 2 ? xs.join('') : `${xs.slice(0, -1).join(', ')} and ${xs[xs.length - 1]}`)
const tenth = (x: number): string => String(Math.round(x * 10) / 10)

// the tests' part, named by what happened and by all of it, with its number where it is one thing alone
export function testsWords(n: Split['names']): string {
  const did = ([[n.add, 'added'], [n.gone, 'taken out'], [n.back, 'opened again'], [n.out, 'recorded as accepted outside ViD']] as [number, string][]).filter(x => x[0] > 0)
  return did.length === 1 ? (did[0]![0] === 1 ? `the test ${did[0]![1]}` : `the ${did[0]![0]} tests ${did[0]![1]}`) : `the tests ${listed(did.map(x => x[1]))}`
}

// the finish date's lines, the period's presses apart: the first is the date or why there is none; each with a name, for the panel. `day` is how t
// is said, for the sum is without it (§5)
export function finishLines(f: Forecast, p: Pace, t: number, period: number, mode: PaceMode, day = 'today'): [string, string][] {
  const span = `the ${periodWords(period).replace(/^1 /, '')} before ${day}`
  if (f.kind === 'done') return []
  if (f.kind === 'young') return [['none', f.from === null ? 'No test is accepted yet, so there is no date.' : `This period can be used from ${shortDay(f.from, t)}, so there is no date yet.`]]
  if (f.kind === 'still') return [['none', `No test was accepted in ${span}, so there is no date.`]]
  if (f.kind === 'far') return [['none', 'At this pace the last test is more than a year away: no date is given.']]
  const a = mode === 'manual' ? 'a working day' : 'a day', unit = mode === 'manual' ? 'working day' : 'day'
  const out: [string, string][] = [
    ['date', `About ${longDay(f.date)}, if the pace holds`],
    ['sum', `${count(f.got, 'test')} accepted in ${span}, ${tenth(f.got / perPeriod(mode, period))} ${a}; ${f.left} left${sum(p.days, t, t, 'got') ? ` when ${day} began` : ''}: ${count(f.work, unit)}.`],
  ]
  const s = f.split
  if (!s) return out
  const way = (n: number) => `${count(Math.abs(n), 'day')} ${n < 0 ? 'sooner' : 'later'}`
  // a part that went the way the whole did needs no word for it
  const part = (n: number) => (s.moved !== 0 && Math.sign(n) === Math.sign(s.moved) ? count(Math.abs(n), 'day') : way(n))
  out.push(['moved', `A week ${day === 'today' ? 'ago' : 'earlier'} it was ${s.moved ? `${shortDay(s.then, t)}. It is ${way(s.moved)}` : 'the same date'}${s.tests || s.pace ? ':' : '.'}`])
  if (s.tests) out.push(['tests', `  ${part(s.tests)} for ${testsWords(s.names)}`])
  if (s.pace) out.push(['pace', `  ${part(s.pace)} for the pace`])
  return out
}
