import type { PaceMode } from './pace'
import type { Pace } from './types'
import { PERIODS, at, dayOf, finishLines, forecast, lastOn, longDay, periodOf, periodWords, shortDay, sum, usableFrom } from './pace'

// PACE-TAB (docs/specs/PACE-TAB-SPEC.md §2): the Progress tab, drawn once for ViD's console and the owner's list with the elements each hands it,
// as drawMessages (listdraw.tsx) is. The figures and the chart stand always; a finish date, in words or in the chart, only while a period is
// pressed. Words take the theme's named colours, the chart's lines ones that read on either theme.

const INK = { plan: '#8a887f', done: '#4f9c6c', axis: '#8a887f' }
const FONT = 'font-family="-apple-system,system-ui,sans-serif"'

type Draw = any
export type PaceKit = { Box: Draw; Text: Draw; Button: Draw; pic: (source: string, alt: string) => unknown; px: number; now: number }
// kept: the number of days the store holds for the project, or anything else for off; names: the releases' names by their number; upTo: the
// last day the history is known to, where that may be before the clock's (§5); none: the clock's
export type PaceView = { mode: PaceMode; kept: unknown; names: Record<number, string>; upTo?: number }
export type PacePresses = { take: (period: number | null) => Promise<void> }

const r1 = (n: number) => Math.round(n * 10) / 10

// a step a day: along to the day, then up or down; a day that changes nothing here, and one on the same point of the picture, add none
const stepPath = (pts: [number, number][]): string => {
  let [lx, ly] = pts[0]!, out = `M${lx} ${ly}`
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
export function chartSvg(p: Pace, t: number, finish: number | null, px: number): string {
  const W = Math.max(240, Math.min(900, Math.floor(px))), H = 190, L = 44, R = 12, T = 12, B = 26
  const first = p.days[0]!.d, last = Math.max(t, finish ?? t, first + 1), most = Math.max(1, ...p.days.map(x => x.plan))
  const X = (d: number) => r1(L + ((d - first) * (W - L - R)) / (last - first)), Y = (n: number) => r1(H - B - (n * (H - T - B)) / most)
  const c = at(p.days, t) ?? p.days[p.days.length - 1]!
  const line = (k: 'plan' | 'done') => stepPath([...p.days.map(x => [Math.round(X(x.d)), Y(x[k])] as [number, number]), [Math.round(X(t)), Y(c[k])]])
  const word = (x: number, y: number, s: string, anchor: string) => `<text x="${r1(x)}" y="${r1(y)}" text-anchor="${anchor}" ${FONT} font-size="11" fill="${INK.axis}">${s}</text>`
  // the days said under it: the first, today and the finish always, one between where there is room
  const marks: [number, string][] = [[first, shortDay(first, t)]]
  const put = (d: number) => {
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

const barSvg = (px: number, done: number, plan: number): string => {
  const w = Math.max(120, Math.min(900, Math.floor(px))), f = Math.max(0, Math.min(w, Math.round((w * done) / Math.max(1, plan))))
  return `<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="8" viewBox="0 0 ${w} 8"><rect width="${w}" height="8" rx="4" fill="${INK.plan}" fill-opacity="0.25"/><rect width="${f}" height="8" rx="4" fill="${INK.done}"/></svg>`
}

// each piece that stands beside another has a name of its own, its release's, its period's or what it says, never its place: on a box, for a
// Text holds none (LIVE-PANELS §8)
export function drawPace(kit: PaceKit, p: Pace, v: PaceView, on: PacePresses): unknown {
  const { Box, Text, Button, pic, px } = kit
  const end = p.days[p.days.length - 1]!
  // a computer whose clock is behind the records: the records' last day is today
  const now = dayOf(kit.now), t = Math.max(v.upTo ?? now, end.d), w = Math.max(240, px)
  const today = t < now ? shortDay(t, now) : 'today'
  const period = p.old ? null : periodOf(v.mode, v.kept)
  const f = period === null ? null : forecast(p, t, period, v.mode)
  const all = !p.old && end.plan > 0 && end.done >= end.plan, last = lastOn(p.days)
  const date = f && f.kind === 'date' ? f : null
  const named = (key: string, x: unknown) => (
    <Box key={`pace-${key}`} flexDirection="column">
      {x}
    </Box>
  )
  const small = (key: string, s: string) =>
    named(
      key,
      <Text size="footnote" color="subtle">
        {s}
      </Text>,
    )
  const press = (key: string, words: string, k: number | null) => (
    <Button key={`pace-${key}`} plain onPress={() => on.take(k)}>
      <Text size="footnote" weight="medium" color="suggestion">
        {words}
      </Text>
    </Button>
  )
  const week = (k: 'got' | 'add' | 'gone' | 'back') => sum(p.days, t - 6, t, k)
  const outside = sum(p.days, p.days[0]!.d, t, 'out')
  // a period is a press once it has gone by whole since the first accepted test, and words until then
  const ready = usableFrom(p, 0)
  const periods = PERIODS[v.mode].map(k =>
    ready === null || t < ready + k
      ? small(`wait-${k}`, `${periodWords(k)}, ${ready === null ? 'once a test is accepted' : `from ${shortDay(ready + k, t)}`}`)
      : k === period
        ? named(`on-${k}`, <Text size="footnote" weight="semibold">{`(${periodWords(k)})`}</Text>)
        : press(String(k), periodWords(k), k),
  )
  const said = f && period !== null ? finishLines(f, p, t, period, v.mode, today) : []
  return (
    <Box key="pace" flexDirection="column" gap={1}>
      {p.old ? named('old', <Text color="warning">{`ViD cannot read the plan now. These figures are from before that, up to ${shortDay(end.d, t)}.`}</Text>) : null}
      {t < now && !p.old ? named('upto', <Text color="warning">{`These figures count up to ${today}: what came after is not known here.`}</Text>) : null}
      <Box key="pace-head" flexDirection="row" flexWrap="wrap" columnGap={2}>
        {named('done', <Text size="heading" weight="semibold">{`${end.done} of ${end.plan} tests accepted`}</Text>)}
        {small('left', [end.done < end.plan ? `${end.plan - end.done} left` : '', last === null ? '' : `the last one accepted on ${shortDay(last, t)}`].filter(Boolean).join(' · '))}
      </Box>
      {named('bar', pic(barSvg(w, end.done, end.plan), `${end.done} of ${end.plan} tests accepted`))}
      {named(
        'chart',
        pic(
          chartSvg(p, t, date ? date.date : null, w),
          `From ${shortDay(p.days[0]!.d, t)} to ${shortDay(t, t)}: the tests in the plan, now ${end.plan}, and the tests accepted, now ${end.done}${date ? `; dashed, at the pace chosen, to ${longDay(date.date)}` : ''}`,
        ),
      )}
      {small('lines', `The line above: tests in the plan. The line below: tests accepted.${date ? ' Dashed: at the pace chosen below.' : ''}`)}
      {/* all four over the same days, today's among them; the pace's own sum is without today */}
      {named('week', <Text>{`${t < now ? `In the 7 days up to ${today}` : 'In the last 7 days, today included'}: ${week('got')} accepted · ${week('add')} added to the plan · ${week('gone')} taken out · ${week('back')} opened again`}</Text>)}
      {all ? named('all', <Text weight="semibold">{`All ${end.plan} tests are accepted${last === null ? '' : `, the last one on ${shortDay(last, t)}`}.`}</Text>) : null}
      {p.old || all ? null : (
        <Box key="pace-finish" flexDirection="column">
          {named('title', <Text weight="semibold">{period === null ? 'Finish date: off' : 'Finish date'}</Text>)}
          {period === null ? named('how', <Text>Turn it on when you judge the pace steady enough.</Text>) : null}
          {said.map(([k, s]) => named(`said-${k}`, <Text {...(k === 'date' ? { weight: 'semibold' } : {})}>{s}</Text>))}
          <Box key="pace-periods" flexDirection="row" flexWrap="wrap" columnGap={2}>
            {small('over', 'Pace taken over:')}
            {periods}
            {period === null ? null : press('off', 'turn it off', null)}
          </Box>
        </Box>
      )}
      <Box key="pace-releases" flexDirection="column">
        {p.releases.map(r => {
          const x = r.days[r.days.length - 1]!, day = lastOn(r.days, p.days), d = date?.releases.find(y => y.n === r.n)
          if (!x.plan) return null
          const when = x.done >= x.plan ? (day === null ? (r.days[0]!.done >= x.plan ? 'accepted from the start' : '') : `the last one accepted on ${shortDay(day, t)}`) : d ? `about ${shortDay(d.date, t)}` : ''
          return (
            <Box key={`pace-release-${r.n}`} flexDirection="row" flexWrap="wrap" columnGap={2}>
              {named('name', <Text>{`Release ${r.n}${v.names[r.n] ? ` · ${v.names[r.n]}` : ''}`}</Text>)}
              {named('now', <Text color="subtle">{`${x.done} of ${x.plan}${when ? ` · ${when}` : ''}`}</Text>)}
            </Box>
          )
        })}
      </Box>
      {outside ? small('outside', `${outside === 1 ? '1 test was' : `${outside} tests were`} recorded as accepted outside ViD: ${outside === 1 ? 'it counts' : 'they count'} as done, not as pace.`) : null}
      {p.noDay ? small('no-day', `${p.noDay === 1 ? '1 accepted test has' : `${p.noDay} accepted tests have`} no day on record: ${p.noDay === 1 ? 'it counts' : 'they count'} as done from the start.`) : null}
      {p.toPlace ? small('to-place', `${p.toPlace === 1 ? '1 test has no step yet and is' : `${p.toPlace} tests have no step yet and are`} not counted.`) : null}
      {small(
        'what',
        `Accepted means accepted by ViD. ${v.mode === 'auto' ? 'Every day counted, nights and weekends too.' : 'Weekdays only; holidays and leave are not taken out.'} The releases are counted one after another. Opened again: the test's words changed, or it failed after it was accepted. Days are UTC. After its last test a release still has its closing run and your walk.`,
      )}
    </Box>
  )
}
