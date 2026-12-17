import { mock, test as kit } from 'claude-code/testing'

import { WORKING_STANDING, LIST_DATA } from './samples'

// ViD's face (0.26.10.29): the panel drawn as the desktop app draws it. Each
// hook here stands for the engine: the project's files, the session, the
// prompt. Every test names the requirement it proves.

export const ROOT = '/project'
export type World = { clock?: boolean; standing?: string; sitting?: string; run?: string; list?: string; setup?: string; console?: string; vconsole?: string; prd?: boolean; panes?: { id: string; title: string }[]; session?: string; surfaces?: string[]; version?: string; vid?: boolean; drop?: string; unfilled?: boolean }
export type Log = { vid: boolean; submits: string[]; asUser: boolean[]; fills: string[]; modes: string[]; opens: any[]; writes: { path: string; text: string }[]; files: Record<string, string>; notices: string[] }

export function world(on: any, w: World, log: Log) {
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

export const PANE = (surface: 'desktop' | 'terminal' | 'vscode' | 'mobile', columns = 60) =>
  ({
    plugin: 'vid',
    component: 'Pane',
    requestId: 'vid',
    surface,
    props: { title: 'ViD', isFocused: false, bodyColumns: columns, placement: 'dock', scroll: { offset: 0, bodyRows: 40 }, view: {} },
  }) as const

export const newLog = (): Log => ({ vid: true, submits: [], asUser: [], fills: [], modes: [], opens: [], writes: [], files: {}, notices: [] })

export async function start($: any, on: any, w: World, store: Record<string, unknown> = {}) {
  const log = newLog()
  world(on, w, log)
  mock.store(on, store)
  await $.session.start({ cwd: ROOT, surface: 'desktop', isInteractive: true })
  return log
}

export const texts = async (ui: any): Promise<string[]> => (await ui.findAll({ type: 'Text' })).map((t: any) => t.text ?? '')

// usability (P4, P5): a run file, its times this many minutes ago (-1: no last step)
export const utc = (minsAgo: number): string => new Date(NOW - minsAgo * 60000 - 10000).toISOString().replace(/\.\d+Z$/, 'Z')
export const RUN = (state: string, since: number, last = -1): string => `${state} ${utc(since)} ${last < 0 ? '-' : utc(last)}\n`
// BL2-4: every test under the kit's per-test limit of 60 s (its own, 5 s, a loaded machine passes), given here once; and one
// time a test, NOW, fixed as it starts: the panel's default clock reads it and the run file's times are reckoned from it
export let NOW = 0
export let RUNNING = ''
export let STOPPED = ''
export const test = (name: string, body: (...a: any[]) => unknown) =>
  kit(name, { timeoutMs: 60000 }, (...a: any[]) => {
    NOW = Date.now()
    RUNNING = RUN('running', 5, 2)
    STOPPED = RUN('stopped', 1, 3)
    return body(...a)
  })

// a sitting changed for one test: fn edits the parsed sitting
export const edited = (text: string, fn: (s: any) => void): string => {
  const s = JSON.parse(text)
  fn(s)
  return JSON.stringify(s)
}
export const item = (id: string, state: string, words: string, more: object = {}) => ({ id, state, who: 'you', words, next: '', note: '', since: '2026-11-20T09:00:00Z', ended: '', ...more })
export const BACKLOG = {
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
export const SETUP = (...modes: string[]): string =>
  [...modes.map(m => `setup-answered key=github-mode value="${m}" at=2026-11-20T00:00:00Z\n`), 'setup-answered key=layout value="one" at=2026-11-20T00:00:00Z\n'].join('')
export const withBacklog = (text: string, fn: (s: any) => void = () => undefined): string =>
  edited(text, s => {
    s.backlog = BACKLOG
    fn(s)
  })
export const allDone = (s: any) => {
  s.current = 10
  s.next = ''
  for (const x of s.stops) x.state = 'done'
}
export const LIST = (fn: (l: any) => void = () => undefined): string => edited(JSON.stringify(LIST_DATA), fn)
export const listed = (fn?: (l: any) => void, w: World = {}): World => ({ standing: withBacklog(WORKING_STANDING, allDone), run: STOPPED, list: LIST(fn), ...w })
// a drawn text, and where it stands among the drawn texts
export const drawn = async (ui: any) => {
  const all = await texts(ui)
  return { all, at: (t: string) => all.findIndex(x => x === t), has: (t: string) => all.some(x => x.includes(t)) }
}
// a store the panel keeps across restarts
export const keeping = (on: any, kept: Record<string, unknown>) => {
  on('store.get', (_: any, e: any) => ({ value: kept[e.key] }))
  on('store.set', (_: any, e: any) => {
    kept[e.key] = JSON.parse(JSON.stringify(e.value))
    return { value: undefined }
  })
}
export const startKept = async ($: any, on: any, w: World, kept: Record<string, unknown>) => {
  const log = newLog()
  world(on, w, log)
  keeping(on, kept)
  await $.session.start({ cwd: ROOT, surface: 'desktop', isInteractive: true })
  return log
}
export const reread = ($: any) => $.command.run({ command: 'vid-panel', args: '' })
// What the desktop app draws of a panel at most: an element and a text are a piece each, 2,000 in all, 32 deep. Past it the app says
// "nothing to show yet" and no more; the kit's own engine draws ten times that.
export const APP_DRAWS = { pieces: 2000, deep: 32, chars: 262144, text: 100000 }
export const measure = (x: any, deep = 1): { pieces: number; deep: number; chars: number; text: number } => {
  if (typeof x === 'string') return { pieces: 1, deep, chars: x.length, text: x.length }
  const kids: any[] = x?.children ?? []
  const own = Object.entries({ ...(x?.props ?? {}), ...(x?.hover ?? {}) }).reduce((n, [k, v]) => n + k.length + (typeof v === 'string' ? v.length : 0), 0)
  return kids.map(k => measure(k, deep + 1)).reduce((a, b) => ({ pieces: a.pieces + b.pieces, deep: Math.max(a.deep, b.deep), chars: a.chars + b.chars, text: a.text + b.text }), { pieces: 1, deep, chars: own, text: 0 })
}
export const inBounds = (x: any) => {
  const m = measure(x)
  return m.pieces < APP_DRAWS.pieces && m.deep <= APP_DRAWS.deep && m.chars < APP_DRAWS.chars && m.text < APP_DRAWS.text
}
export const ofPlan = (l: any, nth: number, per: number) => {
  const card = l.teams[1].releases[0].tracks[0].cards[0]
  const ids = Array.from({ length: 40 }, (_, i) => `LIB-${i}`)
  const states = ['accepted', 'building', 'taken', 'nobody', 'unsent']
  const all = Array.from({ length: nth * per }, (_, i) => ({ ...card, id: `S${i}`, name: `Step ${i} done`, state: states[i % 5], flag: i % 4 ? '' : 'A', ticket: i + 1, url: `https://example.com/${i}`, who: 'Ann', pieces: 5, done: 2, ready: 1, drafts: 1, pulls: [{ n: 51, url: 'https://example.com/51' }], sent: '2026-11-17T09:00:00Z', buildsOn: ['Loans'], holdsUp: 2, tests: 40, testIds: ids, notes: ['One test was reworded.'] }))
  l.plan.releases = [{ ...l.plan.releases[0], steps: all.map(c => ({ id: c.id, name: c.name, state: c.state, fill: 40, flag: c.flag })) }]
  l.teams = [{ ...l.teams[0], releases: [{ n: 0, name: 'First shelf', words: '', tracks: Array.from({ length: nth }, (_, k) => ({ name: `track ${k}`, cards: all.slice(k * per, (k + 1) * per) })) }] }]
  l.rest.holds = Array.from({ length: 70 }, (_, i) => ({ id: `B${i}`, words: `What ViD holds ${i}`, where: 'in The rest' }))
}
export const keysOf = async (ui: any, type: string): Promise<string[]> => (await ui.findAll({ type })).map((b: any) => String(b.props?.key ?? b.key ?? ''))
// every word the console draws, in its order: Text and Button words, and each picture's words, a line each
export const walkWords = (x: any, out: string[] = []): string[] => {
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
export const treeOf = async ($: any, cols = 120) => ($ as any).ui.render(PANE('desktop', cols) as any)
export const seen = async ($: any, cols = 120) => {
  const all = walkWords(await treeOf($, cols))
  // words a Button draws in two Texts, or a picture in two lines, read as one: one space between words
  const one = (t: string) => t.replace(/\s+/g, ' ').trim()
  const joined = one(all.join(' '))
  return { all, joined, at: (t: string) => all.findIndex(x => x.includes(t)), has: (t: string) => joined.includes(one(t)) }
}
// every picture the console draws, its source and its alt
export const picsOf = (x: any, out: { source: string; alt: string }[] = []): { source: string; alt: string }[] => {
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
