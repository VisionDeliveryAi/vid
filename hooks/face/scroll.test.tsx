import { expect, mock, test as kit } from 'claude-code/testing'

import { drawConsole } from './console'
import { blankDesk, blankVidDesk, parseConsole } from './consolemodel'
import { sizeOf } from './listdraw'
import { CONSOLE_DATA, DESIGN_STANDING, DRAFT, DRAFT_STANDING, INTERVIEW, INTERVIEW_STANDING, PAUSE1_STANDING, PAUSE2, PAUSE2_STANDING, WORKING_STANDING, consoleAtSize } from './samples'

// LIVE-PANELS §8: a panel that changes while its reader is scrolled down. What a kit can prove of it: each piece of the two consoles has a
// name, its row's or card's own; an entry more changes the pieces it names and leaves the rest as they were; a panel with nothing new to
// draw is not drawn again; a console's new title opens nothing. How the app itself holds the place is the look of §12.

const test = (name: string, body: (...a: any[]) => unknown) => kit(name, { timeoutMs: 120000 }, body as any)

// --- the two consoles drawn alone, with no engine ------------------------------------------------------------------------------------

const KIT = (cols: number, more: object = {}): any => ({
  Box: 'Box', Text: 'Text', Button: 'Button', Input: 'Input', Select: 'Select', Link: 'Link', pic: (source: string, alt: string) => ({ type: 'Svg', props: { source, alt } }),
  cols, px: Math.max(240, Math.min(848, (cols - 4) * 8)), now: NOW, ...more,
})
const NOW = Date.parse('2026-12-16T21:20:30Z')
const on: any = { set: async () => undefined, say: async () => undefined }
const read = (file: any) => parseConsole(JSON.stringify(file)).value!
const draw = (c: ReturnType<typeof read>, desk: object, cols: number, more: object = {}): any =>
  drawConsole(KIT(cols, more), c, { ...(c.vid ? blankVidDesk() : blankDesk()), ...desk } as any, on)
const nameOf = (x: any): string => String(x?.props?.key ?? x?.key ?? '')
const kidsOf = (x: any): any[] => (x?.children ?? x?.props?.children ?? []).flat(9).filter((y: any) => y !== null && y !== undefined && typeof y !== 'boolean')
// the pieces with no name, or with one a piece beside them has: every element that stands beside another, but for the fixed inside of a
// press (its picture and what lies over it) and of a message (its words and the line under them), which never come nor go
const unnamed = (x: any, out: string[] = [], path = ''): string[] => {
  const kids = kidsOf(x).filter(y => typeof y === 'object')
  const fixed = /^(u-|msg-|all-)/.test(nameOf(x)) || /\/(msg|all)-\d+\/\/?$/.test(path)
  if (kids.length > 1 && !fixed) {
    const had = new Set<string>()
    for (const y of kids) {
      const k = nameOf(y)
      if (!k || had.has(k)) out.push(`${path}${y.type} ${k ? `twice ${k}` : `with no name: ${JSON.stringify(y).slice(0, 120)}`}`)
      had.add(k)
    }
  }
  // a name by count is no name
  if (/^p\d+$/.test(nameOf(x))) out.push(`${path}${nameOf(x)}`)
  kids.forEach(y => unnamed(y, out, `${path}${nameOf(y)}/`))
  return out
}
// what each piece draws, by the names above it
const pieces = (x: any, path = '', out: Map<string, string> = new Map()): Map<string, string> => {
  for (const [i, y] of kidsOf(x).entries()) {
    if (typeof y !== 'object') {
      out.set(`${path}#${i}`, String(y))
      continue
    }
    const { children: _, key: _k, ...p } = y.props ?? {}
    const at = `${path}${nameOf(y) || `${y.type}${i}`}/`
    out.set(at, JSON.stringify([y.type, p]))
    pieces(y, at, out)
  }
  return out
}
const words = (x: any, out: string[] = []): string[] => {
  for (const y of kidsOf(x)) {
    if (typeof y !== 'object') out.push(String(y))
    else if (y.type === 'Svg') out.push(...String(y.props.alt).split('\n').filter(s => s.trim()))
    else words(y, out)
  }
  return out
}

// §9's size: nine stages of forty steps, three under way; 1,000 decisions; 600 messages; 300 findings; 85 agents and 200 log entries a
// DevAgent, three of them in ViD's console. `k`: how many entries more stand at the top of each list
const W = (i: number, what: string) => `${what} ${i}: words of the size a real record carries, a sentence long and then some more of it`
const newest = <T,>(n: number, k: number, one: (i: number) => T): T[] => Array.from({ length: n + k }, (_, j) => one(n + k - j))
const boardAt = (k: number) => ({
  ...CONSOLE_DATA.board,
  stages: Array.from({ length: 9 }, (_, n) => ({
    n, name: W(n, 'Stage'), state: n < 2 ? 'closed' : n < 5 ? 'building' : 'later', steps: 40, rung: n < 2 ? 6 : 0, facts: [W(n, 'Fact')],
    waves: n >= 2 && n < 5 ? [0, 1, 2, 3].map(w => ({ wave: w + 1, steps: Array.from({ length: 10 }, (_, j) => ({ id: `S${n}.${w * 10 + j}`, name: W(j, 'Step').slice(0, 48), ticket: 300 + w * 10 + j, state: 'building', after: '', group: ['done', 'ongoing', 'not started'][j % 3], devagent: '', waits: '' })) })) : [],
  })),
  questions: newest(60, k, i => ({ q: `Q${i}`, asked: W(i, 'Asked'), ruling: i % 4 ? W(i, 'Ruling') : 'waiting', open: i % 4 === 0 })),
  done: newest(120, k, i => ({ day: '16 Dec', time: '04:20', text: W(i, 'Done') })),
})
const DEV = (k: number, n = 1000): any => {
  const c: any = consoleAtSize(), like = c.cards
  c.cards = newest(n, k, i => ({ ...like[i % like.length], id: `D-${1000 + i}`, what: W(i, 'A decision'), thisDevAgent: true }))
  c.agents = newest(85, k, i => ({ agent: `builder-${i}`, ticket: 100 + i, job: W(i, 'Job'), min: '12.5', outcome: W(i, 'Outcome') }))
  c.log = newest(200, k, i => ({ day: '16 Dec', time: '05:41', text: W(i, 'Log entry') }))
  c.board = boardAt(k)
  return c
}
// PACE-TAB: seventy days of the history and a day more a change, a test added, taken out or opened again now and then; nine releases
const PACE = (k: number): any => {
  const n = 70 + k, day = (i: number) => new Date(Date.parse('2026-09-08T00:00:00Z') + i * 86400000).toISOString().slice(0, 10)
  const days = Array.from({ length: n }, (_, i) => [day(i), 4 * i, 900 + Math.floor(i / 9), i ? 5 : 0, 0, i && i % 9 === 0 ? 1 : 0, 0, i ? 1 : 0])
  return { from: day(0), noDay: 2, toPlace: 3, days, releases: Array.from({ length: 9 }, (_, r) => ({ n: r, days: days.map(x => [x[0], Math.min(100, Math.max(0, Number(x[1]) - 100 * r)), 100, 1]) })) }
}
const VID = (k: number): any => ({
  format: 1, kind: 'vid', written: '2026-12-16T21:11:00Z', title: 'Big project', repo: 'owner/code', mode: 'auto', project: 'Big project', projectRight: true, boardWhy: '', board: boardAt(k),
  cards: newest(1000, k, i => ({ id: `ROW-${i}`, family: 'AAAAOBP'[i % 7], what: W(i, 'A decision'), who: 'ViD (its newest decision on the row)', why: W(i, 'Why'), when: '2026-12-01T10:00:00Z', module: '', moved: '' })),
  findings: { md: ['# ViD: what waits on the owner', '', '## Held', '', ...newest(40, k, i => [`### ROW-${i}`, '', `- step-${i}, at a1b2c3: ${W(i, 'evidence missing')}`, '']).flat(), '## Findings', '', '| Severity | Tag | Finding |', '|---|---|---|', ...newest(300, k, i => `| high | ROW-${i} | ${W(i, 'A finding')} |`), ''].join('\n'), path: '.vid/decide/queue.html' },
  replans: [], stages: [{ n: 1, name: 'Signing in', candidate: 1, md: `# Stage 1, closed\n\n${W(1, 'Summary')}\n`, path: '.vid/decide/stage/1/1/summary.md' }], completion: null,
  messages: { manual: false, all: newest(600, k, i => ({ k: i, n: 40 + i, kind: 'do', to: 'Ada', say: `Message ${i} asks for its report.`, state: i % 3 ? 'done' : 'not read yet', open: i % 3 === 0, sent: '2026-12-16T12:00:00Z', taken: '', done: '', asked: '', over: i % 3 ? '2026-12-16T14:00:00Z' : '', url: `https://github.com/owner/code/issues/${40 + i}` })) },
  pace: PACE(k),
  devagents: ['core-a', 'core-b', 'core-c'].map(name => ({ name, file: { ...DEV(k, 0), name }, why: '', posted: '2026-12-16T20:00:00Z', read: '2026-12-16T20:00:00Z' })),
})

// every view of the two consoles: the store that opens it
const CARD = CONSOLE_DATA.cards[0]!.id
const FORM = { id: CARD, state: 'checked', toFix: 9, fields: { kind: 'decision', stage: '1', about: [CARD], hold: 'no' }, marks: Object.fromEntries(['kind', 'stage', 'about', 'promise', 'breaks-if', 'saw', 'where', 'evidence', 'proposal', 'same-as', 'hold'].map(k => [k, { ok: false, why: 'not said' }])) }
const DEV_VIEWS: [string, object][] = [
  ['devagent', { tab: 'devagent' }], ['today', { tab: 'today' }], ['today, the hours open', { tab: 'today', hoursOpen: true, hoursWrong: true, hours: 3 }], ['decisions', { tab: 'decisions' }],
  ['decisions, ticked and said', { tab: 'decisions', preset: 'all', ticks: [CARD], hint: 'Tick a decision first.', said: { bulk: { at: '21:20', text: 'watch fine', how: 'sent' } } }],
  ['decisions, none', { tab: 'decisions', search: 'no such words' }], ['project', { tab: 'project' }],
  ['a decision', { tab: 'decisions', open: CARD, hint: 'Write it first.', said: { [CARD]: { at: '21:20', text: 'watch ask', how: 'filled' } } }],
  ['a finding', { tab: 'decisions', open: CARD, finding: true, addOpen: true, hint: 'x', who: { [CARD]: ['no', 'no', 'yes', ''] }, edits: { [CARD]: { kind: 'decision' } }, said: { [CARD]: { at: '21:20', text: 'watch check', how: 'sent' } } }],
  ['a finding, decided here', { tab: 'decisions', open: CARD, finding: true, who: { [CARD]: ['no', 'no', 'no', 'no'] } }],
]
const VID_VIEWS: [string, object][] = [
  ['project', { tab: 'project' }], ['decisions', { tab: 'decisions' }], ['decisions, the second page', { tab: 'decisions', page: 1 }], ['a decision', { tab: 'decisions', open: 'ROW-9' }], ['records', { tab: 'records' }],
  ['progress', { tab: 'progress' }], ['records, moved on', { tab: 'records', parts: { findings: 4 } }], ['devagents', { tab: 'devagents' }], ['messages', { tab: 'messages' }], ['messages, all', { tab: 'messages', msgAll: true, msgPage: 1 }],
]

test('LIVE-PANELS §8 no piece without a name, none named by its count and none twice, on every view of the two consoles', () => {
  const small = (fn: (c: any) => void = () => undefined) => {
    const c = JSON.parse(JSON.stringify(CONSOLE_DATA))
    c.cards[0].decisions = [1, 2, 3, 4, 5, 6].map(i => ({ key: `ben-2026-12-0${i}T06:12:41Z`, text: 'Retry | why: backoff', by: 'ben', reply: i % 2 ? 'taken' : '' }))
    c.cards[0].decide = { ok: true, why: '' }
    c.form = FORM
    fn(c)
    return c
  }
  const bad: string[] = []
  const look = (who: string, file: any, views: [string, object][], more: object = {}) => {
    const c = read(file)
    for (const [name, desk] of views) for (const cols of [120, 56]) bad.push(...unnamed(draw(c, desk, cols, more)).map(x => `${who}, ${name}, ${cols}: ${x}`))
  }
  look('DevAgent', small(), DEV_VIEWS, { noView: { s: 'no view' }, made: 'Decisions made at 21:17 UTC' })
  look('DevAgent in GitHub manual', small(c => { c.mode = 'manual'; c.cardsMore = 40; c.board.stages[1].n = null; c.board.stages[2].n = null }), DEV_VIEWS.slice(1))
  look('DevAgent at size', DEV(0), DEV_VIEWS)
  look('ViD at size', VID(0), VID_VIEWS)
  // the finish date on, with a week of it before today, with all accepted, and while the plan cannot be read
  const far = (fn: (p: any) => void) => { const v = VID(29); fn(v.pace); return v }
  for (const [name, v] of [['dated', far(() => undefined)], ['all accepted', far(p => p.days.forEach((x: any) => (x[2] = x[1])))], ['old', far(p => (p.old = 1))]] as const) look(`ViD, ${name}`, v, [['progress', { tab: 'progress' }]], { kept: 14 })
  // a record that says the same twice: each its own name
  look('ViD, stages with no number and one name', { ...VID(0), board: { ...VID(0).board, stages: ['Imports', 'Imports', 'Imports-2'].map(name => ({ ...VID(0).board.stages[2], n: null, name })) } }, [['project', { tab: 'project' }]])
  look('ViD, the same words twice', { ...VID(0), findings: { md: '# Same\n\nthe same line\n\nthe same line\n\n- one\n- one\n- one\n', path: 'p' } }, [['records', { tab: 'records' }]])
  expect(bad).toEqual([])
})

// thirty changes, an entry more at the top of each list: what may be drawn otherwise under the name it had (on every tab, besides: how many
// messages are open, how many pages there are, and the modules there are to pick from), how many rows the tab holds, and its last line
const grow = (name: string, at: (k: number) => any, desk: object, changes: RegExp, rows: RegExp | null, last: RegExp, more: object = {}) =>
  test(`LIVE-PANELS §8 ${name} at real-data size, thirty changes one after another: the last line drawn each time, and no piece changes but those the change names`, () => {
    const before: Record<number, { was: Map<string, string>; held: number }> = {}
    for (let k = 0; k <= 30; k++) {
      const c = read(at(k))
      for (const cols of [120, 56]) {
        const { was, held } = before[cols] ?? { was: null, held: -1 }
        const tree = draw(c, desk, cols, more)
        const size = sizeOf(tree)
        expect([k, size.pieces <= 1980, size.chars <= 250000]).toEqual([k, true, true])
        if (k === 0) console.log(`§8: ${name}, ${cols} columns: ${size.pieces} pieces, ${size.chars} characters`)
        const said = words(tree)
        expect([k, last.test(said[said.length - 1]!), said[said.length - 1]]).toEqual([k, true, said[said.length - 1]])
        const now = pieces(tree)
        const n = rows ? [...now.keys()].filter(p => rows.test(p)).length : -1
        if (was) {
          const other = [...now].filter(([p, s]) => was.has(p) && was.get(p) !== s).map(([p]) => p).filter(p => !changes.test(p) && !/\/(u-tab-messages|page-of|module)\//.test(p))
          const come = [...now.keys()].filter(p => !was.has(p)).length, gone = [...was.keys()].filter(p => !now.has(p)).length
          expect([name, cols, k, other.slice(0, 5), n === held, come < now.size / 4, gone < now.size / 4]).toEqual([name, cols, k, [], true, true, true])
        }
        before[cols] = { was: now, held: n }
      }
    }
  })
grow('ViD: Project', VID, { tab: 'project' }, /\/pq\//, null, /^\d+ more ›$/)
// what a day more changes: the figures, the chart and its key, the week's line, each release's; the finish date's words come as the days do
grow('ViD: Progress', VID, { tab: 'progress' }, /\/pace-(head|bar|chart|lines|week|said-[a-z]+|wait-\d+|release-\d+)\//, /\/pace-release-\d+\/$/, /^Accepted means accepted by ViD\./, { kept: 14 })
grow('ViD: Decisions', VID, { tab: 'decisions' }, /\/count\//, /\/drow-[^/]+\/$/, /^Next 25 ›$/)
grow('ViD: Findings and summaries', VID, { tab: 'records' }, /\/(u-)?findings-more\//, null, /^Summary 1: |where ViD runs$/)
grow('ViD: DevAgents', VID, { tab: 'devagents' }, /\/(tables|logq)\//, null, /more in the chat$/)
grow('ViD: Messages, All messages open', VID, { tab: 'messages', msgAll: true }, /\/(messages|messages-more-open|messages-more-past|messages-range)\//, /\/all-\d+\/$/, /^Older$/)
grow('DevAgent: DevAgent', k => DEV(k), { tab: 'devagent' }, /\/(tables|logq)\//, null, /more in the chat$/)
// Today numbers its rows, so each row's number moves on, and the rows past the hours are dimmed
grow('DevAgent: Today', k => DEV(k), { tab: 'today', hours: 8 }, /\/(rank|rest)-[^/]+\/|\/u-row-[^/]+\/Svg/, null, /^Today is Decisions with one filter|opens the decision/)
grow('DevAgent: Decisions', k => DEV(k), { tab: 'decisions' }, /\/count\//, /\/drow-[^/]+\/$/, /^Next 25 ›$/)
grow('DevAgent: Project', k => DEV(k), { tab: 'project' }, /\/pq\//, null, /^\d+ more ›$/)

// --- the panel as the engine runs it: what is written, and what is opened --------------------------------------------------------------

const ROOT = '/project'
const T0 = Date.parse('2026-12-16T21:20:00Z')
const MIN = 60000
type Hub = { clock: ReturnType<typeof mock.clock>; files: Record<string, string>; at: Record<string, { body: string; tag: string } | number>; sets: string[]; opens: string[]; panes: { id: string; title: string }[]; refresh: (() => void) | null }
function hubOn(ev: any, files: Record<string, string>, panes: { id: string; title: string }[] = [], store: object = {}): Hub {
  const h: Hub = { clock: mock.clock(ev, { now: T0 }), files, at: {}, sets: [], opens: [], panes, refresh: null }
  mock.store(ev, store as any)
  ev('state.set', { plugin: 'vid' }, (_: any, e: any, next: any) => {
    h.sets.push(e.key)
    return next(e)
  })
  ev('session.root', () => ({ value: ROOT }))
  ev('session.id', () => ({ value: 'sess-A' }))
  ev('session.surfaces', () => ({ value: ['desktop'] }))
  ev('session.version', () => ({ value: { version: '2.1.345', base: '2.1.345' } }))
  ev('session.start', (_: any, e: any) => ({ cwd: e.cwd }))
  ev('fs.exists', (_: any, e: any) => ({ value: e.path in h.files }))
  ev('fs.read', (_: any, e: any) => (e.path in h.files ? { value: h.files[e.path] } : { deny: 'ENOENT' }))
  ev('command.register', () => ({ value: { command: 'vid-panel' } }))
  ev('tool.call', () => ({ result: 'ok' }))
  ev('ui.open', (_: any, e: any) => {
    h.opens.push(e.title)
    const p = h.panes.find(x => x.id === e.id)
    if (p) p.title = e.title
    else h.panes.push({ id: e.id, title: e.title })
    return { value: { isPlaced: true } }
  })
  ev('ui.panes', () => ({ value: h.panes.map(p => ({ isShown: true, isFocused: false, isPlaced: true, ...p })) }))
  // gh, as github.test.tsx's: an answer by its path, "not changed" for the last tag; a number is a refusal's status
  ev('process.run', (_: any, e: any) => {
    const argv: string[] = e.argv, value = (exitCode: number, stdout: string) => ({ value: { exitCode, stdout, stderr: '', isStdoutTruncated: false, isStderrTruncated: false } })
    if (argv[0] === 'sh') {
      h.refresh?.()
      return value(h.refresh ? 0 : 1, '')
    }
    const r = h.at[argv[argv.length - 1]!] ?? 404
    if (typeof r === 'number') return value(1, `HTTP/2.0 ${r} Said\nX-Ratelimit-Remaining: 4000\r\n\r\n{}`)
    const same = argv.includes(`If-None-Match: ${r.tag}`)
    return value(same ? 1 : 0, `HTTP/2.0 ${same ? 304 : 200} OK\nEtag: ${r.tag}\r\nX-Ratelimit-Remaining: 4000\r\n\r\n${same ? '' : r.body}`)
  })
  return h
}
const begin = async ($: any) => $.session.start({ cwd: ROOT, surface: 'desktop', isInteractive: true })
const pass = async (h: Hub, ms: number) => {
  for (let t = 0; t < ms; t += 5000) await h.clock.advance(5000)
}
const PANE = (columns = 120) => ({ plugin: 'vid', component: 'Pane', requestId: 'vid', surface: 'desktop', props: { title: 'ViD', isFocused: false, bodyColumns: columns, placement: 'dock', scroll: { offset: 0, bodyRows: 40 }, view: {} } }) as const
const press = async ($: any, ...keys: string[]) => {
  const ui = await $.ui.mount(PANE())
  for (const key of keys) await ui.press({ key })
  await ui.unmount()
}
const J = (x: unknown, fn: (f: any) => void = () => undefined): string => {
  const c = JSON.parse(JSON.stringify(x))
  fn(c)
  return JSON.stringify(c)
}
const VSMALL = (written: string, title: string, fn: (f: any) => void = () => undefined) => J({ ...VID(0), written, title, project: title, cards: [], messages: null, devagents: [], board: CONSOLE_DATA.board, findings: null, stages: [] }, fn)
const SETTINGS = 'repo: owner/code\nspec-repo: owner/spec\nstate-repo: owner/records\n'
const VFILE = `${ROOT}/.vid/face/console.json`, DFILE = `${ROOT}/.vid-watch/console.json`, SITTING = `${ROOT}/.vid/face/sitting.json`
const project = (file: string, more: Record<string, string> = {}): Record<string, string> => ({ [`${ROOT}/PRD.md`]: '# A product\n', [`${ROOT}/.vid`]: '', [`${ROOT}/.vid/plan/setup`]: 'setup-answered key=github-mode value="auto"\n', [`${ROOT}/.vid/tw/settings`]: SETTINGS, [VFILE]: file, ...more })
const CONSOLE_AT = 'repos/owner/records/contents/console.json?ref=vid-state/console'
const LIST_AT = 'repos/owner/code/git/matching-refs/heads/vid-dev/view-'
const VIEW_AT = 'repos/owner/code/contents/view.json?ref=vid-dev/view-s'
// the values a drawing reads: one written draws the panel again; round, made and titled are read by none
const draws = (h: Hub) => h.sets.filter(k => !['round', 'made', 'titled'].includes(k))

test('LIVE-PANELS §8 a tick with nothing new writes no state: ViD’s console, also with a run going on in the conversation and its own file made again; GitHub’s minute writes one value once', async ($, ev) => {
  const standing = JSON.parse(WORKING_STANDING)
  const h = hubOn(ev, project(VSMALL('2026-12-16T21:10:00Z', 'One'), { [`${ROOT}/.vid/face/standing.json`]: JSON.stringify(standing) }))
  h.at[CONSOLE_AT] = { body: VSMALL('2026-12-16T21:11:00Z', 'One'), tag: '"c1"' }
  h.at[LIST_AT] = { body: '[]', tag: '"l1"' }
  await begin($)
  await pass(h, 10000)
  await $.ui.render(PANE())
  h.sets = []
  // fifty seconds: nothing at all, the minute gone by too
  await pass(h, 50000)
  expect(h.sets).toEqual([])
  // ten minutes: GitHub read ten times, unchanged: the first line's time, once a minute, and no other value
  await pass(h, 10 * MIN)
  expect([draws(h).every(k => k === 'live'), draws(h).length]).toEqual([true, 10])
  // a run in this conversation: its step, its file made again at a save. None of it is drawn while GitHub's copy is
  h.sets = []
  for (let i = 0; i < 6; i++) {
    h.files[`${ROOT}/.vid/face/run.sess-A`] = `running 2026-12-16T21:2${i}:00Z 2026-12-16T21:2${i}:30Z\n`
    h.files[`${ROOT}/.vid/face/standing.json`] = JSON.stringify({ ...standing, next: `step ${i}` })
    h.files[VFILE] = VSMALL(`2026-12-16T21:3${i}:00Z`, 'One', f => (f.cards = [{ id: `ROW-${i}`, what: 'here alone' }]))
    await $.tool.call({ tool: 'Bash', input: {} } as any).catch(() => undefined)
    await pass(h, 5000)
  }
  expect(draws(h).filter(k => k !== 'live')).toEqual([])
  expect(draws(h).length <= 1).toBe(true)
  // the same copy answered under another tag: the minute's one write, no other
  h.at[CONSOLE_AT] = { body: ` ${VSMALL('2026-12-16T21:11:00Z', 'One')}\n`, tag: '"c1b"' }
  await pass(h, MIN)
  h.sets = []
  await pass(h, MIN)
  h.at[CONSOLE_AT] = { body: `${VSMALL('2026-12-16T21:11:00Z', 'One')}  \n`, tag: '"c1c"' }
  h.sets = []
  await pass(h, MIN)
  expect(draws(h)).toEqual(['live'])
  // what GitHub then gives is drawn
  h.at[CONSOLE_AT] = { body: VSMALL('2026-12-16T21:40:00Z', 'One', f => (f.cards = [{ id: 'ROW-7', family: 'A', what: 'from GitHub' }])), tag: '"c2"' }
  await pass(h, 65000)
  await press($, 'tab-decisions')
  expect(words(await $.ui.render(PANE())).join(' ')).toContain('from GitHub')
})

test('LIVE-PANELS §8 GitHub not read, minute after minute, says the same and writes nothing that is drawn; no time of day lost: the day is drawn when it turns', async ($, ev) => {
  const h = hubOn(ev, project(VSMALL('2026-12-16T21:10:00Z', 'One')))
  h.at[CONSOLE_AT] = 502
  // the panel begins at 23:35, twenty-five minutes before the day turns
  await h.clock.advance(135 * MIN)
  await begin($)
  await pass(h, 10000)
  h.sets = []
  await pass(h, 20 * MIN)
  expect(draws(h)).toEqual([])
  expect(words(await $.ui.render(PANE())).join(' ')).toContain("Shown: this folder's copy of 21:10 UTC.")
  await pass(h, 15 * MIN)
  expect(draws(h)).toEqual(['view'])
  expect(words(await $.ui.render(PANE())).join(' ')).toContain("Shown: this folder's copy of 16 Dec 21:10 UTC.")
})

test('LIVE-PANELS §8 a tick with nothing new writes no state: the DevAgent console, a folder with no note, then with one; a refresh’s start and a view unchanged draw nothing', async ($, ev) => {
  const h = hubOn(ev, { [DFILE]: J(CONSOLE_DATA, f => (f.written = '2026-12-16T21:19:00Z')) })
  await begin($)
  await pass(h, 5000)
  h.sets = []
  await pass(h, 10 * MIN)
  expect(h.sets).toEqual([])
  h.files[`${ROOT}/watch-note.txt`] = 'repo: owner/code\nlogin: ben\ndevagent: s\n'
  h.files[DFILE] = J(CONSOLE_DATA, f => (f.written = '2026-12-16T21:30:00Z'))
  h.at[LIST_AT] = { body: JSON.stringify([{ ref: 'refs/heads/vid-dev/view-s', object: { sha: 's1' } }]), tag: '"l1"' }
  h.at[VIEW_AT] = { body: J(CONSOLE_DATA, f => (f.written = '2026-12-16T21:31:00Z')), tag: '"v1"' }
  await pass(h, 10000)
  h.sets = []
  // Decisions on show: the cards made again at five minutes, here by a refresh that changes nothing but fails
  await press($, 'tab-decisions')
  h.sets = []
  await pass(h, 4 * MIN)
  expect([draws(h).every(k => k === 'live'), draws(h).length]).toEqual([true, 4])
  h.sets = []
  await pass(h, 3 * MIN)
  expect([h.sets.includes('made'), draws(h).filter(k => k !== 'live')]).toEqual([true, []])
})

test('LIVE-PANELS §8 a sitting sent while the console is drawn, then another’s draft in its place: the sent one never asks again', async ($, ev) => {
  const asked = JSON.parse(INTERVIEW), sent = { a: {}, w: {}, note: {}, open: {}, noteOpen: {}, only: {}, sentAt: '21:10', sentText: 'x', sentHow: '', raw: false, ids: false, refused: '' }
  const h = hubOn(ev, project(VSMALL('2026-12-16T21:10:00Z', 'One'), { [`${ROOT}/.vid/tw/settings`]: 'repo: owner/code\n', [SITTING]: INTERVIEW, [`${ROOT}/.vid/face/standing.json`]: INTERVIEW_STANDING }), [], { marks: { [`${asked.sitting}|${asked.session}|${asked.written}`]: sent } })
  await begin($)
  await pass(h, 5000)
  const now = async () => words(await $.ui.render(PANE())).join(' ')
  expect([(await now()).includes('ViD console · One'), (await now()).includes(asked.send)]).toEqual([true, false])
  h.files[SITTING] = DRAFT
  h.files[`${ROOT}/.vid/face/standing.json`] = DRAFT_STANDING
  for (let i = 0; i < 4; i++) {
    await pass(h, 5000)
    expect([i, (await now()).includes('ViD console · One'), (await now()).includes(asked.send)]).toEqual([i, true, false])
  }
})

test('LIVE-PANELS §8 what the time alone changes is drawn when it changes: a message’s age on the Messages tab, and on no other', async ($, ev) => {
  const msg = { k: 1, n: 41, kind: 'do', to: 'Ada', say: 'Send the report.', state: 'not read yet', open: true, sent: '2026-12-16T21:10:00Z', taken: '', done: '', asked: '', over: '', url: '' }
  const h = hubOn(ev, project(VSMALL('2026-12-16T21:10:00Z', 'One', f => (f.messages = { manual: false, all: [msg] })), { [`${ROOT}/.vid/tw/settings`]: 'repo: owner/code\n' }))
  await begin($)
  await pass(h, 5000)
  h.sets = []
  await pass(h, 5 * MIN)
  expect(h.sets).toEqual([])
  await press($, 'tab-messages')
  await pass(h, 10000)
  h.sets = []
  await pass(h, 5 * MIN)
  expect(h.sets).toEqual(['view', 'view', 'view', 'view', 'view'])
  expect(words(await $.ui.render(PANE())).join(' ')).toContain('20 min · not read yet')
})

test('LIVE-PANELS §8 a console’s new title opens nothing: it is taken when the console is next opened; a sitting’s title comes and goes as before', async ($, ev) => {
  const h = hubOn(ev, project(VSMALL('2026-12-16T21:10:00Z', 'One')))
  h.at[CONSOLE_AT] = { body: VSMALL('2026-12-16T21:11:00Z', 'One'), tag: '"c1"' }
  h.at[LIST_AT] = { body: '[]', tag: '"l1"' }
  await begin($)
  await pass(h, 10000)
  expect(h.opens).toEqual(['ViD · One'])
  h.at[CONSOLE_AT] = { body: VSMALL('2026-12-16T21:21:00Z', 'Two'), tag: '"c2"' }
  h.files[VFILE] = VSMALL('2026-12-16T21:21:00Z', 'Two')
  await pass(h, 3 * MIN)
  expect(words(await $.ui.render(PANE())).join(' ')).toContain('ViD · ViD console · Two')
  expect([h.opens, h.panes[0]!.title]).toEqual([['ViD · One'], 'ViD · One'])
  await $.command.run({ command: 'vid-panel', args: '' })
  expect(h.opens).toEqual(['ViD · One', 'ViD · Two'])
  // a sitting that waits: its phrase, then the console's title again
  h.files[SITTING] = PAUSE2
  h.files[`${ROOT}/.vid/face/standing.json`] = PAUSE2_STANDING
  await pass(h, 10000)
  const phrase = JSON.parse(PAUSE2).ready
  expect(h.opens).toEqual(['ViD · One', 'ViD · Two', phrase])
  delete h.files[SITTING]
  await pass(h, 10000)
  expect(h.opens).toEqual(['ViD · One', 'ViD · Two', phrase, 'ViD · Two'])
  await pass(h, 2 * MIN)
  expect(h.opens.length).toBe(4)
})

test('LIVE-PANELS §8 the DevAgent console’s new name opens nothing either, until it is next opened', async ($, ev) => {
  const h = hubOn(ev, { [DFILE]: J(CONSOLE_DATA) })
  await begin($)
  h.files[DFILE] = J(CONSOLE_DATA, f => (f.name = 'core-b'))
  await pass(h, MIN)
  expect([h.opens, words(await $.ui.render(PANE())).join(' ').includes('core-b')]).toEqual([['DevAgent s'], true])
  await $.command.run({ command: 'vid-panel', args: '' })
  expect(h.opens).toEqual(['DevAgent s', 'DevAgent core-b'])
})

// local develop's panel, drawn as before LIVE-PANELS part 5: each view's whole tree, hashed (but for a press's handle), taken from fe155840; taken again
// where the map's stops got the names that begin with their phase, nothing of the panel's own changed
const hashOf = (s: string): string => {
  let h1 = 0xdeadbeef, h2 = 0x41c6ce57
  for (let i = 0; i < s.length; i++) {
    h1 = Math.imul(h1 ^ s.charCodeAt(i), 2654435761)
    h2 = Math.imul(h2 ^ s.charCodeAt(i), 1597334677)
  }
  return `${s.length}-${(h2 >>> 0).toString(16)}-${(h1 >>> 0).toString(16)}`
}
const AT_BASE: Record<string, string> = {
  'none-120': '1094-6d178bba-929a33e2',
  'none-56': '1094-6d178bba-929a33e2',
  'interview-120': '17578-b2f62cb6-ca22b9c6',
  'interview-56': '16073-6be17417-ebed8ebf',
  'draft-120': '11828-7a59a465-287ef94d',
  'draft-56': '10323-34341d18-eff3c8c',
  'pause 1-120': '11573-40716a3c-830216b8',
  'pause 1-56': '10068-2731c8bd-9739e6e9',
  'pause 2-120': '37943-6da25768-4838f068',
  'pause 2-56': '36438-bc740452-1eb4edee',
  'design-120': '11562-b0cef903-a55abdeb',
  'design-56': '10057-78573554-73940cdc',
  'working-120': '11759-af3c83b2-4caadd6',
  'working-56': '10254-aea6f1bd-b7823601',
  writes: 'view,view',
  opens: 'Your questions are ready / ViD / The gaps are ready for you / ViD',
}
test('LIVE-PANELS §8 local develop’s panel is drawn as at the base, writes its minute and is titled as it was', async ($, ev) => {
  const h = hubOn(ev, { [`${ROOT}/PRD.md`]: '# A product\n', [`${ROOT}/.vid`]: '' })
  await begin($)
  const got: Record<string, string> = {}
  for (const [name, standing, sitting] of [['none', '', ''], ['interview', INTERVIEW_STANDING, INTERVIEW], ['draft', DRAFT_STANDING, DRAFT], ['pause 1', PAUSE1_STANDING, ''], ['pause 2', PAUSE2_STANDING, PAUSE2], ['design', DESIGN_STANDING, ''], ['working', WORKING_STANDING, '']] as const) {
    for (const [p, s] of [[`${ROOT}/.vid/face/standing.json`, standing], [SITTING, sitting]] as const) {
      if (s) h.files[p] = s
      else delete h.files[p]
    }
    h.files[`${ROOT}/.vid/face/run.sess-A`] = 'running 2026-12-16T21:00:00Z 2026-12-16T21:10:00Z\n'
    await pass(h, 30000)
    for (const cols of [120, 56]) got[`${name}-${cols}`] = hashOf(JSON.stringify(await $.ui.render(PANE(cols)), (k, v) => (k === 'handle' ? undefined : v)))
  }
  h.sets = []
  await pass(h, 2 * MIN)
  got.writes = h.sets.join()
  got.opens = h.opens.join(' / ')
  expect(JSON.stringify(got, null, 1)).toBe(JSON.stringify(AT_BASE, null, 1))
})
