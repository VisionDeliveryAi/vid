import { expect, test as kit } from 'claude-code/testing'

import type { Forecast, PaceMode } from './pace'
import type { Pace } from './types'
import { dayOf, finishLines, forecast, paceOf, periodOf, testsWords } from './pace'
import { drawPace } from './pacedraw'
import { sizeOf } from './listdraw'

// PACE-TAB (docs/specs/PACE-TAB-SPEC.md §5, §4, §2): the sums of the Progress tab, then the tab as drawn, from made histories in the form
// ViD writes the field in. A test gives the day it is on; nothing here reads a clock.

const test = (name: string, body: (...a: any[]) => unknown) => kit(name, { timeoutMs: 60000 }, body)
const D = (s: string) => dayOf(Date.parse(`${s}T00:00:00Z`))
const iso = (d: number) => new Date(d * 86400000).toISOString().slice(0, 10)
const weekday = (d: number) => { const w = (d + 4) % 7; return w !== 0 && w !== 6 }

// a made project: `does` says what a day did, from the first day on; the field's own lines come of it, and a release's share of it
type Did = { got?: number; out?: number; add?: number; gone?: number; back?: number }
function made(from: string, plan: number, upTo: string, does: (d: number, i: number) => Did, rels: number[] = [1]): any {
  const a = D(from), z = D(upTo), days: any[] = [[from, 0, plan, 0, 0, 0, 0, 0]]
  let done = 0, all = plan
  // the releases: each a share of the plan, filled one after another, the last taking what changes
  const left = rels.map(r => Math.floor((plan * r) / rels.reduce((x, y) => x + y, 0)))
  left[left.length - 1]! += plan - left.reduce((x, y) => x + y, 0)
  const rs = left.map((n, i) => ({ n: i, done: 0, plan: n, days: [[from, 0, n, 0]] as any[] }))
  for (let d = a + 1; d <= z; d++) {
    const x = does(d, d - a), k = { got: 0, out: 0, add: 0, gone: 0, back: 0, ...x }
    if (!(k.got || k.out || k.add || k.gone || k.back)) continue
    done += k.got + k.out - k.back
    all += k.add - k.gone
    days.push([iso(d), done, all, k.got, k.out, k.add, k.gone, k.back])
    const was = rs.map(r => [r.done, r.plan]), got = rs.map(() => 0), end = rs[rs.length - 1]!
    end.plan += k.add - k.gone
    for (let n = k.got + k.out; n > 0; n--) { const i = rs.findIndex(r => r.done < r.plan); rs[i]!.done++; if (n <= k.got) got[i]!++ }
    for (let n = k.back; n > 0; n--) [...rs].reverse().find(r => r.done > 0)!.done--
    rs.forEach((r, i) => { if (r.done !== was[i]![0] || r.plan !== was[i]![1] || got[i]) r.days.push([iso(d), r.done, r.plan, got[i]]) })
  }
  return { from, noDay: 0, toPlace: 0, days, releases: rs.map(r => ({ n: r.n, days: r.days })) }
}
const pace = (x: any): Pace => { const p = paceOf(x); if (!p) throw new Error('the field was not understood'); return p }
const dated = (f: Forecast) => { if (f.kind !== 'date') throw new Error(`no date: ${f.kind}`); return f }
const on = (x: any, day: string, period: number, mode: PaceMode) => forecast(pace(x), D(day), period, mode)

test('the field: whole, or none', () => {
  const x = made('2026-11-02', 10, '2026-11-06', () => ({ got: 1 }))
  expect(pace(x).days).toHaveLength(5)
  expect(pace(x).old).toBe(false)
  expect(pace({ ...x, old: 1 }).old).toBe(true)
  for (const bad of [undefined, null, 'x', {}, { ...x, days: [] }, { ...x, days: [['2026-11-02', 1]] }, { ...x, days: [...x.days].reverse() }, { ...x, noDay: -1 }, { ...x, releases: [{ n: 0 }] }]) expect(paceOf(bad)).toBe(null)
})

test('§5 the pace: weekdays for people, a weekend’s tests counting; every day for DevAgents', () => {
  // Monday 2 November on: 2 a weekday, and 5 on Saturday the 14th
  const x = made('2026-11-02', 100, '2026-11-15', d => (iso(d) === '2026-11-14' ? { got: 5 } : weekday(d) ? { got: 2 } : {}))
  // on Monday the 16th, from the 9th to the 15th: 15 tests in 5 working days; 23 are done, so 77 are left, 25.7 days of work: 26, the 16th the first
  const m = dated(on(x, '2026-11-16', 7, 'manual'))
  expect([m.got, m.left, m.work, iso(m.date)]).toEqual([15, 77, 26, '2026-12-21'])
  // the same for DevAgents: 15 in 7 days, 36 days
  const a = dated(on(x, '2026-11-16', 7, 'auto'))
  expect([a.got, a.left, a.work, iso(a.date)]).toEqual([15, 77, 36, '2026-12-21'])
  // asked on that Saturday, its own five are not counted, and the first working day is Monday's
  const sat = dated(on(x, '2026-11-14', 7, 'manual')), mon = dated(on(made('2026-11-02', 100, '2026-11-13', d => (weekday(d) ? { got: 2 } : {})), '2026-11-14', 7, 'manual'))
  expect([sat.got, sat.left, sat.date]).toEqual([mon.got, mon.left, mon.date])
  expect(weekday(sat.date)).toBe(true)
})

test('§5 today: its tests in neither the pace nor the sum, its plan changes at once', () => {
  const base = (d: number): Did => (weekday(d) ? { got: 2 } : {})
  const quiet = made('2026-11-02', 100, '2026-11-17', d => (iso(d) === '2026-11-17' ? {} : base(d)))
  const busy = made('2026-11-02', 100, '2026-11-17', d => (iso(d) === '2026-11-17' ? { got: 30 } : base(d)))
  const grown = made('2026-11-02', 100, '2026-11-17', d => (iso(d) === '2026-11-17' ? { add: 10 } : base(d)))
  const q = dated(on(quiet, '2026-11-17', 7, 'manual')), b = dated(on(busy, '2026-11-17', 7, 'manual')), g = dated(on(grown, '2026-11-17', 7, 'manual'))
  expect([b.date, b.left, b.got]).toEqual([q.date, q.left, q.got])
  expect([g.left - q.left, g.work - q.work]).toEqual([10, 5])
  // once the day is over, its tests count, and the first day of the week before leaves
  expect(dated(on(busy, '2026-11-18', 7, 'manual')).got).toBe(q.got + 30 - 2)
})

test('§5 each way to no date, and the last day of the year’s limit', () => {
  const x = made('2026-11-02', 100, '2026-11-10', d => (weekday(d) ? { got: 1 } : {})) // the first accepted test on Tuesday the 3rd
  expect(on(x, '2026-11-09', 7, 'manual')).toEqual({ kind: 'young', from: D('2026-11-10') })
  expect(on(x, '2026-11-10', 7, 'manual').kind).toBe('date')
  expect(on(x, '2026-11-05', 3, 'auto')).toEqual({ kind: 'young', from: D('2026-11-06') })
  expect(on(x, '2026-11-06', 3, 'auto').kind).toBe('date')
  expect(on(x, '2026-11-18', 7, 'manual').kind).toBe('still')
  expect(on(made('2026-11-02', 5, '2026-11-10', () => ({})), '2026-11-20', 7, 'manual')).toEqual({ kind: 'young', from: null })
  expect(on(made('2026-11-02', 5, '2026-11-09', (_, i) => (i <= 5 ? { got: 1 } : {})), '2026-11-20', 7, 'manual')).toEqual({ kind: 'done', last: D('2026-11-07') })
  // DevAgents at 7 a week, one a day: 366 left end 365 days away, one more does not
  const year = (left: number) => on(made('2026-11-02', left + 7, '2026-11-09', () => ({ got: 1 })), '2026-11-10', 7, 'auto')
  expect(dated(year(366)).date - D('2026-11-10')).toBe(365)
  expect(year(367).kind).toBe('far')
  expect(on(made('2026-11-02', 5000000, '2026-11-09', () => ({ got: 1 })), '2026-11-10', 7, 'auto').kind).toBe('far')
})

test('§4 the date’s move: steady, tests added, half the pace, and outside records alone', () => {
  const run = (more: (d: number) => Did) => dated(on(made('2026-09-07', 1000, '2026-11-01', d => ({ ...(weekday(d) ? { got: 10 } : {}), ...more(d) })), '2026-11-02', 7, 'manual')).split!
  const steady = run(() => ({}))
  expect([steady.tests, steady.pace, steady.moved]).toEqual([0, 0, 0])
  const added = run(d => (iso(d) === '2026-10-29' ? { add: 100 } : {}))
  expect([added.tests, added.pace]).toEqual([14, 0])
  expect(testsWords(added.names)).toBe('the 100 tests added')
  const slow = run(d => (d >= D('2026-10-26') && weekday(d) ? { got: 5 } : {}))
  expect([slow.tests, slow.pace > 80]).toEqual([0, true])
  const outside = run(d => (iso(d) === '2026-10-29' ? { out: 100 } : {}))
  expect([outside.tests, outside.pace]).toEqual([-14, 0])
  expect(testsWords(outside.names)).toBe('the 100 tests recorded as accepted outside ViD')
  expect(testsWords({ add: 1, gone: 2, back: 3, out: 0 })).toBe('the tests added, taken out and opened again')
  expect(testsWords({ add: 0, gone: 0, back: 1, out: 0 })).toBe('the test opened again')
})

test('§4 a week ago is the date the tab gave that day, a change of its plan in it', () => {
  const x = { from: '2026-10-01', noDay: 0, toPlace: 0, releases: [], days: [['2026-10-01', 1, 100, 1, 0, 0, 0, 0], ['2026-10-25', 8, 100, 7, 0, 0, 0, 0], ['2026-10-26', 8, 200, 0, 0, 100, 0, 0], ['2026-11-01', 15, 200, 7, 0, 0, 0, 0]] }
  expect(dated(on(x, '2026-11-02', 7, 'auto')).split).toEqual({ then: D('2027-05-05'), moved: 0, tests: 0, pace: 0, names: { add: 0, gone: 0, back: 0, out: 0 } })
})

// a made year, every sort of day in it, over nine releases
const YEAR = () => {
  let s = 7
  const r = (n: number) => (s = (s * 16807) % 2147483647) % n
  return made('2026-01-05', 1000, '2027-01-05', (d, i) => ({ got: weekday(d) || r(6) === 0 ? r(8) : 0, out: r(40) === 0 ? r(9) : 0, add: r(12) === 0 ? r(15) : 0, gone: r(25) === 0 ? r(5) : 0, back: i > 20 && r(15) === 0 ? r(4) : 0 }), [1, 2, 3, 4, 5, 4, 3, 2, 1])
}

test('a year, every day of it, both modes: the parts add up, the tests’ part is named, the last release ends with the whole', () => {
  const p = pace(YEAR())
  let dates = 0, splits = 0
  for (const mode of ['manual', 'auto'] as const)
    for (const period of [3, 7, 14, 28])
      for (let t = p.from; t <= D('2027-01-06'); t++) {
        if (periodOf(mode, period) === null) continue
        const f = forecast(p, t, period, mode)
        if (f.kind !== 'date') continue
        dates++
        expect(f.releases[f.releases.length - 1]!.date).toBe(f.date)
        expect(f.releases.every((x, i) => i === 0 || x.date >= f.releases[i - 1]!.date)).toBe(true)
        if (!f.split) continue
        splits++
        const { then, moved, tests, pace: part, names } = f.split
        expect([tests + part, then + moved]).toEqual([moved, f.date])
        expect(then).toBe(dated(forecast(p, t - 7, period, mode)).date)
        if (tests) expect(names.add + names.gone + names.back + names.out).toBeGreaterThan(0)
      }
  expect(dates).toBeGreaterThan(1000)
  expect(splits).toBeGreaterThan(900)
})

test('a minute before and after midnight, UTC: the day is the next one, and what it accepted counts', () => {
  const p = pace(made('2026-11-02', 100, '2026-11-17', d => (iso(d) === '2026-11-17' ? { got: 5 } : weekday(d) ? { got: 2 } : {})))
  const before = dayOf(Date.parse('2026-11-17T23:59:00Z')), after = dayOf(Date.parse('2026-11-18T00:01:00Z'))
  expect(after - before).toBe(1)
  expect(dated(forecast(p, after, 7, 'manual')).got - dated(forecast(p, before, 7, 'manual')).got).toBe(3)
})

test('the words of the date, and of why there is none', () => {
  const x = made('2026-09-07', 1000, '2026-11-01', d => ({ ...(weekday(d) ? { got: 10 } : {}), ...(iso(d) === '2026-10-29' ? { add: 100 } : {}) })), p = pace(x), t = D('2026-11-02')
  const words = (period: number, mode: PaceMode, day = t) => finishLines(forecast(p, day, period, mode), p, day, period, mode).map(x => x[1])
  expect(words(7, 'manual')).toEqual(['About 2 April 2027, if the pace holds', '50 tests accepted in the week before today, 10 a working day; 710 left: 71 working days.', 'A week ago it was 19 Jan. It is 14 days later:', '  14 days for the 100 tests added'].map((s, i) => (i === 0 ? expect.stringMatching(/^About \d+ [A-Z][a-z]+ 20\d\d, if the pace holds$/) : i === 2 ? expect.stringMatching(/^A week ago it was \d+ [A-Z][a-z]+\. It is 14 days later:$/) : s)) as any)
  expect(words(14, 'auto')[1]).toBe('100 tests accepted in the 2 weeks before today, 7.1 a day; 710 left: 100 days.')
  expect(words(7, 'manual', D('2026-11-20'))).toEqual(['No test was accepted in the week before today, so there is no date.'])
})

// ---- the tab, in the kit ----

const PANE = (id: string, px = 640) => ({ plugin: 'vid', component: 'Pane', requestId: id, surface: 'desktop', props: { title: 'ViD', isFocused: false, bodyColumns: Math.floor(px / 8), placement: 'dock', scroll: { offset: 0, bodyRows: 40 }, view: {} } }) as const
const NAMES = { 0: 'Foundation', 1: 'Daily digest', 2: 'Search' }
type Tab = { x: any; now: string; mode: PaceMode; kept?: unknown; taken: (number | null)[]; tree?: any }
// the tab alone, in a pane of its own: what the panels will hand it, from a store that is a value here
const show = async ($: any, on: any, w: Tab) => {
  on('ui.render', ($2: any, e: any) => {
    if (e.requestId !== 'pace-tab') return $2.next?.(e)
    const { Box, Text, Button, Svg } = $2.ui.resolve(e)
    const drawn = drawPace({ Box, Text, Button, pic: (source: string, alt: string) => <Svg source={source} alt={alt} />, px: 640, now: Date.parse(w.now) } as any, pace(w.x), { mode: w.mode, kept: w.kept, names: NAMES }, {
      take: async k => {
        w.taken.push(k)
        w.kept = k
      },
    })
    w.tree = drawn
    return drawn
  })
  return $.ui.mount(PANE('pace-tab'))
}
// every word of the tab, the pictures' own and their descriptions among them
const said = async (ui: any): Promise<string> => {
  const t = (await ui.findAll({ type: 'Text' })).map((x: any) => x.text ?? ''), s = (await ui.findAll({ type: 'Svg' })).map((x: any) => `${x.props?.alt ?? ''} ${(x.props?.source ?? '').replace(/<[^>]*>/g, ' ')}`)
  return [...t, ...s].join('\n')
}
// a press of the tab: the kit presses a mod's own panel alone, so the button's own act is taken from the drawing
const press = async (w: Tab, key: string) => {
  const find = (x: any): any => (Array.isArray(x) ? x.map(find).find(Boolean) : !x || typeof x !== 'object' ? null : x.type === 'Button' && x.props.key === key ? x : find(x.children))
  const b = find(w.tree)
  if (!b) throw new Error(`no button ${key}`)
  await b.onPress()
}
const keys = async (ui: any): Promise<string[]> => (await ui.findAll({ type: 'Button' })).map((b: any) => b.key)
const SAMPLE = () => made('2026-11-02', 640, '2027-02-12', d => (weekday(d) ? { got: 5, ...(iso(d) === '2027-02-11' ? { add: 24, gone: 3 } : {}) } : {}), [1, 2, 3])
const NOW = '2027-02-15T10:00:00Z'

test('the tab: off at first, with no finish in any word or picture; a press turns it on, turn it off ends it', async ($, on) => {
  const w: Tab = { x: SAMPLE(), now: NOW, mode: 'manual', taken: [] }
  let ui = await show($, on, w)
  let all = await said(ui)
  expect(all).toContain('370 of 661 tests accepted')
  expect(all).toContain('291 left · the last one accepted on 12 Feb')
  expect(all).toContain('Finish date: off')
  expect(all).toContain('In the last 7 days, today included: 20 accepted · 24 added to the plan · 3 taken out · 0 opened again')
  expect(all).toContain('Release 0 · Foundation')
  expect(all).not.toMatch(/2027|about|About|pace holds|Dashed|dashed|March|April|May/)
  expect(await keys(ui)).toEqual(['pace-7', 'pace-14', 'pace-28'])
  await press(w, 'pace-14')
  expect(w.taken).toEqual([14])
  await ui.unmount()
  ui = await $.ui.mount(PANE('pace-tab'))
  all = await said(ui)
  expect(all).toMatch(/About \d+ [A-Z][a-z]+ 2027, if the pace holds/)
  expect(all).toContain('50 tests accepted in the 2 weeks before today, 5 a working day; 291 left: 59 working days.')
  expect(all).toMatch(/Release 2 · Search\n\d+ of \d+ · about \d+ /)
  expect(all).toContain('(2 weeks)')
  expect((await ui.findAll({ type: 'Svg' })).some((x: any) => /stroke-dasharray/.test(x.props?.source ?? ''))).toBe(true)
  expect(await keys(ui)).toEqual(['pace-7', 'pace-28', 'pace-off'])
  await press(w, 'pace-off')
  expect(w.taken).toEqual([14, null])
  await ui.unmount()
  ui = await $.ui.mount(PANE('pace-tab'))
  expect(await said(ui)).toContain('Finish date: off')
  await ui.unmount()
})

test('the tab, tests accepted and added today: the week’s line counts today for all it names; the pace’s sum does not, and says so', async ($, on) => {
  const w: Tab = { x: made('2026-11-02', 40, '2026-12-16', d => (iso(d) === '2026-12-16' ? { got: 5, add: 3 } : iso(d) === '2026-11-18' ? { got: 10 } : {})), now: '2026-12-16T10:00:00Z', mode: 'manual', kept: 28, taken: [] }
  const ui = await show($, on, w)
  const all = await said(ui)
  expect(all).toContain('15 of 43 tests accepted')
  expect(all).toContain('the last one accepted on 16 Dec')
  expect(all).toContain('In the last 7 days, today included: 5 accepted · 3 added to the plan · 0 taken out · 0 opened again')
  expect(all).toContain('10 tests accepted in the 4 weeks before today, 0.5 a working day; 33 left when today began: 66 working days.')
  await ui.unmount()
})

test('the tab: a period not yet gone by is words, no press; a kept number the mode does not offer is off', async ($, on) => {
  const x = made('2027-01-26', 640, '2027-02-12', d => (weekday(d) ? { got: 5 } : {}))
  const w: Tab = { x, now: NOW, mode: 'manual', kept: 3, taken: [] }
  const ui = await show($, on, w)
  const all = await said(ui)
  expect(all).toContain('Finish date: off')
  expect(all).toContain('4 weeks, from 24 Feb')
  expect(await keys(ui)).toEqual(['pace-7', 'pace-14'])
  await ui.unmount()
  Object.assign(w, { mode: 'auto', kept: 28 })
  const ui2 = await $.ui.mount(PANE('pace-tab'))
  const auto = await said(ui2)
  expect(auto).toContain('Finish date: off')
  expect(auto).toContain('Every day counted, nights and weekends too.')
  expect(await keys(ui2)).toEqual(['pace-3', 'pace-7', 'pace-14'])
  await ui2.unmount()
  Object.assign(w, { x: made('2027-02-10', 5, '2027-02-12', () => ({})), mode: 'manual', kept: 7 })
  const ui3 = await $.ui.mount(PANE('pace-tab'))
  expect(await said(ui3)).toContain('No test is accepted yet, so there is no date.')
  expect(await keys(ui3)).toEqual(['pace-off'])
  await ui3.unmount()
})

test('the tab: the plan not readable, the line that says so, and no date, no split, no All accepted', async ($, on) => {
  const full = made('2027-01-04', 20, '2027-01-29', d => (weekday(d) ? { got: 1 } : {}))
  const w: Tab = { x: { ...SAMPLE(), old: 1 }, now: NOW, mode: 'manual', kept: 14, taken: [] }
  let ui = await show($, on, w)
  let all = await said(ui)
  expect(all).toContain('ViD cannot read the plan now. These figures are from before that, up to 12 Feb.')
  expect(all).toContain('370 of 661 tests accepted')
  expect(all).not.toMatch(/bout \d|pace holds|A week ago|Finish date|ashed/)
  expect(await keys(ui)).toEqual([])
  await ui.unmount()
  // 20 of 20
  Object.assign(w, { x: { ...full, days: full.days.slice(0, 21), old: 1 } })
  const end = w.x.days[w.x.days.length - 1]
  end[1] = end[2]
  ui = await $.ui.mount(PANE('pace-tab'))
  all = await said(ui)
  expect(all).toContain('20 of 20 tests accepted')
  expect(all).not.toMatch(/All 20|bout \d/)
  await ui.unmount()
  w.x = { ...w.x, old: undefined }
  ui = await $.ui.mount(PANE('pace-tab'))
  expect(await said(ui)).toMatch(/All 20 tests are accepted, the last one on \d+ /)
  expect(await keys(ui)).toEqual([])
  await ui.unmount()
})

test('the tab: the lines said only where they are so', async ($, on) => {
  const w: Tab = { x: SAMPLE(), now: NOW, mode: 'manual', taken: [] }
  let ui = await show($, on, w)
  expect(await said(ui)).not.toMatch(/outside ViD|no day on record|no step yet/)
  await ui.unmount()
  w.x = { ...made('2026-11-02', 640, '2027-02-12', d => (iso(d) === '2026-12-01' ? { out: 86 } : weekday(d) ? { got: 5 } : {})), noDay: 12, toPlace: 5 }
  ui = await $.ui.mount(PANE('pace-tab'))
  const all = await said(ui)
  expect(all).toContain('86 tests were recorded as accepted outside ViD: they count as done, not as pace.')
  expect(all).toContain('12 accepted tests have no day on record: they count as done from the start.')
  expect(all).toContain('5 tests have no step yet and are not counted.')
  await ui.unmount()
  // a release whose test was accepted outside on the day another came into the plan; one with an accepted test taken out and put back; one whose
  // tests were there from the start
  w.x = { from: '2026-11-02', noDay: 1, toPlace: 0,
    days: [['2026-11-02', 1, 3, 0, 0, 0, 0, 0], ['2026-11-03', 2, 4, 0, 1, 1, 0, 0], ['2026-11-04', 3, 3, 1, 0, 0, 1, 0], ['2026-11-05', 2, 2, 0, 0, 0, 1, 0], ['2026-11-06', 3, 3, 0, 0, 1, 0, 0]],
    releases: [{ n: 0, days: [['2026-11-02', 0, 1, 0], ['2026-11-03', 1, 2, 0], ['2026-11-04', 1, 1, 0]] }, { n: 1, days: [['2026-11-02', 0, 1, 0], ['2026-11-04', 1, 1, 1], ['2026-11-05', 0, 0, 0], ['2026-11-06', 1, 1, 0]] }, { n: 2, days: [['2026-11-02', 1, 1, 0]] }] }
  w.now = '2026-11-07T10:00:00Z'
  ui = await $.ui.mount(PANE('pace-tab'))
  const rel = await said(ui)
  expect(rel).toContain('Foundation\n1 of 1 · the last one accepted on 3 Nov')
  expect(rel).toContain('Daily digest\n1 of 1 · the last one accepted on 4 Nov')
  expect(rel).toContain('Search\n1 of 1 · accepted from the start')
  await ui.unmount()
})

test('§8 the tab of a year of days and nine releases: at most 200 pieces and 40,000 characters', async ($, on) => {
  const w: Tab = { x: YEAR(), now: '2027-01-06T10:00:00Z', mode: 'manual', kept: 28, taken: [] }
  const ui = await show($, on, w)
  expect(await said(ui)).toContain('if the pace holds')
  const s = sizeOf(w.tree)
  expect(s.pieces).toBeGreaterThan(20)
  expect(s.pieces).toBeLessThanOrEqual(200)
  expect(s.chars).toBeGreaterThan(2000)
  expect(s.chars).toBeLessThanOrEqual(40000)
  await ui.unmount()
})
