import { expect, mock, test as kit } from 'claude-code/testing'

import { goTo } from './go'
import { blankDesk, blankVidDesk, parseConsole } from './consolemodel'
import { parseList } from './list'
import { CONSOLE_DATA, DESIGN_DECISION, DESIGN_FORM, consoleAtSize, DRAFT, DRAFT_STANDING, ENDED, INTERVIEW, INTERVIEW_F1, INTERVIEW_STANDING, PAUSE1_47, PAUSE1_STANDING, PAUSE2, PAUSE2_STANDING, DESIGN_STANDING, WORKING_STANDING, LIST_DATA } from './samples'

// ViD's face (0.26.10.29): the panel drawn as the desktop app draws it. Each
// hook here stands for the engine: the project's files, the session, the
// prompt. Every test names the requirement it proves.

const ROOT = '/project'
type World = { clock?: boolean; standing?: string; sitting?: string; run?: string; list?: string; setup?: string; console?: string; vconsole?: string; prd?: boolean; panes?: { id: string; title: string }[]; session?: string; surfaces?: string[]; version?: string; vid?: boolean; drop?: string; unfilled?: boolean }
type Log = { vid: boolean; submits: string[]; asUser: boolean[]; fills: string[]; modes: string[]; opens: any[]; writes: { path: string; text: string }[]; files: Record<string, string>; notices: string[] }

function world(on: any, w: World, log: Log) {
  const files = log.files
  const sess = w.session ?? 'sess-A'
  if (w.standing !== undefined) files[`${ROOT}/.vid/face/standing.json`] = w.standing
  if (w.sitting !== undefined) files[`${ROOT}/.vid/face/sitting.json`] = w.sitting
  if (w.run !== undefined) files[`${ROOT}/.vid/face/run.${sess}`] = w.run
  if (w.list !== undefined) files[`${ROOT}/.vid/face/list.json`] = w.list
  if (w.setup !== undefined) files[`${ROOT}/.vid/plan/setup`] = w.setup
  // EW-6: the console's file, in a watch folder
  if (w.console !== undefined) files[`${ROOT}/.vid-watch/console.json`] = w.console
  // BL-B5: ViD's console's file, in a ViD project
  if (w.vconsole !== undefined) files[`${ROOT}/.vid/face/console.json`] = w.vconsole
  if (w.prd) files[`${ROOT}/PRD.md`] = '# A product\n'
  // BL-B5: a test may make the folder no ViD project once started, to draw the DevAgent console from the same world
  log.vid = w.vid !== false
  on('session.root', () => ({ value: ROOT }))
  on('session.id', () => ({ value: sess }))
  on('session.surfaces', () => ({ value: w.surfaces ?? ['desktop'] }))
  on('session.version', () => ({ value: { version: w.version ?? '2.1.321', base: w.version ?? '2.1.321' } }))
  on('fs.exists', (_: any, e: any) => ({ value: e.path in files || (log.vid && e.path === `${ROOT}/.vid`) }))
  on('fs.read', (_: any, e: any) => (e.path in files ? { value: files[e.path] } : { error: 'ENOENT' }))
  on('fs.write', (_: any, e: any) => {
    files[e.path] = e.text
    log.writes.push({ path: e.path, text: e.text })
    return { value: undefined }
  })
  on('command.register', () => ({ value: { command: 'vid-panel' } }))
  // usability (P5): a test that moves the clock uses the kit's mocked clock in place of these two
  if (!w.clock) {
    on('clock.every', () => ({ value: undefined }))
    on('clock.now', () => ({ value: NOW }))
  }
  const panes = w.panes ?? []
  on('ui.open', (_: any, e: any) => {
    log.opens.push(e)
    const p = panes.find(x => x.id === e.id)
    if (p) p.title = e.title ?? e.id
    else panes.push({ id: e.id, title: e.title ?? e.id })
    return { value: { isPlaced: true } }
  })
  on('ui.panes', () => ({ value: panes.map(p => ({ ...p, isShown: true, isFocused: false, isPlaced: true })) }))
  on('ui.toast', (_: any, e: any) => {
    log.notices.push(String(e.text ?? e))
    return { value: undefined }
  })
  on('prompt.submit', (_: any, e: any) => {
    log.submits.push(e.text)
    log.asUser.push(e.asUser === true || e.origin?.asUser === true)
    return w.drop ? { drop: w.drop } : { text: e.text }
  })
  on('prompt.fill', (_: any, e: any) => {
    log.fills.push(e.text)
    log.modes.push(e.mode)
    return { isFilled: !w.unfilled }
  })
  on('turn.complete', (_: any, e: any) => ({ text: e.answer }))
  on('session.start', (_: any, e: any) => ({ cwd: e.cwd }))
}

const PANE = (surface: 'desktop' | 'terminal' | 'vscode' | 'mobile', columns = 60) =>
  ({
    plugin: 'vid',
    component: 'Pane',
    requestId: 'vid',
    surface,
    props: { title: 'ViD', isFocused: false, bodyColumns: columns, placement: 'dock', scroll: { offset: 0, bodyRows: 40 }, view: {} },
  }) as const

const newLog = (): Log => ({ vid: true, submits: [], asUser: [], fills: [], modes: [], opens: [], writes: [], files: {}, notices: [] })

async function start($: any, on: any, w: World, store: Record<string, unknown> = {}) {
  const log = newLog()
  world(on, w, log)
  mock.store(on, store)
  await $.session.start({ cwd: ROOT, surface: 'desktop', isInteractive: true })
  return log
}

const texts = async (ui: any): Promise<string[]> => (await ui.findAll({ type: 'Text' })).map((t: any) => t.text ?? '')

// usability (P4, P5): a run file, its times this many minutes ago (-1: no last step)
const utc = (minsAgo: number): string => new Date(NOW - minsAgo * 60000 - 10000).toISOString().replace(/\.\d+Z$/, 'Z')
const RUN = (state: string, since: number, last = -1): string => `${state} ${utc(since)} ${last < 0 ? '-' : utc(last)}\n`
// BL2-4: every test under the kit's per-test limit of 60 s (its own, 5 s, a loaded machine passes), given here once; and one
// time a test, NOW, fixed as it starts: the panel's default clock reads it and the run file's times are reckoned from it
let NOW = 0
let RUNNING = ''
let STOPPED = ''
const test = (name: string, body: (...a: any[]) => unknown) =>
  kit(name, { timeoutMs: 60000 }, (...a: any[]) => {
    NOW = Date.now()
    RUNNING = RUN('running', 5, 2)
    STOPPED = RUN('stopped', 1, 3)
    return body(...a)
  })

// a sitting changed for one test: fn edits the parsed sitting
const edited = (text: string, fn: (s: any) => void): string => {
  const s = JSON.parse(text)
  fn(s)
  return JSON.stringify(s)
}
const sec = (s: any, id: string) => s.sections.find((x: any) => x.id === id)

test('R8 the map: done, here, to come, and the next stop', async ($, on) => {
  await start($, on, { standing: PAUSE2_STANDING, sitting: PAUSE2 })
  const ui = await $.ui.mount(PANE('desktop'))
  expect((await ui.find({ type: 'Text', text: 'Answer the gaps' }))?.text).toBe('Answer the gaps')
  expect((await ui.find({ type: 'Text', text: /^Step 4 of 9/ }))?.text).toBe('Step 4 of 9 · Your turn · Next: The final wording')
  const svg = await ui.find({ type: 'Svg' })
  expect(svg).toBeDefined()
  await ui.unmount()
})

test('R9 every item drawn once, under its sitting, in ViD order', async ($, on) => {
  await start($, on, { standing: PAUSE2_STANDING, sitting: PAUSE2 })
  const ui = await $.ui.mount(PANE('desktop'))
  const all = await texts(ui)
  const s = JSON.parse(PAUSE2)
  let at = -1
  for (const sec of s.sections) {
    for (const it of sec.items) {
      const shown = sec.kind === 'figures' ? it.text.charAt(0).toUpperCase() + it.text.slice(1) : it.text
      const hits = all.filter(t => t === shown)
      expect(hits.length).toBe(1)
      const i = all.indexOf(shown)
      expect(i).toBeGreaterThan(at)
      at = i
    }
  }
  await ui.unmount()
})

test('R10 the acts offered are exactly the sitting’s, and every list has a field for own words', async ($, on) => {
  await start($, on, { standing: PAUSE1_STANDING, sitting: PAUSE1_47 })
  const ui = await $.ui.mount(PANE('desktop', 120))
  const s = JSON.parse(PAUSE1_47)
  const buttons = (await ui.findAll({ type: 'Button' })).map((b: any) => b.key ?? '')
  for (const sec of s.sections) {
    if (sec.kind !== 'list' && sec.kind !== 'objections') continue
    for (const it of sec.items) {
      const keys = buttons.filter((k: string) => k.startsWith(`${sec.id}/${it.id}-`))
      expect(keys.sort()).toEqual(sec.acts.map((a: any) => `${sec.id}/${it.id}-${a.id}`).sort())
    }
    expect(await ui.find({ type: 'Button', key: `${sec.id}-note` })).toBeDefined()
  }
  await ui.unmount()
})

test('R11 one message, sent only on send, plain words naming each item by id', async ($, on) => {
  const log = await start($, on, { standing: INTERVIEW_STANDING, sitting: INTERVIEW })
  const ui = await $.ui.mount(PANE('desktop'))
  await ui.press({ key: 'questions/Q1-c1' })
  await ui.press({ key: 'challenge/C1-keep' })
  await ui.press({ key: 'questions/Q2-pick' })
  expect(log.submits).toHaveLength(0)
  await ui.press({ key: 'send' })
  expect(log.submits).toHaveLength(1)
  const m = log.submits[0]!
  expect(m).toMatch(/^The interview: my answers, from ViD's panel\./)
  expect(m).toContain('Q1 Who is the digest for?: Recruiters.')
  expect(m).toContain('Q2 How often does it go out?: You pick.')
  expect(m).toContain('C1 Synonym-aware search: Keep.')
  expect(m).not.toMatch(/[{}"]/)
  await ui.unmount()
})

test('R12 after sending the panel shows what was sent and takes no second answer', async ($, on) => {
  const log = await start($, on, { standing: INTERVIEW_STANDING, sitting: INTERVIEW, run: RUNNING })
  const ui = await $.ui.mount(PANE('desktop'))
  await ui.press({ key: 'questions/Q1-c1' })
  await ui.press({ key: 'send' })
  expect(await ui.find({ type: 'Text', text: /^Sent to ViD at / })).toBeDefined()
  expect((await ui.find({ type: 'Text', text: 'Recruiters' }))?.text).toBe('Recruiters')
  expect(await ui.find({ type: 'Button', key: 'send' })).toBeUndefined()
  expect(await ui.find({ type: 'Button', key: 'questions/Q1-c0' })).toBeUndefined()
  expect(log.submits).toHaveLength(1)
  await ui.unmount()
})

test('R13 a mark and its counts show in the same drawing, the row keeping its buttons', async ($, on) => {
  await start($, on, { standing: PAUSE1_STANDING, sitting: PAUSE1_47 })
  const ui = await $.ui.mount(PANE('desktop', 120))
  const before = (await ui.findAll({ type: 'Button' })).filter((b: any) => (b.key ?? '').startsWith('contract/DIM-q01-')).length
  await ui.press({ key: 'contract/DIM-q01-out' })
  expect((await ui.find({ type: 'Text', text: /^Doesn't need it 1$/ }))?.text).toBe("Doesn't need it 1")
  expect((await ui.find({ type: 'Text', text: /^Needs it 46$/ }))?.text).toBe('Needs it 46')
  expect((await ui.find({ type: 'Text', text: /^Not marked 0$/ }))?.text).toBe('Not marked 0')
  expect((await ui.find({ type: 'Text', text: /^47 of 47 marked$/ }))?.text).toBe('47 of 47 marked')
  expect((await ui.findAll({ type: 'Button' })).filter((b: any) => (b.key ?? '').startsWith('contract/DIM-q01-')).length).toBe(before)
  await ui.unmount()
})

test('R14 marks not sent survive a restart, and never appear on another sitting', async ($, on) => {
  const kept: Record<string, unknown> = {}
  const log = newLog()
  world(on, { standing: INTERVIEW_STANDING, sitting: INTERVIEW }, log)
  on('store.get', (_: any, e: any) => ({ value: kept[e.key] }))
  on('store.set', (_: any, e: any) => {
    kept[e.key] = JSON.parse(JSON.stringify(e.value))
    return { value: undefined }
  })
  await $.session.start({ cwd: ROOT, surface: 'desktop', isInteractive: true })
  const ui = await $.ui.mount(PANE('desktop'))
  await ui.press({ key: 'questions/Q1-c1' })
  await ui.unmount()
  const k = Object.keys(kept.marks as object)
  expect(k).toHaveLength(1)
  expect(JSON.stringify(kept.marks)).toContain('choose:Recruiters')
})

test('R14 a restarted panel takes the marks back from the store', async ($, on) => {
  const s = JSON.parse(INTERVIEW)
  const key = `${s.sitting}|${s.session}|${s.written}`
  const m = { a: { 'questions/Q1': 'choose:Recruiters' }, w: {}, note: {}, open: {}, noteOpen: {}, only: {}, sentAt: '', sentText: '', sentHow: '', raw: false, ids: false, refused: '' }
  await start($, on, { standing: INTERVIEW_STANDING, sitting: INTERVIEW }, { marks: { [key]: m, 'pause-1|sess-A|old': m } })
  const ui = await $.ui.mount(PANE('desktop'))
  expect((await ui.find({ type: 'Text', text: /^1 of 2 answered$/ }))?.text).toBe('1 of 2 answered')
  await ui.unmount()
})

test('R15 a sitting another conversation presented is never sent: the words go to the message box', async ($, on) => {
  const log = await start($, on, { standing: INTERVIEW_STANDING, sitting: INTERVIEW, session: 'sess-B' })
  const ui = await $.ui.mount(PANE('desktop'))
  await ui.press({ key: 'questions/Q1-c1' })
  await ui.press({ key: 'send' })
  expect(log.submits).toHaveLength(0)
  expect(log.fills).toHaveLength(1)
  expect(log.fills[0]).toContain('Q1 Who is the digest for?: Recruiters.')
  expect(await ui.find({ type: 'Text', text: /^Put in your message box at / })).toBeDefined()
  expect(await ui.find({ type: 'Text', text: /not the one where ViD asked/ })).toBeDefined()
  await ui.unmount()
})

test('R16 P4 a stop outside the sittings shows the map; stopped there, the panel says so', async ($, on) => {
  await start($, on, { standing: DESIGN_STANDING, sitting: ENDED, run: STOPPED })
  const ui = await $.ui.mount(PANE('desktop'))
  expect((await ui.find({ type: 'Text', text: 'The design' }))?.text).toBe('The design')
  expect(await ui.find({ type: 'Text', text: 'ViD has stopped. Look at the chat.' })).toBeDefined()
  expect(await ui.find({ type: 'Svg' })).toBeDefined()
  await ui.unmount()
})

test('R17 a format it does not know, a file it cannot read, another Claude Code: one plain line', async ($, on) => {
  await start($, on, { standing: PAUSE2_STANDING, sitting: PAUSE2.replace('"format":2', '"format":3') })
  const ui = await $.ui.mount(PANE('desktop'))
  expect(await ui.find({ type: 'Text', text: "This panel can't show this sitting" })).toBeDefined()
  expect(await ui.find({ type: 'Text', text: 'It was written by a newer ViD than this panel can read.' })).toBeDefined()
  expect(await ui.find({ type: 'Text', text: /format/ })).toBeUndefined()
  await ui.unmount()
})

test('R17 a half-read file is said, never drawn half', async ($, on) => {
  await start($, on, { standing: PAUSE2_STANDING, sitting: PAUSE2.slice(0, 200) })
  const ui = await $.ui.mount(PANE('desktop'))
  expect(await ui.find({ type: 'Text', text: /not whole JSON/ })).toBeDefined()
  expect(await ui.find({ type: 'Button', key: 'send' })).toBeUndefined()
  await ui.unmount()
})

test('R17 a Claude Code it was not written for is said in one line', async ($, on) => {
  await start($, on, { standing: PAUSE2_STANDING, sitting: PAUSE2, version: '2.1.400' })
  const ui = await $.ui.mount(PANE('desktop'))
  expect(await ui.find({ type: 'Text', text: /^Written for Claude Code 2\.1\.321; this is 2\.1\.400\./ })).toBeDefined()
  await ui.unmount()
})

test('R18 nothing of the panel appears outside the desktop app', async ($, on) => {
  on('ui.render', ($2: any, e: any) => {
    const { Text } = $2.ui.resolve(e)
    return <Text>engine</Text>
  })
  const log = await start($, on, { standing: INTERVIEW_STANDING, sitting: INTERVIEW, surfaces: ['terminal'] })
  expect(log.opens).toHaveLength(0)
  for (const surface of ['terminal', 'vscode', 'mobile'] as const) {
    const ui = await $.ui.mount(PANE(surface))
    expect((await ui.find({ type: 'Text' }))?.text).toBe('engine')
    expect(await ui.find({ type: 'Button', key: 'send' })).toBeUndefined()
    await ui.unmount()
  }
  const r = await $.command.run({ command: 'vid-panel', args: '' })
  expect(JSON.stringify(r)).toContain('desktop app only')
  expect(log.opens).toHaveLength(0)
})

test('R19 it opens by itself when a sitting waits, never with the keys, and by the command', async ($, on) => {
  const log = await start($, on, { standing: INTERVIEW_STANDING, sitting: INTERVIEW })
  expect(log.opens).toHaveLength(1)
  expect(log.opens[0].focus).toBeUndefined()
  await $.command.run({ command: 'vid-panel', args: '' })
  expect(log.opens).toHaveLength(2)
})

test('R19 it does not open by itself in a folder that is not a ViD project, nor when nothing waits', async ($, on) => {
  const log = await start($, on, { vid: false })
  expect(log.opens).toHaveLength(0)
  const ui = await $.ui.mount(PANE('desktop'))
  expect(await ui.find({ type: 'Text', text: 'No ViD project here' })).toBeDefined()
  await ui.unmount()
})

test('R19 nothing waits: no open', async ($, on) => {
  const log = await start($, on, { standing: WORKING_STANDING, sitting: ENDED })
  expect(log.opens).toHaveLength(0)
})

test('R21 R22 what waits stands first; the send keys; R23 47 items: count, filter, send at the foot', async ($, on) => {
  await start($, on, { standing: PAUSE1_STANDING, sitting: PAUSE1_47 })
  const ui = await $.ui.mount(PANE('desktop', 120))
  const all = await texts(ui)
  expect(all.indexOf('Waits on you')).toBeGreaterThanOrEqual(0)
  expect(all.indexOf('Product summary')).toBeGreaterThanOrEqual(0)
  expect(all.indexOf('Waits on you')).toBeLessThan(all.indexOf('Product summary'))
  expect(all.indexOf('Waits on you')).toBeLessThan(all.indexOf('The qualities it must have'))
  const send = await ui.find({ type: 'Button', key: 'send' })
  expect(send?.props?.hotkey).toBe('s')
  const only = await ui.find({ type: 'Button', key: 'contract-only' })
  expect(only?.props?.hotkey).toBe('u')
  expect(await ui.find({ type: 'Button', key: 'contract-send' })).toBeDefined()
  await ui.press({ key: 'contract/DIM-q02-in' })
  await ui.press({ key: 'contract-only' })
  expect(await ui.find({ type: 'Button', key: 'contract/DIM-q02-in' })).toBeDefined()
  expect(await ui.find({ type: 'Button', key: 'contract/DIM-q03-in' })).toBeUndefined()
  expect(await ui.find({ type: 'Text', text: 'Show all 47' })).toBeDefined()
  await ui.unmount()
})

test('R25 P4 P5 ViD is working: the stop, the time and the last step', async ($, on) => {
  await start($, on, { standing: WORKING_STANDING, sitting: ENDED, run: RUNNING })
  const ui = await $.ui.mount(PANE('desktop'))
  expect(await ui.find({ type: 'Text', text: /^ViD is working on the final wording$/ })).toBeDefined()
  expect(await ui.find({ type: 'Text', text: 'Working for 5 min' })).toBeDefined()
  expect(await ui.find({ type: 'Text', text: 'Last step 2 min ago' })).toBeDefined()
  for (const t of await texts(ui)) expect(t).not.toMatch(/%/)
  expect(await ui.find({ type: 'Progress' })).toBeUndefined()
  await ui.unmount()
})

test('R27 no id or line format on a card unless asked', async ($, on) => {
  await start($, on, { standing: PAUSE2_STANDING, sitting: PAUSE2 })
  const ui = await $.ui.mount(PANE('desktop'))
  const all = await texts(ui)
  for (const t of all) {
    expect(t).not.toMatch(/\b(REQ|INV|OQ|DIM|FEAT|A|F)-[A-Za-z0-9]/)
    expect(t).not.toMatch(/ \| /)
  }
  await ui.press({ key: 'ids' })
  expect((await texts(ui)).some(t => /\bOQ-3\b/.test(t))).toBe(true)
  await ui.unmount()
})

test('every surface the plugin draws on is handed no undefined field', async ($, on) => {
  await start($, on, { standing: PAUSE1_STANDING, sitting: PAUSE1_47 })
  for (const cols of [44, 120]) {
    const ui = await $.ui.mount(PANE('desktop', cols))
    const tree = await ui.drawn()
    expect(tree).toBeDefined()
    await ui.unmount()
  }
})

// a rule in two sections, one key, a refused send, a send from another conversation
const withFeatures = (n: number): string => {
  const s = JSON.parse(PAUSE1_47)
  const f = s.sections.find((x: any) => x.id === 'features')
  while (f.items.length < n) f.items.push({ ...f.items[0], id: `FEAT-9${f.items.length}`, text: `Feature ${f.items.length}` })
  return JSON.stringify(s)
}

test('R24 U is one key: on the longest list only, however many lists have four items or more', async ($, on) => {
  await start($, on, { standing: PAUSE1_STANDING, sitting: withFeatures(4) })
  const ui = await $.ui.mount(PANE('desktop', 120))
  const u = (await ui.findAll({ type: 'Button' })).filter((b: any) => b.props?.hotkey === 'u').map((b: any) => b.key)
  expect(u).toEqual(['contract-only'])
  await ui.unmount()
})

test('R27 feature rows and decisions show no goal, tier or grounding codes', async ($, on) => {
  await start($, on, { standing: PAUSE1_STANDING, sitting: PAUSE1_47 })
  const ui = await $.ui.mount(PANE('desktop', 120))
  for (const t of await texts(ui)) {
    expect(t).not.toMatch(/\bT[0-2]\b|\bG[0-9]+\b|grounds /)
  }
  await ui.unmount()
})

test('R12 an answer the engine refused is not shown as sent, and can be sent again', async ($, on) => {
  const kept: Record<string, unknown> = {}
  on('store.get', (_: any, e: any) => ({ value: kept[e.key] }))
  on('store.set', (_: any, e: any) => {
    kept[e.key] = JSON.parse(JSON.stringify(e.value))
    return { value: undefined }
  })
  const log = newLog()
  world(on, { standing: INTERVIEW_STANDING, sitting: INTERVIEW, drop: 'the session is busy' }, log)
  await $.session.start({ cwd: ROOT, surface: 'desktop', isInteractive: true })
  const ui = await $.ui.mount(PANE('desktop'))
  await ui.press({ key: 'questions/Q1-c1' })
  await ui.press({ key: 'send' })
  expect(log.submits).toHaveLength(1)
  expect(await ui.find({ type: 'Text', text: /^Sent to ViD at / })).toBeUndefined()
  expect(await ui.find({ type: 'Text', text: /the session is busy/ })).toBeDefined()
  expect(await ui.find({ type: 'Button', key: 'send' })).toBeDefined()
  await ui.press({ key: 'send' })
  expect(log.submits).toHaveLength(2)
  await ui.unmount()
})

test('R11 R12 a sitting another conversation already sent is shown sent, and not sent again', async ($, on) => {
  const s = JSON.parse(INTERVIEW)
  const key = `${s.sitting}|${s.session}|${s.written}`
  const sent = { a: { 'questions/Q1': 'choose:Job seekers' }, w: {}, note: {}, open: {}, noteOpen: {}, only: {}, sentAt: '14:02', sentText: 'x', sentHow: 'sent', raw: false, ids: false, refused: '' }
  const kept: Record<string, unknown> = { marks: {} }
  const log = newLog()
  world(on, { standing: INTERVIEW_STANDING, sitting: INTERVIEW }, log)
  on('store.get', (_: any, e: any) => ({ value: kept[e.key] }))
  on('store.set', (_: any, e: any) => {
    kept[e.key] = JSON.parse(JSON.stringify(e.value))
    return { value: undefined }
  })
  await $.session.start({ cwd: ROOT, surface: 'desktop', isInteractive: true })
  const ui = await $.ui.mount(PANE('desktop'))
  await ui.press({ key: 'questions/Q1-c1' })
  kept.marks = { [key]: sent }
  await ui.press({ key: 'send' })
  expect(log.submits).toHaveLength(0)
  expect(JSON.stringify(kept.marks)).toContain('"sentAt":"14:02"')
  expect(await ui.find({ type: 'Text', text: /Job seekers/ })).toBeDefined()
  expect(await ui.find({ type: 'Text', text: /Recruiters/ })).toBeUndefined()
  await ui.unmount()
})

// a refused fill, plain lines kept
test('R12 R15 words the app did not put in the message box are not shown as put there', async ($, on) => {
  const log = await start($, on, { standing: INTERVIEW_STANDING, sitting: INTERVIEW, session: 'sess-B', unfilled: true })
  const ui = await $.ui.mount(PANE('desktop'))
  await ui.press({ key: 'questions/Q1-c1' })
  await ui.press({ key: 'send' })
  expect(log.fills).toHaveLength(1)
  expect(await ui.find({ type: 'Text', text: /^Put in your message box at / })).toBeUndefined()
  expect(await ui.find({ type: 'Text', text: /^Not sent: / })).toBeDefined()
  expect(await ui.find({ type: 'Button', key: 'send' })).toBeDefined()
  await ui.unmount()
})

test('R27 a line of plain words that mentions grounds or a goal is drawn', async ($, on) => {
  const text = edited(PAUSE1_47, s => {
    sec(s, 'findings').items[0].detail = ['Overrule it on the grounds that the archive is public, as for T2 and G1 before.']
  })
  await start($, on, { standing: PAUSE1_STANDING, sitting: text })
  const ui = await $.ui.mount(PANE('desktop', 120))
  expect(await ui.find({ type: 'Text', text: /on the grounds that the archive is public/ })).toBeDefined()
  await ui.unmount()
})

// the look, against the design
test('polish: "To read" stands after the last thing to answer; empty sections in one line; scorecard labels as words', async ($, on) => {
  await start($, on, { standing: PAUSE2_STANDING, sitting: PAUSE2 })
  const ui = await $.ui.mount(PANE('desktop'))
  const all = await texts(ui)
  expect(all.lastIndexOf('To read')).toBeGreaterThan(all.indexOf('Each rule in plain words'))
  expect(all.filter(t => t === 'None at this pause.')).toHaveLength(0)
  expect(all.some(t => /^Nothing at this pause: /.test(t))).toBe(true)
  expect(all).toContain('Faithful')
  expect(all.indexOf('Waits on you')).toBeGreaterThanOrEqual(0)
  await ui.unmount()
})

test('polish: ViD suggests, the version line at the foot', async ($, on) => {
  await start($, on, { standing: PAUSE1_STANDING, sitting: PAUSE1_47, version: '2.1.400' })
  const ui = await $.ui.mount(PANE('desktop', 120))
  const all = await texts(ui)
  expect(all).toContain('ViD suggests fix it: within one day')
  expect(all.findIndex(t => t.startsWith('Written for Claude Code'))).toBeGreaterThan(all.indexOf("The critic's findings"))
  await ui.unmount()
})

test('polish: the own answer sits in an outlined box', async ($, on) => {
  await start($, on, { standing: INTERVIEW_STANDING, sitting: INTERVIEW })
  const ui = await $.ui.mount(PANE('desktop'))
  await ui.press({ key: 'questions/Q1-write' })
  await ui.input({ key: 'questions/Q1-words', text: 'Graduates' })
  const boxes = (await ui.findAll({ type: 'Box' })).filter((b: any) => b.props?.borderColor === 'claude')
  expect(boxes.length).toBeGreaterThan(0)
  await ui.unmount()
})

// --- usability, release A ------------------------------------------------------------------------------------

test('P1 every item starts at its preset, said beside it; the foot counts what was changed and what needs an answer', async ($, on) => {
  await start($, on, { standing: PAUSE1_STANDING, sitting: PAUSE1_47 })
  const ui = await $.ui.mount(PANE('desktop', 120))
  // 47 qualities, 3 features, 1 finding: every one at a preset; the summary and the empty decisions are not counted
  expect((await texts(ui)).filter(t => t === "ViD's recommendation")).toHaveLength(51)
  expect(await ui.find({ type: 'Text', text: 'You changed 0 of 51. 0 need your answer.' })).toBeDefined()
  expect(await ui.find({ type: 'Text', text: 'Needs your answer' })).toBeUndefined()
  await ui.press({ key: 'findings/F-01-fix' })
  await ui.press({ key: 'contract/DIM-q05-out' })
  expect((await texts(ui)).filter(t => t === 'You changed 2 of 51. 1 needs your answer.').length).toBeGreaterThan(0)
  expect((await texts(ui)).filter(t => t === 'Needs your answer')).toHaveLength(1)
  expect((await texts(ui)).filter(t => t === "ViD's recommendation")).toHaveLength(49)
  await ui.unmount()
})

test('P1 an item with no preset, or with no recommendation said outright, starts unanswered', async ($, on) => {
  const text = edited(INTERVIEW, s => {
    sec(s, 'challenge').items.push({ id: 'C2', text: 'The archive', detail: [], recommend: '', choices: [], value: '', preset: '', presetBy: '', alone: false, norecommend: true })
  })
  await start($, on, { standing: INTERVIEW_STANDING, sitting: text })
  const ui = await $.ui.mount(PANE('desktop'))
  expect((await texts(ui)).filter(t => t === 'Needs your answer')).toHaveLength(2)
  expect(await ui.find({ type: 'Text', text: 'ViD has no recommendation' })).toBeDefined()
  expect(await ui.find({ type: 'Text', text: 'You changed 0 of 4. 2 need your answer.' })).toBeDefined()
  await ui.unmount()
})

test('P1 the message: the changes, then as ViD recommended, left as ViD wrote them, not answered', async ($, on) => {
  const log = await start($, on, { standing: PAUSE1_STANDING, sitting: PAUSE1_47 })
  const ui = await $.ui.mount(PANE('desktop', 120))
  await ui.press({ key: 'contract/DIM-q01-out' })
  await ui.press({ key: 'findings/F-01-fix' })
  await ui.press({ key: 'send' })
  const m = log.submits[0]!
  const lines = m.split('\n')
  const at = (l: string) => lines.indexOf(l)
  expect(at("DIM-q01 Quality number 1 holds for every subscriber: Doesn't need it.")).toBeGreaterThan(at('The qualities it must have:'))
  const left = lines.find(l => l.startsWith('Left as ViD wrote them: DIM-q02, DIM-q03'))!
  expect(left).toBeDefined()
  expect(left).not.toContain('DIM-q01')
  expect(at(left)).toBeGreaterThan(at("DIM-q01 Quality number 1 holds for every subscriber: Doesn't need it."))
  expect(lines).toContain('Left as ViD wrote them: FEAT-01, FEAT-02, FEAT-03.')
  expect(at('Not answered: F-01.')).toBeGreaterThan(at("The critic's findings:"))
  expect(m).not.toContain('As ViD recommended: F-01')
  await ui.unmount()
})

test('P1 an answer never touched is sent as ViD recommended, apart from the person’s own', async ($, on) => {
  const log = await start($, on, { standing: INTERVIEW_STANDING, sitting: INTERVIEW })
  const ui = await $.ui.mount(PANE('desktop'))
  await ui.press({ key: 'questions/Q2-c0' })
  await ui.press({ key: 'send' })
  const m = log.submits[0]!
  expect(m).toContain('Q2 How often does it go out?: Daily.')
  expect(m).toContain('As ViD recommended: Q1 (Job seekers).')
  expect(m).toContain('As ViD recommended: C1 (Cut).')
  expect(m).not.toContain('Q1 Who is the digest for?: Job seekers.')
  expect(m).not.toContain('Not answered')
  await ui.unmount()
})

test('P1 a decision is never counted, never said to need an answer, and stands', async ($, on) => {
  const text = edited(PAUSE1_47, s => {
    const d = sec(s, 'decisions')
    d.empty = false
    d.why = ''
    d.items = [{ id: 'A-005', text: 'Digests go out at seven', detail: [], recommend: '', choices: [], value: '', preset: '', presetBy: '', alone: false, norecommend: false }]
  })
  const log = await start($, on, { standing: PAUSE1_STANDING, sitting: text })
  const ui = await $.ui.mount(PANE('desktop', 120))
  expect(await ui.find({ type: 'Text', text: 'You changed 0 of 51. 0 need your answer.' })).toBeDefined()
  expect(await ui.find({ type: 'Text', text: 'Needs your answer' })).toBeUndefined()
  await ui.press({ key: 'send' })
  expect(log.submits[0]!).not.toMatch(/Not answered: A-005/)
  await ui.unmount()
})

test('P1 a format-1 sitting is still drawn', async ($, on) => {
  await start($, on, { standing: INTERVIEW_STANDING, sitting: INTERVIEW_F1 })
  const ui = await $.ui.mount(PANE('desktop'))
  expect(await ui.find({ type: 'Text', text: 'Who is the digest for?' })).toBeDefined()
  expect(await ui.find({ type: 'Text', text: "This panel can't show this sitting" })).toBeUndefined()
  expect((await texts(ui)).filter(t => t === 'Needs your answer')).toHaveLength(3)
  await ui.unmount()
})

test('P2 "As recommended": on a section with a change, for the whole sitting with A, never sending', async ($, on) => {
  const log = await start($, on, { standing: PAUSE1_STANDING, sitting: PAUSE1_47 })
  const ui = await $.ui.mount(PANE('desktop', 120))
  expect(await ui.find({ type: 'Button', key: 'contract-as-recommended' })).toBeUndefined()
  expect(await ui.find({ type: 'Button', key: 'as-recommended' })).toBeUndefined()
  await ui.press({ key: 'contract/DIM-q01-out' })
  await ui.press({ key: 'features/FEAT-01-change' })
  expect(await ui.find({ type: 'Button', key: 'contract-as-recommended' })).toBeDefined()
  expect(await ui.find({ type: 'Button', key: 'findings-as-recommended' })).toBeUndefined()
  await ui.press({ key: 'contract-as-recommended' })
  expect(await ui.find({ type: 'Text', text: 'You changed 1 of 51. 0 need your answer.' })).toBeDefined()
  const all = await ui.find({ type: 'Button', key: 'as-recommended' })
  expect(all?.props?.hotkey).toBe('a')
  await ui.press({ key: 'contract/DIM-q02-in' })
  await ui.press({ key: 'as-recommended' })
  expect(await ui.find({ type: 'Text', text: 'You changed 0 of 51. 0 need your answer.' })).toBeDefined()
  expect(await ui.find({ type: 'Button', key: 'as-recommended' })).toBeUndefined()
  expect(log.submits).toHaveLength(0)
  await ui.unmount()
})

test('P3 plain choices: Needs it and Doesn’t need it, Fix it and Leave it; the ruling kept on record', async ($, on) => {
  const log = await start($, on, { standing: PAUSE1_STANDING, sitting: PAUSE1_47 })
  const ui = await $.ui.mount(PANE('desktop', 120))
  const all = await texts(ui)
  expect(all).toContain('Needs it')
  expect(all).toContain("Doesn't need it")
  expect(all).toContain('Leave it')
  for (const w of ['Strike', 'In', 'Out', 'Overrule']) expect(all).not.toContain(w)
  await ui.press({ key: 'contract/DIM-q03-out' })
  await ui.press({ key: 'send' })
  expect(log.submits[0]!).toContain("The qualities I marked 'Doesn't need it' are out; keep my ruling on record.")
  await ui.unmount()
})

test('P3 no quality marked Doesn’t need it: no ruling sentence', async ($, on) => {
  const log = await start($, on, { standing: PAUSE1_STANDING, sitting: PAUSE1_47 })
  const ui = await $.ui.mount(PANE('desktop', 120))
  await ui.press({ key: 'send' })
  expect(log.submits[0]!).not.toContain("Doesn't need it")
  await ui.unmount()
})

test('P4 running, at a stop with no sittings: working, and its questions come in the chat', async ($, on) => {
  await start($, on, { standing: DESIGN_STANDING, sitting: ENDED, run: RUNNING })
  const ui = await $.ui.mount(PANE('desktop'))
  expect(await ui.find({ type: 'Text', text: 'ViD is working on the design' })).toBeDefined()
  expect(await ui.find({ type: 'Text', text: "This stop's questions come in the chat, not here." })).toBeDefined()
  expect(await ui.find({ type: 'Text', text: 'Working for 5 min' })).toBeDefined()
  await ui.unmount()
})

test('P4 stopped, at a stop with sittings: ViD has stopped, never working', async ($, on) => {
  await start($, on, { standing: WORKING_STANDING, sitting: ENDED, run: STOPPED })
  const ui = await $.ui.mount(PANE('desktop'))
  expect(await ui.find({ type: 'Text', text: 'ViD has stopped. Look at the chat.' })).toBeDefined()
  expect(await ui.find({ type: 'Text', text: 'If it asked you something, the question is there. The next sitting shows here when ViD writes it.' })).toBeDefined()
  expect(await ui.find({ type: 'Text', text: /^ViD is working/ })).toBeUndefined()
  await ui.unmount()
})

test('P4 no file for its conversation: the session is taken as stopped', async ($, on) => {
  await start($, on, { standing: WORKING_STANDING, sitting: ENDED })
  const ui = await $.ui.mount(PANE('desktop'))
  expect(await ui.find({ type: 'Text', text: 'ViD has stopped. Look at the chat.' })).toBeDefined()
  await ui.unmount()
})

test('P4 after a send: stopped while the sitting still waits, one line under the receipt; running, none', async ($, on) => {
  const log = await start($, on, { standing: INTERVIEW_STANDING, sitting: INTERVIEW, run: STOPPED })
  let ui = await $.ui.mount(PANE('desktop'))
  await ui.press({ key: 'send' })
  expect(log.submits).toHaveLength(1)
  expect(await ui.find({ type: 'Text', text: /^Sent to ViD at / })).toBeDefined()
  expect(await ui.find({ type: 'Text', text: 'ViD has stopped. Look at the chat.' })).toBeDefined()
  await ui.unmount()
})

test('P4 after a send while running: no stopped line', async ($, on) => {
  await start($, on, { standing: INTERVIEW_STANDING, sitting: INTERVIEW, run: RUNNING })
  const ui = await $.ui.mount(PANE('desktop'))
  await ui.press({ key: 'send' })
  expect(await ui.find({ type: 'Text', text: 'ViD has stopped. Look at the chat.' })).toBeUndefined()
  await ui.unmount()
})

test('P4 a waiting sitting is drawn over a standing one stop behind', async ($, on) => {
  const behind = edited(PAUSE1_STANDING, s => {
    s.turn = 'vid'
    s.sitting = ''
    s.session = ''
  })
  await start($, on, { standing: behind, sitting: PAUSE2 })
  const ui = await $.ui.mount(PANE('desktop'))
  expect(await ui.find({ type: 'Text', text: 'Waits on you' })).toBeDefined()
  expect(await ui.find({ type: 'Button', key: 'send' })).toBeDefined()
  await ui.unmount()
})

test('P4 the recorder: a turn that ends, and one interrupted, write the file stopped, keeping the last step', async ($, on) => {
  const last = '2026-11-15T10:00:00Z'
  const log = await start($, on, { standing: WORKING_STANDING, sitting: ENDED, run: `running 2026-11-15T09:50:00Z ${last}\n` })
  await $.turn.complete({ answer: 'done', durationMs: 5, isAborted: false, turnId: 't1', reason: 'answer' })
  const mine = () => log.writes.filter(w => w.path === `${ROOT}/.vid/face/run.sess-A`)
  expect(mine()).toHaveLength(1)
  expect(mine()[0]!.text).toMatch(new RegExp(`^stopped \\d{4}-\\d\\d-\\d\\dT\\d\\d:\\d\\d:\\d\\dZ ${last}\\n$`))
  await $.turn.complete({ answer: '', durationMs: 5, isAborted: true, turnId: 't2', reason: 'aborted' })
  expect(mine()).toHaveLength(2)
  expect(mine()[1]!.text).toMatch(/^stopped /)
  expect(mine()[1]!.text).toContain(last)
  // a helper's turn is not the session's
  await $.turn.complete({ answer: '', durationMs: 5, isAborted: false, turnId: 't3', reason: 'answer', agentId: 'a1' })
  expect(mine()).toHaveLength(2)
})

test('P4 the recorder writes nothing where no standing is', async ($, on) => {
  const log = await start($, on, { sitting: ENDED })
  await $.turn.complete({ answer: '', durationMs: 5, isAborted: true, turnId: 't1', reason: 'aborted' })
  expect(log.writes).toHaveLength(0)
})

test('P5 before the first step of a turn there is no last-step line', async ($, on) => {
  await start($, on, { standing: WORKING_STANDING, sitting: ENDED, run: RUN('running', 3) })
  const ui = await $.ui.mount(PANE('desktop'))
  expect(await ui.find({ type: 'Text', text: 'Working for 3 min' })).toBeDefined()
  expect(await ui.find({ type: 'Text', text: /^Last step/ })).toBeUndefined()
  await ui.unmount()
})

test('P5 a last step under a minute ago is said so', async ($, on) => {
  await start($, on, { standing: WORKING_STANDING, sitting: ENDED, run: `running ${utc(4)} ${new Date().toISOString().replace(/\.\d+Z$/, 'Z')}\n` })
  const ui = await $.ui.mount(PANE('desktop'))
  expect(await ui.find({ type: 'Text', text: 'Last step under a minute ago' })).toBeDefined()
  await ui.unmount()
})

test('P6 a wait of four parts with the second running', async ($, on) => {
  const st = edited(WORKING_STANDING, s => {
    s.wait = { parts: [{ name: 'Read the PRD', state: 'done' }, { name: 'Write the plain sentences', state: 'now' }, { name: 'Check them', state: 'to come' }, { name: 'Show you', state: 'to come' }], now: 'Writing the plain sentences for 11 rules' }
  })
  await start($, on, { standing: st, sitting: ENDED, run: RUNNING })
  const ui = await $.ui.mount(PANE('desktop'))
  const all = await texts(ui)
  const at = (t: string) => all.indexOf(t)
  expect(at('✓ Read the PRD')).toBeGreaterThan(at('Working for 5 min'))
  expect(at('● Write the plain sentences')).toBeGreaterThan(at('✓ Read the PRD'))
  expect(at('○ Check them')).toBeGreaterThan(at('● Write the plain sentences'))
  expect(at('○ Show you')).toBeGreaterThan(at('○ Check them'))
  expect(all).toContain('Now: Writing the plain sentences for 11 rules')
  await ui.unmount()
})

const aloneSitting = (): string =>
  edited(PAUSE1_47, s => {
    const f = sec(s, 'findings').items[0]
    f.alone = true
    f.preset = ''
    f.presetBy = ''
    const w = sec(s, 'withdrawn')
    w.empty = false
    w.why = ''
    w.items = [{ id: 'REQ-002~2', text: 'Every digest carries a working one-click unsubscribe', detail: ['stops all digests within one day', "arm 2 of REQ-002 withdrawn under ViD's draft A-005"], recommend: '', choices: ['Keep the check', 'Remove it'], value: '', preset: '', presetBy: '', alone: true, norecommend: false }]
  })

test('P7 asked on its own: never marked, never reached by As recommended; send only once each is answered', async ($, on) => {
  const log = await start($, on, { standing: PAUSE1_STANDING, sitting: aloneSitting() })
  const ui = await $.ui.mount(PANE('desktop', 120))
  expect((await texts(ui)).filter(t => t === 'Asked on its own')).toHaveLength(2)
  expect(await ui.find({ type: 'Text', text: 'ViD suggests: Fix it: within one day' })).toBeDefined()
  expect(await ui.find({ type: 'Button', key: 'send' })).toBeUndefined()
  expect(await ui.find({ type: 'Button', key: 'contract-send' })).toBeUndefined()
  expect(await ui.find({ type: 'Text', text: '2 questions asked on their own still need your answer.' })).toBeDefined()
  expect(await ui.find({ type: 'Text', text: 'You changed 0 of 50. 2 need your answer.' })).toBeDefined()
  await ui.press({ key: 'contract/DIM-q01-out' })
  await ui.press({ key: 'as-recommended' })
  expect(await ui.find({ type: 'Text', text: 'You changed 0 of 50. 2 need your answer.' })).toBeDefined()
  await ui.press({ key: 'withdrawn/REQ-002~2-c0' })
  expect(await ui.find({ type: 'Text', text: '1 question asked on its own still needs your answer.' })).toBeDefined()
  expect(await ui.find({ type: 'Button', key: 'send' })).toBeUndefined()
  await ui.press({ key: 'findings/F-01-fix' })
  expect(await ui.find({ type: 'Button', key: 'send' })).toBeDefined()
  await ui.press({ key: 'send' })
  const m = log.submits[0]!
  expect(m).toContain('F-01 The unsubscribe has no time bound: Fix it.')
  expect(m).not.toContain('As ViD recommended: F-01')
  const lines = m.split('\n')
  expect(lines.indexOf('REQ-002~2 Every digest carries a working one-click unsubscribe: Keep the check.')).toBeGreaterThan(lines.indexOf('Asked on their own:'))
  await ui.unmount()
})

test('P14 words leave with their button: Change with words, then Fine, sends no words', async ($, on) => {
  const log = await start($, on, { standing: PAUSE1_STANDING, sitting: PAUSE1_47 })
  const ui = await $.ui.mount(PANE('desktop', 120))
  await ui.press({ key: 'features/FEAT-02-change' })
  await ui.input({ key: 'features/FEAT-02-words', text: 'Split it in two' })
  await ui.press({ key: 'features/FEAT-02-ok' })
  await ui.press({ key: 'send' })
  expect(log.submits[0]!).not.toContain('Split it in two')
  await ui.unmount()
})

test('P14 words stay with a button that takes them', async ($, on) => {
  const log = await start($, on, { standing: PAUSE1_STANDING, sitting: PAUSE1_47 })
  const ui = await $.ui.mount(PANE('desktop', 120))
  await ui.press({ key: 'features/FEAT-02-change' })
  await ui.input({ key: 'features/FEAT-02-words', text: 'Split it in two' })
  await ui.press({ key: 'send' })
  expect(log.submits[0]!).toContain('FEAT-02 synonym-aware search: Change: Split it in two.')
  await ui.unmount()
})

// --- usability, release C -------------------------------------------------------------------------------------

const critic = (): string =>
  edited(PAUSE1_47, s => {
    const f = sec(s, 'findings')
    const base = f.items[0]
    f.items = [
      { ...base, id: 'F-01', text: 'The daily digest has no time bound', about: 'features/FEAT-01' },
      { ...base, id: 'F-02', text: 'A quality the sitting does not show', about: 'contract/DIM-none', recommend: '', preset: '', presetBy: '' },
      { ...base, id: 'F-03', text: 'The unsubscribe is not tested', about: '', recommend: '', preset: '', presetBy: '' },
    ]
  })

test('P10 a finding about an item is drawn under it, once; the rest stay in the findings', async ($, on) => {
  const log = await start($, on, { standing: PAUSE1_STANDING, sitting: critic() })
  const ui = await $.ui.mount(PANE('desktop', 120))
  const all = await texts(ui)
  const at = (t: string) => all.indexOf(t)
  expect(all.filter(t => t === 'The daily digest has no time bound')).toHaveLength(1)
  expect(at('The daily digest has no time bound')).toBeGreaterThan(at('the daily digest'))
  expect(at('The daily digest has no time bound')).toBeLessThan(at('synonym-aware search'))
  expect(all.filter(t => t === "ViD's critic:")).toHaveLength(1)
  expect(at("The critic's findings: 2 here, 1 beside what they are about.")).toBeGreaterThan(at('synonym-aware search'))
  expect(at('A quality the sitting does not show')).toBeGreaterThan(at("The critic's findings: 2 here, 1 beside what they are about."))
  expect(at('The unsubscribe is not tested')).toBeGreaterThan(at("The critic's findings: 2 here, 1 beside what they are about."))
  expect((await ui.findAll({ type: 'Button' })).filter((b: any) => (b.key ?? '').startsWith('findings/F-01-'))).toHaveLength(2)
  await ui.press({ key: 'findings/F-01-fix' })
  await ui.press({ key: 'send' })
  const m = log.submits[0]!
  expect(m.split('\n').indexOf('Not answered: F-01, F-02, F-03.')).toBeGreaterThan(m.split('\n').indexOf("The critic's findings:"))
  await ui.unmount()
})

test('P10 with no finding placed the title is as before', async ($, on) => {
  await start($, on, { standing: PAUSE1_STANDING, sitting: PAUSE1_47 })
  const ui = await $.ui.mount(PANE('desktop', 120))
  expect(await ui.find({ type: 'Text', text: "The critic's findings" })).toBeDefined()
  expect(await ui.find({ type: 'Text', text: "ViD's critic:" })).toBeUndefined()
  await ui.unmount()
})

test('P11 a done stop holds what was agreed there, shown on hover; a stop not done holds none', async ($, on) => {
  await start($, on, { standing: PAUSE1_STANDING, sitting: PAUSE1_47 })
  const ui = await $.ui.mount(PANE('desktop', 120))
  const all = await texts(ui)
  expect(all.filter(t => /^The interview: 3 items, agreed \d+ [A-Z][a-z]{2}$/.test(t))).toHaveLength(1)
  expect(all.filter(t => t === 'Done')).toHaveLength(1)
  expect(all.some(t => /^Agree the summary: /.test(t))).toBe(false)
  // hidden until hovered (the kit hands back no hover prop; the look item checks the reveal)
  const tip = (await ui.findAll({ type: 'Box' })).filter((b: any) => b.props?.position === 'absolute' && b.props?.display === 'none')
  expect(tip).toHaveLength(2)
  await ui.unmount()
})

test('P11 the new stretch of line is drawn moving once the stop moves on, and not on a first drawing', async ($, on) => {
  const log = await start($, on, { standing: INTERVIEW_STANDING, sitting: INTERVIEW })
  let ui = await $.ui.mount(PANE('desktop', 120))
  const svgs = async () => (await ui.findAll({ type: 'Svg' })).map((x: any) => String(x.props?.source ?? '')).join('')
  expect(await svgs()).not.toContain('class="grow"')
  await ui.unmount()
  log.files[`${ROOT}/.vid/face/standing.json`] = PAUSE1_STANDING
  log.files[`${ROOT}/.vid/face/sitting.json`] = PAUSE1_47
  await $.turn.complete({ answer: '', durationMs: 5, isAborted: false, turnId: 't1', reason: 'answer' })
  ui = await $.ui.mount(PANE('desktop', 120))
  const src = await svgs()
  expect(src).toContain('class="grow"')
  expect(src).toContain('prefers-reduced-motion')
  await ui.unmount()
})

test('P12 a waiting sitting asks for its phrase as the title, and draws it first; nothing pops up', async ($, on) => {
  const log = await start($, on, { standing: INTERVIEW_STANDING, sitting: INTERVIEW, run: RUNNING })
  expect(log.opens).toHaveLength(1)
  expect(log.opens[0].title).toBe('Your questions are ready')
  expect(log.opens[0].focus).toBeUndefined()
  const ui = await $.ui.mount(PANE('desktop'))
  expect((await texts(ui))[0]).toBe('Your questions are ready')
  await ui.press({ key: 'send' })
  expect(log.opens[log.opens.length - 1].title).toBe('ViD')
  expect(await ui.find({ type: 'Text', text: 'Your questions are ready' })).toBeUndefined()
  expect(log.notices).toHaveLength(0)
  await ui.unmount()
})

test('P12 when no sitting waits, an open pane is titled ViD', async ($, on) => {
  const log = await start($, on, { standing: WORKING_STANDING, sitting: ENDED, panes: [{ id: 'vid', title: 'Your summary is ready' }] })
  expect(log.opens.map(o => o.title)).toEqual(['ViD'])
  await $.turn.complete({ answer: '', durationMs: 5, isAborted: false, turnId: 't1', reason: 'answer' })
  expect(log.opens).toHaveLength(1)
})

test('P13 a drafting sitting: its cards under "Still changing", no button, no send, never waiting on the person', async ($, on) => {
  const log = await start($, on, { standing: DRAFT_STANDING, sitting: DRAFT, run: RUNNING })
  expect(log.opens).toHaveLength(0)
  const ui = await $.ui.mount(PANE('desktop', 120))
  const all = await texts(ui)
  const at = (t: string) => all.indexOf(t)
  expect(at('ViD is drafting agree the summary. Still changing.')).toBeGreaterThan(at('Working for 5 min'))
  expect(at('Quality number 1 holds for every subscriber')).toBeGreaterThan(at('ViD is drafting agree the summary. Still changing.'))
  expect(all).toContain('Product summary')
  expect((await ui.findAll({ type: 'Button' })).filter((b: any) => /\//.test(b.key ?? '') || b.key === 'send')).toHaveLength(0)
  expect(all.some(t => /Your turn/.test(t))).toBe(false)
  await ui.unmount()
})

test('P13 the same sitting written: its cards get their buttons', async ($, on) => {
  const waiting = edited(DRAFT, s => {
    s.state = 'waiting'
  })
  await start($, on, { standing: DRAFT_STANDING, sitting: waiting, run: RUNNING })
  const ui = await $.ui.mount(PANE('desktop', 120))
  expect(await ui.find({ type: 'Button', key: 'contract/DIM-q01-in' })).toBeDefined()
  expect(await ui.find({ type: 'Text', text: /Still changing/ })).toBeUndefined()
  await ui.unmount()
})

// --- usability, release A's review -------------------------------------------------------------------------------

test('P3 with a note on the qualities, the ruling sentence still ends the section', async ($, on) => {
  const log = await start($, on, { standing: PAUSE1_STANDING, sitting: PAUSE1_47 })
  const ui = await $.ui.mount(PANE('desktop', 120))
  await ui.press({ key: 'contract/DIM-q03-out' })
  await ui.press({ key: 'contract-note' })
  await ui.input({ key: 'contract-note-text', text: 'Merge 4 and 5' })
  await ui.press({ key: 'send' })
  const lines = log.submits[0]!.split('\n')
  const head = lines.indexOf('The qualities it must have:')
  const end = lines.indexOf('', head)
  expect(lines[end - 1]).toBe("The qualities I marked 'Doesn't need it' are out; keep my ruling on record.")
  expect(lines.slice(head, end)).toContain('Note: Merge 4 and 5')
  await ui.unmount()
})

test('P7 two withdrawn clauses of one rule are told apart on their cards', async ($, on) => {
  const text = edited(PAUSE1_47, s => {
    const w = sec(s, 'withdrawn')
    w.empty = false
    w.why = ''
    const item = (n: number) => ({ id: `REQ-002~${n}`, text: 'Every digest carries a working one-click unsubscribe', detail: [`arm ${n} of REQ-002 withdrawn under ViD's draft A-005`], recommend: '', choices: ['Keep the check', 'Remove it'], value: '', preset: '', presetBy: '', alone: true, norecommend: false, about: '' })
    w.items = [item(2), item(3)]
  })
  await start($, on, { standing: PAUSE1_STANDING, sitting: text })
  const ui = await $.ui.mount(PANE('desktop', 120))
  const all = await texts(ui)
  expect(all).toContain('Clause 2 of this rule')
  expect(all).toContain('Clause 3 of this rule')
  await ui.unmount()
})

test('P5 the wait redraws as the clock moves on', async ($, on) => {
  const T0 = Date.parse('2026-11-15T10:00:00Z')
  const clock = mock.clock(on, { now: T0 })
  await start($, on, { clock: true, standing: WORKING_STANDING, sitting: ENDED, run: 'running 2026-11-15T09:55:00Z 2026-11-15T09:58:00Z\n' })
  const ui = await $.ui.mount(PANE('desktop'))
  expect(await ui.find({ type: 'Text', text: 'Working for 5 min' })).toBeDefined()
  expect(await ui.find({ type: 'Text', text: 'Last step 2 min ago' })).toBeDefined()
  await clock.advance(3 * 60000)
  expect(await ui.find({ type: 'Text', text: 'Working for 8 min' })).toBeDefined()
  expect(await ui.find({ type: 'Text', text: 'Last step 5 min ago' })).toBeDefined()
  await ui.unmount()
})

// --- usability, release B -------------------------------------------------------------------------------------

const withPages = (text: string): string =>
  edited(text, s => {
    s.pages = [
      { id: 'prd', title: 'The PRD', file: '/project/.vid/pages/PRD.html', link: 'https://claude.ai/artifact/abc', stops: [3, 4, 5] },
      { id: 'foundation', title: 'The technical foundation', file: '/project/.vid/pages/FOUNDATION.html', link: '', stops: [6, 7] },
    ]
  })

test('P9 every page of the index is named under the map, a link where it has one, its file where not', async ($, on) => {
  await start($, on, { standing: withPages(WORKING_STANDING), sitting: ENDED, run: RUNNING })
  const ui = await $.ui.mount(PANE('desktop'))
  const all = await texts(ui)
  expect(all).toContain('To read:')
  const link = await ui.find({ type: 'Link' })
  expect(link?.props?.href).toBe('https://claude.ai/artifact/abc')
  expect(link?.props?.label).toBe('The PRD')
  expect(all).toContain('The technical foundation: /project/.vid/pages/FOUNDATION.html')
  // each page's row is keyed (a Link and a Text carry no key of their own, so the row is a keyed Box)
  expect(await ui.find({ type: 'Box', key: 'page-prd' })).toBeDefined()
  expect(await ui.find({ type: 'Box', key: 'page-foundation' })).toBeDefined()
  expect(all.indexOf('To read:')).toBeLessThan(all.indexOf('ViD is working on the final wording'))
  await ui.unmount()
})

test('P9 a waiting sitting first names the pages due at its stop, to read whole', async ($, on) => {
  await start($, on, { standing: withPages(PAUSE1_STANDING), sitting: PAUSE1_47 })
  const ui = await $.ui.mount(PANE('desktop', 120))
  const all = await texts(ui)
  expect(all).toContain('Read it whole first: The PRD')
  expect(all.indexOf('Read it whole first: The PRD')).toBeLessThan(all.indexOf('Waits on you'))
  await ui.unmount()
})

test('P9 no index: nothing to read is drawn', async ($, on) => {
  await start($, on, { standing: PAUSE1_STANDING, sitting: PAUSE1_47 })
  const ui = await $.ui.mount(PANE('desktop', 120))
  const all = await texts(ui)
  expect(all).not.toContain('To read:')
  expect(all.some(t => t.startsWith('Read it whole first'))).toBe(false)
  await ui.unmount()
})

// --- usability, release C's review ------------------------------------------------------------------------------

const aboutOne = (about: string, patch: Record<string, unknown> = {}): string =>
  edited(PAUSE1_47, s => {
    const f = sec(s, 'findings')
    f.items = [{ ...f.items[0], id: 'F-09', text: 'The summary promises a daily digest', about, recommend: '', preset: '', presetBy: '', ...patch }]
  })

test('P10 a finding about an item that draws no notes (text) stays in its section, drawn once', async ($, on) => {
  await start($, on, { standing: PAUSE1_STANDING, sitting: aboutOne('thesis/T1') })
  const ui = await $.ui.mount(PANE('desktop', 120))
  expect((await texts(ui)).filter(t => t === 'The summary promises a daily digest')).toHaveLength(1)
  expect(await ui.find({ type: 'Text', text: "The critic's findings" })).toBeDefined()
  await ui.unmount()
})

test('P10 an alone finding about a text item can still be answered and sent', async ($, on) => {
  const log = await start($, on, { standing: PAUSE1_STANDING, sitting: aboutOne('thesis/T1', { alone: true }) })
  const ui = await $.ui.mount(PANE('desktop', 120))
  await ui.press({ key: 'findings/F-09-fix' })
  await ui.press({ key: 'send' })
  expect(log.submits).toHaveLength(1)
  await ui.unmount()
})

test('P10 a finding still to answer is never hidden with the item it sits under', async ($, on) => {
  await start($, on, { standing: PAUSE1_STANDING, sitting: aboutOne('contract/DIM-q01') })
  const ui = await $.ui.mount(PANE('desktop', 120))
  await ui.press({ key: 'contract-only' })
  expect((await texts(ui)).filter(t => t === 'The summary promises a daily digest')).toHaveLength(1)
  await ui.unmount()
})

// 0.26.10.29.6 (S10): the headings ViD's pointing draws
test('S10 where to look: one heading above the pointed items, each with its why, one above the rest; order kept, none hidden', async ($, on) => {
  const text = edited(PAUSE1_47, s => {
    const c = sec(s, 'contract')
    c.items[0].look = 'An open finding'
    c.items[1].look = 'No recommendation'
  })
  await start($, on, { standing: PAUSE1_STANDING, sitting: text })
  const ui = await $.ui.mount(PANE('desktop', 120))
  const all = await texts(ui)
  const at = (t: string) => all.indexOf(t)
  const q = (n: number) => `Quality number ${n} holds for every subscriber`
  expect(all.filter(t => t === 'Look here first')).toHaveLength(1)
  expect(all.filter(t => t === 'The rest, as recommended')).toHaveLength(1)
  expect(at('Look here first')).toBeLessThan(at(q(1)))
  expect(at('An open finding')).toBeGreaterThan(at(q(1)))
  expect(at('No recommendation')).toBeGreaterThan(at(q(2)))
  expect(at('The rest, as recommended')).toBeGreaterThan(at(q(2)))
  expect(at('The rest, as recommended')).toBeLessThan(at(q(3)))
  for (let n = 1; n <= 47; n++) expect(all.filter(t => t === q(n))).toHaveLength(1)
  for (let n = 1; n < 47; n++) expect(at(q(n))).toBeLessThan(at(q(n + 1)))
  await ui.unmount()
})

test('S10 a pointed finding about another item stays first in its own section, not beside its target', async ($, on) => {
  const text = edited(PAUSE1_47, s => {
    const f = sec(s, 'findings')
    const base = f.items[0]
    f.items = [
      { ...base, id: 'F-11', text: 'A pointed finding about a quality', about: 'contract/DIM-q01', look: 'An open finding' },
      { ...base, id: 'F-12', text: 'An ordinary finding', about: '', look: '' },
    ]
  })
  await start($, on, { standing: PAUSE1_STANDING, sitting: text })
  const ui = await $.ui.mount(PANE('desktop', 120))
  const all = await texts(ui)
  const at = (t: string) => all.indexOf(t)
  expect(all.filter(t => t === 'A pointed finding about a quality')).toHaveLength(1)
  expect(all.filter(t => t === "ViD's critic:")).toHaveLength(0)
  expect(at('A pointed finding about a quality')).toBeGreaterThan(at('Look here first'))
  expect(at('A pointed finding about a quality')).toBeLessThan(at('The rest, as recommended'))
  expect(at('An ordinary finding')).toBeGreaterThan(at('The rest, as recommended'))
  await ui.unmount()
})

test('S10 a section with no pointed item draws neither heading', async ($, on) => {
  await start($, on, { standing: PAUSE1_STANDING, sitting: PAUSE1_47 })
  const ui = await $.ui.mount(PANE('desktop', 120))
  expect(await ui.find({ type: 'Text', text: 'Look here first' })).toBeUndefined()
  expect(await ui.find({ type: 'Text', text: 'The rest, as recommended' })).toBeUndefined()
  await ui.unmount()
})

// --- FB-3 D1: the backlog; D2: the parts of a long call -------------------------------------------------------------

const item = (id: string, state: string, words: string, more: object = {}) => ({ id, state, who: 'you', words, next: '', note: '', since: '2026-11-20T09:00:00Z', ended: '', ...more })
const BACKLOG = {
  items: [
    item('Q4', 'to do', 'the move publish S03', { next: 'done "<words>"' }),
    item('B2', 'doing', 'push the branch', { next: 'run the release', note: 'half done' }),
    item('B3', 'waiting', 'the bank account', { who: 'Ann', note: 'asked on Monday' }),
    item('Q7', 'aside', 'the trigger step-slow S02'),
    item('B5', 'to do', 'decide the export'),
  ],
  done: [item('B1', 'done', 'read the terms', { note: 'read', ended: '2026-11-21T09:00:00Z' }), item('Q1', 'done', 'the old question', { note: 'no longer there', ended: '2026-11-20T09:00:00Z' })],
  doneCount: 14,
}
// PD §11: the plan's setup, its github-mode answers in the order given, oldest first
const SETUP = (...modes: string[]): string =>
  [...modes.map(m => `setup-answered key=github-mode value="${m}" at=2026-11-20T00:00:00Z\n`), 'setup-answered key=layout value="one" at=2026-11-20T00:00:00Z\n'].join('')
const withBacklog = (text: string, fn: (s: any) => void = () => undefined): string =>
  edited(text, s => {
    s.backlog = BACKLOG
    fn(s)
  })
const allDone = (s: any) => {
  s.current = 10
  s.next = ''
  for (const x of s.stops) x.state = 'done'
}
const PARTS = { parts: [{ name: 'Reading GitHub', state: 'done' }, { name: 'Working out what changed', state: 'now' }, { name: 'Saving the records', state: 'to come' }], now: 'ticket 7 of 21', stop: '', written: '' }

// FB-5 A1: the backlog's items are drawn from the owner's list alone, each in the line the sort gave it
const NOT_WRITTEN = 'Your list is not written yet. ViD writes it at its next call.'
test('FB-3 D1 the backlog with no list written yet: its counts, and no item drawn', async ($, on) => {
  await start($, on, { standing: withBacklog(WORKING_STANDING), run: STOPPED })
  const ui = await $.ui.mount(PANE('desktop'))
  const all = await texts(ui)
  expect(all).toContain(NOT_WRITTEN)
  expect(all).toContain('2 to do · 1 in progress · 1 waiting · 1 set aside')
  expect(all.some(t => t.includes('push the branch'))).toBe(false)
  // never the map's step of a project past defining
  expect(all.some(t => /^Step \d of 9/.test(t))).toBe(false)
  await ui.unmount()
})

test('FB-3 D1 the mode run stands before done, idle, working and stopped; a waiting sitting stands before it', async ($, on) => {
  const log = await start($, on, { standing: withBacklog(WORKING_STANDING, allDone) })
  const ui = await $.ui.mount(PANE('desktop'))
  for (const [cur, run] of [[10, STOPPED], [1, STOPPED], [5, RUNNING], [5, STOPPED]] as const) {
    log.files[`${ROOT}/.vid/face/standing.json`] = withBacklog(WORKING_STANDING, s => {
      s.current = cur
    })
    log.files[`${ROOT}/.vid/face/run.sess-A`] = run
    await $.command.run({ command: 'vid-panel', args: '' })
    const all = await texts(ui)
    expect(all).toContain(NOT_WRITTEN)
    expect(all.some(t => /Every stop is done|Nothing waits on you here|ViD is working on|^ViD has stopped/.test(t))).toBe(false)
  }
  log.files[`${ROOT}/.vid/face/standing.json`] = withBacklog(PAUSE2_STANDING)
  log.files[`${ROOT}/.vid/face/sitting.json`] = PAUSE2
  await $.command.run({ command: 'vid-panel', args: '' })
  expect(await texts(ui)).not.toContain(NOT_WRITTEN)
  await ui.unmount()
})

test('FB-3 D1 no backlog, or an empty one with no parts: the panel as before', async ($, on) => {
  const log = await start($, on, { standing: edited(WORKING_STANDING, s => { s.backlog = { items: [], done: [], doneCount: 0 } }), run: STOPPED })
  const ui = await $.ui.mount(PANE('desktop'))
  expect(await texts(ui)).toContain('ViD has stopped. Look at the chat.')
  expect(log.opens).toHaveLength(0)
  await ui.unmount()
})

test('FB-3 D1 it opens once a conversation for the backlog, never with the keys; not outside the desktop app', async ($, on) => {
  // PD §11: in GitHub manual, by the setup's newest github-mode answer
  const log = await start($, on, { standing: withBacklog(WORKING_STANDING), run: STOPPED, setup: SETUP('manual') })
  expect(log.opens).toHaveLength(1)
  expect(log.opens[0].focus).toBeUndefined()
  expect(log.opens[0].title).toBe('ViD')
  await $.tool.call({ tool: 'Bash', input: {} } as any).catch(() => undefined)
  await $.turn.complete({ answer: 'done', stop: 'stop' } as any).catch(() => undefined)
  expect(log.opens).toHaveLength(1)
})

test('FB-3 D1 a project on the terminal alone: no open', async ($, on) => {
  const log = await start($, on, { standing: withBacklog(WORKING_STANDING), surfaces: ['terminal'] })
  expect(log.opens).toHaveLength(0)
})

test('FB-3 D1 long words are cut, and nothing undefined is drawn', async ($, on) => {
  const long = 'x'.repeat(900)
  await start($, on, { standing: withBacklog(WORKING_STANDING, s => { s.wait = { ...PARTS, stop: long } }), run: STOPPED })
  const ui = await $.ui.mount(PANE('desktop'))
  const all = await texts(ui)
  expect(all.some(t => t.startsWith('It needs: xxx') && t.endsWith('…') && t.length < 320)).toBe(true)
  expect(all.some(t => /undefined/.test(t))).toBe(false)
  await ui.unmount()
})

test('FB-3 D2 the parts of a long call, drawn in the mode run while the session runs, with every stop done', async ($, on) => {
  await start($, on, { standing: withBacklog(WORKING_STANDING, s => { allDone(s); s.wait = PARTS }), run: RUNNING })
  const ui = await $.ui.mount(PANE('desktop'))
  const all = await texts(ui)
  const at = (t: string) => all.indexOf(t)
  expect(at('✓ Reading GitHub')).toBeGreaterThan(-1)
  expect(at('● Working out what changed')).toBeGreaterThan(at('✓ Reading GitHub'))
  expect(at('○ Saving the records')).toBeGreaterThan(at('● Working out what changed'))
  expect(all).toContain('Now: ticket 7 of 21')
  expect(at(NOT_WRITTEN)).toBeGreaterThan(at('Now: ticket 7 of 21'))
  await ui.unmount()
})

test('FB-3 D2 a take-stock with no backlog yet draws its parts too', async ($, on) => {
  await start($, on, { standing: edited(WORKING_STANDING, s => { allDone(s); s.backlog = { items: [], done: [], doneCount: 0 }; s.wait = PARTS }), run: RUNNING })
  const ui = await $.ui.mount(PANE('desktop'))
  expect(await texts(ui)).toContain('● Working out what changed')
  await ui.unmount()
})

test('FB-3 D2 a killed call leaves nothing hanging: no parts once the session has stopped, nor in a later turn', async ($, on) => {
  const log = await start($, on, { standing: withBacklog(WORKING_STANDING, s => { s.wait = PARTS }), run: STOPPED })
  const ui = await $.ui.mount(PANE('desktop'))
  expect((await texts(ui)).some(t => /Reading GitHub|ticket 7 of 21/.test(t))).toBe(false)
  log.files[`${ROOT}/.vid/face/standing.json`] = withBacklog(WORKING_STANDING, s => { s.wait = { ...PARTS, written: utc(20) } })
  log.files[`${ROOT}/.vid/face/run.sess-A`] = RUNNING
  await $.command.run({ command: 'vid-panel', args: '' })
  expect((await texts(ui)).some(t => /Reading GitHub|ticket 7 of 21/.test(t))).toBe(false)
  await ui.unmount()
})

test('FB-3 D2 a stop is said in amber with Look at the chat, with the session stopped', async ($, on) => {
  const stopped = { parts: [{ name: 'Reading each ticket', state: 'done' }, { name: 'Checking the plan', state: 'stopped' }], now: 'your yes to the plan', stop: 'your yes to the plan', written: utc(3) }
  await start($, on, { standing: withBacklog(WORKING_STANDING, s => { s.wait = stopped }), run: STOPPED })
  const ui = await $.ui.mount(PANE('desktop'))
  const t = await ui.find({ type: 'Text', text: 'ViD stopped at: Checking the plan' })
  expect(t).toBeDefined()
  expect((t as any).props.color).toBe('warning')
  expect(await texts(ui)).toContain('It needs: your yes to the plan')
  expect(await texts(ui)).toContain('Look at the chat.')
  await ui.unmount()
})

// --- FB-7 B6: a run that has stopped, or hangs ----------------------------------------------------------------------

const STATE = (run: string, session = 'sess-A'): string => `mode: tickets\nrun: ${run}\nsession: ${session}\nplan: required\n\n## The plan\n\nrun: nothing of this\n`
const ENDED_RUN = 'ViD has stopped and its run is not finished. Say continue in the chat.'
const amber = async (ui: any, text: string) => ((await ui.find({ type: 'Text', text })) as any)?.props.color

test('FB-7 B6 a run whose last step is over 20 minutes old: amber, what it is still on and since when; gone at the next step', async ($, on) => {
  const log = await start($, on, { standing: withBacklog(WORKING_STANDING, s => { s.wait = { ...PARTS, now: '' } }), run: RUN('running', 60, 19) })
  log.files[`${ROOT}/.vid/RUN-STATE.md`] = STATE('active')
  const ui = await $.ui.mount(PANE('desktop'))
  expect((await texts(ui)).some(t => /^Still on /.test(t))).toBe(false)
  expect(await texts(ui)).toContain('ViD is working')
  const at = (parts: string) => `Still on ${parts}, since `
  for (const [wait, on_] of [[{ ...PARTS, now: '' }, 'Working out what changed'], [{ ...PARTS, parts: [] }, 'ticket 7 of 21'], [{ ...PARTS, parts: [], now: '' }, 'its last step'], [{ ...PARTS, written: utc(200) }, 'its last step']] as const) {
    log.files[`${ROOT}/.vid/face/standing.json`] = withBacklog(WORKING_STANDING, s => { s.wait = wait })
    log.files[`${ROOT}/.vid/face/run.sess-A`] = RUN('running', 60, 21)
    await $.command.run({ command: 'vid-panel', args: '' })
    const t = (await texts(ui)).find(x => x.startsWith(at(on_)))
    expect([on_, t !== undefined && /, since \d+ [A-Z][a-z]+, \d\d:\d\d UTC$/.test(t)]).toEqual([on_, true])
    expect(await amber(ui, t!)).toBe('warning')
    expect(await texts(ui)).not.toContain('ViD is working')
    expect(await texts(ui)).not.toContain(ENDED_RUN)
  }
  // a turn begun 5 minutes ago, with no step yet, is not over 20 minutes on the step before it
  log.files[`${ROOT}/.vid/face/run.sess-A`] = RUN('running', 5, 90)
  await $.command.run({ command: 'vid-panel', args: '' })
  expect((await texts(ui)).some(t => /^Still on /.test(t))).toBe(false)
  // the next step
  log.files[`${ROOT}/.vid/face/run.sess-A`] = RUN('running', 60, 0)
  await $.command.run({ command: 'vid-panel', args: '' })
  expect((await texts(ui)).some(t => /^Still on /.test(t))).toBe(false)
  expect(await texts(ui)).toContain('ViD is working')
  await ui.unmount()
})

test('FB-7 B6 a run whose session ended its turn with run: active: amber, gone at the next step', async ($, on) => {
  const log = await start($, on, { standing: withBacklog(WORKING_STANDING, allDone), run: STOPPED })
  log.files[`${ROOT}/.vid/RUN-STATE.md`] = STATE('active')
  const ui = await $.ui.mount(PANE('desktop'))
  await $.command.run({ command: 'vid-panel', args: '' })
  expect(await amber(ui, ENDED_RUN)).toBe('warning')
  expect((await texts(ui)).some(t => /^ViD is working|^Still on /.test(t))).toBe(false)
  // a session line no conversation's id was known for, or none: said all the same
  for (const st of [STATE('active', 'connect-4242-1763977200'), STATE('active').replace('session: sess-A\n', '')]) {
    log.files[`${ROOT}/.vid/RUN-STATE.md`] = st
    await $.command.run({ command: 'vid-panel', args: '' })
    expect(await texts(ui)).toContain(ENDED_RUN)
  }
  log.files[`${ROOT}/.vid/face/run.sess-A`] = RUN('running', 0, 0)
  await $.command.run({ command: 'vid-panel', args: '' })
  expect(await texts(ui)).not.toContain(ENDED_RUN)
  await ui.unmount()
})

test('FB-7 B6 a run that waits, is paused, stopped in words or complete, another conversation, a stop of a call or a sitting: no such line', async ($, on) => {
  const log = await start($, on, { standing: withBacklog(WORKING_STANDING, allDone), run: STOPPED })
  const ui = await $.ui.mount(PANE('desktop'))
  for (const st of [STATE('waiting'), STATE('stopped owner asked to pause'), STATE('stopped the plan'), STATE('complete'), STATE('active', 'sess-B'), 'mode: tickets\n', '## The plan\n\nrun: active\n']) {
    log.files[`${ROOT}/.vid/RUN-STATE.md`] = st
    await $.command.run({ command: 'vid-panel', args: '' })
    expect([st, (await texts(ui)).includes(ENDED_RUN)]).toEqual([st, false])
  }
  // the same while a step is over 20 minutes old: a run that waits, is paused, stopped, complete or another conversation's draws as working
  log.files[`${ROOT}/.vid/face/run.sess-A`] = RUN('running', 60, 40)
  for (const st of [STATE('waiting'), STATE('stopped owner asked to pause'), STATE('complete'), STATE('active', 'sess-B'), 'mode: tickets\n']) {
    log.files[`${ROOT}/.vid/RUN-STATE.md`] = st
    await $.command.run({ command: 'vid-panel', args: '' })
    expect([st, (await texts(ui)).some(t => /^Still on /.test(t)), (await texts(ui)).includes('ViD is working')]).toEqual([st, false, true])
  }
  // GitHub manual, by the newest mode answered: neither line; GitHub auto again: both
  log.files[`${ROOT}/.vid/RUN-STATE.md`] = STATE('active')
  const modes = ['auto', 'manual', 'auto'].map(x => `setup-answered key=github-mode value="${x}" at=2026-11-20T00:00:00Z\n`)
  for (const [n, drawn_] of [[2, false], [3, true]] as const) {
    log.files[`${ROOT}/.vid/plan/setup`] = modes.slice(0, n).join('') + 'setup-answered key=layout value="one" at=2026-11-20T00:00:00Z\n'
    for (const run of [STOPPED, RUN('running', 60, 40)]) {
      log.files[`${ROOT}/.vid/face/run.sess-A`] = run
      await $.command.run({ command: 'vid-panel', args: '' })
      expect([n, run, (await texts(ui)).some(t => t === ENDED_RUN || /^Still on /.test(t))]).toEqual([n, run, drawn_])
    }
  }
  log.files[`${ROOT}/.vid/face/run.sess-A`] = STOPPED
  // a call that stopped says its own stop alone
  log.files[`${ROOT}/.vid/RUN-STATE.md`] = STATE('active')
  log.files[`${ROOT}/.vid/face/standing.json`] = withBacklog(WORKING_STANDING, s => { s.wait = { parts: [], now: 'your yes', stop: 'your yes', written: utc(3) } })
  await $.command.run({ command: 'vid-panel', args: '' })
  expect(await texts(ui)).not.toContain(ENDED_RUN)
  expect(await texts(ui)).toContain('ViD stopped')
  // a sitting's panel, and a project with no list, as they were
  for (const run of [STOPPED, RUN('running', 60, 40)]) {
    log.files[`${ROOT}/.vid/face/run.sess-A`] = run
    log.files[`${ROOT}/.vid/face/standing.json`] = WORKING_STANDING
    await $.command.run({ command: 'vid-panel', args: '' })
    expect((await texts(ui)).some(t => t === ENDED_RUN || /^Still on /.test(t))).toBe(false)
  }
  await ui.unmount()
})

// --- FB-5 A1: the owner's list --------------------------------------------------------------------------------------

const LIST = (fn: (l: any) => void = () => undefined): string => edited(JSON.stringify(LIST_DATA), fn)
const listed = (fn?: (l: any) => void, w: World = {}): World => ({ standing: withBacklog(WORKING_STANDING, allDone), run: STOPPED, list: LIST(fn), ...w })
const SECTIONS = ['My to do', 'Waiting', 'Changed', 'The rest', 'The plan', 'Team North', 'Team South', 'Team East', 'Tickets of no step in the plan']
// a drawn text, and where it stands among the drawn texts
const drawn = async (ui: any) => {
  const all = await texts(ui)
  return { all, at: (t: string) => all.findIndex(x => x === t), has: (t: string) => all.some(x => x.includes(t)) }
}
// a store the panel keeps across restarts
const keeping = (on: any, kept: Record<string, unknown>) => {
  on('store.get', (_: any, e: any) => ({ value: kept[e.key] }))
  on('store.set', (_: any, e: any) => {
    kept[e.key] = JSON.parse(JSON.stringify(e.value))
    return { value: undefined }
  })
}
const startKept = async ($: any, on: any, w: World, kept: Record<string, unknown>) => {
  const log = newLog()
  world(on, w, log)
  keeping(on, kept)
  await $.session.start({ cwd: ROOT, surface: 'desktop', isInteractive: true })
  return log
}
const reread = ($: any) => $.command.run({ command: 'vid-panel', args: '' })

test('FB-5 A1 the sections, numbered and in order, narrow and wide, with a link to each', async ($, on) => {
  await start($, on, listed())
  for (const cols of [44, 60, 120]) {
    const ui = await $.ui.mount(PANE('desktop', cols))
    const { all } = await drawn(ui)
    let last = -1
    for (const [i, t] of SECTIONS.entries()) {
      expect(await ui.find({ type: 'Button', key: `go-${i + 1}` })).toBeDefined()
      const box: any = await ui.find({ type: 'Box', key: `sec-${i + 1}` })
      expect(box).toBeDefined()
      const at = all.lastIndexOf(t)
      expect(at).toBeGreaterThan(last)
      expect(all[at - 1]).toBe(String(i + 1))
      last = at
    }
    expect(await ui.find({ type: 'Box', key: 'sec-10' })).toBeUndefined()
    expect(all.some(t => /undefined|NaN/.test(t))).toBe(false)
    await ui.unmount()
  }
})

test('FB-5 A1 the sections say their counts, all open', async ($, on) => {
  await start($, on, listed())
  const ui = await $.ui.mount(PANE('desktop', 120))
  const { all, has } = await drawn(ui)
  for (const t of ['3, only you can do, in order', '1', '2, nothing needed from you', '1 with ViD, 1 yours later', '2 releases, 5 steps, 3 teams', '3 steps: 1 accepted, 1 being built, 1 nobody has', 'no step yet']) expect(all).toContain(t)
  expect(has('Branch library')).toBe(true)
  expect(has('20 November, 15:03 UTC')).toBe(true)
  for (const t of ['Cleo', 'Say which books go first.', 'since 18 Nov', 'The reading room closed two pieces.', 'Your tests were merged.', 'ViD is on it; you are told when it is done', 'Checks the two late answers.', 'Yours later', 'After the catalog', 'the order of the shelves.', 'Goes to the team by itself, when its time comes', 'One test reworded after its ticket went out.', 'Suggested by ViD', 'Weighed and left out: a new plan proposal, since nothing is accepted yet']) expect(has(t)).toBe(true)
  // the new mark, on the line that is new alone
  expect(all).toContain('new: Ann, 14:10')
  expect(all.filter(t => t.startsWith('new'))).toHaveLength(1)
  await ui.unmount()
})

test('FB-5 A1 My to do: the first line open, one open at a time, its number its own', async ($, on) => {
  await start($, on, listed())
  const ui = await $.ui.mount(PANE('desktop'))
  let d = await drawn(ui)
  for (const t of ['1.1', '1.2', '1.4', 'How long a loan lasts', 'Two words for late books', 'Tell Bo the shelf is ready', 'Decide the fine, then the notice.']) expect(d.all).toContain(t)
  expect(d.all).toContain('Ann asks how long a member keeps a book.')
  expect(d.all).toContain('How long is a loan?')
  expect(d.all).not.toContain('The desk asks two things.')
  await ui.press({ key: 'line-Q14' })
  d = await drawn(ui)
  expect(d.all).toContain('The desk asks two things.')
  expect(d.all).not.toContain('Ann asks how long a member keeps a book.')
  await ui.press({ key: 'line-Q14' })
  d = await drawn(ui)
  expect(d.all).not.toContain('The desk asks two things.')
  expect(d.all).not.toContain('Ann asks how long a member keeps a book.')
  await ui.unmount()
})

test('FB-5 A1 the choice ViD would take first, with why; the others after it', async ($, on) => {
  await start($, on, listed())
  const ui = await $.ui.mount(PANE('desktop'))
  const { has } = await drawn(ui)
  expect(has('ViD would choose “Three weeks”')).toBe(true)
  expect(has('most members read slowly')).toBe(true)
  const keys = (await ui.findAll({ type: 'Button' })).map((b: any) => b.key ?? b.props?.key ?? '').filter((k: string) => k.startsWith('ans-Q12-B3-0-'))
  expect(keys).toEqual(['ans-Q12-B3-0-2', 'ans-Q12-B3-0-1', 'ans-Q12-B3-0-3'])
  expect((await ui.find({ type: 'Button', key: 'ans-Q12-B3-0-2' }) as any).props.variant).toBe('primary')
  expect((await ui.find({ type: 'Button', key: 'ans-Q12-B3-0-1' }) as any).props.variant).not.toBe('primary')
  await ui.unmount()
})

test('FB-5 A1 a press says the number, the title, the answer and the ids, as the owner; the line is sent once and the next opens', async ($, on) => {
  const kept: Record<string, unknown> = {}
  const log = await startKept($, on, listed(), kept)
  const ui = await $.ui.mount(PANE('desktop'))
  await ui.press({ key: 'ans-Q12-B3-0-1' })
  expect(log.submits).toEqual(['1.1 · How long a loan lasts: Two weeks (Q12, B3)'])
  expect(log.asUser).toEqual([true])
  expect(log.fills).toHaveLength(0)
  let d = await drawn(ui)
  expect(d.has('sent at')).toBe(true)
  expect(d.has('Two weeks')).toBe(true)
  expect(d.all).toContain('The desk asks two things.')
  expect(d.all).toContain('2, only you can do, in order')
  for (const k of ['ans-Q12-B3-0-1', 'ans-Q12-B3-0-2', 'off-Q12-B3', 'explain-Q12-B3', 'line-Q12-B3']) expect(await ui.find({ type: 'Button', key: k })).toBeUndefined()
  // the same sort written again: still sent; the line's number gone to another line, it is told by its ids
  log.files[`${ROOT}/.vid/face/list.json`] = LIST(l => {
    l.written = '2026-11-20T15:20:00Z'
    l.todo[1].n = '1.1'
  })
  await reread($)
  d = await drawn(ui)
  expect(d.has('sent at')).toBe(true)
  expect(await ui.find({ type: 'Button', key: 'ans-Q12-B3-0-1' })).toBeUndefined()
  // another conversation's panel, from the store
  expect(JSON.stringify(kept)).toContain('Q12,B3')
  // the next sort: a line again
  log.files[`${ROOT}/.vid/face/list.json`] = LIST(l => {
    l.sortedAt = '2026-11-21T09:00:00Z'
  })
  await reread($)
  expect(await ui.find({ type: 'Button', key: 'ans-Q12-B3-0-1' })).toBeDefined()
  await ui.unmount()
})

test('FB-5 A1 a line another conversation sent, or this one before a restart, is drawn sent and not sent again', async ($, on) => {
  const kept: Record<string, unknown> = {}
  kept.list = { sent: { '2026-11-20T15:03:00Z|Q12,B3': { at: '15:10', how: 'sent', words: 'Two weeks' } }, asked: {} }
  const log = await startKept($, on, listed(), kept)
  const ui = await $.ui.mount(PANE('desktop'))
  const d = await drawn(ui)
  expect(d.has('sent at 15:10')).toBe(true)
  expect(await ui.find({ type: 'Button', key: 'ans-Q12-B3-0-1' })).toBeUndefined()
  // sent by another conversation after this panel was drawn: the press sends nothing
  kept.list = { sent: { ...(kept.list as any).sent, '2026-11-20T15:03:00Z|Q20': { at: '15:11', how: 'sent', words: 'Sent' } }, asked: {} }
  await ui.press({ key: 'line-Q20' })
  if (await ui.find({ type: 'Button', key: 'ans-Q20-0-1' })) await ui.press({ key: 'ans-Q20-0-1' })
  expect(log.submits).toHaveLength(0)
  await ui.unmount()
})

test('FB-5 A1 two questions on one line: sent together, once both are answered', async ($, on) => {
  const log = await start($, on, listed())
  const ui = await $.ui.mount(PANE('desktop'))
  await ui.press({ key: 'line-Q14' })
  await ui.press({ key: 'ans-Q14-1-2' })
  expect(log.submits).toHaveLength(0)
  expect((await ui.find({ type: 'Button', key: 'ans-Q14-1-2' }) as any).props.variant).toBe('primary')
  await ui.press({ key: 'ans-Q14-0-1' })
  expect(log.submits).toEqual(['1.2 · Two words for late books: A fine; ViD (Q14)'])
  await ui.unmount()
})

test('FB-5 A1 a message with no choice is drawn whole, and answered as sent', async ($, on) => {
  const log = await start($, on, listed())
  const ui = await $.ui.mount(PANE('desktop'))
  await ui.press({ key: 'line-Q20' })
  expect((await drawn(ui)).all).toContain('Bo, the shelf is ready. Will you take it?')
  await ui.press({ key: 'ans-Q20-0-1' })
  expect(log.submits).toEqual(['1.4 · Tell Bo the shelf is ready: Sent (Q20)'])
  await ui.unmount()
})

test('FB-5 A1 a press the app refused goes into the message box; one it would not take either can be pressed again', async ($, on) => {
  const log = await start($, on, listed(undefined, { drop: 'the session is busy' }))
  const ui = await $.ui.mount(PANE('desktop'))
  await ui.press({ key: 'ans-Q12-B3-0-1' })
  expect(log.submits).toHaveLength(1)
  expect(log.fills.map(t => t.trim())).toEqual(['1.1 · How long a loan lasts: Two weeks (Q12, B3)'])
  expect((await drawn(ui)).has('in your message box')).toBe(true)
  expect(await ui.find({ type: 'Button', key: 'ans-Q12-B3-0-1' })).toBeUndefined()
  // a second one keeps the first in the box
  await ui.press({ key: 'line-Q20' })
  await ui.press({ key: 'ans-Q20-0-1' })
  expect(log.modes).toEqual(['append', 'append'])
  await ui.unmount()
})

test('FB-5 A1 refused by the box too: not sent, said so, and pressed again', async ($, on) => {
  const kept: Record<string, unknown> = {}
  const log = await startKept($, on, listed(undefined, { drop: 'the session is busy', unfilled: true }), kept)
  const ui = await $.ui.mount(PANE('desktop'))
  await ui.press({ key: 'ans-Q12-B3-0-1' })
  expect((await drawn(ui)).has('Not sent: the session is busy')).toBe(true)
  expect(JSON.stringify(kept)).not.toContain('Q12,B3')
  expect(await ui.find({ type: 'Button', key: 'ans-Q12-B3-0-1' })).toBeDefined()
  await ui.press({ key: 'ans-Q12-B3-0-1' })
  expect(log.submits).toHaveLength(2)
  await ui.unmount()
})

test('FB-5 A1 Put it off, Explain it, and the numbers and links, shown at a press', async ($, on) => {
  const log = await start($, on, listed())
  const ui = await $.ui.mount(PANE('desktop'))
  expect((await drawn(ui)).has('Ticket 31')).toBe(false)
  await ui.press({ key: 'details-Q12-B3' })
  expect((await drawn(ui)).has('Ticket 31')).toBe(true)
  expect((await ui.findAll({ type: 'Link' })).some((l: any) => l.props.href === 'https://example.com/31')).toBe(true)
  // a question is asked once, and the line still takes its answer
  await ui.press({ key: 'explain-Q12-B3' })
  expect(log.submits).toEqual(['1.1 · How long a loan lasts: Explain it (Q12, B3)'])
  expect((await drawn(ui)).has('asked in the chat')).toBe(true)
  expect(await ui.find({ type: 'Button', key: 'explain-Q12-B3' })).toBeUndefined()
  await ui.press({ key: 'off-Q12-B3' })
  expect(log.submits[1]).toBe('1.1 · How long a loan lasts: Put it off (Q12, B3)')
  expect(await ui.find({ type: 'Button', key: 'off-Q12-B3' })).toBeUndefined()
  // a line with no numbers has no button for them
  expect(await ui.find({ type: 'Button', key: 'details-Q14' })).toBeUndefined()
  await ui.unmount()
})

test('FB-5 A1 nothing for the owner: said only with no item unsorted; the last sort kept, with not sorted yet', async ($, on) => {
  const log = await start($, on, listed(l => { l.todo = [] }))
  const ui = await $.ui.mount(PANE('desktop'))
  expect((await drawn(ui)).has('Nothing is yours now')).toBe(true)
  log.files[`${ROOT}/.vid/face/list.json`] = LIST(l => { l.todo = []; l.unsorted = 2; l.state = 'stale' })
  await reread($)
  let d = await drawn(ui)
  expect(d.has('Nothing is yours now')).toBe(false)
  expect(d.has('2 not sorted yet')).toBe(true)
  log.files[`${ROOT}/.vid/face/list.json`] = LIST(l => { l.unsorted = 1; l.state = 'stale' })
  await reread($)
  d = await drawn(ui)
  expect(d.all).toContain('How long a loan lasts')
  expect(d.has('1 not sorted yet')).toBe(true)
  // never sorted: the plan and the teams whole
  log.files[`${ROOT}/.vid/face/list.json`] = LIST(l => { l.state = 'none'; l.sortedAt = ''; l.unsorted = 4; l.todo = []; l.waiting = []; l.changed = []; l.rest = { ...l.rest, vid: [], later: [], team: [], suggested: [], leftOut: [] } })
  await reread($)
  d = await drawn(ui)
  expect(d.has('Nothing is yours now')).toBe(false)
  expect(d.has('4 not sorted yet')).toBe(true)
  expect(d.all).toContain('Loans')
  expect(await ui.find({ type: 'Button', key: 'holds' })).toBeDefined()
  await ui.unmount()
})

test('FB-5 A1 the rest ends with everything ViD holds and the counts, closed until pressed', async ($, on) => {
  await start($, on, listed())
  const ui = await $.ui.mount(PANE('desktop'))
  let d = await drawn(ui)
  expect(d.has('the trigger step-slow')).toBe(false)
  expect(d.has('tests in steps not sent')).toBe(false)
  expect(await ui.find({ type: 'Button', key: 'holds' })).toBeDefined()
  await ui.press({ key: 'holds' })
  d = await drawn(ui)
  for (const t of ['Q12', 'the question loan-days', 'Q30', 'the trigger step-slow', 'The plan', '7 tests in steps not sent']) expect(d.has(t)).toBe(true)
  await ui.unmount()
})

test('FB-5 A1 what a wait holds is closed until pressed', async ($, on) => {
  await start($, on, listed())
  const ui = await $.ui.mount(PANE('desktop'))
  expect((await drawn(ui)).has('Asked on ticket 40.')).toBe(false)
  await ui.press({ key: 'waiting-details' })
  expect((await drawn(ui)).has('Asked on ticket 40.')).toBe(true)
  await ui.unmount()
})

test('FB-5 A1 the plan: a box a step, filled by its pieces, what is stuck, and what holds the rest up', async ($, on) => {
  await start($, on, listed())
  const ui = await $.ui.mount(PANE('desktop', 120))
  const { all, has } = await drawn(ui)
  const boxes = (await ui.findAll({ type: 'Svg' })).map((x: any) => x.props.alt)
  for (const t of ['Catalog: accepted', 'Loans: being built, 40% of its pieces done', 'Members: sent, nobody has it', 'Fines: taken', 'Notices: not sent yet']) expect(boxes.filter((b: string) => b === t)).toHaveLength(1)
  for (const t of ['1 accepted', '1 being built, filled by the pieces done', '1 taken, no pieces yet', '1 sent to the team, nobody has it', '1 not sent yet', '1 of 2 steps accepted', '0 of 3 steps accepted', '1 being built: Ann.', 'Ann first.', 'What holds the rest up: 2 steps', '4 steps are not accepted. These 2 wait on nothing; 1 of the other 2 builds on them, directly or through other steps.', 'Ann; 2 of 5 pieces done', 'Nobody has it, 9 days.', '1 builds on it', '2 build on it']) expect(has(t)).toBe(true)
  expect((await ui.find({ type: 'Text', text: 'Stuck: 1 nobody has.' }) as any).props.color).toBe('warning')
  expect(all.indexOf('What holds the rest up: 2 steps')).toBeLessThan(all.lastIndexOf('Team North'))
  await ui.unmount()
})

test('FB-5 A1 the teams: every card open, tracks side by side from 90 columns, one under the other below', async ($, on) => {
  await start($, on, listed())
  for (const [cols, dir] of [[89, 'column'], [90, 'row'], [44, 'column']] as const) {
    const ui = await $.ui.mount(PANE('desktop', cols))
    const row: any = await ui.find({ type: 'Box', key: 'tracks-1-0-0' })
    expect(row?.props.flexDirection).toBe(dir)
    const { all, has } = await drawn(ui)
    for (const id of ['S01', 'S02', 'S03', 'S04', 'S05']) expect(await ui.findAll({ type: 'Box', key: `card-${id}` })).toHaveLength(1)
    for (const t of ['Release 0', 'First shelf', 'North, track 2', 'Being built', 'Nobody has it', 'Not sent yet', 'Taken', 'Accepted', '2 of 5 pieces done', 'Ann', '1 ready, 1 draft', '17 Nov, 3 days ago', '1 later step', 'Loans; Members', 'nothing that is not accepted', 'One test was reworded; the team is told later.']) expect(has(t)).toBe(true)
    expect(all.filter(t => t === '3 of 3 pieces done')).toHaveLength(1)
    // the tests' ids are folded
    expect(has('LIB-002')).toBe(false)
    await ui.press({ key: 'tests-S02' })
    expect((await drawn(ui)).has('LIB-002 LIB-003')).toBe(true)
    await ui.press({ key: 'tests-S02' })
    const links = (await ui.findAll({ type: 'Link' })).map((l: any) => `${l.props.label} ${l.props.href}`)
    for (const l of ['#12 S02 https://example.com/12', '#51 https://example.com/51', '#52 https://example.com/52']) expect(links).toContain(l)
    // the pull requests in one row that wraps, after how many there are
    expect(all).toContain('Pull requests: 1 ready, 1 draft:')
    const pulls: any = await ui.find({ type: 'Box', key: 'pulls-S02' })
    expect([pulls?.props.flexDirection, pulls?.props.flexWrap]).toEqual(['row', 'wrap'])
    expect(pulls.children.map((x: any) => x.type)).toEqual(['Text', 'Link', 'Link'])
    await ui.unmount()
  }
})

test('FB-5 A1 with no plan to draw (GitHub auto) the sections end at The rest', async ($, on) => {
  await start($, on, listed(l => { l.plan = { releases: [], hold: { open: 0, others: 0, built: 0, rows: [] } }; l.teams = [] }))
  const ui = await $.ui.mount(PANE('desktop'))
  expect(await ui.find({ type: 'Box', key: 'sec-4' })).toBeDefined()
  expect(await ui.find({ type: 'Box', key: 'sec-5' })).toBeUndefined()
  expect(await ui.find({ type: 'Button', key: 'go-5' })).toBeUndefined()
  await ui.unmount()
})

test('FB-5 A1 the list is the panel with nothing in the backlog too', async ($, on) => {
  await start($, on, { standing: edited(WORKING_STANDING, s => { s.backlog = { items: [], done: [], doneCount: 0 } }), run: STOPPED, list: LIST() })
  const ui = await $.ui.mount(PANE('desktop'))
  expect((await drawn(ui)).all).toContain('How long a loan lasts')
  await ui.unmount()
})

test('FB-5 A1 a call’s parts stand above the list, and its stop', async ($, on) => {
  await start($, on, listed(undefined, { standing: withBacklog(WORKING_STANDING, s => { allDone(s); s.wait = PARTS }), run: RUNNING }))
  const ui = await $.ui.mount(PANE('desktop'))
  const { all } = await drawn(ui)
  expect(all.indexOf('● Working out what changed')).toBeGreaterThan(-1)
  expect(all.indexOf('● Working out what changed')).toBeLessThan(all.lastIndexOf('My to do'))
  await ui.unmount()
})

test('FB-5 A1 a list it cannot read, or of another form, is said in one line; none written yet, the counts', async ($, on) => {
  const log = await start($, on, listed(undefined, { list: '{"format":1,' }))
  const ui = await $.ui.mount(PANE('desktop'))
  expect((await drawn(ui)).has('could not be read')).toBe(true)
  log.files[`${ROOT}/.vid/face/list.json`] = LIST(l => { l.format = 2 })
  await reread($)
  expect((await drawn(ui)).has('written by a newer ViD')).toBe(true)
  delete log.files[`${ROOT}/.vid/face/list.json`]
  await reread($)
  const d = await drawn(ui)
  expect(d.has('2 to do · 1 in progress · 1 waiting · 1 set aside')).toBe(true)
  expect(d.has('not written yet')).toBe(true)
  await ui.unmount()
})

test('FB-5 A1 a field left out is drawn as none, and a long plan is drawn whole', async ($, on) => {
  const log = await start($, on, listed(undefined, { list: '{"format":1,"state":"sorted","todo":[{"n":"1.1","ids":["Q1"],"title":"A line"}],"plan":{"releases":[{"n":0,"steps":[{"id":"S01"}]}]},"teams":[{"name":"North","releases":[{"tracks":[{"cards":[{"id":"S01"}]}]}]}]}' }))
  const ui = await $.ui.mount(PANE('desktop', 120))
  let d = await drawn(ui)
  expect(d.all).toContain('A line')
  expect(d.all.some(t => /undefined|NaN/.test(t))).toBe(false)
  const ids = Array.from({ length: 40 }, (_, i) => `LIB-${i}`)
  log.files[`${ROOT}/.vid/face/list.json`] = LIST(l => {
    l.teams[0].releases = [{ n: 0, name: 'First shelf', words: '', tracks: [1, 2, 3].map(t => ({ name: `track ${t}`, cards: Array.from({ length: 40 }, (_, i) => ({ ...l.teams[1].releases[0].tracks[0].cards[0], id: `S${t}-${i}`, name: `Step ${t}-${i}`, tests: 40, testIds: ids })) })) }]
  })
  await reread($)
  d = await drawn(ui)
  expect(new Set(d.all.join('\n').match(/Step \d-\d+/g))).toHaveProperty('size', 120)
  await ui.unmount()
})

// What the desktop app draws of a panel at most: an element and a text are a piece each, 2,000 in all, 32 deep. Past it the app says
// "nothing to show yet" and no more; the kit's own engine draws ten times that.
const APP_DRAWS = { pieces: 2000, deep: 32, chars: 262144, text: 100000 }
const measure = (x: any, deep = 1): { pieces: number; deep: number; chars: number; text: number } => {
  if (typeof x === 'string') return { pieces: 1, deep, chars: x.length, text: x.length }
  const kids: any[] = x?.children ?? []
  const own = Object.entries({ ...(x?.props ?? {}), ...(x?.hover ?? {}) }).reduce((n, [k, v]) => n + k.length + (typeof v === 'string' ? v.length : 0), 0)
  return kids.map(k => measure(k, deep + 1)).reduce((a, b) => ({ pieces: a.pieces + b.pieces, deep: Math.max(a.deep, b.deep), chars: a.chars + b.chars, text: a.text + b.text }), { pieces: 1, deep, chars: own, text: 0 })
}
const inBounds = (x: any) => {
  const m = measure(x)
  return m.pieces < APP_DRAWS.pieces && m.deep <= APP_DRAWS.deep && m.chars < APP_DRAWS.chars && m.text < APP_DRAWS.text
}
const ofPlan = (l: any, nth: number, per: number) => {
  const card = l.teams[1].releases[0].tracks[0].cards[0]
  const ids = Array.from({ length: 40 }, (_, i) => `LIB-${i}`)
  const states = ['accepted', 'building', 'taken', 'nobody', 'unsent']
  const all = Array.from({ length: nth * per }, (_, i) => ({ ...card, id: `S${i}`, name: `Step ${i} done`, state: states[i % 5], flag: i % 4 ? '' : 'A', ticket: i + 1, url: `https://example.com/${i}`, who: 'Ann', pieces: 5, done: 2, ready: 1, drafts: 1, pulls: [{ n: 51, url: 'https://example.com/51' }], sent: '2026-11-17T09:00:00Z', buildsOn: ['Loans'], holdsUp: 2, tests: 40, testIds: ids, notes: ['One test was reworded.'] }))
  l.plan.releases = [{ ...l.plan.releases[0], steps: all.map(c => ({ id: c.id, name: c.name, state: c.state, fill: 40, flag: c.flag })) }]
  l.teams = [{ ...l.teams[0], releases: [{ n: 0, name: 'First shelf', words: '', tracks: Array.from({ length: nth }, (_, k) => ({ name: `track ${k}`, cards: all.slice(k * per, (k + 1) * per) })) }] }]
  l.rest.holds = Array.from({ length: 70 }, (_, i) => ({ id: `B${i}`, words: `What ViD holds ${i}`, where: 'in The rest' }))
}

test('FB-5 A1 the panel never holds more than the app draws, however long the plan', async ($, on) => {
  const log = await start($, on, listed())
  for (const [nth, per, whole] of [[3, 15, true], [3, 40, false], [3, 130, false]] as const) {
    log.files[`${ROOT}/.vid/face/list.json`] = LIST(l => ofPlan(l, nth, per))
    await reread($)
    const links = await (async () => {
      const ui = await $.ui.mount(PANE('desktop', 120))
      const keys = (await ui.findAll({ type: 'Button' })).map((b: any) => b.props.key as string)
      await ui.unmount()
      return keys
    })()
    const go = links.filter(k => k.startsWith('go-')).map(k => k.slice(3))
    expect(go.length).toBeGreaterThan(4)
    for (const n of go) expect(links.filter(k => k === `top-${n}`)).toHaveLength(1)
    // everything ViD holds shut, then shown
    for (const held of [false, true]) {
      if (held) {
        const ui = await $.ui.mount(PANE('desktop', 120))
        await ui.press({ key: 'holds' })
        await ui.unmount()
      }
      for (const cols of [120, 56]) {
        expect([nth * per, held, cols, inBounds(await ($ as any).ui.render(PANE('desktop', cols) as any))]).toEqual([nth * per, held, cols, true])
      }
    }
    const ui = await $.ui.mount(PANE('desktop', 120))
    const { all } = await drawn(ui)
    // every step named in its team, whole or in a line; with room, every card whole
    const said = all.join('\n')
    for (let i = 0; i < nth * per; i++) expect(said.includes(`Step ${i} done`)).toBe(true)
    if (whole) for (let i = 0; i < nth * per; i++) expect(await ui.findAll({ type: 'Box', key: `card-S${i}` })).toHaveLength(1)
    // what is closed is said on the panel, never dropped in silence
    expect(said.includes('closed to fit')).toBe(!whole)
    expect(all).toContain('How long a loan lasts')
    await ui.press({ key: 'holds' })
    await ui.unmount()
  }
  // past even that: My to do is drawn, and the steps are said to be too many
  log.files[`${ROOT}/.vid/face/list.json`] = LIST(l => ofPlan(l, 3, 700))
  await reread($)
  expect(inBounds(await ($ as any).ui.render(PANE('desktop', 56) as any))).toBe(true)
  const { all, has } = await drawn(await $.ui.mount(PANE('desktop', 56)))
  expect(all).toContain('How long a loan lasts')
  expect(has('too many to draw here')).toBe(true)
})

test('FB-7 B6 both lines drawn on a list at real size, within what the app draws', async ($, on) => {
  const log = await start($, on, listed())
  log.files[`${ROOT}/.vid/RUN-STATE.md`] = STATE('active')
  for (const per of [15, 40, 130]) {
    log.files[`${ROOT}/.vid/face/list.json`] = LIST(l => ofPlan(l, 3, per))
    for (const [run, words] of [[STOPPED, /^ViD has stopped and its run is not finished/], [RUN('running', 60, 40), /^Still on its last step, since /]] as const) {
      log.files[`${ROOT}/.vid/face/run.sess-A`] = run
      await reread($)
      for (const cols of [120, 56]) {
        const x = await ($ as any).ui.render(PANE('desktop', cols) as any)
        const m = measure(x)
        console.log(`FB-7 B6: ${3 * per} steps, ${cols} columns, ${words.source.slice(1, 9)}: ${m.pieces} pieces, ${m.deep} deep, ${m.chars} characters`)
        expect(inBounds(x)).toBe(true)
      }
      const ui = await $.ui.mount(PANE('desktop', 120))
      const { all } = await drawn(ui)
      expect(all.some(t => words.test(t))).toBe(true)
      expect(all).toContain('How long a loan lasts')
      await ui.unmount()
    }
  }
})

test('FB-5 A1 a sitting too long to draw whole is drawn in parts, every item reached, its marks kept; past that it says so, and is never blank', async ($, on) => {
  const log = await start($, on, { standing: PAUSE1_STANDING, sitting: PAUSE1_47 })
  expect(inBounds(await ($ as any).ui.render(PANE('desktop', 56) as any))).toBe(true)
  const long = (n: number, sections = 1) => edited(PAUSE1_47, s => {
    s.sections = s.sections.filter((x: any) => x.kind === 'list' && x.items.length >= 4).slice(0, 1).flatMap((x: any) => Array.from({ length: sections }, (_, k) => ({ ...x, id: `${x.id}${k || ''}`, items: Array.from({ length: n }, (_, i) => ({ ...x.items[0], id: `X${i}`, text: `Rule ${i} holds`, look: '' })) })))
  })
  const ruled = (all: string[]) => all.filter(t => /^Rule \d+ holds$/.test(t))
  log.files[`${ROOT}/.vid/face/sitting.json`] = long(47)
  await reread($)
  const ui: any = await $.ui.mount(PANE('desktop', 56))
  expect(ruled((await drawn(ui)).all)).toHaveLength(47)
  expect(await ui.find({ type: 'Button', key: 'contract-later-top' })).toBeUndefined()
  log.files[`${ROOT}/.vid/face/sitting.json`] = long(200)
  await reread($)
  const seen = new Set<string>()
  for (let i = 0; i < 5; i++) {
    const { all, has } = await drawn(ui)
    expect(inBounds(await ($ as any).ui.render(PANE('desktop', 56) as any))).toBe(true)
    expect(has(`${i * 40 + 1} to ${i * 40 + 40} of 200`)).toBe(true)
    for (const t of ruled(all)) seen.add(t)
    if (i < 4) await ui.press({ key: 'contract-later-top' })
  }
  expect(seen.size).toBe(200)
  expect(await ui.find({ type: 'Button', key: 'contract-later-top' })).toBeUndefined()
  // a mark of one part stands on the others
  await ui.press({ key: 'contract/X199-out' })
  await ui.press({ key: 'contract-earlier-foot' })
  expect((await drawn(ui)).has("Doesn't need it 1")).toBe(true)
  expect((await drawn(ui)).has('Send is for all of them')).toBe(true)
  // a part of another size skips no item: the first 40 so long that 20 are drawn, the rest 40 at a time
  log.files[`${ROOT}/.vid/face/sitting.json`] = edited(long(170), s => { s.sections[0].items.forEach((x: any, i: number) => { x.detail = i < 40 ? ['y'.repeat(7000)] : [] }) })
  await reread($)
  for (let i = 0; i < 12; i++) if (await ui.find({ type: 'Button', key: 'contract-earlier-top' })) await ui.press({ key: 'contract-earlier-top' })
  const got = new Set<string>()
  for (let i = 0; i < 12; i++) {
    for (const t of ruled((await drawn(ui)).all)) got.add(t)
    if (!(await ui.find({ type: 'Button', key: 'contract-later-top' }))) break
    await ui.press({ key: 'contract-later-top' })
  }
  expect(got.size).toBe(170)
  // many short sections are drawn in parts too
  log.files[`${ROOT}/.vid/face/sitting.json`] = long(9, 12)
  await reread($)
  expect(inBounds(await ($ as any).ui.render(PANE('desktop', 56) as any))).toBe(true)
  expect((await drawn(ui)).all).not.toContain('This panel is too long for the app to draw')
  // past even that: said, with a way back, the marks kept
  log.files[`${ROOT}/.vid/face/sitting.json`] = long(200, 80)
  await reread($)
  expect((await drawn(ui)).all).toContain('This panel is too long for the app to draw')
  log.files[`${ROOT}/.vid/face/sitting.json`] = long(47)
  await reread($)
  expect((await drawn(ui)).has('Send is for all of them')).toBe(false)
  await ui.unmount()
})

test('FB-5 A1 what one press unfolds past the bound can be folded again: the marks kept', async ($, on) => {
  const log = await start($, on, listed(l => { ofPlan(l, 3, 15); l.rest.holds = Array.from({ length: 420 }, (_, i) => ({ id: `B${i}`, words: `What ViD holds ${i}`, where: 'in The rest' })) }))
  const ui: any = await $.ui.mount(PANE('desktop', 110))
  expect((await drawn(ui)).all).toContain('How long a loan lasts')
  await ui.press({ key: 'holds' })
  expect((await drawn(ui)).all).toContain('This panel is too long for the app to draw')
  await ui.press({ key: 'fold' })
  expect((await drawn(ui)).all).toContain('How long a loan lasts')
  await ui.unmount()
  void log
})

test('FB-5 A1 a press that makes a long list too long to draw whole leaves its item on show', async ($, on) => {
  const of = (n: number) => edited(PAUSE1_47, s => {
    const sec = s.sections.find((x: any) => x.kind === 'decided' && x.acts.some((a: any) => a.words))
    const item = s.sections.find((x: any) => x.items.length).items[0]
    s.sections = [{ ...sec, empty: '', items: Array.from({ length: n }, (_, i) => ({ ...item, recommend: '', id: `X${i}`, text: `Rule ${i} holds`, detail: [], look: '' })) }]
  })
  const sec = JSON.parse(of(1)).sections[0]
  const act = sec.acts.find((a: any) => a.words).id
  const log = await start($, on, { standing: PAUSE1_STANDING, sitting: of(60) })
  const ui: any = await $.ui.mount(PANE('desktop', 110))
  let n = 60
  while (!(await ui.find({ type: 'Button', key: `${sec.id}-later-top` }))) {
    log.files[`${ROOT}/.vid/face/sitting.json`] = of(++n)
    await reread($)
  }
  log.files[`${ROOT}/.vid/face/sitting.json`] = of(--n)
  await reread($)
  expect(await ui.find({ type: 'Button', key: `${sec.id}-later-top` })).toBeUndefined()
  for (let i = n - 1; i > n - 30; i--) {
    await ui.press({ key: `${sec.id}/X${i}-${act}` })
    expect(await ui.find({ type: 'Input', key: `${sec.id}/X${i}-words` })).toBeDefined()
    if (await ui.find({ type: 'Button', key: `${sec.id}-earlier-top` })) break
  }
  expect(await ui.find({ type: 'Button', key: `${sec.id}-earlier-top` })).toBeDefined()
  await ui.unmount()
})

test('FB-5 A1 a long draft is drawn in its first items, and says how many more; a plan with no team says its steps are left out', async ($, on) => {
  const log = await start($, on, { standing: DRAFT_STANDING, sitting: edited(DRAFT, s => {
    const sec = s.sections.find((x: any) => x.items.length)
    s.sections = [{ ...sec, items: Array.from({ length: 500 }, (_, i) => ({ ...sec.items[0], id: `D${i}`, text: `Draft ${i}`, detail: ['one', 'two'] })) }]
  }), run: RUNNING })
  const ui: any = await $.ui.mount(PANE('desktop', 110))
  const { has } = await drawn(ui)
  expect(has('Still changing')).toBe(true)
  expect(has('and 460 more, to see when ViD has finished')).toBe(true)
  await ui.unmount()
  void log
})

test('FB-5 A1 a plan given up says so in The plan, with no team too; long names that hover are counted', async ($, on) => {
  const log = await start($, on, listed(l => { ofPlan(l, 1, 1000); l.teams = [] }))
  const ui: any = await $.ui.mount(PANE('desktop', 56))
  expect((await drawn(ui)).has('Its steps are too many to draw here')).toBe(true)
  expect(inBounds(await ($ as any).ui.render(PANE('desktop', 56) as any))).toBe(true)
  log.files[`${ROOT}/.vid/face/list.json`] = LIST(l => { ofPlan(l, 1, 3); l.teams = []; l.plan.releases[0].steps.forEach((x: any, i: number) => { x.id = 'X'.repeat(32000) + i }) })
  await reread($)
  expect(inBounds(await ($ as any).ui.render(PANE('desktop', 56) as any))).toBe(true)
  await ui.unmount()
})

test('FB-5 A1 a section that is no team is named as it stands, and steps in no release under no release', async ($, on) => {
  await start($, on, listed())
  const ui = await $.ui.mount(PANE('desktop', 110))
  const { all } = await drawn(ui)
  expect(all).toContain('Tickets of no step in the plan')
  expect(all).not.toContain('Team Tickets of no step in the plan')
  expect(all).toContain('Signs')
  expect(all.some((x: string) => x.startsWith('Release -1'))).toBe(false)
  await ui.unmount()
})

test('FB-5 A1 a link of the top row scrolls to its section; refused, the panel stays as it is', async ($, on) => {
  const asked: any[] = []
  const engine = (answer: () => unknown): any => ({ ui: { scroll: async (a: any) => (asked.push(a), answer()) } })
  await goTo(engine(() => ({})), 'vid', 5)
  await goTo(engine(() => ({ deny: 'another move came first' })), 'vid', 6)
  await goTo(engine(() => { throw new Error('no surface') }), 'vid', 7)
  await goTo(engine(() => ({})), 'vid', 0)
  expect(asked).toEqual([...[5, 6, 7].map(n => ({ to: { key: `top-${n}` }, in: 'vid', block: 'start' })), { to: 'start', in: 'vid' }])
  // in the panel: the kit refuses a module's own scroll, and the press breaks nothing
  await start($, on, listed())
  const ui = await $.ui.mount(PANE('desktop'))
  const before = (await drawn(ui)).all
  await ui.press({ key: 'go-5' })
  expect((await drawn(ui)).all).toEqual(before)
  // the app knows where a drawing's buttons stand and of no box: what a link moves to is a button, at every size, and pressed too it breaks nothing
  await ui.press({ key: 'top-5' })
  expect((await drawn(ui)).all).toEqual(before)
  await ui.unmount()
})

test('FB-5 A1 with a list and an empty backlog it opens by itself, once, never with the keys', async ($, on) => {
  // PD §11: in GitHub manual, by the setup's newest github-mode answer
  const log = await start($, on, { standing: edited(WORKING_STANDING, s => { s.backlog = { items: [], done: [], doneCount: 0 } }), run: STOPPED, list: LIST(), setup: SETUP('auto', 'manual') })
  expect(log.opens).toHaveLength(1)
  expect(log.opens[0].focus).toBeUndefined()
  await $.turn.complete({ answer: 'done', stop: 'stop' } as any).catch(() => undefined)
  expect(log.opens).toHaveLength(1)
})

// PD §11: GitHub auto does not open GitHub manual's panel by itself
test('AUTO-PANEL in GitHub auto it does not open by itself for a run; the command opens it', async ($, on) => {
  const log = await start($, on, { standing: withBacklog(WORKING_STANDING), run: STOPPED, list: LIST(), setup: SETUP('manual', 'auto') })
  expect(log.opens).toHaveLength(0)
  await $.tool.call({ tool: 'Bash', input: {} } as any).catch(() => undefined)
  await $.turn.complete({ answer: 'done', stop: 'stop' } as any).catch(() => undefined)
  expect(log.opens).toHaveLength(0)
  const r = await $.command.run({ command: 'vid-panel', args: '' })
  expect(JSON.stringify(r)).toContain('panel opened')
  expect(log.opens).toHaveLength(1)
  expect(log.opens[0].title).toBe('ViD')
  // the owner's list is made in GitHub auto as before, so the panel the command opens draws it
  const ui = await $.ui.mount(PANE('desktop'))
  expect(await texts(ui)).toContain('1 My to do')
  await ui.unmount()
})

test('AUTO-PANEL with no github-mode answer it does not open by itself for a run', async ($, on) => {
  const log = await start($, on, { standing: withBacklog(WORKING_STANDING), run: STOPPED, list: LIST(), setup: SETUP() })
  expect(log.opens).toHaveLength(0)
  await $.turn.complete({ answer: 'done', stop: 'stop' } as any).catch(() => undefined)
  expect(log.opens).toHaveLength(0)
})

test('AUTO-PANEL with no setup written it does not open by itself for a run', async ($, on) => {
  const log = await start($, on, { standing: withBacklog(WORKING_STANDING), run: STOPPED, list: LIST() })
  expect(log.opens).toHaveLength(0)
})

test('AUTO-PANEL a sitting that waits in GitHub auto opens it by itself as before', async ($, on) => {
  const log = await start($, on, { standing: withBacklog(INTERVIEW_STANDING), sitting: INTERVIEW, run: RUNNING, setup: SETUP('auto') })
  expect(log.opens).toHaveLength(1)
  expect(log.opens[0].title).toBe('Your questions are ready')
  expect(log.opens[0].focus).toBeUndefined()
})

test('FB-5 A1 the pages to read stand once, at the foot of the list', async ($, on) => {
  await start($, on, listed(undefined, { standing: withPages(withBacklog(WORKING_STANDING, allDone)) }))
  const ui = await $.ui.mount(PANE('desktop'))
  const { all } = await drawn(ui)
  expect(all.filter(t => t === 'To read:')).toHaveLength(1)
  expect(all.indexOf('To read:')).toBeGreaterThan(all.findIndex(t => t.startsWith('Drawn from')))
  expect(all.findIndex(t => t.startsWith('Drawn from'))).toBeGreaterThan(all.lastIndexOf('Team East'))
  expect(all.findIndex(t => t.startsWith('The technical foundation: '))).toBeGreaterThan(all.indexOf('To read:'))
  expect((await ui.findAll({ type: 'Link' })).filter((l: any) => l.props.label === 'The PRD')).toHaveLength(1)
  await ui.unmount()
})

test('FB-5 A1 a second answer in the message box starts on a new line; the first does not', async ($, on) => {
  const log = await start($, on, listed(undefined, { drop: 'the session is busy' }))
  const ui = await $.ui.mount(PANE('desktop'))
  await ui.press({ key: 'ans-Q12-B3-0-1' })
  await ui.press({ key: 'line-Q20' })
  await ui.press({ key: 'ans-Q20-0-1' })
  expect(log.fills).toEqual(['1.1 · How long a loan lasts: Two weeks (Q12, B3)', '\n1.4 · Tell Bo the shelf is ready: Sent (Q20)'])
  await ui.unmount()
})

test('FB-5 A1 a read of the same files draws nothing again; a list written again is drawn', async ($, on) => {
  mock.clock(on, { now: Date.parse('2026-11-20T16:00:00Z') })
  let sets = 0
  on('state.set', { plugin: 'vid', key: 'view' } as any, (_: any, e: any, next: any) => {
    sets++
    return next(e)
  })
  const log = await start($, on, listed(undefined, { clock: true }))
  const ui = await $.ui.mount(PANE('desktop'))
  expect(sets).toBeGreaterThan(0)
  sets = 0
  await reread($)
  await reread($)
  expect(sets).toBe(0)
  log.files[`${ROOT}/.vid/face/list.json`] = LIST(l => { l.written = '2026-11-20T16:00:00Z' })
  await reread($)
  expect(sets).toBe(1)
  await ui.unmount()
})

test('FB-5 A1 what was weighed and left out, with no stop before the next', async ($, on) => {
  await start($, on, listed(l => { l.rest.leftOut = ['a new plan, since nothing is accepted.', 'more steps', 'a fine.'] }))
  const ui = await $.ui.mount(PANE('desktop'))
  expect((await drawn(ui)).all).toContain('Weighed and left out: a new plan, since nothing is accepted; more steps; a fine.')
  await ui.unmount()
})

// ---------------------------------------------------------------------------------------------------------------------------
// EW-6: the DevAgent console, in a watch session alone (a folder with no .vid and no PRD.md, holding .vid-watch/console.json).
// The console is the approved design's pictures, with the panel's Buttons, Inputs and Selects where the design has its controls:
// what it says is read from both, the words its Texts and Buttons draw and the words its pictures draw (each picture's alt).
const CONS = (fn: (c: any) => void = () => undefined): string => edited(JSON.stringify(CONSOLE_DATA), fn)
const watching = (fn?: (c: any) => void, w: World = {}): World => ({ vid: false, console: CONS(fn), ...w })
const BAR = 'ViD · DevAgent console · s · ben'
const keysOf = async (ui: any, type: string): Promise<string[]> => (await ui.findAll({ type })).map((b: any) => String(b.props?.key ?? b.key ?? ''))
// every word the console draws, in its order: Text and Button words, and each picture's words, a line each
const walkWords = (x: any, out: string[] = []): string[] => {
  if (x === null || x === undefined || typeof x === 'boolean') return out
  if (typeof x === 'string' || typeof x === 'number') {
    out.push(String(x))
    return out
  }
  if (Array.isArray(x)) {
    x.forEach(y => walkWords(y, out))
    return out
  }
  const p = x.props ?? {}
  if (typeof p.source === 'string' && typeof p.alt === 'string') {
    out.push(...p.alt.split('\n').filter((s: string) => s.trim()))
    return out
  }
  const kids = x.children ?? p.children
  if ((kids === undefined || (Array.isArray(kids) && !kids.length)) && typeof p.label === 'string') out.push(p.label)
  walkWords(kids, out)
  return out
}
const treeOf = async ($: any, cols = 120) => ($ as any).ui.render(PANE('desktop', cols) as any)
const seen = async ($: any, cols = 120) => {
  const all = walkWords(await treeOf($, cols))
  // words a Button draws in two Texts, or a picture in two lines, read as one: one space between words
  const one = (t: string) => t.replace(/\s+/g, ' ').trim()
  const joined = one(all.join(' '))
  return { all, joined, at: (t: string) => all.findIndex(x => x.includes(t)), has: (t: string) => joined.includes(one(t)) }
}
// every picture the console draws, its source and its alt
const picsOf = (x: any, out: { source: string; alt: string }[] = []): { source: string; alt: string }[] => {
  if (!x || typeof x !== 'object') return out
  if (Array.isArray(x)) {
    x.forEach(y => picsOf(y, out))
    return out
  }
  const p = x.props ?? {}
  if (typeof p.source === 'string') out.push({ source: p.source, alt: String(p.alt ?? '') })
  picsOf(x.children ?? p.children, out)
  return out
}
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
  for (const id of MINE.slice(3, 8)) expect(await ui.find({ type: 'Box', key: `dim-${id}` })).toBeDefined()
  for (const id of MINE.slice(0, 3)) expect(await ui.find({ type: 'Box', key: `dim-${id}` })).toBeUndefined()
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

// --- FP-P1 §2 (F-34 panel): the asks of GitHub, drawn from the call's lines; no item, no answer ---------------------------

const ASKS = (l: any) => {
  l.asks = [{ what: 'Ticket #31 asks ViD to decide whether its work is done, at commit abc123def456.', command: '/vid:vid-accept-step 31 abc123def456' }]
  l.pieceAsks = ['Pull request #44 asks for a decision at fedcba987654: its step is S02, ticket #31']
}

test('FP-P1 F-34 the asks: a group at the end of My to do, the command under each; the piece asks at the end of Waiting', async ($, on) => {
  await start($, on, listed(ASKS))
  const ui = await $.ui.mount(PANE('desktop', 120))
  const { all, at } = await drawn(ui)
  const mine = at('Asked of ViD on GitHub'), piece = at("Asked on a piece; ViD decides at the step's ticket")
  expect(mine).toBeGreaterThan(at('How long a loan lasts'))
  expect(mine).toBeLessThan(all.lastIndexOf('Waiting'))
  expect(at('Ticket #31 asks ViD to decide whether its work is done, at commit abc123def456.')).toBeGreaterThan(mine)
  expect(at('/vid:vid-accept-step 31 abc123def456')).toBeGreaterThan(mine)
  expect(piece).toBeGreaterThan(at('Say which books go first.'))
  expect(piece).toBeLessThan(all.lastIndexOf('Changed'))
  expect(at('Pull request #44 asks for a decision at fedcba987654: its step is S02, ticket #31')).toBeGreaterThan(piece)
  // the count of My to do counts the sort's items alone
  expect(all).toContain('3, only you can do, in order')
  await ui.unmount()
})

test('FP-P1 F-34 My to do is not empty while an ask stands, nor Waiting while a piece asks', async ($, on) => {
  const log = await start($, on, listed(l => { ASKS(l); l.todo = []; l.waiting = [] }))
  const ui = await $.ui.mount(PANE('desktop'))
  let d = await drawn(ui)
  expect(d.has('Nothing is yours now')).toBe(false)
  expect(d.has('You wait on nobody.')).toBe(false)
  expect(d.has('Ticket #31 asks ViD')).toBe(true)
  expect(d.has('Pull request #44 asks')).toBe(true)
  log.files[`${ROOT}/.vid/face/list.json`] = LIST(l => { l.todo = []; l.waiting = []; l.asks = []; l.pieceAsks = [] })
  await reread($)
  d = await drawn(ui)
  expect(d.has('Nothing is yours now')).toBe(true)
  expect(d.has('You wait on nobody.')).toBe(true)
  expect(d.has('Asked of ViD on GitHub')).toBe(false)
  expect(d.has('Asked on a piece')).toBe(false)
  await ui.unmount()
})

test('FP-P1 F-34 a list written before the asks (no such keys) reads as none and is drawn as it was', async ($, on) => {
  const old = LIST(l => { delete l.asks; delete l.pieceAsks })
  const p = parseList(old)
  expect(p.problem).toBe('')
  expect([p.value?.asks, p.value?.pieceAsks]).toEqual([[], []])
  await start($, on, listed(undefined, { list: old }))
  const ui = await $.ui.mount(PANE('desktop'))
  const d = await drawn(ui)
  expect(d.all).toContain('How long a loan lasts')
  expect(d.has('Asked of ViD on GitHub')).toBe(false)
  expect(d.all.some(t => /undefined|NaN/.test(t))).toBe(false)
  await ui.unmount()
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
      format: 1, kind: 'vid', written: '2026-12-03T06:10:00Z', title: 'Lending desk',
      mode: 'auto', name: '', login: '', lanes: [], keeps: '', project: 'Lending desk', stage: '', about: '', projectRight: true,
      notes: { saved: '', behind: false, why: '' }, counts: { held: 0, open: 0, merged: 0, mergedOf: 0, agents: 0, runs: 0, testMinutes: 0, questions: 0, answered: 0, lost: 0, newForYou: 0 },
      now: [], next: [], tickets: [], agents: [], runs: [], log: [], logMore: 0, questions: [], questionsMore: 0, standIns: [], hours: 0, form: null, cards: VCARDS,
      board: JSON.parse(JSON.stringify(CONSOLE_DATA.board)), boardWhy: '',
      findings: { md: VFIND, path: '/project/.vid/decide/queue.html' },
      replans: [
        { at: '2026-12-02T10:00:00Z', what: 'split', why: 'the inbox step split in two' },
        { at: '2026-12-01T10:00:00Z', what: 'rows', why: 'two rows moved to stage 3' },
      ],
      stages: [
        { n: 2, name: 'Applications', candidate: 2, md: '# Stage 2, closed\n\nThe summary of stage two.\n', path: '/project/.vid/decide/stage/2/2/summary.md' },
        { n: 1, name: 'Signing in', candidate: 1, md: '# Stage 1, closed\n\nThe summary of stage one.\n', path: '/project/.vid/decide/stage/1/1/summary.md' },
      ],
      completion: { md: '# The completion report\n\n## 2. Completion\n\nComplete: every condition holds.\n', outcome: 'met', path: '/project/.vid/decide/completion.md' },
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
    const ui = await $.ui.mount(PANE('desktop', cols))
    await ui.press({ key: 'findings-more' })
    await ui.unmount()
    if (++presses > 100) {
      bad.push('no end after 100 presses')
      break
    }
  }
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
  // back to the start: the first items again, the press gone
  const ui = await $.ui.mount(PANE('desktop', 56))
  await ui.press({ key: 'findings-start' })
  await ui.unmount()
  const tree = await treeOf($, 56)
  expect([walkWords(tree).some(t => /^item-1:/.test(t)), pressable(tree).includes('findings-start'), pressable(tree).includes('findings-more')]).toEqual([true, false, true])
  expect([log.submits, log.fills, log.writes]).toEqual([[], [], []])
})

test('the records view: wide tables, a huge table head and a long heading, each paged to its end, no part past what one draw holds', async ($, on) => {
  const wide = (r: number, k: number) => `${'word '.repeat(118)}cell-${r}-${k}`
  const pages: [string, string[]][] = [
    // four columns of twenty rows, each cell some 600 characters
    [['# F', '', '| A | B | C | D |', '|---|---|---|---|', ...Array.from({ length: 20 }, (_, r) => `| ${Array.from({ length: 4 }, (_, k) => wide(r, k)).join(' | ')} |`), '', 'END-MARK-1', ''].join('\n'), Array.from({ length: 80 }, (_, i) => `cell-${Math.floor(i / 4)}-${i % 4}`)],
    // sixteen columns in one row, each cell under 200 characters
    [['# F', '', `| ${Array.from({ length: 16 }, (_, k) => `H${k}`).join(' | ')} |`, `|${'---|'.repeat(16)}`, `| ${Array.from({ length: 16 }, (_, k) => `${'x'.repeat(180)} col-${k}`).join(' | ')} |`, '', 'END-MARK-1', ''].join('\n'), Array.from({ length: 16 }, (_, k) => `col-${k}`)],
    // one column whose head is longer than a whole draw
    [['# F', '', `| ${'word '.repeat(60000)}end-of-head |`, '|---|', '| the-small-row |', '', 'END-MARK-1', ''].join('\n'), ['end-of-head', 'the-small-row']],
    // twelve columns of forty rows, each cell a word with no space in it
    [['# F', '', `| ${Array.from({ length: 12 }, (_, k) => `H${k}`).join(' | ')} |`, `|${'---|'.repeat(12)}`, ...Array.from({ length: 40 }, (_, r) => `| ${Array.from({ length: 12 }, (_, k) => `checks/cases/face-kit-${r}-${k}.sh`).join(' | ')} |`), '', 'END-MARK-1', ''].join('\n'), ['face-kit-39-11.sh', 'face-kit-0-0.sh']],
    // a heading longer than one picture holds
    [[`# ${'heading '.repeat(1000)}heading-end`, '', 'END-MARK-1', ''].join('\n'), ['heading-end']],
    // a table of a head alone, longer than a whole draw
    [['# F', '', `| ${'word '.repeat(60000)}lone-head-end |`, '|---|', '', 'END-MARK-1', ''].join('\n'), ['lone-head-end']],
  ]
  const log = await start($, on, vidWorld(f => { f.stages = []; f.completion = null }))
  await vpress($, 'tab-records')
  for (const [n, [md, marks]] of pages.entries()) {
    log.files[`${ROOT}/.vid/face/console.json`] = VID_FILE(f => { f.findings = { md, path: '/project/.vid/decide/queue.html' }; f.stages = []; f.completion = null })
    await reread($)
    for (const cols of [56, 120]) {
      const { bad, presses, words } = await pagedToEnd($, cols)
      // a narrow column breaks a word over its lines, and a head is drawn in capitals: read with no white space, without case
      const one = words.replace(/\s+/g, '').toLowerCase()
      expect([n, cols, bad, marks.filter(t => !one.includes(t.toLowerCase())), one.includes('end-mark-1')]).toEqual([n, cols, [], [], true])
      if (!presses) continue
      const ui = await $.ui.mount(PANE('desktop', cols))
      await ui.press({ key: 'findings-start' })
      await ui.unmount()
    }
  }
  expect([log.submits, log.fills, log.writes]).toEqual([[], [], []])
})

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
// each press's handle, which the kit makes anew at every run); the hashes below were taken from main's face module with this same test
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
  'devagent-120': '69361-5686ab6a-944f5d6e',
  'devagent-56': '70846-265bb009-8dffdb80',
  'today-120': '91327-7a00165d-9c73726f',
  'today-56': '73039-71c7c636-94dfedc1',
  'decisions-120': '126457-2f3a2693-7f7d0d5c',
  'decisions-56': '119758-19cffbd0-578e0fbf',
  'project-120': '57991-aa418389-9e51643e',
  'project-56': '58586-3079c13-550b8244',
}
const AS_MAIN_MANUAL: Record<string, string> = {
  'manual-project-120': '56040-59cbc55f-ac7f666c',
  'manual-project-56': '56635-1655b7ed-41b10e0a',
  'card-120': '42740-e8ec3037-33d482d2',
  'card-56': '43687-ce789b1d-dec177d2',
  'finding-120': '108174-dd6a0fd9-eb09efa5',
  'finding-56': '109116-9baf8c9-b09a14fc',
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
      }
      const ui = await $.ui.mount(PANE('desktop', 120))
      const { has } = await drawn(ui)
      expect(has(`All messages (${n})`)).toBe(true)
      if (n === 40 && per === 0) await ui.press({ key: 'messages' })
      await ui.unmount()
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
    for (const name of ['project', 'decisions', 'records', 'devagents', 'messages']) {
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
