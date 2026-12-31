import { expect } from 'claude-code/testing'

import { blankDesk, blankVidDesk, parseConsole, pathWords, tabsOf } from './consolemodel'
import { parseList } from './list'
import { sizeOf } from './listdraw'
import { CONSOLE_DATA, DESIGN_DECISION, DESIGN_FORM, consoleAtSize, INTERVIEW, INTERVIEW_STANDING, WORKING_STANDING, LIST_DATA } from './samples'
import { ROOT, world, PANE, start, texts, utc, NOW, RUNNING, STOPPED, test, edited, item, SETUP, withBacklog, allDone, LIST, listed, drawn, startKept, reread, APP_DRAWS, measure, inBounds, ofPlan, keysOf, walkWords, treeOf, seen, picsOf, type World, type Log } from './world'

// ---------------------------------------------------------------------------------------------------------------------------
// EW-6: the DevAgent console, in a watch session alone (a folder with no .vid and no PRD.md, holding .vid-watch/console.json).
// The console is the approved design's pictures, with the panel's Buttons, Inputs and Selects where the design has its controls:
// what it says is read from both, the words its Texts and Buttons draw and the words its pictures draw (each picture's alt).
const CONS = (fn: (c: any) => void = () => undefined): string => edited(JSON.stringify(CONSOLE_DATA), fn)
const watching = (fn?: (c: any) => void, w: World = {}): World => ({ vid: false, console: CONS(fn), ...w })
const BAR = 'ViD · DevAgent console · s · ben'
const tab = async ($: any, name: string) => {
  const ui = await $.ui.mount(PANE('desktop', 120))
  await ui.press({ key: `tab-${name}` })
  await ui.unmount()
}
const openCard = async (ui: any, id: string) => {
  await ui.press({ key: 'tab-decisions' })
  await ui.press({ key: 'preset-all' })
  await ui.press({ key: `row-${id}` })
}
const countLine = async ($: any): Promise<string> => (await seen($)).all.find(t => / of \d+ · sorted by strongest flag/.test(t)) ?? ''
const rowsShown = async (ui: any): Promise<string[]> => (await keysOf(ui, 'Button')).filter(k => k.startsWith('row-')).map(k => k.slice(4))
const MINE = ['si ROW-33@#57', 'D-112', 'ac#64', 'si ROW-51@#72', 'ac#61 ROW-40', 'q#41:3', 'D-121', 'D-020', 'pr#80.1']

test('EW-6 the console opens by itself once in a watch folder, titled for the DevAgent; Watch with no name; never on the terminal', async ($, on) => {
  const log = await start($, on, watching())
  expect(log.opens).toHaveLength(1)
  expect(log.opens[0].title).toBe('DevAgent s')
  expect(log.opens[0].focus).toBeUndefined()
  await $.tool.call({ tool: 'Bash', input: {} } as any).catch(() => undefined)
  await $.turn.complete({ answer: 'done', stop: 'stop' } as any).catch(() => undefined)
  expect(log.opens).toHaveLength(1)
  expect((await seen($)).all.includes(BAR)).toBe(true)
  expect(log.writes).toHaveLength(0)
})

test('EW-6 with no DevAgent name the console opens titled Watch', async ($, on) => {
  const log = await start($, on, watching(c => (c.name = '')))
  expect(log.opens.map(o => o.title)).toEqual(['Watch'])
})

test('EW-6 the console does not open by itself outside the desktop app', async ($, on) => {
  const log = await start($, on, watching(undefined, { surfaces: ['terminal'] }))
  expect(log.opens).toHaveLength(0)
})

const ownersPanel = async ($: any, log: Log) => {
  expect(log.opens.some(o => /DevAgent/.test(o.title ?? ''))).toBe(false)
  expect((await seen($)).has('DevAgent console')).toBe(false)
  const ui = await $.ui.mount(PANE('desktop', 120))
  expect((await keysOf(ui, 'Button')).some(k => k.startsWith('tab-'))).toBe(false)
  await ui.unmount()
}

test('EW-6 a ViD project folder (.vid) holding a console file draws the owner’s panel, never the console', async ($, on) => {
  await ownersPanel($, await start($, on, { console: CONS() }))
})

test('EW-6 a ViD project folder (PRD.md) holding a console file draws the owner’s panel, never the console', async ($, on) => {
  await ownersPanel($, await start($, on, { vid: false, prd: true, console: CONS() }))
})

test('EW-6 with no console file nothing of the console shows', async ($, on) => {
  const log = await start($, on, { vid: false })
  expect(log.opens).toHaveLength(0)
  const ui = await $.ui.mount(PANE('desktop', 120))
  expect(await ui.find({ type: 'Text', text: 'No ViD project here' })).toBeDefined()
  await ui.unmount()
  expect((await seen($)).has('DevAgent console')).toBe(false)
})

test('EW-6 a console file it cannot read is said in one line, never drawn half', async ($, on) => {
  const log = await start($, on, { vid: false, console: '{"format":1,' })
  expect((await seen($)).all.includes('The console’s file could not be read.')).toBe(true)
  let ui = await $.ui.mount(PANE('desktop', 120))
  expect((await keysOf(ui, 'Button')).some(k => k.startsWith('tab-'))).toBe(false)
  await ui.unmount()
  log.files[`${ROOT}/.vid-watch/console.json`] = CONS(c => (c.format = 2))
  await reread($)
  expect((await seen($)).all.includes('The console’s file is of format 2; this panel reads format 1.')).toBe(true)
})

test('EW-6 the four tabs in the design’s order, Project only with the project right', async ($, on) => {
  const log = await start($, on, watching())
  let ui = await $.ui.mount(PANE('desktop', 120))
  expect((await keysOf(ui, 'Button')).filter(k => k.startsWith('tab-'))).toEqual(['tab-devagent', 'tab-today', 'tab-decisions', 'tab-project'])
  const { all } = await seen($)
  expect(['DevAgent s', 'Today', 'Decisions', 'Project'].map(t => all.indexOf(t))).toEqual([...['DevAgent s', 'Today', 'Decisions', 'Project'].map(t => all.indexOf(t))].sort((a, b) => a - b))
  // every view carries the same tab bar and the window's bar
  for (const name of ['today', 'decisions', 'project', 'devagent']) {
    await ui.press({ key: `tab-${name}` })
    expect((await keysOf(ui, 'Button')).filter(k => k.startsWith('tab-'))).toEqual(['tab-devagent', 'tab-today', 'tab-decisions', 'tab-project'])
    expect((await seen($)).all.includes(BAR)).toBe(true)
  }
  await ui.unmount()
  log.files[`${ROOT}/.vid-watch/console.json`] = CONS(c => (c.projectRight = false))
  await reread($)
  ui = await $.ui.mount(PANE('desktop', 120))
  expect((await keysOf(ui, 'Button')).filter(k => k.startsWith('tab-'))).toEqual(['tab-devagent', 'tab-today', 'tab-decisions'])
  await ui.unmount()
  expect(log.submits).toHaveLength(0)
})

test('EW-6 in GitHub manual there is no DevAgent tab and no Decide; it opens on Today', async ($, on) => {
  await start($, on, watching(c => (c.mode = 'manual')))
  const ui = await $.ui.mount(PANE('desktop', 120))
  expect((await keysOf(ui, 'Button')).filter(k => k.startsWith('tab-'))).toEqual(['tab-today', 'tab-decisions', 'tab-project'])
  expect((await seen($)).has('I have 3 hours')).toBe(true)
  await openCard(ui, 'pr#80.1')
  expect((await keysOf(ui, 'Button')).includes('decide')).toBe(false)
  expect((await seen($)).all.some(t => t.startsWith('Decide'))).toBe(false)
  await ui.press({ key: 'raise' })
  for (const k of [1, 2, 3, 4]) await ui.press({ key: `t${k}-no` })
  expect((await keysOf(ui, 'Button')).includes('decide')).toBe(false)
  expect((await seen($)).all.some(t => t.startsWith('Decide'))).toBe(false)
  await ui.unmount()
})

test('EW-6 DevAgent: the head, the seven tiles, both boxes, the ticket cards and their rungs, the tables, the log, the questions and the notes', async ($, on) => {
  const log = await start($, on, watching())
  const { all, at, has } = await seen($)
  // the head
  for (const t of ['DevAgent s', 'lanes notify and jobs · kept by ben · job board, stage 2', CONSOLE_DATA.about, 'as of 28 Nov, 06:10 UTC', 'notes on GitHub: saved 06:02 ✓']) expect([t, has(t)]).toEqual([t, true])
  // the seven tiles, in order, the last opening Today
  const tiles = ['Tickets held', 'Merged', 'Agents started', 'Reported runs', 'Questions', 'Lost runs', 'New for you']
  expect(tiles.map(t => all.indexOf(t)).every((x, i, a) => x >= 0 && (i === 0 || x > a[i - 1]))).toBe(true)
  for (const t of ['1 open', 'of 3', '~70 test min', '5 answered', 'Today ›']) expect([t, all.includes(t)]).toEqual([t, true])
  // both boxes, in order
  expect(at('HAPPENING NOW')).toBeLessThan(at('EXPECTED NEXT'))
  for (const t of [...CONSOLE_DATA.now, ...CONSOLE_DATA.next]) expect([t, has(t)]).toEqual([t, true])
  // the ticket cards: open first, eleven rungs each, each rung's record as the design says it
  expect(at('S2.5 · TICKET #79 · PR #80')).toBeLessThan(at('S2.3 · TICKET #70 · PR #71'))
  for (const t of ['building', 'Claimed', 'Tests · 4c2e', 'Red run · 7 red', 'Tests untouched', 'Builder · b3e2', 'Untouched ✓', 'Head run · 61 passed', 'Fault · caught', 'Grade · 1 note it', 'Ask · accepted', 'Merged · 3f2a', '9 rows. 2 questions, both answered from the spec. Base 9c1e04a.']) expect([t, has(t)]).toEqual([t, true])
  // the tables, the log by day, the questions and the notes
  for (const t of ['AGENTS STARTED', 'REPORTED RUNS', 'builder-14', 'running', 'pr-80-4c2e-1', '7 red, as expected', 'LOG', '28 NOV', '27 NOV', '05:41', '#70 merged (PR #71); 2 decisions recorded', '8 more ›', 'QUESTIONS POSTED', 'WAITING', 'ANSWERED', '#79 · TA', '3 more ›', 'STAND-IN NOTES AND WORKAROUNDS', 'stand-in', 'workaround', 'change', CONSOLE_DATA.standIns[2].text]) expect([t, has(t)]).toEqual([t, true])
  expect(has('A question the work went on from with a default is also a decision: its review lives in Decisions.')).toBe(true)
  // the tile opens Today, with no line sent
  const ui = await $.ui.mount(PANE('desktop', 120))
  await ui.press({ key: 'tile-today' })
  await ui.unmount()
  expect((await seen($)).has('I have 3 hours')).toBe(true)
  expect(log.submits).toHaveLength(0)
})

test('EW-6 DevAgent: the notes chip turns warm with the reason while the notes are not saved', async ($, on) => {
  await start($, on, watching(c => (c.notes = { saved: '2026-11-27T22:00:00Z', behind: true, why: 'the notes branch was refused' })))
  expect((await seen($)).has('notes on GitHub: saved 27 Nov 22:00 · not saved since: the notes branch was refused')).toBe(true)
})

test('EW-6 Today: the ranking from the file, the cut at 3 hours after the third row, five dimmed rows; the hours kept in the panel', async ($, on) => {
  const log = await start($, on, watching())
  const ui = await $.ui.mount(PANE('desktop', 120))
  await ui.press({ key: 'tab-today' })
  const { all, at, has } = await seen($)
  expect(has('DevAgent s · lanes notify, jobs · its tickets, plus what reaches every lane (a stand-in, a known limit, a repeated class)')).toBe(true)
  for (const t of ['I have 3 hours', 'lanes notify, jobs', 'new since I last checked 9']) expect([t, has(t)]).toEqual([t, true])
  // this DevAgent's tickets plus what reaches every lane, in the file's order: three above the cut, five dimmed, no more
  expect(await rowsShown(ui)).toEqual(MINE.slice(0, 8))
  const cut = at('fits your 3 hours ↑ · below, for when there is more time')
  expect(cut).toBeGreaterThan(at('Client address taken'))
  expect(cut).toBeLessThan(at('Payment provider'))
  for (const [i, id] of MINE.slice(0, 8).entries()) expect([id, JSON.stringify(await ui.find({ type: 'Box', key: `rank-${id}` })).includes('opacity=\\"0.62')]).toEqual([id, i >= 3])
  // the columns: rank, decision, why check, family, module, size, checked
  for (const t of ['#', 'Decision', 'Why check', 'Family', 'Module', 'Size', 'Checked', 'ana: doubt', '1 stand-in', '6 no reason', '7 moved', '10 costly to undo']) expect([t, all.includes(t)]).toEqual([t, true])
  // the hours: a one-line box, kept in the panel, no line sent
  await ui.press({ key: 'hours' })
  const box: any = await ui.find({ type: 'Input', key: 'hours-words' })
  expect(box?.props?.rows ?? 1).toBe(1)
  await ui.input({ key: 'hours-words', text: '20' })
  expect((await seen($)).has('I have 20 hours')).toBe(true)
  expect(await rowsShown(ui)).toEqual(MINE)
  await ui.unmount()
  expect(log.submits).toHaveLength(0)
  expect(log.writes).toHaveLength(0)
})

test('EW-6 Decisions: the saved filters, the field filters and the search narrow the list together; the count; the empty line', async ($, on) => {
  const log = await start($, on, watching())
  const ui = await $.ui.mount(PANE('desktop', 120))
  await ui.press({ key: 'tab-decisions' })
  expect(await countLine($)).toBe('9 of 11 · sorted by strongest flag, then your modules, then newest')
  expect((await keysOf(ui, 'Button')).filter(k => k.startsWith('preset-'))).toEqual(['preset-mine', 'preset-unchecked', 'preset-doubt', 'preset-new', 'preset-all'])
  expect((await seen($)).all.filter(t => ['This DevAgent', 'Not checked', 'Doubts open', 'New since I last checked', 'All lanes'].includes(t))).toHaveLength(5)
  const each: [string, string[]][] = [
    ['preset-all', CONSOLE_DATA.cards.map(c => c.id)],
    ['preset-doubt', ['si ROW-33@#57']],
    ['preset-new', ['si ROW-33@#57', 'D-112', 'ac#64', 'si ROW-51@#72']],
    ['preset-unchecked', ['D-112', 'ac#64', 'si ROW-51@#72', 'ac#61 ROW-40', 'q#41:3', 'D-121', 'pr#80.1']],
    ['preset-mine', MINE],
  ]
  for (const [k, ids] of each) {
    await ui.press({ key: k })
    expect([k, await rowsShown(ui)]).toEqual([k, ids])
  }
  // the design's four field filters, each a list to pick one from, `any` first
  expect(await keysOf(ui, 'Select')).toEqual(['family', 'flag', 'module', 'size'])
  const family: any = await ui.find({ type: 'Select', key: 'family' })
  expect(family.props.options.map((o: any) => o.label)).toEqual(['any', 'product', 'build', 'test', 'acceptance', 'owner’s'])
  const flag: any = await ui.find({ type: 'Select', key: 'flag' })
  expect(flag.props.options.map((o: any) => o.label).slice(0, 3)).toEqual(['any', '1 stand-in', '2 accepted short'])
  await ui.select({ key: 'family', value: 'B' })
  expect(await rowsShown(ui)).toEqual(['D-112', 'pr#80.1'])
  await ui.select({ key: 'flag', value: '6' })
  expect(await rowsShown(ui)).toEqual(['D-112', 'pr#80.1'])
  await ui.select({ key: 'module', value: 'notify' })
  expect(await rowsShown(ui)).toEqual(['pr#80.1'])
  await ui.select({ key: 'module', value: 'any' })
  await ui.select({ key: 'size', value: 'read' })
  expect(await rowsShown(ui)).toEqual(['D-112', 'pr#80.1'])
  const search: any = await ui.find({ type: 'Input', key: 'search' })
  expect(search?.props?.rows).toBe(1)
  await ui.input({ key: 'search', text: 'retries' })
  expect(await rowsShown(ui)).toEqual(['pr#80.1'])
  expect(await countLine($)).toBe('1 of 11 · sorted by strongest flag, then your modules, then newest')
  await ui.input({ key: 'search', text: 'D-112' })
  expect(await rowsShown(ui)).toEqual(['D-112'])
  await ui.input({ key: 'search', text: 'nothing like this' })
  expect(await rowsShown(ui)).toEqual([])
  expect((await seen($)).has('No decision matches these filters. Clear one to see more.')).toBe(true)
  await ui.unmount()
  expect(log.submits).toHaveLength(0)
})

test('EW-6 Decisions: 25 rows a page, the page’s buttons send nothing; two ticks and Log fine send one line naming both ids', async ($, on) => {
  const log = await start($, on, watching(c => Object.assign(c, { cards: consoleAtSize().cards })))
  const ui = await $.ui.mount(PANE('desktop', 120))
  await ui.press({ key: 'tab-decisions' })
  await ui.press({ key: 'preset-all' })
  const first = await rowsShown(ui)
  expect(first).toHaveLength(25)
  expect(first[0]).toBe('D-1000')
  await ui.press({ key: 'page-next' })
  const second = await rowsShown(ui)
  expect(second).toHaveLength(25)
  expect(second[0]).toBe('D-1025')
  await ui.press({ key: 'page-prev' })
  expect((await rowsShown(ui))[0]).toBe('D-1000')
  expect(log.submits).toHaveLength(0)
  // the ticks: kept in the panel; the bulk bar, as the design draws it, counts them
  expect((await seen($)).all.includes('0 selected')).toBe(true)
  await ui.press({ key: 'tick-D-1001' })
  expect((await seen($)).all.includes('1 selected')).toBe(true)
  await ui.press({ key: 'tick-D-1003' })
  expect((await seen($)).all.includes('☑')).toBe(true)
  expect((await seen($)).all.includes('2 selected')).toBe(true)
  expect(log.submits).toHaveLength(0)
  await ui.press({ key: 'log-fine' })
  expect(log.submits).toEqual(['watch fine D-1001 D-1003'])
  expect(log.asUser).toEqual([true])
  expect((await seen($)).all.includes('0 selected')).toBe(true)
  await ui.press({ key: 'tick-D-1002' })
  await ui.press({ key: 'tick-D-1004' })
  await ui.press({ key: 'clear' })
  expect((await seen($)).all.includes('0 selected')).toBe(true)
  // with nothing ticked, Log fine says so and sends nothing
  await ui.press({ key: 'log-fine' })
  expect(log.submits).toHaveLength(1)
  await ui.unmount()
  expect(log.writes).toHaveLength(0)
})

test('EW-6 a row opens its decision with no line sent; Back returns to the list with its filters kept', async ($, on) => {
  const log = await start($, on, watching())
  const ui = await $.ui.mount(PANE('desktop', 120))
  await ui.press({ key: 'tab-decisions' })
  await ui.select({ key: 'family', value: 'B' })
  const before = await countLine($)
  await ui.press({ key: 'row-D-112' })
  const { all, has } = await seen($)
  expect(log.submits).toHaveLength(0)
  for (const t of ['‹ Back to the list', 'Build · D-112 · decided by builder · recorded at the merge of #57 · not checked', 'Mail queued in a table, sent by a job every 5 seconds', 'FOR A BUILD DECISION, ASK:', 'Is it held by a row?', 'partly: ROW-33 only against a stand-in', 'WHERE IT CAME FROM, AND WHAT BUILDS ON IT', '← commit 3f2a   Role: builder', 'Rows', '1 on a stand-in', 'Merged on it', 'Steps to come', 'Modules depend', 'why', 'not given']) expect([t, has(t)]).toEqual([t, true])
  expect(all.includes('overlaps')).toBe(false)
  const note: any = await ui.find({ type: 'Input', key: 'note-D-112' })
  expect([note?.props?.rows, note?.props?.placeholder, note?.props?.submitLabel]).toEqual([2, 'In your own words', undefined])
  expect(has('A note, or a question optional for Fine and Doubt; your question for Ask')).toBe(true)
  await ui.press({ key: 'back' })
  expect(await countLine($)).toBe(before)
  expect(await rowsShown(ui)).toEqual(['D-112', 'pr#80.1'])
  await ui.unmount()
  expect(log.submits).toHaveLength(0)
})

test('EW-6 Decide is drawn off on another DevAgent’s or a merged ticket, and on with its own', async ($, on) => {
  await start($, on, watching())
  const ui = await $.ui.mount(PANE('desktop', 120))
  for (const [id, why] of [['D-112', '#57 is merged'], ['pr#63.1', '#62 is held by DevAgent t']]) {
    await openCard(ui, id)
    expect((await keysOf(ui, 'Button')).includes('decide')).toBe(false)
    expect((await seen($)).all.includes(`Decide · not here: ${why}`)).toBe(true)
    await ui.press({ key: 'back' })
  }
  await openCard(ui, 'pr#80.1')
  expect((await keysOf(ui, 'Button')).includes('decide')).toBe(true)
  expect((await seen($)).has('Your decision what, and why; it goes to DevAgent s')).toBe(true)
  expect(await ui.find({ type: 'Input', key: 'note-pr#80.1' })).toBeDefined()
  await ui.unmount()
})

test('EW-6 Fine, Doubt, Ask, Probe and Decide each send their one line, as the person', async ($, on) => {
  const log = await start($, on, watching())
  const ui = await $.ui.mount(PANE('desktop', 120))
  await openCard(ui, 'pr#80.1')
  expect((await keysOf(ui, 'Button')).filter(k => ['fine', 'doubt', 'ask', 'probe', 'decide', 'raise'].includes(k))).toEqual(['fine', 'doubt', 'ask', 'probe', 'decide', 'raise'])
  await ui.input({ key: 'note-pr#80.1', text: 'the record answers it' })
  expect(log.submits).toHaveLength(0)
  await ui.press({ key: 'fine' })
  expect(log.submits).toEqual(['watch fine pr#80.1 — the record answers it'])
  await ui.input({ key: 'note-pr#80.1', text: 'not settled yet' })
  await ui.press({ key: 'doubt' })
  expect(log.submits[1]).toBe('watch doubt pr#80.1 — not settled yet')
  await ui.input({ key: 'note-pr#80.1', text: 'Does the spec give a retry count?' })
  await ui.press({ key: 'ask' })
  expect(log.submits[2]).toBe('watch ask pr#80.1 — Does the spec give a retry count?')
  await ui.press({ key: 'probe' })
  expect(log.submits[3]).toBe('watch probe pr#80.1')
  await ui.input({ key: 'note-pr#80.1', text: 'Retry three times, after 2, 4 and 8 seconds | why: the provider asks for backoff' })
  await ui.press({ key: 'decide' })
  expect(log.submits[4]).toBe('watch decide pr#80.1 — Retry three times, after 2, 4 and 8 seconds | why: the provider asks for backoff')
  expect(log.submits).toHaveLength(5)
  expect(log.asUser).toEqual([true, true, true, true, true])
  await ui.unmount()
  expect(log.writes).toHaveLength(0)
})

test('EW-6 the finding page: four noes offer Decide, a yes names who decides; Draft and Check send their lines with the fields', async ($, on) => {
  const log = await start($, on, watching())
  const ui = await $.ui.mount(PANE('desktop', 120))
  await openCard(ui, 'pr#80.1')
  await ui.press({ key: 'raise' })
  let s = await seen($)
  for (const t of ['‹ Back to the decision', 'New finding · from pr#80.1', 'Who decides this?']) expect([t, s.has(t)]).toEqual([t, true])
  for (const k of [1, 2, 3, 4]) await ui.press({ key: `t${k}-no` })
  expect((await keysOf(ui, 'Button')).includes('decide')).toBe(true)
  await ui.press({ key: 't2-yes' })
  expect((await seen($)).all.some(t => t.startsWith('The owner decides (T2): this is a finding.'))).toBe(true)
  expect((await keysOf(ui, 'Button')).includes('decide')).toBe(false)
  await ui.press({ key: 'back-finding' })
  await ui.press({ key: 'back' })
  // on merged work, four noes still draw Decide off
  await openCard(ui, 'D-112')
  await ui.press({ key: 'raise' })
  for (const k of [1, 2, 3, 4]) await ui.press({ key: `t${k}-no` })
  expect((await keysOf(ui, 'Button')).includes('decide')).toBe(false)
  expect((await seen($)).all.includes('Decide · not here: #57 is merged')).toBe(true)
  await ui.press({ key: 't1-yes' })
  expect(log.submits).toHaveLength(0)
  await ui.press({ key: 'draft' })
  expect(log.submits).toEqual(['watch draft D-112'])
  await ui.press({ key: 'kind-defect' })
  await ui.input({ key: 'field-saw', text: 'mail waits after a deploy' })
  await ui.input({ key: 'field-promise', text: 'an applicant is told within a minute' })
  await ui.input({ key: 'field-breaksIf', text: 'nobody is told' })
  expect(log.submits).toHaveLength(1)
  await ui.press({ key: 'check' })
  expect(log.submits).toHaveLength(2)
  const lines = log.submits[1].split('\n')
  expect(lines[0]).toBe('watch check D-112')
  expect(lines.slice(1).map(l => l.split(':')[0])).toEqual(['kind', 'stage', 'about', 'promise', 'breaks-if', 'saw', 'where', 'evidence', 'proposal', 'same-as', 'hold'])
  for (const l of ['kind: defect', 'saw: mail waits after a deploy', 'breaks-if: nobody is told', 'about: D-112', 'hold: no', 'where: 3f2a']) expect([l, lines.includes(l)]).toEqual([l, true])
  // Open the issue is off until a check has passed every field
  expect((await keysOf(ui, 'Button')).includes('open-issue')).toBe(false)
  expect((await seen($)).all.some(t => t.startsWith('Open the issue · '))).toBe(true)
  await ui.unmount()
  expect(log.writes).toHaveLength(0)
})

test('EW-6 the finding page: the marks from the file show ✓ or ✗ beside each field; Open the issue opens only once every field passed', async ($, on) => {
  const fields = { kind: 'defect', stage: '2', hold: 'no', about: ['D-112', 'ROW-33'], saw: 'nothing restarts the mail job, see jobs/mail_worker', promise: 'an applicant is told within a minute', breaksIf: 'mail waits after a deploy', proposal: '', evidence: 'probe on ben’s log, attempt 1: confirmed', where: 'commit 3f2a', sameAs: 'none' }
  const ok = { ok: true, why: '' }
  const log = await start($, on, watching(c => (c.form = { id: 'D-112', state: 'checked', toFix: 1, fields, marks: { kind: ok, saw: { ok: false, why: 'a file path belongs in where; say it in product words here' }, promise: ok, breaksIf: ok } })))
  let ui = await $.ui.mount(PANE('desktop', 120))
  await openCard(ui, 'D-112')
  await ui.press({ key: 'raise' })
  const s = await seen($)
  expect(s.all.includes('✗ a file path belongs in where; say it in product words here')).toBe(true)
  expect(s.all.filter(t => t === '✓').length).toBeGreaterThan(1)
  expect(s.all.includes('Open the issue · 1 field to fix')).toBe(true)
  expect((await keysOf(ui, 'Button')).includes('open-issue')).toBe(false)
  const saw: any = await ui.find({ type: 'Input', key: 'field-saw' })
  expect(saw?.props?.value).toBe(fields.saw)
  const strip = picsOf(await treeOf($)).map(p => p.alt).find(a => a.startsWith('The form:'))
  expect(strip).toBe('The form: drafted, checked, 1 field to fix')
  await ui.unmount()
  log.files[`${ROOT}/.vid-watch/console.json`] = CONS(c => (c.form = { id: 'D-112', state: 'checked', toFix: 0, fields: { ...fields, saw: 'nothing restarts the mail job after a deploy' }, marks: { kind: ok, saw: ok, promise: ok, breaksIf: ok } }))
  await reread($)
  ui = await $.ui.mount(PANE('desktop', 120))
  expect((await keysOf(ui, 'Button')).includes('open-issue')).toBe(true)
  await ui.press({ key: 'open-issue' })
  expect(log.submits).toHaveLength(1)
  expect(log.submits[0].split('\n')[0]).toBe('watch open-issue D-112')
  expect(log.submits[0]).toContain('\nsaw: nothing restarts the mail job after a deploy\n')
  expect(log.submits[0]).toContain('\nabout: D-112, ROW-33\n')
  await ui.unmount()
})

test('EW-6 typing goes through Input alone, and what is typed stays in the panel until a press', async ($, on) => {
  const log = await start($, on, watching())
  const ui = await $.ui.mount(PANE('desktop', 120))
  const inputs: Record<string, string[]> = {}
  inputs.devagent = await keysOf(ui, 'Input')
  await ui.press({ key: 'tab-today' })
  await ui.press({ key: 'hours' })
  inputs.today = await keysOf(ui, 'Input')
  await ui.press({ key: 'tab-decisions' })
  await ui.press({ key: 'preset-all' })
  await ui.press({ key: 'tick-D-112' })
  await ui.press({ key: 'tick-D-121' })
  inputs.decisions = await keysOf(ui, 'Input')
  await ui.press({ key: 'row-pr#80.1' })
  inputs.decision = await keysOf(ui, 'Input')
  await ui.input({ key: 'note-pr#80.1', text: 'kept words' })
  await ui.press({ key: 'raise' })
  await ui.press({ key: 'about-add' })
  inputs.finding = await keysOf(ui, 'Input')
  await ui.press({ key: 'tab-project' })
  inputs.project = await keysOf(ui, 'Input')
  expect(inputs).toEqual({ devagent: [], today: ['hours-words'], decisions: ['search'], decision: ['note-pr#80.1'], finding: ['field-saw', 'field-promise', 'field-breaksIf', 'about-new'], project: [] })
  // a tab goes to its view; the decision opened again still holds the words; nothing was sent or written
  await ui.press({ key: 'tab-decisions' })
  expect(await ui.find({ type: 'Input', key: 'note-pr#80.1' })).toBeUndefined()
  await ui.press({ key: 'row-pr#80.1' })
  const note: any = await ui.find({ type: 'Input', key: 'note-pr#80.1' })
  expect(note?.props?.value).toBe('kept words')
  expect(log.submits).toHaveLength(0)
  expect(log.writes).toHaveLength(0)
  await ui.unmount()
})

test('EW-6 Project: the head, the tiles, the three boxes, how a stage ships, the stages and steps, the questions and what has been done', async ($, on) => {
  const log = await start($, on, watching())
  await tab($, 'project')
  const { at, has } = await seen($)
  for (const t of ['Job board · the build', CONSOLE_DATA.board.run, 'as of 28 Nov, 06:10 UTC', 'Stage now', 'of 0–6', 'Stages closed', 'of 7', 'Steps closed', 'of 41', 'Tickets published', '3 open', 'Pull requests merged', 'Rows accepted', 'Waiting on the owner', 'Q14 ›', 'DevAgents', 's, t, u', 'HAPPENING NOW', 'EXPECTED NEXT', 'WAITING ON THE OWNER', 'HOW EACH STAGE SHIPS', '6 · Live', 'STAGES AND THEIR STEPS', 'Walking skeleton', 'S2.7 Applicant inbox', 'AFTER S2.5', 'Signing in', 'Live operation', 'THE OWNER’S QUESTIONS', 'Reports over 500 rows: cut them, or page them?', 'WHAT HAS BEEN DONE', '11 more ›']) expect([t, has(t)]).toEqual([t, true])
  expect(at('HAPPENING NOW')).toBeLessThan(at('EXPECTED NEXT'))
  expect(log.submits).toHaveLength(0)
})

// LIVE-PANELS §8: the Project tab with three stages under way, in ViD's console and in an engineer's, the board being one
const stageOfSteps = (n: number | null, state: string, name: string, waves = 2, each = 2) => ({
  n, name, state, steps: waves * each, rung: 0, facts: [],
  waves: Array.from({ length: waves }, (_, w) => ({ wave: w + 1, steps: Array.from({ length: each }, (_, k) => ({ id: `S${n ?? 'x'}.${w * each + k}`, name: `step ${w * each + k} of ${name}`, ticket: null, state: 'after', after: '', group: 'not started', devagent: '', waits: '' })) })),
})
const THREE = [stageOfSteps(0, 'closing', 'skeleton'), stageOfSteps(1, 'building', 'lists'), stageOfSteps(2, 'building', 'sharing'), stageOfSteps(3, 'closed', 'notes'), stageOfSteps(4, 'later', 'billing')]
// each stage card's picture: its words and whether it carries the accent ring
const stageCards = async ($: any, cols = 120) => picsOf(await treeOf($, cols)).filter(p => /^STAGE (\d+|NOT KNOWN) · \d+ STEPS/i.test(p.alt))
for (const [who, world] of [['ViD’s console', () => vidWorld(f => { f.board.stages = THREE; f.board.counts.stage = '0' })], ['an engineer’s console', () => watching(c => { c.board.stages = THREE; c.board.counts.stage = '0' })], ['an engineer’s console in GitHub manual', () => watching(c => { c.mode = 'manual'; c.board.stages = THREE; c.board.counts.stage = '0' })]] as [string, () => World][])
  test(`LIVE-PANELS §8 Project, ${who}: every stage building or closing draws its steps and the accent; Stage now names them`, async ($, on) => {
    const log = await start($, on, world())
    await tab($, 'project')
    for (const cols of [120, 56]) {
      const { has } = await seen($, cols)
      expect([cols, has('Stage now 0, 1 and 2 of 0–6')]).toEqual([cols, true])
      for (const s of THREE) expect([cols, s.n, s.waves.flatMap(w => w.steps).map(x => has(`${x.id} ${x.name}`))]).toEqual([cols, s.n, Array(4).fill(s.n! < 3)])
      // the accent: the ring of a stage's card is drawn on those three alone
      const cards = await stageCards($, cols)
      const ring = (p: { source: string }) => p.source.includes('fill="none" class="sa" stroke-width="2"')
      expect([cols, cards.map(p => p.alt.split('\n')[0].toLowerCase())]).toEqual([cols, ['stage 0 · 4 steps', 'stage 1 · 4 steps', 'stage 2 · 4 steps', 'stage 3 · 4 steps', 'stage 4 · 4 steps']])
      expect([cols, cards.map(ring)]).toEqual([cols, [true, true, true, false, false]])
    }
    expect([log.submits, log.writes]).toEqual([[], []])
  })

test('LIVE-PANELS §8 Project: with no stage under way the one the counts name is drawn with its steps, as before', async ($, on) => {
  await start($, on, watching(c => { c.board.stages = [stageOfSteps(0, 'closed', 'skeleton'), stageOfSteps(1, 'closed', 'lists')]; c.board.counts.stage = '1' }))
  await tab($, 'project')
  const { has } = await seen($)
  expect([has('Stage now 1 of 0–6'), has('S1.0 step 0 of lists'), has('S0.0 step 0 of skeleton')]).toEqual([true, true, false])
})

test('LIVE-PANELS §8 Project: a stage whose name is no number is headed Stage not known, with its steps, never stage 0', async ($, on) => {
  const log = await start($, on, watching(c => { c.board.stages = [stageOfSteps(null, 'building', 'Stage later', 1, 131)]; c.board.counts.stage = '-' }))
  await tab($, 'project')
  let s = await seen($)
  expect([s.has('STAGE NOT KNOWN · 131 STEPS'), s.joined.includes('STAGE 0'), s.has('Stage now not known of 0–6'), s.has('Sx.130 step 130 of Stage later')]).toEqual([true, false, true, true])
  // two such stages, one not begun: both with their steps, the one under way alone with the accent
  log.files[`${ROOT}/.vid-watch/console.json`] = CONS(c => { c.board.stages = [stageOfSteps(1, 'building', 'lists'), stageOfSteps(null, 'later', 'nowhere')]; c.board.counts.stage = '1' })
  await reread($)
  s = await seen($)
  expect([s.has('Stage now 1 of 0–6'), s.has('STAGE NOT KNOWN · 4 STEPS'), s.has('Sx.0 step 0 of nowhere')]).toEqual([true, true, true])
})

test('LIVE-PANELS §8 Project: nine stages of forty steps under way stay within what the app draws, and each says how many steps more', async ($, on) => {
  const long = 'a step named as long as a real one is, with some words more'
  await start($, on, watching(c => { c.board.stages = Array.from({ length: 9 }, (_, n) => stageOfSteps(n, 'building', long, 5, 8)) }))
  await tab($, 'project')
  for (const cols of [120, 56]) {
    const tree = await treeOf($, cols)
    const all = (await seen($, cols)).joined
    const drawn = new Set(all.match(/S\d\.\d+ step/g)).size, more = [...all.matchAll(/(\d+) more in the chat/g)].reduce((k, m) => k + Number(m[1]), 0)
    expect([cols, inBounds(tree), drawn > 0 && drawn < 360, drawn + more]).toEqual([cols, true, true, 360])
  }
})

// at real-data size, each view in a case of its own (the kit gives a case five seconds, and a busy machine needs them)
const atSize = async ($: any, on: any) => start($, on, { vid: false, console: JSON.stringify(consoleAtSize()) })
const checkAtSize = async ($: any, name: string, budget: (all: string[], ui: any) => Promise<void>) => {
  const bad: string[] = []
  for (const cols of [120, 56]) {
    const tree = await treeOf($, cols)
    const m = measure(tree)
    console.log(`EW-6: ${name}, ${cols} columns: ${m.pieces} pieces, ${m.deep} deep, ${m.chars} characters`)
    if (!inBounds(tree)) bad.push(`${name}-${cols}`)
    for (const p of picsOf(tree)) if (p.source.length > 131072) bad.push(`${name}-${cols} picture of ${p.source.length}`)
  }
  const { all } = await seen($)
  expect([name, all.includes('ViD · DevAgent console · s · ben')]).toEqual([name, true])
  const ui = await $.ui.mount(PANE('desktop', 120))
  await budget(all, ui)
  await ui.unmount()
  expect(bad).toEqual([])
}
const pressAll = async ($: any, keys: string[]) => {
  const ui = await $.ui.mount(PANE('desktop', 120))
  for (const k of keys) await ui.press({ key: k })
  await ui.unmount()
}

test('EW-6 at real-data size DevAgent stays within what the app draws, inside its budgets', async ($, on) => {
  const log = await atSize($, on)
  await checkAtSize($, 'devagent', async all => {
    expect(all.filter(t => /^S\d+\.\d+ · ticket #\d+/i.test(t)).length).toBeLessThanOrEqual(8)
    expect(all.filter(t => /Log entry \d+:/.test(t)).length).toBeLessThanOrEqual(8)
    expect(all.filter(t => /Question \d+:/.test(t)).length).toBeLessThanOrEqual(5)
    expect(all.filter(t => /Stand-in \d+:/.test(t)).length).toBeLessThanOrEqual(6)
    expect(all.filter(t => /^builder-\d+$/.test(t)).length).toBeLessThanOrEqual(5)
    expect(all.filter(t => /^pr-\d+-a1b2-1$/.test(t)).length).toBeLessThanOrEqual(5)
  })
  expect([log.submits, log.writes]).toEqual([[], []])
})

test('EW-6 at real-data size Today stays within what the app draws, at its hours', async ($, on) => {
  const log = await atSize($, on)
  await tab($, 'today')
  await checkAtSize($, 'today', async (_, ui) => expect((await rowsShown(ui)).length).toBeGreaterThan(0))
  expect([log.submits, log.writes]).toEqual([[], []])
})

test('EW-6 at real-data size Today stays within what the app draws, at 400 hours', async ($, on) => {
  const log = await atSize($, on)
  await tab($, 'today')
  const ui = await $.ui.mount(PANE('desktop', 120))
  await ui.press({ key: 'hours' })
  await ui.input({ key: 'hours-words', text: '400' })
  await ui.unmount()
  await checkAtSize($, 'today-400-hours', async (_, ui2) => expect((await rowsShown(ui2)).length).toBeGreaterThan(0))
  expect([log.submits, log.writes]).toEqual([[], []])
})

test('EW-6 at real-data size Decisions and a decision stay within what the app draws', async ($, on) => {
  const log = await atSize($, on)
  await tab($, 'decisions')
  await checkAtSize($, 'decisions', async (_, ui) => expect((await rowsShown(ui)).length).toBeLessThanOrEqual(25))
  await pressAll($, ['preset-all', 'row-D-1000'])
  await checkAtSize($, 'decision', async all => {
    expect(all.filter(t => t.startsWith('← link ')).length).toBeLessThanOrEqual(12)
    expect(all.includes('28 more in the chat')).toBe(true)
  })
  expect([log.submits, log.writes]).toEqual([[], []])
})

test('EW-6 at real-data size the finding page and Project stay within what the app draws', async ($, on) => {
  const log = await atSize($, on)
  await pressAll($, ['tab-decisions', 'preset-all', 'row-D-1000', 'raise'])
  await checkAtSize($, 'finding', async all => expect(all.some(t => t.includes('Who decides this?'))).toBe(true))
  await tab($, 'project')
  await checkAtSize($, 'project', async all => {
    expect(all.filter(t => /Done \d+:/.test(t)).length).toBeLessThanOrEqual(15)
    expect(all.filter(t => /Asked \d+:/.test(t)).length).toBeLessThanOrEqual(10)
  })
  expect([log.submits, log.writes]).toEqual([[], []])
})

// EW-6 (the card's decisions, probes and commit): what lane C's file carries for a card, drawn where the design draws it
const KEY = 'ben-2026-11-28T06:12:41Z'
const DEC = 'Retry three times, after 2, 4 and 8 seconds | why: the provider asks for backoff'
const withCard = (id: string, more: object) => (c: any) => {
  const k = c.cards.find((x: any) => x.id === id)
  Object.assign(k, more)
}

test('EW-6 a decision posted on the card is drawn as posted, and the DevAgent’s reply once it is taken', async ($, on) => {
  const log = await start($, on, watching(withCard('pr#80.1', { decisions: [{ key: KEY, text: DEC, by: 'ben', reply: '' }] })))
  const ui = await $.ui.mount(PANE('desktop', 120))
  await openCard(ui, 'pr#80.1')
  await ui.unmount()
  let s = await seen($)
  for (const t of ['POSTED ON PR #80', `EN: decision ${KEY}`, DEC, 'by: ben']) expect([t, s.has(t)]).toEqual([t, true])
  expect(s.has('REPLIED')).toBe(false)
  log.files[`${ROOT}/.vid-watch/console.json`] = CONS(withCard('pr#80.1', { decisions: [{ key: KEY, text: DEC, by: 'ben', reply: 'taken' }] }))
  await reread($)
  s = await seen($)
  expect(s.has('DEVAGENT S REPLIED')).toBe(true)
  expect(s.has(`DM: taken "EN: decision ${KEY}"`)).toBe(true)
  expect(s.at('POSTED ON PR #80')).toBeLessThan(s.at('DEVAGENT S REPLIED'))
  expect(log.submits).toHaveLength(0)
})

test('EW-6 the line Decide sent is shown until the file carries that decision', async ($, on) => {
  const log = await start($, on, watching())
  const ui = await $.ui.mount(PANE('desktop', 120))
  await openCard(ui, 'pr#80.1')
  await ui.input({ key: 'note-pr#80.1', text: DEC })
  await ui.press({ key: 'decide' })
  await ui.unmount()
  expect(log.submits).toEqual([`watch decide pr#80.1 — ${DEC}`])
  expect((await seen($)).all.some(t => t.startsWith('✓ sent at '))).toBe(true)
  log.files[`${ROOT}/.vid-watch/console.json`] = CONS(withCard('pr#80.1', { decisions: [{ key: KEY, text: DEC, by: 'ben', reply: '' }] }))
  await reread($)
  const s = await seen($)
  expect(s.all.some(t => t.startsWith('✓ sent at '))).toBe(false)
  expect(s.has('POSTED ON PR #80')).toBe(true)
})

test('EW-6 the finding’s evidence offers the card’s probes, newest first, and choose another cycles them; where shows the card’s commit', async ($, on) => {
  const probes = [
    { link: 'https://example.com/issues/5#probe-2', attempt: 2, observed: 'refuted', on: 'ana’s log' },
    { link: 'https://example.com/issues/5#probe-1', attempt: 1, observed: 'confirmed', on: 'ben’s log' },
  ]
  const log = await start($, on, watching(withCard('D-112', { probes, commit: '3f2a9c1' })))
  const ui = await $.ui.mount(PANE('desktop', 120))
  await openCard(ui, 'D-112')
  await ui.press({ key: 'raise' })
  expect((await seen($)).has('commit 3f2a9c1')).toBe(true)
  await ui.press({ key: 'evidence-next' })
  expect((await seen($)).has('probe on ana’s log, attempt 2: refuted')).toBe(true)
  expect((await seen($)).all.includes('choose another')).toBe(true)
  await ui.press({ key: 'evidence-next' })
  expect((await seen($)).has('probe on ben’s log, attempt 1: confirmed')).toBe(true)
  await ui.press({ key: 'evidence-next' })
  expect((await seen($)).has('probe on ana’s log, attempt 2: refuted')).toBe(true)
  expect(log.submits).toHaveLength(0)
  await ui.press({ key: 'check' })
  const lines = log.submits[0].split('\n')
  expect(lines).toContain('evidence: https://example.com/issues/5#probe-2 refuted')
  expect(lines).toContain('where: 3f2a9c1')
  await ui.unmount()
})

test('EW-6 a card with no commit shows where as not found; a file without the three fields still draws', async ($, on) => {
  await start($, on, watching())
  const ui = await $.ui.mount(PANE('desktop', 120))
  await openCard(ui, 'q#41:3')
  expect((await seen($)).has('POSTED ON')).toBe(false)
  await ui.press({ key: 'raise' })
  await ui.unmount()
  const s = await seen($)
  expect(s.all.includes('not found')).toBe(true)
  expect(s.has('Who decides this?')).toBe(true)
  expect(s.all.some(t => /undefined|NaN/.test(t))).toBe(false)
})

test('EW-6 at real-data size a decision with many posted decisions and probes stays within what the app draws', async ($, on) => {
  const big = consoleAtSize()
  Object.assign(big.cards[0], {
    decisions: Array.from({ length: 30 }, (_, i) => ({ key: `ben-2026-11-28T06:${String(i).padStart(2, '0')}:00Z`, text: `${DEC} ${i}`, by: 'ben', reply: i % 2 ? 'taken' : '' })),
    probes: Array.from({ length: 40 }, (_, i) => ({ link: `https://example.com/issues/5#probe-${40 - i}`, attempt: 40 - i, observed: 'confirmed', on: 'ben’s log' })),
    commit: '3f2a9c1',
  })
  await start($, on, { vid: false, console: JSON.stringify(big) })
  let ui = await $.ui.mount(PANE('desktop', 120))
  await openCard(ui, 'D-1000')
  await ui.unmount()
  for (const cols of [120, 56]) expect([cols, inBounds(await treeOf($, cols))]).toEqual([cols, true])
  expect((await seen($)).all.filter(t => t.startsWith('EN: decision ')).length).toBeLessThanOrEqual(5)
  ui = await $.ui.mount(PANE('desktop', 120))
  await ui.press({ key: 'raise' })
  await ui.press({ key: 'evidence-next' })
  await ui.unmount()
  for (const cols of [120, 56]) expect([cols, inBounds(await treeOf($, cols))]).toEqual([cols, true])
})

// EW-6, the look: the console is the approved design's own look, its pictures in the design's tokens in both themes, each design
// element drawn in its view, and what the engineer presses the panel's Button over that element's picture
const LIGHT_TOKENS = { bg: '#f6f7f5', panel: '#ffffff', fg: '#1d2420', muted: '#5b6660', line: '#d9dfdb', accent: '#1f6f5c', 'accent-soft': '#e3f0ec', warn: '#9a5b00', 'warn-soft': '#fbf0de', ok: '#2e7d4f', 'ok-soft': '#e2f2e8', hub: '#2b4a7a', 'hub-soft': '#e6ecf6' }
const DARK_TOKENS = { bg: '#141917', panel: '#1b221f', fg: '#e4ebe7', muted: '#9aa8a1', line: '#2f3a35', accent: '#5fc2a6', 'accent-soft': '#1d332c', warn: '#e0a54a', 'warn-soft': '#3a2d17', ok: '#6fcf97', 'ok-soft': '#1b3326', hub: '#8fb0e6', 'hub-soft': '#1e2a3d' }
// the design's views, each reached as the engineer reaches it, from the design's own example data
const VIEWS: [string, (ui: any) => Promise<void>][] = [
  ['devagent', async () => undefined],
  ['today', async ui => ui.press({ key: 'tab-today' })],
  ['decisions', async ui => ui.press({ key: 'tab-decisions' })],
  ['decision', async ui => openCard(ui, 'D-112')],
  ['decide', async ui => {
    await openCard(ui, 'pr#80.1')
    await ui.input({ key: 'note-pr#80.1', text: DESIGN_DECISION.text })
  }],
  ['finding', async ui => {
    await openCard(ui, 'D-112')
    await ui.press({ key: 'raise' })
    await ui.press({ key: 't1-no' })
    await ui.press({ key: 't2-yes' })
  }],
  ['project', async ui => ui.press({ key: 'tab-project' })],
]
const designWorld = () => watching(c => {
  c.form = DESIGN_FORM
  c.cards.find((k: any) => k.id === 'pr#80.1').decisions = [DESIGN_DECISION]
})
const eachView = async ($: any, fn: (name: string, tree: any) => Promise<void>) => {
  for (const [name, go] of VIEWS) {
    const ui = await $.ui.mount(PANE('desktop', 120))
    await ui.press({ key: 'tab-devagent' })
    await go(ui)
    await ui.unmount()
    await fn(name, await treeOf($))
    if (name === 'decide' || name === 'finding' || name === 'decision') {
      const back = await $.ui.mount(PANE('desktop', 120))
      if (name === 'finding') await back.press({ key: 'back-finding' })
      await back.press({ key: 'back' })
      await back.unmount()
    }
  }
}
// the pressable elements of the design, each the panel's Button over its picture
const PRESSABLE = /^(tab-|preset-|tick-|t\d-(yes|no)$|kind-|stage-|hold-|about-|page-|fine$|doubt$|ask$|probe$|decide$|raise$|back$|back-finding$|draft$|check$|open-issue$|log-fine$|log-doubt$|clear$|hours$|evidence-next$)/
const pressables = (x: any, under: boolean, out: { key: string; on: boolean }[] = []) => {
  if (!x || typeof x !== 'object') return out
  if (Array.isArray(x)) {
    x.forEach(y => pressables(y, under, out))
    return out
  }
  const p = x.props ?? {}
  const kids = x.children ?? p.children ?? []
  const key = String(p.key ?? x.key ?? '')
  if (x.type === 'Button' && PRESSABLE.test(key)) out.push({ key, on: under })
  // a Box holding a picture and, beside it, the Button laid over it
  const holds = Array.isArray(kids) && kids.some((k: any) => k && typeof k === 'object' && typeof (k.props ?? {}).source === 'string')
  pressables(kids, under || (x.type === 'Box' && p.position === 'relative' && holds), out)
  return out
}

test('EW-6 look: every picture carries the design’s tokens, light by default and dark under prefers-color-scheme', async ($, on) => {
  await start($, on, designWorld())
  const missing: string[] = []
  await eachView($, async (name, tree) => {
    const pics = picsOf(tree)
    expect([name, pics.length > 3]).toEqual([name, true])
    for (const p of pics) {
      const [light, dark] = p.source.split('@media (prefers-color-scheme: dark)')
      if (dark === undefined) {
        missing.push(`${name}: a picture with no dark block`)
        continue
      }
      for (const [k, v] of Object.entries(LIGHT_TOKENS)) if (!light.includes(`--${k}:${v}`)) missing.push(`${name}: light ${k}`)
      for (const [k, v] of Object.entries(DARK_TOKENS)) if (!dark.includes(`--${k}:${v}`)) missing.push(`${name}: dark ${k}`)
      for (const fam of ['"IBM Plex Sans",system-ui', '"IBM Plex Mono",ui-monospace', '"Fraunces",Georgia']) if (!p.source.includes(fam)) missing.push(`${name}: ${fam}`)
    }
  })
  expect(Array.from(new Set(missing))).toEqual([])
})

test('EW-6 look: each element the design draws is a picture in its view, as the design draws it', async ($, on) => {
  await start($, on, designWorld())
  const has = (pics: { source: string; alt: string }[], words: string, part: RegExp) => pics.some(p => p.alt.includes(words) && part.test(p.source))
  const seenIn: Record<string, string[]> = {}
  await eachView($, async (name, tree) => {
    const pics = picsOf(tree)
    const want: [string, boolean][] = [
      // the window's bar: its three dots and its line, on the page's background
      ['window bar', has(pics, 'ViD · DevAgent console · s · ben', /(<circle[^>]*r="4.5"[^>]*class="fl"\/>.*){3}/)],
      // the tab bar: the current tab over its accent line
      ['current tab', pics.some(p => /height="2" class="fa"/.test(p.source) && ['DevAgent s', 'Today', 'Decisions', 'Project'].includes(p.alt))],
    ]
    if (name === 'devagent') want.push(
      ['New for you on the accent tint', has(pics, 'New for you', /class="fA sa"/)],
      ['a count tile', has(pics, 'Tickets held', /rx="8" class="fb sl"/)],
      ['the framed boxes', has(pics, 'HAPPENING NOW', /class="fb sl"/) && has(pics, 'EXPECTED NEXT', /class="fb sl"/)],
      ['the current ticket card, ringed in the accent', has(pics, 'S2.5 · TICKET #79 · PR #80', /class="fp sa"/)],
      ['its eleven rungs, each a top border by its state', pics.some(p => p.alt.includes('S2.5 · TICKET #79') && (p.source.match(/height="4" class="f[aol]"/g) ?? []).length === 11)],
      ['the state pill', has(pics, 'building', /class="fA"/)],
      ['the notes chip', has(pics, 'notes on GitHub: saved 06:02 ✓', /class="fO"/)],
      ['the log by day, a dot an entry', has(pics, '28 NOV', /<circle[^>]*class="fo"/)],
      ['the questions’ state pills', has(pics, 'WAITING', /class="fW"/)],
      ['the stand-ins’ kind chips', has(pics, 'workaround', /class="fA"/)],
    )
    if (name === 'today') want.push(
      ['the scope line in the accent, mono', has(pics, 'its tickets, plus what reaches every lane', /class="zm fa"/)],
      ['the filter chips', has(pics, 'lanes notify, jobs', /rx="6" class="fb sl"/)],
      ['a flag chip on the hub tint', has(pics, '1 stand-in', /class="fH"/)],
      ['the agent’s reading, dashed in the warm colour', has(pics, '10 costly to undo', /class=" sw"[^>]*stroke-dasharray/)],
      ['the cut line over its accent border', has(pics, 'fits your 3 hours', /height="2" class="fa"/)],
      ['the dimmed rows', pics.some(p => /opacity="0.62"/.test(p.source))],
      ['the table’s header', has(pics, 'Why check', /class="fb"/)],
    )
    if (name === 'decisions') want.push(
      ['the saved filters as pills', pics.filter(p => ['This DevAgent', 'Not checked', 'Doubts open', 'New since I last checked', 'All lanes'].includes(p.alt) && /rx="1[0-9.]*" class="f[ba] s[la]"/.test(p.source)).length === 5],
      ['the field filters’ labels', has(pics, 'FAMILY', /class="zm fu"/) && has(pics, 'SEARCH', /class="zm fu"/)],
      ['the result line', has(pics, '9 of 11', /class="zs fu"/)],
      ['the table’s header', has(pics, 'Who', /class="fb"/)],
    )
    if (name === 'decision') want.push(
      ['the title in the serif', has(pics, 'Mail queued in a table', /class="zh fg"/)],
      ['the fields, their keys in mono', has(pics, 'held by', /class="zm fu"/)],
      ['not given in the warm colour', has(pics, 'not given', /class="zs fw"[^>]*>not given/)],
      ['the chain of the trace in mono', has(pics, '← commit 3f2a', /class="zm fg"/)],
      ['the reach tiles', has(pics, 'Modules depend', /class="fb sl"/)],
      ['Decide drawn off', has(pics, 'Decide · not here: #57 is merged', /opacity="0.55"/)],
    )
    if (name === 'decide') want.push(
      ['Posted on PR #80', has(pics, 'POSTED ON PR #80', /class="zm fg"/)],
      ['DevAgent s replied', has(pics, 'DEVAGENT S REPLIED', /DM: taken/)],
    )
    if (name === 'finding') want.push(
      ['the form’s state', has(pics, '1 field to fix', /class="fA sa"/)],
      ['who decides, a line under each test', pics.filter(p => /stroke-dasharray="3 3"/.test(p.source)).length === 4],
      ['a mark beside a field', has(pics, '✗ a file path belongs in "where"', /class="zs fw"/)],
      ['the picked values', has(pics, 'commit 3f2a', /rx="6" class="fb sl"/)],
    )
    if (name === 'project') want.push(
      ['Waiting on the owner on the warm tint', has(pics, 'Waiting on the owner', /class="fW sw"/)],
      ['how each stage ships, the last warm', has(pics, '6 · Live', /class="fp sw"/)],
      ['the current stage’s card', has(pics, 'Applicants hear back', /class="fp sa"/)],
      ['the six-rung strip', pics.some(p => p.alt.includes('Applicants hear back') && (p.source.match(/height="4" class="f[aol]"/g) ?? []).length >= 6)],
      ['the step chips, a left border by state', has(pics, 'S2.5 Mail to applicants', /width="4" height="[\d.]+" rx="4" class="fa"/)],
      ['the later stages', has(pics, 'Live operation', /rx="7" class="fp sl"/)],
      ['the open question in the warm colour', has(pics, 'Reports over 500 rows', /class="zs fw"[^>]*>Reports/)],
    )
    seenIn[name] = want.filter(([, ok]) => !ok).map(([what]) => what)
  })
  expect(seenIn).toEqual({ devagent: [], today: [], decisions: [], decision: [], decide: [], finding: [], project: [] })
})

test('EW-6 look: what the engineer presses is the panel’s Button laid over that element’s picture', async ($, on) => {
  await start($, on, designWorld())
  const bare: string[] = []
  let all = 0
  await eachView($, async (name, tree) => {
    const ps = pressables(tree, false)
    all += ps.length
    for (const p of ps) if (!p.on) bare.push(`${name}: ${p.key}`)
  })
  expect(all).toBeGreaterThan(40)
  expect(bare).toEqual([])
})

// (that console.tsx draws with none of the owner's panel colours is the case face-console-look's: the kit reads no file)

// The preview: each view's drawn tree, written out for the preview pages (ew-console-preview.py turns them into pages)
// (the kit passes no environment and writes no file, so the trees are printed on every run, a line each)
const preview = (name: string, tree: any) => console.log(`EW6-PREVIEW ${name} ${JSON.stringify(tree)}`)
test('EW-6 preview: the design’s views, from the design’s example data', async ($, on) => {
  await start($, on, designWorld())
  let n = 0
  await eachView($, async (name, tree) => {
    preview(name, tree)
    n++
  })
  expect(n).toBe(7)
})
const previewAtSize = async ($: any, on: any, steps: [string, (ui: any) => Promise<void>][]) => {
  const big = consoleAtSize()
  big.form = { ...DESIGN_FORM, id: 'D-1000' }
  await start($, on, { vid: false, console: JSON.stringify(big) })
  for (const [name, go] of steps) {
    const ui = await $.ui.mount(PANE('desktop', 120))
    await go(ui)
    await ui.unmount()
    preview(`big-${name}`, await treeOf($))
  }
}
test('EW-6 preview: DevAgent, Today and Decisions at real-data size', async ($, on) => {
  await previewAtSize($, on, [['devagent', async () => undefined], ['today', async ui => ui.press({ key: 'tab-today' })], ['decisions', async ui => ui.press({ key: 'tab-decisions' })]])
})
test('EW-6 preview: a decision, the finding page and Project at real-data size', async ($, on) => {
  await previewAtSize($, on, [['decision', async ui => openCard(ui, 'D-1000')], ['finding', async ui => ui.press({ key: 'raise' })], ['project', async ui => ui.press({ key: 'tab-project' })]])
})

// EW-6, the look, from the lead's comparison with the design page
test('EW-6 look: the bulk bar is drawn as the design draws it, also with nothing ticked', async ($, on) => {
  const log = await start($, on, watching())
  await tab($, 'decisions')
  const pics = picsOf(await treeOf($))
  expect(pics.some(p => p.alt.includes('0 selected') && /class="fA sa"/.test(p.source))).toBe(true)
  const ui = await $.ui.mount(PANE('desktop', 120))
  expect((await keysOf(ui, 'Button')).filter(k => ['log-fine', 'log-doubt', 'clear'].includes(k))).toEqual(['log-fine', 'log-doubt', 'clear'])
  await ui.press({ key: 'log-fine' })
  await ui.unmount()
  expect(log.submits).toHaveLength(0)
})

// the words a Button draws itself
const buttonWords = (x: any, out: { key: string; words: string }[] = []): { key: string; words: string }[] => {
  if (!x || typeof x !== 'object') return out
  if (Array.isArray(x)) {
    x.forEach(y => buttonWords(y, out))
    return out
  }
  const p = x.props ?? {}
  const kids = x.children ?? p.children ?? []
  if (x.type === 'Button') out.push({ key: String(p.key ?? x.key ?? ''), words: (walkWords(kids).join('') || String(p.label ?? '')).trim() })
  else buttonWords(kids, out)
  return out
}

test('EW-6 look: a pressable picture carries its words in the design’s colours, and the Button laid over it shows none', async ($, on) => {
  await start($, on, designWorld())
  const worded: string[] = []
  await eachView($, async (name, tree) => {
    for (const b of buttonWords(tree)) if ((PRESSABLE.test(b.key) || b.key.startsWith('row-') || b.key === 'tile-today') && b.words) worded.push(`${name}: ${b.key} says ${b.words}`)
  })
  expect(worded).toEqual([])
  // the picked saved filter: the accent fill, its words in the panel's colour (.pre.on)
  await tab($, 'decisions')
  const ui = await $.ui.mount(PANE('desktop', 120))
  await ui.press({ key: 'preset-mine' })
  await ui.unmount()
  const pics = picsOf(await treeOf($))
  expect(pics.some(p => p.alt === 'This DevAgent' && /class="fa sa"/.test(p.source) && /class="zs fp"[^>]*>This DevAgent</.test(p.source))).toBe(true)
  // a row's decision: its id in mono, its words under it, in the picture
  expect(pics.some(p => /class="zm fg"[^>]*>D-112</.test(p.source) && p.alt.includes('Mail queued in a table'))).toBe(true)
})

test('EW-6 look: Happening now and Expected next bold the ticket’s reference and name, as the design does', async ($, on) => {
  await start($, on, designWorld())
  const src = picsOf(await treeOf($)).map(p => p.source).join('\n')
  expect(src).toMatch(/font-weight="700">#79 S2\.5 Mail to applicants</)
  expect(src).toMatch(/font-weight="700">#70 S2\.3 Job alerts</)
})

test('EW-6 look: a value not given is drawn in the warm colour, as the design draws it', async ($, on) => {
  await start($, on, designWorld())
  const ui = await $.ui.mount(PANE('desktop', 120))
  await openCard(ui, 'D-112')
  await ui.unmount()
  expect(picsOf(await treeOf($)).some(p => /class="zs fw"[^>]*>not given</.test(p.source))).toBe(true)
})

test('EW-6 look: the text boxes have no button of their own; what is typed is kept as it is typed', async ($, on) => {
  await start($, on, designWorld())
  const ui = await $.ui.mount(PANE('desktop', 120))
  const boxes: any[] = []
  await ui.press({ key: 'tab-decisions' })
  boxes.push(await ui.find({ type: 'Input', key: 'search' }))
  await ui.press({ key: 'row-D-112' })
  boxes.push(await ui.find({ type: 'Input', key: 'note-D-112' }))
  await ui.press({ key: 'raise' })
  for (const k of ['field-saw', 'field-promise', 'field-breaksIf', 'field-proposal']) boxes.push(await ui.find({ type: 'Input', key: k }))
  await ui.unmount()
  expect(boxes.map(b => [b?.props?.key, b?.props?.submitLabel])).toEqual([['search', undefined], ['note-D-112', undefined], ['field-saw', undefined], ['field-promise', undefined], ['field-breaksIf', undefined], ['field-proposal', undefined]])
})

// the preview at the narrow width too, so a picture's words are seen to wrap, never clip
test('EW-6 preview: the design’s views at 56 columns', async ($, on) => {
  await start($, on, designWorld())
  let n = 0
  for (const [name, go] of VIEWS) {
    const ui = await $.ui.mount(PANE('desktop', 56))
    await ui.press({ key: 'tab-devagent' })
    await go(ui)
    await ui.unmount()
    preview(`${name}-56`, await treeOf($, 56))
    const back = await $.ui.mount(PANE('desktop', 56))
    if (name === 'finding') await back.press({ key: 'back-finding' })
    if (['decide', 'finding', 'decision'].includes(name)) await back.press({ key: 'back' })
    await back.unmount()
    n++
  }
  expect(n).toBe(7)
})

test('EW-6 Today: the hours box is drawn only once its chip is pressed, and closes once used', async ($, on) => {
  const log = await start($, on, watching())
  const ui = await $.ui.mount(PANE('desktop', 120))
  await ui.press({ key: 'tab-today' })
  expect(await keysOf(ui, 'Input')).toEqual([])
  await ui.press({ key: 'hours' })
  expect(await keysOf(ui, 'Input')).toEqual(['hours-words'])
  await ui.input({ key: 'hours-words', text: '4' })
  expect(await keysOf(ui, 'Input')).toEqual([])
  await ui.unmount()
  expect((await seen($)).has('I have 4 hours')).toBe(true)
  expect(log.submits).toHaveLength(0)
})

test('EW-6 in GitHub manual Today and Decisions are scoped by the watcher’s modules alone, with what reaches every lane', async ($, on) => {
  await start($, on, watching(c => {
    c.mode = 'manual'
    for (const k of c.cards) k.thisDevAgent = false
    c.cards.find((k: any) => k.id === 'D-020').mine = false
  }))
  const ui = await $.ui.mount(PANE('desktop', 120))
  await ui.press({ key: 'tab-today' })
  await ui.press({ key: 'hours' })
  await ui.input({ key: 'hours-words', text: '40' })
  // mine or reaching every lane: in the watcher's modules (jobs, notify), or flags 1, 2, 4
  const scoped = ['si ROW-33@#57', 'D-112', 'ac#64', 'si ROW-51@#72', 'ac#61 ROW-40', 'q#41:3', 'D-121', 'pr#80.1']
  expect(await rowsShown(ui)).toEqual(scoped)
  await ui.press({ key: 'tab-decisions' })
  await ui.press({ key: 'preset-mine' })
  expect(await rowsShown(ui)).toEqual(scoped)
  await ui.unmount()
})

test('EW-6 the vid-panel command in a watch folder opens the pane titled for the DevAgent', async ($, on) => {
  const log = await start($, on, watching())
  expect(log.opens.map(o => o.title)).toEqual(['DevAgent s'])
  await $.command.run({ command: 'vid-panel', args: '' })
  expect(log.opens.map(o => o.title)).toEqual(['DevAgent s', 'DevAgent s'])
})

test('EW-6 a line the app does not take goes into the message box, exactly', async ($, on) => {
  const log = await start($, on, watching(undefined, { drop: 'busy' }))
  const ui = await $.ui.mount(PANE('desktop', 120))
  await openCard(ui, 'pr#80.1')
  await ui.press({ key: 'probe' })
  await ui.unmount()
  expect(log.submits).toEqual(['watch probe pr#80.1'])
  expect([log.fills, log.modes]).toEqual([['watch probe pr#80.1'], ['append']])
  const s = await seen($)
  expect(s.all.includes('✓ in your message box, for you to send: watch probe pr#80.1')).toBe(true)
  expect(s.has('The app did not take the line')).toBe(false)
})

test('EW-6 a line neither the app nor the message box takes is not kept as sent, and the console says so', async ($, on) => {
  const log = await start($, on, watching(undefined, { drop: 'busy', unfilled: true }))
  const ui = await $.ui.mount(PANE('desktop', 120))
  await openCard(ui, 'pr#80.1')
  await ui.press({ key: 'probe' })
  await ui.unmount()
  expect(log.fills).toEqual(['watch probe pr#80.1'])
  const s = await seen($)
  expect(s.has('The app did not take the line. Press again, or say it in the chat.')).toBe(true)
  expect(s.all.some(t => /^(✓ |sending: )/.test(t))).toBe(false)
})

// ---- BL-B5: ViD's console in GitHub auto: the DevAgent console's own drawing, fed from ViD's records -------------------------------
const VFIND = [
  '# ViD: what waits on the owner',
  '',
  'Rows, by each one’s newest decision: 1 held.',
  '',
  '## Held',
  '',
  '### ROW-004',
  '',
  '- step-3, at a1b2c3: evidence missing',
  '  - the nested record line',
  '',
  '## Findings',
  '',
  '| Severity | Tag | Finding |',
  '|---|---|---|',
  '| high | ROW-004 | the **bold run** and [the link words](https://example.invalid/x) |',
  '',
].join('\n')
// the cards as checks/next-page.sh console writes them from ViD's records: the fields a record gives, the others left out (empty)
const VCARDS = [
  { id: 'ac#41', family: 'A', what: '#41 at a1b2c3d4e5f6: ticket: #40 · S2.1 · the inbox', who: 'ViD (vid: decision at a1b2c3d4e5f6)', why: 'ROW-003 held: evidence missing; ROW-004 accepted', when: '2026-12-02T09:00:00Z', module: '', moved: '' },
  { id: 'P-0007', family: 'B', what: 'the inbox step split in two', who: 'ViD (a re-plan: split)', why: 'trigger: a step too large · evidence: 14 rows', when: '2026-12-01T10:00:00Z', module: '', moved: '' },
  { id: 'ROW-003 ruling 1', family: 'O', what: 'ROW-003 accepted', who: 'the owner (a held row’s ruling)', why: 'accept it, its tests pass', when: '2026-11-30T10:00:00Z', module: '', moved: '' },
  { id: 'own Q2', family: 'O', what: 'How long does a loan last?', who: 'waiting on the owner', why: '', when: '', module: '', moved: '' },
  { id: 'D-001', family: 'P', what: 'Amounts are kept in whole cents.', who: 'the spec (DECISIONS.md)', why: 'no rounding drift', when: '', module: 'ledger', moved: '' },
  { id: 'D-002', family: 'B', what: 'The inbox reads the queue in pages of 50.', who: 'the dev side', why: '', when: '', module: 'inbox', moved: 'replaced by D-003' },
]
const VID_FILE = (fn: (f: any) => void = () => undefined): string =>
  edited(
    JSON.stringify({
      format: 1, kind: 'vid', written: '2026-12-03T06:10:00Z', title: 'Lending desk', repo: 'owner/code',
      mode: 'auto', name: '', login: '', lanes: [], keeps: '', project: 'Lending desk', stage: '', about: '', projectRight: true,
      notes: { saved: '', behind: false, why: '' }, counts: { held: 0, open: 0, merged: 0, mergedOf: 0, agents: 0, runs: 0, testMinutes: 0, questions: 0, answered: 0, lost: 0, newForYou: 0 },
      now: [], next: [], tickets: [], agents: [], runs: [], log: [], logMore: 0, questions: [], questionsMore: 0, standIns: [], hours: 0, form: null, cards: VCARDS,
      board: JSON.parse(JSON.stringify(CONSOLE_DATA.board)), boardWhy: '',
      findings: { md: VFIND, path: '.vid/decide/queue.html' },
      replans: [
        { at: '2026-12-02T10:00:00Z', what: 'split', why: 'the inbox step split in two' },
        { at: '2026-12-01T10:00:00Z', what: 'rows', why: 'two rows moved to stage 3' },
      ],
      stages: [
        { n: 2, name: 'Applications', candidate: 2, md: '# Stage 2, closed\n\nThe summary of stage two.\n', path: '.vid/decide/stage/2/2/summary.md' },
        { n: 1, name: 'Signing in', candidate: 1, md: '# Stage 1, closed\n\nThe summary of stage one.\n', path: '.vid/decide/stage/1/1/summary.md' },
      ],
      completion: { md: '# The completion report\n\n## 2. Completion\n\nComplete: every condition holds.\n', outcome: 'met', path: '.vid/decide/completion.md' },
    }),
    fn,
  )
// the DevAgents registered with the project, in the registry's order: one whose console has not reached ViD, one with its own
const VDEVS = [
  { name: 't', file: null, why: 'DevAgent has posted nothing to GitHub yet', posted: '', read: '2026-12-03T06:09:00Z' },
  { name: 's', file: JSON.parse(JSON.stringify(CONSOLE_DATA)), why: '', posted: CONSOLE_DATA.notes.saved, read: '2026-12-03T06:09:00Z' },
]
// the same file as a DevAgent's: no kind, so none of ViD's own
const AS_DEVAGENT = (fn: (f: any) => void = () => undefined) => VID_FILE(f => { delete f.kind; fn(f) })
const AUTO = SETUP('manual', 'auto')
const vidWorld = (fn?: (f: any) => void, w: World = {}): World => ({ setup: AUTO, vconsole: VID_FILE(fn), ...w })
const VBAR = 'ViD · ViD console · Lending desk'
const vpress = async ($: any, ...keys: string[]) => {
  const ui = await $.ui.mount(PANE('desktop', 120))
  for (const key of keys) await ui.press({ key })
  await ui.unmount()
}

test('BL-B5 in GitHub auto with its file the console opens by itself once a conversation, titled ViD · the title', async ($, on) => {
  const log = await start($, on, vidWorld())
  expect(log.opens.map(o => o.title)).toEqual(['ViD · Lending desk'])
  expect(log.opens[0].focus).toBeUndefined()
  await $.tool.call({ tool: 'Bash', input: {} } as any).catch(() => undefined)
  await $.turn.complete({ answer: 'done', stop: 'stop' } as any).catch(() => undefined)
  expect(log.opens).toHaveLength(1)
  expect((await seen($)).all.includes(VBAR)).toBe(true)
  expect([log.submits, log.fills, log.writes]).toEqual([[], [], []])
})

test('BL-B5 the console does not open by itself outside the desktop app', async ($, on) => {
  const log = await start($, on, vidWorld(undefined, { surfaces: ['terminal'] }))
  expect(log.opens).toHaveLength(0)
})

const noVid = async ($: any) => {
  expect((await seen($)).has('ViD console')).toBe(false)
  const ui = await $.ui.mount(PANE('desktop', 120))
  expect((await keysOf(ui, 'Button')).some(k => k.startsWith('tab-'))).toBe(false)
  await ui.unmount()
}

test('BL-B5 in GitHub manual with a file present there is no console: the owner’s panel opens as today', async ($, on) => {
  const log = await start($, on, { standing: withBacklog(WORKING_STANDING), run: STOPPED, list: LIST(), setup: SETUP('auto', 'manual'), vconsole: VID_FILE() })
  expect(log.opens.map(o => o.title)).toEqual(['ViD'])
  await noVid($)
  const ui = await $.ui.mount(PANE('desktop'))
  expect(await texts(ui)).toContain('1 My to do')
  await ui.unmount()
})

test('BL-B5 with no github-mode answer, or none written, there is no console', async ($, on) => {
  const log = await start($, on, { vconsole: VID_FILE(), setup: SETUP() })
  expect(log.opens).toHaveLength(0)
  await noVid($)
  log.files[`${ROOT}/.vid/plan/setup`] = 'setup-answered key=github-mode value="the toy" words="x" at=2026-11-19T09:00:00Z\n'
  await reread($)
  await noVid($)
})

test('BL-B5 in GitHub auto with no file nothing of it shows, and /vid-panel draws the owner’s list', async ($, on) => {
  const log = await start($, on, { standing: withBacklog(WORKING_STANDING), run: STOPPED, list: LIST(), setup: AUTO })
  expect(log.opens).toHaveLength(0)
  await reread($)
  expect(log.opens.map(o => o.title)).toEqual(['ViD'])
  await noVid($)
  const ui = await $.ui.mount(PANE('desktop'))
  expect(await texts(ui)).toContain('1 My to do')
  await ui.unmount()
})

test('BL-B5 a sitting that waits in GitHub auto draws the owner’s panel; once answered, the console again', async ($, on) => {
  const log = await start($, on, vidWorld(undefined, { standing: withBacklog(INTERVIEW_STANDING), sitting: INTERVIEW, run: RUNNING }))
  expect(log.opens.map(o => o.title)).toEqual(['Your questions are ready'])
  await noVid($)
  log.files[`${ROOT}/.vid/face/sitting.json`] = edited(INTERVIEW, s => { s.state = 'ended'; s.ended = '2026-11-16T01:00:00Z' })
  await reread($)
  expect((await seen($)).all.includes(VBAR)).toBe(true)
  expect(log.opens[log.opens.length - 1].title).toBe('ViD · Lending desk')
})

test('BL-B5 /vid-panel in GitHub auto opens the console', async ($, on) => {
  const log = await start($, on, vidWorld(undefined, { surfaces: ['desktop'] }))
  const r = await reread($)
  expect(JSON.stringify(r)).toContain('panel opened')
  expect(log.opens.map(o => o.title)).toEqual(['ViD · Lending desk', 'ViD · Lending desk'])
  expect((await seen($)).all.includes(VBAR)).toBe(true)
})

test('BL-B5 a folder that is no ViD project, with the DevAgent console’s file, still draws the DevAgent console', async ($, on) => {
  const log = await start($, on, watching(undefined, { vconsole: VID_FILE(), setup: AUTO }))
  expect(log.opens.map(o => o.title)).toEqual(['DevAgent s'])
  expect((await seen($)).all.includes(BAR)).toBe(true)
  expect((await seen($)).has('ViD console')).toBe(false)
})

test('BL-B5 its tabs: Project, Decisions, Findings and summaries, then DevAgents while the file has any; no Today; Project first', async ($, on) => {
  const log = await start($, on, vidWorld())
  const ui = await $.ui.mount(PANE('desktop', 120))
  const tabs = ['tab-project', 'tab-decisions', 'tab-records']
  expect((await keysOf(ui, 'Button')).filter(k => k.startsWith('tab-'))).toEqual(tabs)
  // it opens on Project: the stage cards drawn, no decision's row
  expect([(await seen($)).has('Findings and summaries'), (await keysOf(ui, 'Button')).some(k => k.startsWith('row-'))]).toEqual([true, false])
  for (const k of ['tab-decisions', 'tab-records', 'tab-project']) {
    await ui.press({ key: k })
    expect((await keysOf(ui, 'Button')).filter(x => x.startsWith('tab-'))).toEqual(tabs)
  }
  await ui.unmount()
  expect([log.submits, log.fills, log.writes]).toEqual([[], [], []])
  // with DevAgents registered, one tab for them, last
  log.files[`${ROOT}/.vid/face/console.json`] = VID_FILE(f => (f.devagents = VDEVS))
  await reread($)
  let u = await $.ui.mount(PANE('desktop', 120))
  expect((await keysOf(u, 'Button')).filter(k => k.startsWith('tab-'))).toEqual([...tabs, 'tab-devagents'])
  await u.unmount()
  // with no project right, no Project tab, as the DevAgent console's: it opens on Decisions
  log.files[`${ROOT}/.vid/face/console.json`] = VID_FILE(f => (f.projectRight = false))
  await reread($)
  u = await $.ui.mount(PANE('desktop', 120))
  expect([(await keysOf(u, 'Button')).filter(k => k.startsWith('tab-')), (await keysOf(u, 'Button')).some(k => k.startsWith('row-'))]).toEqual([['tab-decisions', 'tab-records'], true])
  await u.unmount()
})

test('BL-B5 Decisions: every card of the file, at All lanes, with no This DevAgent and no DevAgent’s scope line', async ($, on) => {
  await start($, on, vidWorld())
  const ui = await $.ui.mount(PANE('desktop', 120))
  await ui.press({ key: 'tab-decisions' })
  const keys = await keysOf(ui, 'Button')
  await ui.unmount()
  expect([keys.includes('preset-mine'), keys.includes('preset-all')]).toEqual([false, true])
  const s = await seen($)
  for (const k of VCARDS) for (const t of [k.id, k.what]) expect([t, s.has(t)]).toEqual([t, true])
  expect([s.has('This DevAgent'), s.has('DevAgent · lanes'), s.has('its tickets, plus what reaches every lane')]).toEqual([false, false, false])
})

// the coordinator's ruling (3 Dec): an engineer's checks of a DevAgent's work are the DevAgent's alone, and no ViD skill reads their lines
const WATCH_PRESSES = /(^|-)(fine|doubt|ask|probe|raise|decide|clear|unchecked|new|mine)$|^tick-/
const WATCH_WORDS = ['This DevAgent', 'Not checked', 'Doubts open', 'New since I last checked', 'Log fine', 'Log doubt', 'selected', 'Fine and Doubt', 'Raise a finding', 'A note, or a question']
test('BL-B5 no press that sends a watch line and no preset of an engineer’s checks: in Decisions and on a decision opened', async ($, on) => {
  const log = await start($, on, vidWorld())
  const ui = await $.ui.mount(PANE('desktop', 120))
  await ui.press({ key: 'tab-decisions' })
  const list = await keysOf(ui, 'Button')
  const listSeen = await seen($)
  await openCard(ui, 'ac#41')
  const page = await keysOf(ui, 'Button')
  const inputs = (await ui.findAll({ type: 'Input' })).length
  await ui.unmount()
  const s = await seen($)
  for (const t of ['ac#41', VCARDS[0].what, VCARDS[0].who, VCARDS[0].why]) expect([t, s.has(t)]).toEqual([t, true])
  expect([list.filter(k => WATCH_PRESSES.test(k)), list.filter(k => k.startsWith('preset-')), WATCH_WORDS.filter(t => listSeen.has(t))]).toEqual([[], ['preset-all'], []])
  expect([page.filter(k => WATCH_PRESSES.test(k)), inputs, WATCH_WORDS.filter(t => s.has(t)), s.joined.includes('Decide')]).toEqual([[], 0, [], false])
  expect([log.submits, log.fills, log.writes]).toEqual([[], [], []])
})

// the same drawing: ViD's console and a DevAgent's, given the same file, draw the same pictures but for the bar, the tabs, the DevAgent's
// scope line and its own preset; the DevAgent console read from its own folder once the folder is no ViD project
// (in order and one for one, each drawing's pictures but those named as its own: the same sources, the same
// count, in the same order; 'same' or where the first differs)
// a skip reads a picture's words, its source and the words of the picture before it
type Skip = (alt: string, source: string, prev: string) => boolean
const sameAsDevAgent = async ($: any, on: any, vidKeys: string[], devKeys: string[], vskip: Skip, dskip: Skip, vfn?: (f: any) => void, dfile = AS_DEVAGENT()) => {
  const log = await start($, on, vidWorld(vfn, { console: dfile }))
  await vpress($, ...vidKeys)
  const vid = await Promise.all([120, 56].map(async cols => picsOf(await treeOf($, cols))))
  log.vid = false
  await reread($)
  await vpress($, ...devKeys)
  const dev = await Promise.all([120, 56].map(async cols => picsOf(await treeOf($, cols))))
  expect((await seen($)).all.some(t => t.startsWith('ViD · DevAgent console'))).toBe(true)
  return [0, 1].map(i => {
    const v = vid[i].filter((p, k, a) => !vskip(p.alt, p.source, a[k - 1]?.alt ?? '')), w = dev[i].filter((p, k, a) => !dskip(p.alt, p.source, a[k - 1]?.alt ?? ''))
    const at = Array.from({ length: Math.max(v.length, w.length) }, (_, k) => k).find(k => v[k]?.source !== w[k]?.source)
    if (at === undefined) return v.length > 3 ? 'same' : `only ${v.length} pictures`
    return `${[120, 56][i]} columns, picture ${at + 1} of ${v.length} and ${w.length}: ${(v[at]?.alt ?? 'none').slice(0, 50)} | ${(w[at]?.alt ?? 'none').slice(0, 50)}`
  })
}
const TABPICS = /^(Decisions|Project|Findings and summaries|DevAgent|Today)\b/

test('BL-B5 Project: the DevAgent console’s Project view itself, picture for picture, from the same board', async ($, on) => {
  const d = await sameAsDevAgent($, on, ['tab-project'], ['tab-project'], a => a.startsWith('ViD · ViD console') || TABPICS.test(a), a => a.startsWith('ViD · DevAgent console') || TABPICS.test(a))
  expect(JSON.stringify(d)).toBe(JSON.stringify(['same', 'same']))
})

test('BL-B5 DevAgents: a chip for each registered DevAgent in the registry’s order; the first with a console chosen; one with none says so', async ($, on) => {
  const log = await start($, on, vidWorld(f => (f.devagents = VDEVS)))
  const ui = await $.ui.mount(PANE('desktop', 120))
  await ui.press({ key: 'tab-devagents' })
  expect((await keysOf(ui, 'Button')).filter(k => k.startsWith('da-'))).toEqual(['da-t', 'da-s'])
  let s = await seen($)
  expect([s.has('lanes notify and jobs'), s.has('No view of DevAgent')]).toEqual([true, false])
  await ui.press({ key: 'da-t' })
  s = await seen($)
  expect([s.has('No view of DevAgent t yet: DevAgent has posted nothing to GitHub yet.'), s.has('lanes notify and jobs')]).toEqual([true, false])
  await ui.press({ key: 'da-s' })
  expect((await seen($)).has('lanes notify and jobs')).toBe(true)
  await ui.unmount()
  expect([log.submits, log.fills, log.writes]).toEqual([[], [], []])
  // none with a console: the first, and its line
  log.files[`${ROOT}/.vid/face/console.json`] = VID_FILE(f => (f.devagents = [VDEVS[0]]))
  await reread($)
  expect((await seen($)).has('No view of DevAgent t yet')).toBe(true)
})

test('BL-B5 DevAgents: the chosen DevAgent drawn picture for picture as its own console’s DevAgent view, but the New for you tile', async ($, on) => {
  // the tabs and the chips by their exact words, so the view's own head (DevAgent s · lanes …) is never left out; a picture of no words
  // (a rule) left out of both
  const VTAB = ['', 'Project', 'Decisions', 'Findings and summaries', 'DevAgents', 'DevAgent s', 'DevAgent t'], DTAB = ['', 'DevAgent s', 'Today', 'Decisions', 'Project']
  const d = await sameAsDevAgent($, on, ['tab-devagents', 'da-s'], [], a => VTAB.includes(a) || a.startsWith('ViD · ViD console') || a.startsWith('As DevAgent s last posted it on GitHub'), a => DTAB.includes(a) || a.startsWith('ViD · DevAgent console') || a.startsWith('New for you'), f => (f.devagents = VDEVS), CONS())
  expect(JSON.stringify(d)).toBe(JSON.stringify(['same', 'same']))
})

test('BL2-1 D3.6 DevAgents: above the chosen view, when DevAgent last posted it on GitHub and when ViD read it; with no post, its own form', async ($, on) => {
  // the file written 3 Dec: the notes saved on 28 Nov said with their day, the read the same day by its time alone
  const log = await start($, on, vidWorld(f => (f.devagents = VDEVS)))
  await vpress($, 'tab-devagents', 'da-s')
  let s = await seen($)
  const LINE = 'As DevAgent s last posted it on GitHub, 28 Nov 06:02 · read 06:09'
  expect([s.has(LINE), s.at(LINE) >= 0 && s.at(LINE) < s.at('lanes notify and jobs'), s.has('has posted nothing yet')]).toEqual([true, true, false])
  // a view whose notes were never saved: its own form, the read still said
  log.files[`${ROOT}/.vid/face/console.json`] = VID_FILE(f => (f.devagents = [{ ...VDEVS[1], posted: '' }]))
  await reread($)
  s = await seen($)
  expect([s.has('DevAgent s has posted nothing yet · read 06:09'), s.has('last posted it on GitHub'), s.has('lanes notify and jobs')]).toEqual([true, false, true])
  // nothing posted, and nothing read either: it is not said to have posted nothing
  log.files[`${ROOT}/.vid/face/console.json`] = VID_FILE(f => (f.devagents = [{ ...VDEVS[1], posted: '', read: '' }]))
  await reread($)
  s = await seen($)
  expect([s.has('ViD has not looked yet at what is on GitHub for DevAgent s'), s.has('has posted nothing yet')]).toEqual([true, false])
})

test('BL2-1 D3.6 the DevAgent console draws no such line: the line is ViD’s DevAgents tab’s alone', async ($, on) => {
  await start($, on, watching())
  for (const t of ['devagent', 'today', 'decisions', 'project']) {
    await tab($, t)
    const s = await seen($)
    expect([t, s.has('last posted it on GitHub'), s.has('has posted nothing yet'), s.has('No view of DevAgent')]).toEqual([t, false, false, false])
  }
})

test('BL-B5 Decisions: the DevAgent console’s Decisions view at All lanes, picture for picture, but its scope line and what logs checks', async ($, on) => {
  // but for what logs an engineer's checks, the DevAgent's alone: its presets, each row's tick and the bulk bar (its last piece, of no
  // words, after Clear); the ticks' column stays on both sides, empty in ViD's (a picture of no words, 30 wide), so it is left out of
  // both; every other picture of no words, each row's separator among them, counted in order
  const DEV_ONLY = /^(This DevAgent|Not checked|Doubts open|New since I last checked|DevAgent · lanes|[☐☑]|\d+ selected|Log fine|Log doubt|Clear)/
  const gutter = (a: string, src: string) => a === '' && /^<svg [^>]*width="3[02]" /.test(src)
  const d = await sameAsDevAgent($, on, ['tab-decisions'], ['tab-decisions', 'preset-all'], (a, src) => gutter(a, src) || a.startsWith('ViD · ViD console') || TABPICS.test(a), (a, _src, prev) => (a === '' && prev === 'Clear') || a.startsWith('ViD · DevAgent console') || TABPICS.test(a) || DEV_ONLY.test(a))
  expect(JSON.stringify(d)).toBe(JSON.stringify(['same', 'same']))
})

test('BL-B5 Findings and summaries: what waits on the owner, the completion report with its outcome, each stage’s summary, each with its path', async ($, on) => {
  const log = await start($, on, vidWorld())
  await vpress($, 'tab-records')
  // a section's head is drawn in capitals, as every head of this console's: read without case
  const low = async () => {
    const j = (await seen($)).joined.toLowerCase()
    return { has: (t: string) => j.includes(t.toLowerCase()), at: (t: string) => j.indexOf(t.toLowerCase()) }
  }
  let s = await low()
  for (const t of ['What waits on the owner', '/project/.vid/decide/queue.html', 'ROW-004', 'The completion report', 'met', '/project/.vid/decide/completion.md', 'Complete: every condition holds.', 'Stage 2 · Applications · candidate 2', 'The summary of stage two.', '/project/.vid/decide/stage/2/2/summary.md', 'Stage 1 · Signing in · candidate 1', 'The summary of stage one.']) expect([t, s.has(t)]).toEqual([t, true])
  expect([s.at('What waits on the owner') < s.at('The completion report'), s.at('The completion report') < s.at('Stage 2 · Applications · candidate 2'), s.at('Stage 2 · Applications · candidate 2') < s.at('Stage 1 · Signing in · candidate 1')]).toEqual([true, true, true])
  log.files[`${ROOT}/.vid/face/console.json`] = VID_FILE(f => { f.completion.outcome = 'unmet 3'; f.stages[0].name = '' })
  await reread($)
  s = await low()
  expect([s.has('unmet 3'), s.has('Stage 2 · candidate 2')]).toEqual([true, true])
  log.files[`${ROOT}/.vid/face/console.json`] = VID_FILE(f => { f.findings = null; f.stages = []; f.completion = null })
  await reread($)
  expect((await seen($)).has('Nothing waits on the owner, and no stage has closed yet.')).toBe(true)
  expect([log.submits, log.fills, log.writes]).toEqual([[], [], []])
})

// LIVE-PANELS §4: the file's paths are from the project's folder: the local copy's drawn with that folder before them (the test above), one
// whole already as it stands (a file written before), GitHub's copy said to be where ViD runs; repo, the code repository's name
test('LIVE-PANELS §4 a record’s path: the panel’s own folder before it, a whole one as it stands, GitHub’s said where ViD runs; repo is read', async ($, on) => {
  expect(pathWords('.vid/decide/queue.html', '/project')).toBe('/project/.vid/decide/queue.html')
  expect(pathWords('.vid/decide/queue.html', '/project/')).toBe('/project/.vid/decide/queue.html')
  expect(pathWords('/elsewhere/.vid/decide/queue.html', '/project')).toBe('/elsewhere/.vid/decide/queue.html')
  expect(pathWords('.vid/decide/queue.html')).toBe(".vid/decide/queue.html in the project's folder where ViD runs")
  expect(pathWords('')).toBe('')
  expect([parseConsole(VID_FILE()).value!.vid!.repo, parseConsole(VID_FILE(f => delete f.repo)).value!.vid!.repo]).toEqual(['owner/code', ''])
  const log = await start($, on, vidWorld(f => { f.findings.path = '/elsewhere/.vid/decide/queue.html' }))
  await vpress($, 'tab-records')
  const { has } = await seen($)
  expect([has('/elsewhere/.vid/decide/queue.html'), has('/project/elsewhere'), has('/project/.vid/decide/completion.md'), has('where ViD runs')]).toEqual([true, false, true, false])
  expect([log.submits, log.writes]).toEqual([[], []])
})

test('BL-B5 a file that cannot be read, of another format, or not of kind vid, is said in one line', async ($, on) => {
  const log = await start($, on, vidWorld(undefined, { vconsole: '{"format":1,' }))
  expect((await seen($)).all.includes('The console’s file could not be read.')).toBe(true)
  log.files[`${ROOT}/.vid/face/console.json`] = VID_FILE(f => (f.format = 2))
  await reread($)
  expect((await seen($)).all.includes('The console’s file is of format 2; this panel reads format 1.')).toBe(true)
  log.files[`${ROOT}/.vid/face/console.json`] = AS_DEVAGENT()
  await reread($)
  const s = await seen($)
  expect([s.all.includes('ViD’s console file is not of kind vid.'), s.all.includes('ViD · ViD console')]).toEqual([true, true])
})

// at real-data size: each view within what the app draws (APP_DRAWS), and each picture within what it draws of one
const W60 = (i: number, what: string) => `${what} ${i}: words of the size a real record carries, a sentence long and then some more of it`
const nest6 = (k: number) => Array.from({ length: 6 }, (_, d) => `${'  '.repeat(d)}- ${W60(k * 10 + d, 'Nested')}`)
const VID_AT_SIZE = (): string => {
  const big = consoleAtSize()
  const held = Array.from({ length: 40 }, (_, i) => [`### ROW-${100 + i}`, '', `- step-${i}, at a1b2c3: ${W60(i, 'evidence missing')}`, `- step-${i}, at d4e5f6: ${W60(i, 'answered')}`, ...nest6(i), ''].join('\n'))
  const finds = Array.from({ length: 300 }, (_, i) => `| ${['high', 'medium', 'low'][i % 3]} | ROW-${i} | ${W60(i, 'A finding')} |`)
  const findings = ['# ViD: what waits on the owner', '', '## Held', '', ...held, '', '## Findings', '', '| Severity | Tag | Finding |', '|---|---|---|', ...finds, ''].join('\n')
  const summary = (n: number) => [`# Stage ${n}`, '', ...Array.from({ length: 52 }, (_, i) => (i % 9 === 0 ? `## Part ${i}` : `- ${W60(i, 'Summary line')}`)), ...nest6(n), ''].join('\n')
  const report = ['# The completion report', '', ...Array.from({ length: 192 }, (_, i) => (i % 20 === 0 ? `## ${i / 20 + 1}. Part` : `- ${W60(i, 'Report line')}`)), ''].join('\n')
  const cards = Array.from({ length: 450 }, (_, i) => ({ id: `ROW-${i}`, family: 'AAAAOBP'[i % 7], what: W60(i, 'A decision'), who: 'ViD (its newest decision on the row)', why: W60(i, 'Why'), when: `2026-11-${String(30 - (i % 28)).padStart(2, '0')}T10:00:00Z`, module: '', moved: '' }))
  return VID_FILE(f => {
    f.board = big.board
    f.cards = cards
    f.findings = { md: findings, path: '/project/.vid/decide/queue.html' }
    f.stages = Array.from({ length: 9 }, (_, i) => ({ n: 8 - i, name: W60(8 - i, 'Stage'), candidate: 1, md: summary(8 - i), path: `/project/.vid/decide/stage/${8 - i}/1/summary.md` }))
    f.completion = { md: report, outcome: 'unmet 2', path: '/project/.vid/decide/completion.md' }
  })
}
for (const name of ['decisions', 'project', 'records']) {
  test(`BL-B5 at real-data size ${name} stays within what the app draws`, async ($, on) => {
    await start($, on, vidWorld(undefined, { vconsole: VID_AT_SIZE() }))
    await vpress($, `tab-${name}`)
    const bad: string[] = []
    for (const cols of [120, 56]) {
      const tree = await treeOf($, cols)
      const m = measure(tree)
      console.log(`BL-B5: ${name}, ${cols} columns: ${m.pieces} pieces, ${m.deep} deep, ${m.chars} characters`)
      if (!inBounds(tree)) bad.push(`${name}-${cols}`)
      for (const p of picsOf(tree)) if (p.source.length > 131072) bad.push(`${name}-${cols} picture of ${p.source.length}`)
    }
    const { all } = await seen($)
    expect([name, all.includes(VBAR), bad]).toEqual([name, true, []])
    // a page too long is cut and says so, with where the whole page is
    if (name === 'records') expect(all.some(t => /^\d+ more parts · the whole page: \/project\/\.vid\/decide\//.test(t))).toBe(true)
  })
}

test('BL-B5 a record’s block too big for one picture is drawn in pieces, each picture within the limit, drawn to its end', async ($, on) => {
  const paras = Array.from({ length: 20 }, (_, i) => `${'some words '.repeat(190)}paragraph ${i}`).join('\n\n')
  const huge = `${'some words '.repeat(4200)}the-last-words`
  const log = await start($, on, vidWorld(f => {
    f.findings.md = `# ViD: what waits on the owner\n\n${paras}\n`
    f.stages[0].md = `# Stage 2, closed\n\n${huge}\n`
  }))
  await vpress($, 'tab-records')
  const bad: string[] = []
  const measured = async () => {
    for (const cols of [120, 56]) {
      const tree = await treeOf($, cols)
      if (!inBounds(tree)) bad.push(`${cols} out of bounds`)
      for (const p of picsOf(tree)) if (p.source.length > 131072) bad.push(`${cols}: a picture of ${p.source.length}`)
    }
  }
  await measured()
  // the block alone on the tab: drawn to its end, in more than one picture
  log.files[`${ROOT}/.vid/face/console.json`] = VID_FILE(f => { f.findings = null; f.completion = null; f.stages = [{ ...f.stages[0], md: `# Stage 2, closed\n\n${huge}\n` }] })
  await reread($)
  await measured()
  const pics = picsOf(await treeOf($, 56)).filter(p => /some words/.test(p.alt))
  expect([bad, (await seen($, 56)).all.some(t => /the-last-words/.test(t)), pics.length > 1]).toEqual([[], true, true])
})

test('BL-B5 a table row too big for one picture: every word of each cell drawn (or the cut said), each cell inside its picture, each picture within the limit', async ($, on) => {
  const md = ['# ViD: what waits on the owner', '', '| Finding | Mark |', '|---|---|', `| ${'some words '.repeat(2300)}the-cell-end | IMPORTANT |`, '| a small row | small |', ''].join('\n')
  await start($, on, vidWorld(f => { f.findings = { md, path: '/project/.vid/decide/queue.html' }; f.stages = []; f.completion = null }))
  await vpress($, 'tab-records')
  for (const cols of [120, 56]) {
    const bad: string[] = []
    const tree = await treeOf($, cols)
    if (!inBounds(tree)) bad.push(`${cols} out of bounds`)
    let important = 0
    for (const p of picsOf(tree)) {
      if (p.source.length > 131072) bad.push(`${cols}: a picture of ${p.source.length}`)
      const [, w, h] = /viewBox="0 0 ([\d.]+) ([\d.]+)"/.exec(p.source)!.map(Number)
      for (const m of p.source.matchAll(/<text x="(-?[\d.]+)" y="(-?[\d.]+)"[^>]*>(.*?)<\/text>/g)) {
        const x = Number(m[1]), y = Number(m[2])
        if (x < 0 || x > w || y < 0 || y > h) bad.push(`${cols}: ${m[3].replace(/<[^>]*>/g, '').slice(0, 30)} at ${x},${y} outside ${w}x${h}`)
        if (/IMPORTANT/.test(m[3])) important++
      }
    }
    // the cell's last words drawn, or the page's cut line says what is not (never a cell cut in silence)
    const { all } = await seen($, cols)
    const whole = all.some(t => /the-cell-end/.test(t)) || all.some(t => / more parts · the whole page: \/project\/\.vid\/decide\/queue\.html$/.test(t))
    expect([cols, bad.slice(0, 5), important, whole]).toEqual([cols, [], 1, true])
  }
})

// a long row drawn as its cells draws every column of the table's head, an empty cell where the row has none
test('BL-B5 a long row with fewer cells than the head: every column’s head drawn, the missing cell empty', async ($, on) => {
  const md = ['# ViD: what waits on the owner', '', '| Finding | Mark |', '|---|---|', `| ${'some words '.repeat(2300)}the-cell-end |`, ''].join('\n')
  await start($, on, vidWorld(f => { f.findings = { md, path: '/project/.vid/decide/queue.html' }; f.stages = []; f.completion = null }))
  await vpress($, 'tab-records')
  for (const cols of [120, 56]) {
    const j = (await seen($, cols)).joined.toLowerCase()
    const cut = / more parts · the whole page: /.test(j)
    expect([cols, j.includes('the-cell-end') || cut, j.includes('mark') || cut]).toEqual([cols, true, true])
  }
})

// a record page longer than one draw is paged in the panel: its "more parts" line a press that moves the page's start to the part after
// the last one drawn, a press back to the start; every part reached, every draw within what the app draws, nothing sent to the chat
// the keys of the buttons a drawing holds
const pressable = (x: any, out: string[] = []): string[] => {
  if (!x || typeof x !== 'object') return out
  if (Array.isArray(x)) {
    x.forEach(y => pressable(y, out))
    return out
  }
  if (x.type === 'Button') out.push(String(x.props?.key ?? x.key ?? ''))
  pressable(x.children ?? x.props?.children, out)
  return out
}
// the findings page paged from its start to its end at a width: what each draw held, and what went wrong on the way
const pagedToEnd = async ($: any, cols: number): Promise<{ bad: string[]; presses: number; words: string }> => {
  const bad: string[] = []
  const words: string[] = []
  let presses = 0
  const ui = await $.ui.mount(PANE('desktop', cols))
  for (;;) {
    const tree = await treeOf($, cols)
    if (!inBounds(tree)) bad.push(`draw ${presses}: past what the app draws`)
    for (const p of picsOf(tree)) if (p.source.length > 131072) bad.push(`draw ${presses}: a picture of ${p.source.length}`)
    const all = walkWords(tree)
    words.push(all.join('\n'))
    const keys = pressable(tree)
    // the page's start, once moved on, can be pressed back to; the path line stays while parts are left
    if (presses > 0 && !keys.includes('findings-start')) bad.push(`draw ${presses}: no press back to the start`)
    if (!keys.includes('findings-more')) break
    if (!/\b\d+ more parts · the whole page: \/project\/\.vid\/decide\/queue\.html\b/.test(all.join(' '))) bad.push(`draw ${presses}: no path line`)
    await ui.press({ key: 'findings-more' })
    if (++presses > 100) {
      bad.push('no end after 100 presses')
      break
    }
  }
  if (presses) await ui.press({ key: 'findings-start' })
  await ui.unmount()
  return { bad, presses, words: words.join('\n') }
}
test('the records view: a findings page of 3,000 items paged to its end in the panel, each draw within what the app draws, nothing sent', async ($, on) => {
  const items = Array.from({ length: 3000 }, (_, i) => `- item-${i + 1}: a finding of the length a real record line carries`)
  const md = ['# ViD: what waits on the owner', '', '## Findings', '', ...items, ''].join('\n')
  const log = await start($, on, vidWorld(f => { f.findings = { md, path: '/project/.vid/decide/queue.html' } }))
  await vpress($, 'tab-records')
  const { bad, presses, words } = await pagedToEnd($, 56)
  const reached = new Set(Array.from(words.matchAll(/\bitem-(\d+):/g), m => Number(m[1])))
  const missed = Array.from({ length: 3000 }, (_, i) => i + 1).filter(i => !reached.has(i))
  console.log(`the records view: 3,000 items reached in ${presses + 1} draws`)
  expect([bad, presses > 0, reached.has(3000), missed.slice(0, 5), missed.length]).toEqual([[], true, true, [], 0])
  // pressed back to the start: the first items again, the press gone
  const tree = await treeOf($, 56)
  expect([walkWords(tree).some(t => /^item-1:/.test(t)), pressable(tree).includes('findings-start'), pressable(tree).includes('findings-more')]).toEqual([true, false, true])
  expect([log.submits, log.fills, log.writes]).toEqual([[], [], []])
})

const pagesToEnd = async ($: any, on: any, which: 'tables' | 'heads') => {
  const wide = (r: number, k: number) => `${'word '.repeat(118)}cell-${r}-${k}`
  const tables: [string, string[]][] = [
    // four columns of twenty rows, each cell some 600 characters
    [['# F', '', '| A | B | C | D |', '|---|---|---|---|', ...Array.from({ length: 20 }, (_, r) => `| ${Array.from({ length: 4 }, (_, k) => wide(r, k)).join(' | ')} |`), '', 'END-MARK-1', ''].join('\n'), Array.from({ length: 80 }, (_, i) => `cell-${Math.floor(i / 4)}-${i % 4}`)],
    // sixteen columns in one row, each cell under 200 characters
    [['# F', '', `| ${Array.from({ length: 16 }, (_, k) => `H${k}`).join(' | ')} |`, `|${'---|'.repeat(16)}`, `| ${Array.from({ length: 16 }, (_, k) => `${'x'.repeat(180)} col-${k}`).join(' | ')} |`, '', 'END-MARK-1', ''].join('\n'), Array.from({ length: 16 }, (_, k) => `col-${k}`)],
    // twelve columns of forty rows, each cell a word with no space in it
    [['# F', '', `| ${Array.from({ length: 12 }, (_, k) => `H${k}`).join(' | ')} |`, `|${'---|'.repeat(12)}`, ...Array.from({ length: 40 }, (_, r) => `| ${Array.from({ length: 12 }, (_, k) => `checks/cases/face-kit-${r}-${k}.sh`).join(' | ')} |`), '', 'END-MARK-1', ''].join('\n'), ['face-kit-39-11.sh', 'face-kit-0-0.sh']],
  ]
  const heads: [string, string[]][] = [
    // one column whose head is longer than a whole draw
    [['# F', '', `| ${'word '.repeat(60000)}end-of-head |`, '|---|', '| the-small-row |', '', 'END-MARK-1', ''].join('\n'), ['end-of-head', 'the-small-row']],
    // a heading longer than one picture holds
    [[`# ${'heading '.repeat(1000)}heading-end`, '', 'END-MARK-1', ''].join('\n'), ['heading-end']],
    // a table of a head alone, longer than a whole draw
    [['# F', '', `| ${'word '.repeat(60000)}lone-head-end |`, '|---|', '', 'END-MARK-1', ''].join('\n'), ['lone-head-end']],
  ]
  const log = await start($, on, vidWorld(f => { f.stages = []; f.completion = null }))
  await vpress($, 'tab-records')
  for (const [n, [md, marks]] of { tables, heads }[which].entries()) {
    log.files[`${ROOT}/.vid/face/console.json`] = VID_FILE(f => { f.findings = { md, path: '/project/.vid/decide/queue.html' }; f.stages = []; f.completion = null })
    await reread($)
    for (const cols of [56, 120]) {
      const { bad, words } = await pagedToEnd($, cols)
      // a narrow column breaks a word over its lines, and a head is drawn in capitals: read with no white space, without case
      const one = words.replace(/\s+/g, '').toLowerCase()
      expect([n, cols, bad, marks.filter(t => !one.includes(t.toLowerCase())), one.includes('end-mark-1')]).toEqual([n, cols, [], [], true])
    }
  }
  expect([log.submits, log.fills, log.writes]).toEqual([[], [], []])
}
test('the records view: wide tables, each paged to its end, no part past what one draw holds', async ($, on) => pagesToEnd($, on, 'tables'))
test('the records view: a huge table head and a long heading, each paged to its end, no part past what one draw holds', async ($, on) => pagesToEnd($, on, 'heads'))

test('the records view: a store saved before has no starts; each page keeps its own start; a start past a shorter page reads as its first part', async ($, on) => {
  expect(blankDesk().parts).toEqual({})
  const old: any = { ...blankVidDesk(), tab: 'records' }
  delete old.parts
  const long = (tag: string, n: number) => ['# T', '', ...Array.from({ length: n }, (_, i) => `- ${tag}-${i + 1}: a line of the length a real record line carries`), ''].join('\n')
  const log = await start($, on, vidWorld(f => { f.findings = { md: long('find', 3000), path: '/project/.vid/decide/queue.html' }; f.stages[0].md = long('sum', 3000) }), { vdesk: old })
  const press = async (...keys: string[]) => {
    const ui = await $.ui.mount(PANE('desktop', 56))
    for (const key of keys) await ui.press({ key })
    await ui.unmount()
  }
  await press('tab-records')
  // each page's range line, in the pages' order, and whether a numbered line is drawn
  const state = async () => {
    const tree = await treeOf($, 56)
    const words = walkWords(tree).join('\n')
    return { keys: pressable(tree), ranges: Array.from(words.matchAll(/parts (\d+) to (\d+) of (\d+)/g), m => [Number(m[1]), Number(m[2]), Number(m[3])]), has: (t: string, i: number) => new RegExp(`\\b${t}-${i}:`).test(words) }
  }
  let s = await state()
  expect([s.has('find', 1), s.has('sum', 1), s.keys.filter(k => k.endsWith('-start')), s.ranges]).toEqual([true, true, [], []])
  // the findings page moved on twice, the stage's summary once: each from its own start, the part before it not drawn (a page's
  // first part is its heading, so its part k is its item k - 1)
  await press('findings-more', 'findings-more', 'summary-2-more')
  s = await state()
  const [[fa, fb], [sa, sb]] = s.ranges
  expect([s.ranges.length, fa > 2, sa > 2, s.has('find', fa - 1), s.has('find', fb - 1), s.has('find', fa - 2), s.has('sum', sa - 1), s.has('sum', sb - 1), s.has('sum', sa - 2)]).toEqual([2, true, true, true, true, false, true, true, false])
  // the findings page back to its start; the summary's start kept
  await press('findings-start')
  s = await state()
  expect([s.has('find', 1), s.keys.includes('findings-start'), s.ranges.map(r => r[0])]).toEqual([true, false, [sa]])
  // a findings page now shorter than its kept start: drawn from its first part
  await press('findings-more', 'findings-more')
  log.files[`${ROOT}/.vid/face/console.json`] = VID_FILE(f => { f.findings = { md: long('find', 5), path: '/project/.vid/decide/queue.html' }; f.stages[0].md = long('sum', 3000) })
  await reread($)
  s = await state()
  // drawn from its first part (as many as the long summary beside it leaves room for): no range line and nothing to go back to
  expect([s.keys.includes('findings-start'), s.ranges.map(r => r[0])]).toEqual([false, [sa]])
  expect([log.submits, log.fills, log.writes]).toEqual([[], [], []])
})

// BL-B5: the DevAgent console drawn as main 2782cd0d draws it, byte for byte: each view's whole tree, hashed, at two widths (but for
// each press's handle, which the kit makes anew at every run); the hashes below were taken from main's face module with this same test;
// Project's four were taken again with LIVE-PANELS §8 (stage 1, closing, carries the accent, and Stage now names 1 and 2), and all
// fourteen with its S1: each piece's name, and a picture holding the colours it uses alone; what they draw is the same
const hashOf = (s: string): string => {
  let h1 = 0xdeadbeef, h2 = 0x41c6ce57
  for (let i = 0; i < s.length; i++) {
    const ch = s.charCodeAt(i)
    h1 = Math.imul(h1 ^ ch, 2654435761)
    h2 = Math.imul(h2 ^ ch, 1597334677)
  }
  h1 = Math.imul(h1 ^ (h1 >>> 16), 2246822507) ^ Math.imul(h2 ^ (h2 >>> 13), 3266489909)
  h2 = Math.imul(h2 ^ (h2 >>> 16), 2246822507) ^ Math.imul(h1 ^ (h1 >>> 13), 3266489909)
  return `${s.length}-${(h2 >>> 0).toString(16)}-${(h1 >>> 0).toString(16)}`
}
const drawnAs = async ($: any, name: string, got: Record<string, string>) => {
  for (const cols of [120, 56]) got[`${name}-${cols}`] = hashOf(JSON.stringify(await treeOf($, cols), (k, v) => (k === 'handle' ? undefined : v)))
}
const AS_MAIN_AUTO: Record<string, string> = {
  'devagent-120': '57839-fcf05c43-e45443b',
  'devagent-56': '59324-e7574b68-f3edd8e',
  'today-120': '66099-2598985-54c619c6',
  'today-56': '52975-a162457e-5af54dc8',
  'decisions-120': '93167-82c96c30-3a080f1',
  'decisions-56': '87152-832e7438-ccd88cdb',
  'project-120': '49987-a56bed49-c7b77c87',
  'project-56': '50584-80cdcb5d-6e38244',
}
const AS_MAIN_MANUAL: Record<string, string> = {
  'manual-project-120': '48618-8e7db8f8-f3993c6',
  'manual-project-56': '49215-3b01a845-7a751357',
  'card-120': '33373-bc5d6208-7b61f5b5',
  'card-56': '34320-3ddff90d-83794af5',
  'finding-120': '77002-ee45665e-cb81b1b8',
  'finding-56': '77944-7b4edae-c61c9381',
}

test('BL-B5 the DevAgent console draws byte for byte as main: its four views in GitHub auto, at two widths', async ($, on) => {
  await start($, on, watching())
  const got: Record<string, string> = {}
  for (const t of ['devagent', 'today', 'decisions', 'project']) {
    await tab($, t)
    await drawnAs($, t, got)
  }
  expect(JSON.stringify(got)).toBe(JSON.stringify(AS_MAIN_AUTO))
})

test('BL-B5 the DevAgent console draws byte for byte as main: GitHub manual, a decision opened and its finding, at two widths', async ($, on) => {
  await start($, on, watching(c => (c.mode = 'manual')))
  const got: Record<string, string> = {}
  await tab($, 'project')
  await drawnAs($, 'manual-project', got)
  const ui = await $.ui.mount(PANE('desktop', 120))
  await openCard(ui, 'D-112')
  await ui.unmount()
  await drawnAs($, 'card', got)
  const ui2 = await $.ui.mount(PANE('desktop', 120))
  await ui2.press({ key: 'raise' })
  await ui2.unmount()
  await drawnAs($, 'finding', got)
  expect(JSON.stringify(got)).toBe(JSON.stringify(AS_MAIN_MANUAL))
})

// --- ViD's messages to the dev side (the DevAgent communication design §3.8) -----------------------------------------------

// n messages newest first, as checks/tell.sh json writes them: every third open, the others finished, k minutes apart from now back
const MESSAGES = (n: number, manual = false) => ({
  manual,
  all: Array.from({ length: n }, (_, i) => {
    const k = n - i, open = !manual && k % 3 === 0
    return { k, n: 40 + k, kind: 'do', to: manual ? 'the team' : 'Ada', say: `Message ${k} asks for its report.`, state: manual ? 'sent' : open ? 'not read yet' : 'done', open, sent: utc(i * 10 + 5), taken: open || manual ? '' : utc(i * 10 + 3), done: open || manual ? '' : utc(i * 10 + 2), asked: '', over: open ? '' : utc(i * 10 + (manual ? 5 : 2)), url: `https://github.com/owner/code/issues/${40 + k}#issuecomment-${k}` }
  }),
})
const said = (all: string[]) => all.filter(t => /^\S.*: Message \d+ asks/.test(t)).map(t => Number(/Message (\d+)/.exec(t)![1]))

test('§3.8 the messages stand between Changed and The rest: open ones oldest first, the finished of the past day crossed out, each with its link', async ($, on) => {
  await start($, on, listed(l => { l.messages = MESSAGES(7) }))
  const ui = await $.ui.mount(PANE('desktop', 120))
  const { all, at, has } = await drawn(ui)
  expect(all.lastIndexOf('Changed')).toBeLessThan(all.lastIndexOf('Messages'))
  expect(all.lastIndexOf('Messages')).toBeLessThan(all.lastIndexOf('The rest'))
  expect(all).toContain('2 open')
  expect(said(all)).toEqual([3, 6, 7, 5, 4, 2, 1])
  expect(has('45 min · not read yet ·')).toBe(true)
  expect(has('done 2 min ago ·')).toBe(true)
  const struck = (await ui.findAll({ type: 'Text' })).filter((t: any) => t.props.strikethrough === true).map((t: any) => t.text)
  expect(said(struck)).toEqual([7, 5, 4, 2, 1])
  const hrefs = (await ui.findAll({ type: 'Link' })).map((l: any) => l.props.href)
  for (let k = 1; k <= 7; k++) expect(hrefs).toContain(`https://github.com/owner/code/issues/${40 + k}#issuecomment-${k}`)
  expect(at('▸ All messages (7)')).toBeGreaterThan(at('Ada: Message 1 asks for its report.'))
  // no item of the owner's
  expect(all).toContain('3, only you can do, in order')
  await ui.unmount()
})

test('§3.8 All messages opens in the panel, newest first, 25 a page, each with its state and times', async ($, on) => {
  await start($, on, listed(l => { l.messages = MESSAGES(60); l.messages.all.forEach((x: any) => { if (!x.open) x.over = '2026-01-02T10:00:00Z'; x.open = false }) }))
  const ui = await $.ui.mount(PANE('desktop', 120))
  expect(said((await drawn(ui)).all)).toEqual([])
  const range = (a: number, b: number) => Array.from({ length: a - b + 1 }, (_, i) => a - i)
  await ui.press({ key: 'messages' })
  let d = await drawn(ui)
  expect(said(d.all)).toEqual(range(60, 36))
  expect(d.has('1 to 25 of 60, newest first')).toBe(true)
  expect(d.all.some(t => /^done · sent \d+ \w+, \d\d:\d\d UTC · taken .* UTC · done .* UTC ·$/.test(t))).toBe(true)
  expect(await ui.find({ type: 'Button', key: 'messages-newer' })).toBeUndefined()
  await ui.press({ key: 'messages-older' })
  expect(said((await drawn(ui)).all)).toEqual(range(35, 11))
  await ui.press({ key: 'messages-older' })
  d = await drawn(ui)
  expect(said(d.all)).toEqual(range(10, 1))
  expect(await ui.find({ type: 'Button', key: 'messages-older' })).toBeUndefined()
  await ui.press({ key: 'messages-newer' })
  expect(said((await drawn(ui)).all)).toEqual(range(35, 11))
  await ui.press({ key: 'messages' })
  expect(said((await drawn(ui)).all)).toEqual([])
  await ui.unmount()
})

test('§3.8 GitHub manual: what was sent in the past day, nothing open, nothing crossed out', async ($, on) => {
  await start($, on, listed(l => { l.messages = MESSAGES(3, true) }))
  const ui = await $.ui.mount(PANE('desktop', 120))
  const { all, has } = await drawn(ui)
  expect(said(all)).toEqual([3, 2, 1])
  expect([has('not read yet'), all.some(t => /^\d+ open$|^none open$/.test(t))]).toEqual([false, false])
  expect((await ui.findAll({ type: 'Text' })).some((t: any) => t.props.strikethrough === true)).toBe(false)
  expect(has('All messages (3)')).toBe(true)
  await ui.unmount()
})

test('§3.8 a list with no messages is drawn as it was: no section, the same tree', async ($, on) => {
  const log = await start($, on, listed())
  const draw = async () => JSON.stringify(await ($ as any).ui.render(PANE('desktop', 120) as any))
  const before = await draw()
  expect(before.includes('Messages')).toBe(false)
  for (const none of [undefined, null, { manual: false, all: [] }]) {
    log.files[`${ROOT}/.vid/face/list.json`] = LIST(l => { l.messages = none })
    await reread($)
    expect(await draw()).toBe(before)
  }
  expect(parseList(LIST()).value?.messages).toBeNull()
})

test('§3.8 several hundred messages stay within what the app draws, All messages open or shut, beside a plan of any size', async ($, on) => {
  const log = await start($, on, listed(l => { l.messages = MESSAGES(3) }))
  const most: Record<number, number> = {}
  for (const per of [0, 40, 130]) {
    for (const n of [40, 400, 900]) {
      log.files[`${ROOT}/.vid/face/list.json`] = LIST(l => {
        if (per) ofPlan(l, 3, per)
        l.messages = MESSAGES(n)
        l.messages.all.forEach((x: any) => { x.say = `${x.say.slice(0, -1)} ${'in many plain words '.repeat(8)}`.slice(0, 160) })
      })
      await reread($)
      for (const cols of [120, 56]) {
        const x = await ($ as any).ui.render(PANE('desktop', cols) as any)
        const m = measure(x)
        console.log(`§3.8: ${n} messages, ${3 * per} steps, ${cols} columns: ${m.pieces} pieces, ${m.chars} characters, ${m.text} of text`)
        expect([n, per, cols, inBounds(x)]).toEqual([n, per, cols, true])
        expect(JSON.stringify(x).includes('too long for the app')).toBe(false)
        most[per * 1000 + cols] = Math.max(most[per * 1000 + cols] ?? 0, n > 40 && !per ? m.pieces : 0)
        if (!per && n > 40) expect(m.pieces).toBe(most[per * 1000 + cols])
        expect(walkWords(x).some(t => t.includes(`All messages (${n})`))).toBe(true)
      }
      if (n === 40 && per === 0) await vpress($, 'messages')
    }
  }
})

// the same section in ViD's console, a tab of its own (GitHub auto, where the panel is the console once its file is there)
const tabsHere = async (ui: any) => (await keysOf(ui, 'Button')).filter(k => k.startsWith('tab-'))

test('§3.8 ViD’s console: a Messages tab, the open ones in its name, drawn as the list draws the section', async ($, on) => {
  const log = await start($, on, vidWorld(f => { f.messages = MESSAGES(7); f.devagents = VDEVS }))
  const ui = await $.ui.mount(PANE('desktop', 120))
  expect(await tabsHere(ui)).toEqual(['tab-project', 'tab-decisions', 'tab-records', 'tab-devagents', 'tab-messages'])
  expect((await seen($)).all.includes('Messages (2 open)')).toBe(true)
  expect(said((await drawn(ui)).all)).toEqual([])
  await ui.press({ key: 'tab-messages' })
  const { all, at, has } = await drawn(ui)
  expect(said(all)).toEqual([3, 6, 7, 5, 4, 2, 1])
  expect([has('45 min · not read yet ·'), has('done 2 min ago ·')]).toEqual([true, true])
  const struck = (await ui.findAll({ type: 'Text' })).filter((t: any) => t.props.strikethrough === true).map((t: any) => t.text)
  expect(said(struck)).toEqual([7, 5, 4, 2, 1])
  const hrefs = (await ui.findAll({ type: 'Link' })).map((l: any) => l.props.href)
  for (let k = 1; k <= 7; k++) expect(hrefs).toContain(`https://github.com/owner/code/issues/${40 + k}#issuecomment-${k}`)
  expect(at('▸ All messages (7)')).toBeGreaterThan(at('Ada: Message 1 asks for its report.'))
  await ui.unmount()
  // a message taken since: the file written again is drawn again, in the tab on show
  log.files[`${ROOT}/.vid/face/console.json`] = VID_FILE(f => { f.messages = MESSAGES(7); f.messages.all.forEach((x: any) => { if (x.open) Object.assign(x, { open: false, state: 'done', over: utc(1) }) }) })
  await reread($)
  const s = await seen($)
  expect([s.all.includes('Messages'), s.all.includes('Messages (2 open)')]).toEqual([true, false])
  expect([log.submits, log.fills, log.writes]).toEqual([[], [], []])
})

test('§3.8 ViD’s console: All messages opens in the tab, newest first, 25 a page', async ($, on) => {
  await start($, on, vidWorld(f => { f.messages = MESSAGES(60); f.messages.all.forEach((x: any) => { if (!x.open) x.over = '2026-01-02T10:00:00Z'; x.open = false }) }))
  const ui = await $.ui.mount(PANE('desktop', 120))
  const range = (a: number, b: number) => Array.from({ length: a - b + 1 }, (_, i) => a - i)
  await ui.press({ key: 'tab-messages' })
  expect((await drawn(ui)).has('None open, and none finished in the past day.')).toBe(true)
  await ui.press({ key: 'messages' })
  const d = await drawn(ui)
  expect([said(d.all), d.has('1 to 25 of 60, newest first')]).toEqual([range(60, 36), true])
  await ui.press({ key: 'messages-older' })
  await ui.press({ key: 'messages-older' })
  expect(said((await drawn(ui)).all)).toEqual(range(10, 1))
  await ui.press({ key: 'messages-newer' })
  expect(said((await drawn(ui)).all)).toEqual(range(35, 11))
  await ui.press({ key: 'messages' })
  expect(said((await drawn(ui)).all)).toEqual([])
  await ui.unmount()
})

test('§3.8 a console with no messages is drawn as it was, and a DevAgent’s own console never shows them', async ($, on) => {
  const log = await start($, on, vidWorld(f => { f.devagents = VDEVS }))
  const draw = async () => JSON.stringify(await ($ as any).ui.render(PANE('desktop', 120) as any))
  const before = await draw()
  expect(before.includes('Messages')).toBe(false)
  for (const none of [null, { manual: false, all: [] }]) {
    log.files[`${ROOT}/.vid/face/console.json`] = VID_FILE(f => { f.devagents = VDEVS; f.messages = none })
    await reread($)
    expect(await draw()).toBe(before)
  }
  expect(parseConsole(VID_FILE()).value?.vid?.messages).toBeNull()
  expect(parseConsole(AS_DEVAGENT(f => { f.messages = MESSAGES(3) })).value?.vid).toBeNull()
})

test('§3.8 a DevAgent’s own console with messages in its file has no such tab', async ($, on) => {
  await start($, on, watching((c: any) => { c.messages = MESSAGES(3) }))
  const ui = await $.ui.mount(PANE('desktop', 120))
  expect(await tabsHere(ui)).toEqual(['tab-devagent', 'tab-today', 'tab-decisions', 'tab-project'])
  await ui.unmount()
})

test('§3.8 ViD’s console at real-data size with several hundred messages: every tab stays within what the app draws', async ($, on) => {
  const log = await start($, on, vidWorld())
  const sized = (n: number) => edited(VID_AT_SIZE(), (f: any) => {
    f.devagents = [{ ...VDEVS[1], file: consoleAtSize() }, ...Array.from({ length: 9 }, (_, i) => ({ ...VDEVS[0], name: `n${i}` }))]
    f.messages = MESSAGES(n)
    f.messages.all.forEach((x: any) => { x.say = `${x.say.slice(0, -1)} ${'in many plain words '.repeat(8)}`.slice(0, 160) })
  })
  const most: Record<number, number> = {}
  for (const n of [40, 400, 900]) {
    log.files[`${ROOT}/.vid/face/console.json`] = sized(n)
    await reread($)
    // the other tabs take nothing from the messages but the count in a tab's name: drawn with the fewest and the most
    for (const name of n === 400 ? ['messages'] : ['project', 'decisions', 'records', 'devagents', 'messages']) {
      await vpress($, `tab-${name}`)
      // All messages open from here on
      if (name === 'messages' && n === 40) await vpress($, 'messages')
      for (const cols of [120, 56]) {
        const x = await ($ as any).ui.render(PANE('desktop', cols) as any)
        const m = measure(x)
        console.log(`§3.8 console: ${n} messages, ${name}, ${cols} columns: ${m.pieces} pieces, ${m.chars} characters, ${m.text} of text`)
        expect([n, name, cols, inBounds(x)]).toEqual([n, name, cols, true])
        expect(JSON.stringify(x).includes('too long for the app')).toBe(false)
        if (name === 'messages') {
          expect(JSON.stringify(x).includes(`▾ All messages (${n})`)).toBe(true)
          if (n === 400) most[cols] = m.pieces
          if (n === 900) expect(m.pieces).toBe(most[cols])
        }
      }
    }
  }
})

test('§3.8 after a switch from GitHub manual, what was posted there is sent: not open, not crossed out, beside GitHub auto’s own', async ($, on) => {
  const mixed = () => ({ manual: false, all: [...MESSAGES(3).all, ...MESSAGES(1, true).all.map((x: any) => ({ ...x, k: 0, say: 'Message 0 asks for its report.' }))] })
  await start($, on, vidWorld(f => { f.messages = mixed() }))
  const ui = await $.ui.mount(PANE('desktop', 120))
  await ui.press({ key: 'tab-messages' })
  const struck = (await ui.findAll({ type: 'Text' })).filter((t: any) => t.props.strikethrough === true).map((t: any) => t.text)
  expect([said((await drawn(ui)).all).includes(0), said(struck).sort()]).toEqual([true, [1, 2]])
  expect((await seen($)).all.includes('Messages (1 open)')).toBe(true)
  await ui.unmount()
})

// PACE-TAB (docs/specs/PACE-TAB-SPEC.md §2, §6, §11): the progress over time and the finish date, in both panels. The field as ViD writes it: a
// project of 640 tests, five accepted a day for the sixty days up to yesterday, in two releases
const PACE = (fn: (p: any) => void = () => undefined): any => {
  const day = (back: number) => new Date(NOW - back * 86400000).toISOString().slice(0, 10)
  const days = Array.from({ length: 61 }, (_, i) => [day(61 - i), i * 5, 640, i ? 5 : 0, 0, 0, 0, 0])
  const p = { from: day(61), noDay: 0, toPlace: 0, days, releases: [{ n: 0, days: days.slice(0, 21).map(x => [x[0], x[1], 100, x[3]]) }, { n: 1, days: days.slice(20).map((x, i) => [x[0], i * 5, 540, i ? 5 : 0]) }] }
  fn(p)
  return p
}
const PACE_KEY = `pace ${ROOT}`
const DATED = /bout \d|pace holds|ashed|A week ago/
const noStarts = (on: any): string[] => {
  const ran: string[] = []
  on('process.run', (_: any, e: any) => {
    ran.push(String(e.argv))
    return { value: { exitCode: 1, stdout: '', stderr: '', isStdoutTruncated: false, isStderrTruncated: false } }
  })
  return ran
}

test('PACE-TAB GitHub auto: Progress after Project; off at first; a press turns it on and keeps the days, another conversation’s press is taken, turn it off ends it', async ($, on) => {
  const kept: Record<string, unknown> = {}, ran = noStarts(on)
  const log = await startKept($, on, vidWorld(f => { f.written = new Date(NOW).toISOString(); f.pace = PACE(); f.board.stages[0].n = 0; f.board.stages[0].name = 'Foundation'; f.devagents = VDEVS }), kept)
  const tabs = async () => {
    const ui = await $.ui.mount(PANE('desktop', 120))
    const got = (await keysOf(ui, 'Button')).filter(k => k.startsWith('tab-'))
    await ui.unmount()
    return got
  }
  expect(await tabs()).toEqual(['tab-project', 'tab-progress', 'tab-decisions', 'tab-records', 'tab-devagents'])
  // the console opens on Project, as before
  expect((await seen($)).has('Rows accepted')).toBe(true)
  await vpress($, 'tab-progress')
  let s = await seen($)
  for (const t of ['300 of 640 tests accepted', 'Finish date: off', 'Release 0 · Foundation', 'Release 1', 'Every day counted, nights and weekends too.', '3 days', '1 week', '2 weeks']) expect([t, s.has(t)]).toEqual([t, true])
  expect([s.joined.match(DATED), s.has('Rows accepted')]).toEqual([null, false])
  await vpress($, 'pace-7')
  s = await seen($)
  expect([kept[PACE_KEY], s.has('35 tests accepted in the week before today, 5 a day; 340 left: 68 days.'), s.has('(1 week)'), DATED.test(s.joined)]).toEqual([7, true, true, true])
  // another conversation of the project presses another period, then this one's next read
  kept[PACE_KEY] = 14
  await $.tool.call({ tool: 'Bash', input: {} } as any).catch(() => undefined)
  await reread($)
  expect((await seen($)).has('(2 weeks)')).toBe(true)
  await vpress($, 'pace-off')
  s = await seen($)
  expect([kept[PACE_KEY], s.has('Finish date: off'), s.joined.match(DATED)]).toEqual([null, true, null])
  expect([Object.keys(kept), ran, log.submits, log.fills, log.writes]).toEqual([[PACE_KEY], [], [], [], []])
})

test('PACE-TAB a conversation begun later has the period pressed in this project, and none pressed in another', async ($, on) => {
  await startKept($, on, vidWorld(f => { f.pace = PACE() }), { [PACE_KEY]: 14, 'pace /another': 3 })
  await vpress($, 'tab-progress')
  expect((await seen($)).has('(2 weeks)')).toBe(true)
})

test('PACE-TAB a period of another project alone is off here', async ($, on) => {
  await startKept($, on, vidWorld(f => { f.pace = PACE() }), { 'pace /another': 7, pace: 7 })
  await vpress($, 'tab-progress')
  expect((await seen($)).has('Finish date: off')).toBe(true)
})

test('PACE-TAB no field, or one not understood: no tab and the same console; the DevAgent console has none though its file holds one', async ($, on) => {
  const log = await startKept($, on, vidWorld(), { [PACE_KEY]: 7 })
  const tree = async () => JSON.stringify(await treeOf($, 120), (k, v) => (k === 'handle' ? undefined : v))
  const before = await tree()
  expect(before.includes('tab-progress')).toBe(false)
  for (const bad of [null, 'x', {}, PACE(p => { p.days = [] }), PACE(p => { p.releases = null }), PACE(p => { p.days[3][1] = -1 })]) {
    log.files[`${ROOT}/.vid/face/console.json`] = VID_FILE(f => { f.pace = bad })
    await reread($)
    expect(await tree()).toBe(before)
  }
  // no right to the whole project's tab: no progress of it either
  expect(tabsOf(parseConsole(VID_FILE(f => { f.pace = PACE(); f.projectRight = false })).value!).map(t => t[0])).toEqual(['decisions', 'records'])
  const dev = parseConsole(AS_DEVAGENT(f => { f.pace = PACE() })).value!
  expect([dev.vid, tabsOf(dev).map(t => t[0]).includes('progress')]).toEqual([null, false])
})

test('PACE-TAB GitHub manual: My list and Progress at the top; My list is drawn byte for byte as before; Progress, on and off', async ($, on) => {
  const kept: Record<string, unknown> = { [PACE_KEY]: 3 }, ran = noStarts(on)
  const log = await startKept($, on, listed(l => { l.messages = MESSAGES(3, true) }), kept)
  const j = (x: any) => JSON.stringify(x, (k, v) => (k === 'handle' ? undefined : v))
  const render = () => ($ as any).ui.render(PANE('desktop', 120) as any)
  const file = (fn: (l: any) => void) => { log.files[`${ROOT}/.vid/face/list.json`] = LIST(l => { l.messages = MESSAGES(3, true); fn(l) }) }
  const before = j(await render())
  expect(before.includes('view-progress')).toBe(false)
  file(l => { l.pace = { days: 'x' } })
  await reread($)
  expect(j(await render())).toBe(before)
  file(l => { l.pace = PACE() })
  await reread($)
  // the piece that holds the two presses and the list: the list in it is the list as it was
  const holds = (x: any): any => {
    const kids = (x?.children ?? x?.props?.children ?? []).flat?.(9) ?? []
    return kids.some((y: any) => (y?.props?.key ?? y?.key) === 'views') ? kids : kids.map(holds).find(Boolean)
  }
  const kids = holds(await render())
  expect([kids.length, before.includes(j(kids[1]))]).toEqual([2, true])
  // and with that piece put back in its place, the whole panel is
  const own = j(kids[1]), now = j(await render())
  expect(now.split(own).map(t => t.length > 0)).toEqual([true, true])
  let ui = await $.ui.mount(PANE('desktop', 120))
  expect((await keysOf(ui, 'Button')).slice(0, 3)).toEqual(['view-list', 'view-progress', 'go-1'])
  await ui.press({ key: 'view-progress' })
  let d = await drawn(ui)
  // 3 days is no period of people's: off
  expect([d.has('300 of 640 tests accepted'), d.has('Finish date: off'), d.has('Weekdays only'), d.has('My to do'), d.all.some(t => DATED.test(t)), d.has('The list is kept in the project')]).toEqual([true, true, true, false, false, false])
  expect((await keysOf(ui, 'Button')).filter(k => k.startsWith('pace-'))).toEqual(['pace-7', 'pace-14', 'pace-28'])
  expect(d.has(`Release ${LIST_DATA.plan.releases[0]!.n} · ${LIST_DATA.plan.releases[0]!.name}`)).toBe(true)
  await ui.press({ key: 'pace-14' })
  d = await drawn(ui)
  expect([kept[PACE_KEY], d.has('(2 weeks)'), d.has('70 tests accepted in the 2 weeks before today, 7 a working day')]).toEqual([14, true, true])
  await ui.press({ key: 'pace-off' })
  expect([kept[PACE_KEY], (await drawn(ui)).has('Finish date: off')]).toEqual([null, true])
  await ui.press({ key: 'view-list' })
  expect(before.includes(j(holds(await render())[1]))).toBe(true)
  // the field gone while Progress is on show: the list
  await ui.press({ key: 'view-progress' })
  file(() => undefined)
  await reread($)
  expect(j(await render())).toBe(before)
  await ui.unmount()
  expect([ran, log.submits, log.fills, log.writes]).toEqual([[], [], [], []])
})

test('PACE-TAB the plan not readable, in both panels: the line that says so, no date, no presses, no All accepted', async ($, on) => {
  const full = (p: any) => { p.old = 1; for (const x of p.days) x[2] = 300 }
  const log = await startKept($, on, vidWorld(f => { f.pace = PACE(full) }), { [PACE_KEY]: 7 })
  await vpress($, 'tab-progress')
  const at = async () => {
    const s = await seen($)
    const ui = await $.ui.mount(PANE('desktop', 120))
    const presses = (await keysOf(ui, 'Button')).filter(k => k.startsWith('pace-'))
    await ui.unmount()
    return [s.has('ViD cannot read the plan now. These figures are from before that'), s.has('300 of 300 tests accepted'), DATED.test(s.joined), s.has('All 300'), presses]
  }
  expect(await at()).toEqual([true, true, false, false, []])
  log.files[`${ROOT}/.vid/plan/setup`] = SETUP('auto', 'manual')
  delete log.files[`${ROOT}/.vid/face/console.json`]
  log.files[`${ROOT}/.vid/face/standing.json`] = withBacklog(WORKING_STANDING, allDone)
  log.files[`${ROOT}/.vid/face/list.json`] = LIST(l => { l.pace = PACE(full) })
  await reread($)
  await vpress($, 'view-progress')
  expect(await at()).toEqual([true, true, false, false, []])
})

test('PACE-TAB the tabs of the two panels in size: a year of days and nine releases within a panel, at both widths', async ($, on) => {
  const year = PACE(p => {
    p.days = Array.from({ length: 365 }, (_, i) => [new Date(NOW - (366 - i) * 86400000).toISOString().slice(0, 10), i * 5, 2400 + i, i ? 5 : 0, 0, 1, 0, 0])
    p.from = p.days[0][0]
    p.releases = Array.from({ length: 9 }, (_, n) => ({ n, days: p.days.map((x: any) => [x[0], Math.floor(x[1] / 9), 300, 1]) }))
  })
  await startKept($, on, vidWorld(f => { f.pace = year }), { [PACE_KEY]: 14 })
  await vpress($, 'tab-progress')
  for (const cols of [56, 120]) {
    const s = sizeOf(await treeOf($, cols))
    expect([cols, s.pieces < 300, s.chars < 60000, (await seen($, cols)).has('if the pace holds')]).toEqual([cols, true, true, true])
  }
})
