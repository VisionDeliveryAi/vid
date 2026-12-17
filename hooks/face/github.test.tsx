import { expect, mock, test as kit } from 'claude-code/testing'

import { answerOf, blankLive, countsTo, repoName, tokenOf } from './github'
import { letGo, readConsole } from './kept'
import { CONSOLE_DATA } from './samples'

// LIVE-PANELS §6, §7 and §10: the panel reads GitHub. A faked gh answers as gh 2.100.0 does (its first line, its headers, a blank line, the
// body; "not changed" and every refusal exit 1, not signed in exit 4 with nothing said); the clock is the test's. Each fake's own words on
// the error stream hold SECRET, which must reach no drawing, no line sent and no log.

const ROOT = '/project'
const T0 = Date.parse('2026-12-16T21:20:00Z')
const SECRET = 'gho_SECRET'
const REC = 'owner/records'
const CODE = 'owner/code'
const MIN = 60000
const test = (name: string, body: (...a: any[]) => unknown) => kit(name, { timeoutMs: 60000 }, body as any)

type Reply = { status?: number; body?: string; tag?: string; head?: string[]; exit?: number; hang?: boolean; none?: boolean; late?: number }
type Hub = {
  clock: ReturnType<typeof mock.clock>
  files: Record<string, string>
  // the ways gh can be started; every answer by its path; the calls, and how many were under way at once
  bins: string[]
  at: Record<string, Reply>
  all: Reply | null
  left: number
  calls: { argv: string[]; init: any }[]
  asked: () => string[]
  under: number
  most: number
  refresh: ((h: Hub) => Promise<{ exit?: number; none?: boolean }> | { exit?: number; none?: boolean }) | null
  panes: { id: string; title: string; isPlaced?: boolean }[]
  opens: string[]
  writes: string[]
  submits: string[]
  logs: string[]
  store: Record<string, unknown>
}
const contents = (repo: string, file: string, branch: string) => `repos/${repo}/contents/${file}?ref=${branch}`
const CONSOLE_AT = (repo = REC) => contents(repo, 'console.json', 'vid-state/console')
const LOCK_AT = (repo = REC) => contents(repo, 'lock', 'vid-state/lock')
const LIST_AT = `repos/${CODE}/git/matching-refs/heads/vid-dev/view-`
const VIEW_AT = (t: string) => contents(CODE, 'view.json', `vid-dev/view-${t}`)
const refs = (x: Record<string, string>) => JSON.stringify(Object.entries(x).map(([t, sha]) => ({ ref: `refs/heads/vid-dev/view-${t}`, object: { sha, type: 'commit' } })))

function hubOn(on: any, files: Record<string, string>, store: Record<string, unknown> = {}, surfaces = ['desktop'], dir: string[] = []): Hub {
  const h: Hub = {
    clock: mock.clock(on, { now: T0 }), files, bins: ['gh'], at: {}, all: null, left: 4800, calls: [], under: 0, most: 0, refresh: null, panes: [], opens: [], writes: [], submits: [], logs: [], store,
    asked: () => h.calls.map(c => c.argv[c.argv.length - 1]!),
  }
  on('store.get', (_: any, e: any) => ({ value: store[e.key] }))
  on('store.set', (_: any, e: any) => {
    store[e.key] = e.value
    return { value: undefined }
  })
  on('session.root', () => ({ value: ROOT }))
  on('session.id', () => ({ value: 'sess-A' }))
  on('session.surfaces', () => ({ value: surfaces }))
  on('session.version', () => ({ value: { version: '2.1.345', base: '2.1.345' } }))
  on('fs.exists', (_: any, e: any) => ({ value: e.path in h.files || dir.includes(e.path) }))
  on('fs.read', (_: any, e: any) => (e.path in h.files ? { value: h.files[e.path] } : { deny: 'ENOENT' }))
  on('fs.write', (_: any, e: any) => {
    h.writes.push(e.path)
    return { value: undefined }
  })
  on('command.register', () => ({ value: { command: 'vid-panel' } }))
  on('ui.open', (_: any, e: any) => {
    h.opens.push(e.title)
    const p = h.panes.find(x => x.id === e.id)
    if (p) p.title = e.title
    else h.panes.push({ id: e.id, title: e.title })
    return { value: { isPlaced: true } }
  })
  on('ui.panes', () => ({ value: h.panes.map(p => ({ isShown: true, isFocused: false, isPlaced: true, ...p })) }))
  on('ui.log', (_: any, e: any) => {
    h.logs.push(JSON.stringify(e))
    return { value: undefined }
  })
  on('ui.toast', (_: any, e: any) => {
    h.logs.push(JSON.stringify(e))
    return { value: undefined }
  })
  on('prompt.submit', (_: any, e: any) => {
    h.submits.push(e.text)
    return { text: e.text }
  })
  on('session.start', (_: any, e: any) => ({ cwd: e.cwd }))
  on('process.run', async (_: any, e: any) => {
    const argv: string[] = e.argv
    h.calls.push({ argv, init: e.init ?? {} })
    const value = (exitCode: number, stdout = '') => ({ value: { exitCode, stdout, stderr: `${SECRET} said by the program`, isStdoutTruncated: false, isStderrTruncated: false } })
    if (argv[0] === 'sh') {
      const r = h.refresh ? await h.refresh(h) : { none: true }
      return r.none ? { deny: `spawn sh ENOENT ${SECRET}` } : value(r.exit ?? 0, `${SECRET} as of now`)
    }
    if (!h.bins.includes(argv[0]!)) return { deny: `spawn ${argv[0]} ENOENT ${SECRET}` }
    h.under++
    h.most = Math.max(h.most, h.under)
    try {
      const path = argv[argv.length - 1]!
      const r: Reply = h.all ?? h.at[path] ?? { status: 404 }
      if (r.hang) {
        await h.clock.sleep(e.init?.timeoutMs ?? 30000)
        return { deny: `timed out ${SECRET}` }
      }
      if (r.late) await h.clock.sleep(r.late)
      if (r.none) return value(1)
      if (r.exit) return value(r.exit)
      const sent = argv.find(a => a.startsWith('If-None-Match: '))?.slice(15)
      const same = r.tag !== undefined && sent === r.tag
      const status = same ? 304 : r.status ?? 200
      const head = [...(r.tag ? [`Etag: ${r.tag}`] : []), ...(r.head ?? [`X-Ratelimit-Remaining: ${h.left}`])].join('\r\n')
      return value(status === 200 ? 0 : 1, `HTTP/2.0 ${status} ${status === 200 ? 'OK' : 'Said'}\n${head}\r\n\r\n${status === 200 ? r.body ?? '' : `{"message":"${SECRET}"}`}`)
    } finally {
      h.under--
    }
  })
  return h
}
const begin = async ($: any) => $.session.start({ cwd: ROOT, surface: 'desktop', isInteractive: true })
// the next ticks of the panel's five-second timer, for so long
const pass = async (h: Hub, ms: number) => {
  for (let t = 0; t < ms; t += 5000) await h.clock.advance(5000)
}

const PANE = (columns = 120) => ({ plugin: 'vid', component: 'Pane', requestId: 'vid', surface: 'desktop', props: { title: 'ViD', isFocused: false, bodyColumns: columns, placement: 'dock', scroll: { offset: 0, bodyRows: 40 }, view: {} } }) as const
const walk = (x: any, fn: (n: any) => void): void => {
  if (x === null || typeof x !== 'object') return
  if (Array.isArray(x)) return x.forEach(y => walk(y, fn))
  fn(x)
  walk(x.children ?? x.props?.children, fn)
}
const wordsIn = (x: any): string => {
  if (x === null || x === undefined || typeof x === 'boolean') return ''
  if (typeof x !== 'object') return String(x)
  if (Array.isArray(x)) return x.map(wordsIn).join(' ')
  return typeof x.props?.source === 'string' ? String(x.props.alt) : wordsIn(x.children ?? x.props?.children)
}
const look = async ($: any, cols = 120) => {
  const tree = await $.ui.render(PANE(cols))
  const all = wordsIn(tree).replace(/\s+/g, ' ')
  expect(JSON.stringify(tree).includes(SECRET)).toBe(false)
  // the panel's first line: the first Text it draws
  let line = '', wrap = ''
  const keys: string[] = []
  walk(tree, n => {
    if (!line && n.type === 'Text') [line, wrap] = [wordsIn(n), String(n.props?.wrap)]
    if (n.type === 'Button') keys.push(String(n.props?.key ?? n.key ?? ''))
  })
  return { tree, all, line, wrap, keys, tabs: keys.filter(k => k.startsWith('tab-')).map(k => k.slice(4)), has: (s: string) => all.includes(s) }
}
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
const DEV = (written: string, fn: (f: any) => void = () => undefined) => J(CONSOLE_DATA, f => {
  f.written = written
  f.notes.saved = written
  fn(f)
})
const VIDC = (written: string, title: string, fn: (f: any) => void = () => undefined) => J(
  {
    format: 1, kind: 'vid', written, title, repo: CODE, mode: 'auto', project: title, projectRight: true, cards: [], board: CONSOLE_DATA.board, boardWhy: '',
    findings: { md: '# What waits\n\n- one thing\n', path: '.vid/decide/queue.html' }, replans: [], stages: [], completion: null, devagents: [],
  },
  fn,
)
const DA = (name: string, file: string | null, read = '2026-12-16T20:00:00Z') => ({ name, file: file ? JSON.parse(file) : null, why: file ? '' : 'nothing posted', posted: '', read })
const AUTO = 'setup-answered key=github-mode value="auto"\n'
const SETTINGS = `repo: ${CODE}\nspec-repo: owner/spec\nstate-repo: ${REC}\n`
const project = (more: Record<string, string> = {}, setup = AUTO): Record<string, string> => ({ [`${ROOT}/PRD.md`]: '# A product\n', [`${ROOT}/.vid/plan/setup`]: setup, [`${ROOT}/.vid/tw/settings`]: SETTINGS, [`${ROOT}/.vid/face/console.json`]: VIDC('2026-12-11T11:54:00Z', 'Here'), ...more })
const NOTE = `repo: ${CODE}\nlogin: ben\ndevagent: s\nenvironment: one command\n`
const watch = (more: Record<string, string> = {}): Record<string, string> => ({ [`${ROOT}/watch-note.txt`]: NOTE, ...more })
const LOCAL = `${ROOT}/.vid-watch/console.json`
const posted = (h: Hub, body: string, tag = '"c1"', repo = REC) => {
  h.at[CONSOLE_AT(repo)] = { body, tag }
}
const views = (h: Hub, x: Record<string, { sha: string; body: string }>) => {
  h.at[LIST_AT] = { body: refs(Object.fromEntries(Object.entries(x).map(([t, v]) => [t, v.sha]))), tag: `"l-${Object.values(x).map(v => v.sha).join('-')}"` }
  for (const [t, v] of Object.entries(x)) h.at[VIEW_AT(t)] = { body: v.body, tag: `"v-${v.sha}"` }
}

test('LIVE-PANELS §6 read well: GitHub’s console is drawn, older than this folder’s; the first line says when GitHub was read and each part posted, three DevAgents and then how many more', async ($, on) => {
  const h = hubOn(on, project({ [`${ROOT}/.vid/face/console.json`]: VIDC('2026-12-16T21:19:00Z', 'Here') }))
  const names = ['core-a', 'core-b', 'core-c', 'core-d', 'core-e']
  posted(h, VIDC('2026-12-16T21:11:00Z', 'There', f => (f.devagents = names.map(n => DA(n, null)))))
  views(h, Object.fromEntries(names.map((n, i) => [n, { sha: `s${i}`, body: DEV(`2026-12-16T21:0${i}:00Z`) }])))
  await begin($)
  let s = await look($)
  expect([s.has('Here'), s.line]).toEqual([true, "GitHub is being read. Shown: this folder's copy of 21:19 UTC."])
  await pass(h, 5000)
  s = await look($)
  expect(s.line).toBe('GitHub read 21:20 UTC · ViD posted 21:11 · core-a 21:00 · core-b 21:01 · core-c 21:02 · +2')
  expect([s.has('There'), s.has('Here'), s.wrap]).toEqual([true, false, 'truncate-end'])
  await press($, 'tab-records')
  s = await look($)
  expect([s.has(".vid/decide/queue.html in the project's folder where ViD runs"), s.has('/project/.vid')]).toEqual([true, false])
  // one after another, each with its limit, by gh api as a read
  expect([h.most, h.calls.every(c => c.init.timeoutMs === 20000)]).toEqual([1, true])
  expect(h.asked()).toEqual([LOCK_AT(), CONSOLE_AT(), LIST_AT, ...names.map(VIEW_AT)])
  expect(h.calls[1]!.argv).toEqual(['gh', 'api', '-i', '-H', 'Accept: application/vnd.github.raw+json', CONSOLE_AT()])
})

test('LIVE-PANELS §6 a console ViD could not post: the owner’s own folder says so first, since when, and that GitHub’s older copy is shown; not once GitHub’s is as new, nor over a fault of the reading', async ($, on) => {
  const NOTE_ = `${ROOT}/.vid/console-post.failed`, mine = `${ROOT}/.vid/face/console.json`
  const h = hubOn(on, project({ [mine]: VIDC('2026-12-16T21:19:00Z', 'Here'), [NOTE_]: `2026-12-16T21:12:00Z the console could not be posted to ${REC}: not this branch ${SECRET}\n` }))
  posted(h, VIDC('2026-12-16T21:11:00Z', 'There'))
  h.at[LIST_AT] = { body: '[]' }
  await begin($)
  await pass(h, 5000)
  let s = await look($)
  expect([s.line, s.has('There')]).toEqual(["ViD's panel could not be posted to GitHub since 21:12 UTC. Shown: GitHub's older copy, of 21:11 UTC.", true])
  // a fault of the reading is said first
  h.all = { none: true }
  await pass(h, 60000)
  expect((await look($)).line.startsWith('GitHub could not be read since')).toBe(true)
  // posted at last, the note gone with it
  h.all = null
  posted(h, VIDC('2026-12-16T21:19:00Z', 'There'), '"c3"')
  await pass(h, 60000)
  s = await look($)
  expect(s.line).toBe('GitHub read 21:22 UTC · ViD posted 21:19')
  delete h.files[NOTE_]
  // failing again from here, with a newer copy in this folder
  h.files[mine] = VIDC('2026-12-16T21:22:30Z', 'Here')
  h.files[NOTE_] = `2026-12-16T21:22:31Z the console could not be posted to ${REC}: why\n`
  await pass(h, 5000)
  expect((await look($)).line).toBe("ViD's panel could not be posted to GitHub since 21:22 UTC. Shown: GitHub's older copy, of 21:19 UTC.")
  // its branch gone, and this folder's copy, the same as the one read, refused when posted again
  h.files[mine] = VIDC('2026-12-16T21:19:00Z', 'Here')
  h.at[CONSOLE_AT()] = { status: 404 }
  h.at[`repos/${REC}`] = { body: '{}' }
  await pass(h, 60000)
  expect((await look($)).line).toBe("ViD's panel could not be posted to GitHub since 21:22 UTC. Shown: what was read at 21:22 UTC.")
})
test('LIVE-PANELS §6 a console never posted, its first post refused: since when, and this folder’s copy', async ($, on) => {
  const h = hubOn(on, project({ [`${ROOT}/.vid/console-post.failed`]: `2026-12-16T21:12:00Z the console could not be posted to ${REC}: why\n` }))
  h.at[`repos/${REC}`] = { body: '{}' }
  h.at[LIST_AT] = { body: '[]' }
  await begin($)
  await pass(h, 5000)
  expect((await look($)).line).toBe("ViD's panel could not be posted to GitHub since 21:12 UTC. Shown: this folder's copy of 11 Dec 11:54 UTC.")
})
test('LIVE-PANELS §6 a minute later nothing changed: what was drawn stays, the last tags sent, no view read again, and the time moves', async ($, on) => {
  const h = hubOn(on, project())
  posted(h, VIDC('2026-12-16T21:11:00Z', 'There', f => (f.devagents = [DA('core-a', null)])))
  views(h, { 'core-a': { sha: 's1', body: DEV('2026-12-16T21:09:00Z') } })
  await begin($)
  await pass(h, 5000)
  const n = h.calls.length
  await pass(h, 50000)
  expect(h.calls.length).toBe(n)
  await pass(h, 15000)
  expect(h.asked().slice(n)).toEqual([CONSOLE_AT(), LIST_AT])
  expect(h.calls.slice(n).map(c => c.argv.filter(a => a.startsWith('If-None-Match')))).toEqual([['If-None-Match: "c1"'], ['If-None-Match: "l-s1"']])
  const s = await look($)
  expect([s.has('There'), s.line]).toEqual([true, 'GitHub read 21:21 UTC · ViD posted 21:11 · core-a 21:09'])
  // one view's commit moved: that view alone is read
  views(h, { 'core-a': { sha: 's2', body: DEV('2026-12-16T21:21:00Z') } })
  await pass(h, 60000)
  expect(h.asked().slice(n + 2)).toEqual([CONSOLE_AT(), LIST_AT, VIEW_AT('core-a')])
  expect((await look($)).line).toBe('GitHub read 21:22 UTC · ViD posted 21:11 · core-a 21:21')
})

// each row of the table, twice: with nothing read yet, the folder's own copy shown; and after a good read, what was read kept
const row = (name: string, fail: (h: Hub) => void, never: string, after: string) => test(`LIVE-PANELS §6 the first line: ${name}`, async ($, on) => {
  const h = hubOn(on, project())
  fail(h)
  await begin($)
  await pass(h, 30000)
  let s = await look($)
  expect([s.line, s.has('Here')]).toEqual([never, true])
  h.all = null
  h.at = {}
  h.bins = ['gh']
  h.left = 4800
  posted(h, VIDC('2026-12-16T21:11:00Z', 'There'))
  h.at[LIST_AT] = { body: '[]' }
  // each is tried again by itself, the longest five minutes later
  await pass(h, 6 * MIN)
  s = await look($)
  expect([s.has('There'), s.line.startsWith('GitHub read 21:2')]).toEqual([true, true])
  const good = s.line.slice(12, 17)
  fail(h)
  await pass(h, 90000)
  s = await look($)
  expect([s.line, s.has('There'), s.has('Here')]).toEqual([after.replace('<good>', good).replace('<good>', good), true, false])
})
const COPY = "Shown: this folder's copy of 11 Dec 11:54 UTC."
row('slow', h => (h.all = { hang: true }), `GitHub could not be read: it did not answer in 20 seconds. ${COPY}`, 'GitHub could not be read since <good> UTC: it did not answer in 20 seconds. Shown: what was read then.')
row('no connection', h => (h.all = { none: true }), `GitHub could not be read: no connection to GitHub. ${COPY}`, 'GitHub could not be read since <good> UTC: no connection to GitHub. Shown: what was read then.')
row('a fault of GitHub’s own', h => (h.all = { status: 502 }), `GitHub could not be read: GitHub has a fault of its own. ${COPY}`, 'GitHub could not be read since <good> UTC: GitHub has a fault of its own. Shown: what was read then.')
row('not signed in, by its exit', h => (h.all = { exit: 4 }), `This computer is not signed in to GitHub (gh). ${COPY}`, 'This computer is not signed in to GitHub (gh). Shown: what was read at <good> UTC.')
row('not signed in, by GitHub’s answer', h => (h.all = { status: 401 }), `This computer is not signed in to GitHub (gh). ${COPY}`, 'This computer is not signed in to GitHub (gh). Shown: what was read at <good> UTC.')
row('no gh', h => (h.bins = []), `This computer is not signed in to GitHub (gh). ${COPY}`, 'This computer is not signed in to GitHub (gh). Shown: what was read at <good> UTC.')
row('may not open it', h => (h.all = { status: 404 }), `Your GitHub sign-in cannot open ViD's records. Ask the project's owner. ${COPY}`, "Your GitHub sign-in cannot open ViD's records. Ask the project's owner. Shown: what was read at <good> UTC.")
row('nothing posted yet', h => (h.at = { [`repos/${REC}`]: { body: '{}' }, [LIST_AT]: { body: '[]' } }), `ViD has not posted its panel to GitHub yet. ${COPY}`, 'ViD has not posted its panel to GitHub yet. Shown: what was read at <good> UTC.')
row('a file it cannot read', h => posted(h, '{"format":9,"kind":"vid"}', '"c9"'), `ViD's panel on GitHub is of a form this panel cannot read. ${COPY}`, "ViD's panel on GitHub is of a form this panel cannot read. Shown: what was read at <good> UTC.")

test('LIVE-PANELS §6 GitHub’s wait is obeyed: its time said, and no read before it; by the reset time where no calls are left', async ($, on) => {
  const h = hubOn(on, project())
  h.all = { status: 403, head: ['Retry-After: 600', 'X-Ratelimit-Remaining: 4000'] }
  await begin($)
  await pass(h, 5000)
  expect((await look($)).line).toBe(`GitHub asks this account to wait until 21:30 UTC. ${COPY}`)
  const n = h.calls.length
  expect(n).toBe(1)
  await pass(h, 9 * MIN)
  expect(h.calls.length).toBe(n)
  h.all = { status: 403, head: ['X-Ratelimit-Remaining: 0', `X-Ratelimit-Reset: ${Date.parse('2026-12-16T21:45:00Z') / 1000}`] }
  await pass(h, 2 * MIN)
  expect(h.calls.length).toBe(n + 1)
  expect((await look($)).line).toBe(`GitHub asks this account to wait until 21:45 UTC. ${COPY}`)
  await pass(h, 12 * MIN)
  expect(h.calls.length).toBe(n + 1)
  // a 429 with no time is a wait of a minute, not a refusal
  expect([answerOf('HTTP/2.0 429 Too Many\r\n\r\n', 1, T0).kind, answerOf('HTTP/2.0 429 Too Many\r\n\r\n', 1, T0).until]).toEqual(['wait', T0 + MIN])
})

test('LIVE-PANELS §6 the last call there was: what it read is drawn, and nothing more is read before GitHub’s time; an answer cut short is no answer', async ($, on) => {
  const h = hubOn(on, project())
  const reset = [`X-Ratelimit-Remaining: 0`, `X-Ratelimit-Reset: ${Date.parse('2026-12-16T21:30:00Z') / 1000}`]
  posted(h, VIDC('2026-12-16T21:11:00Z', 'There'))
  h.at[LIST_AT] = { body: '[]', head: reset }
  await begin($)
  await pass(h, 5000)
  const s = await look($)
  expect([s.has('There'), s.line]).toEqual([true, 'GitHub asks this account to wait until 21:30 UTC. Shown: what was read at 21:20 UTC.'])
  const n = h.calls.length
  await pass(h, 9 * MIN)
  expect(h.calls.length).toBe(n)
  h.at[LIST_AT] = { body: '[]' }
  await pass(h, 2 * MIN)
  expect((await look($)).line.startsWith('GitHub read 21:3')).toBe(true)
  expect(answerOf('HTTP/2.0 200 OK\nEtag: "x"\r\n\r\n{"format":1,"ki', 1, T0).kind).toBe('connection')
})

// the app takes each value of the state apart at every read: a console kept there as parts made a quiet five seconds most of a second
test('LIVE-PANELS §8 the state holds a console’s file as its words, never as parts; the same words are made into parts once', async ($, on) => {
  const h = hubOn(on, project()), kept: any[] = []
  on('state.set', { plugin: 'vid' }, (_: any, e: any, next: any) => {
    if (['desk', 'vdesk'].includes(String(e.key))) kept.push(e.value?.value?.file ?? e.value?.file)
    if (e.key === 'live') {
      const g = e.value?.value ?? e.value
      kept.push(g.console, ...Object.values(g.views ?? {}).map((v: any) => v.file))
    }
    return next(e)
  })
  const there = VIDC('2026-12-16T21:11:00Z', 'There', f => { f.devagents = [DA('core-a', DEV('2026-12-16T21:05:00Z'))] }), view = DEV('2026-12-16T21:09:00Z')
  posted(h, there)
  views(h, { 'core-a': { sha: 's1', body: view } })
  await begin($)
  await pass(h, 65000)
  expect([kept.includes(there), kept.includes(view), kept.filter(x => typeof x !== 'string')]).toEqual([true, true, []])
  const one = readConsole(there).value
  letGo()
  expect([one === null, readConsole(there).value === one]).toEqual([false, true])
})

test('LIVE-PANELS §6 a round of many slow reads is never taken for a dead one: no second beside it', async ($, on) => {
  const h = hubOn(on, project())
  const names = Array.from({ length: 18 }, (_, i) => `core-${i}`)
  posted(h, VIDC('2026-12-16T21:11:00Z', 'There', f => (f.devagents = names.map(n => DA(n, null)))))
  h.at[LIST_AT] = { body: refs(Object.fromEntries(names.map(n => [n, 'x1']))) }
  for (const n of names) h.at[VIEW_AT(n)] = { status: 404, late: 19000 }
  await begin($)
  await pass(h, 7 * MIN)
  expect([h.most, h.asked().filter(p => p.includes('view.json')).length >= names.length]).toEqual([1, true])
})

test('LIVE-PANELS §7 a fault of the list’s own bars no refresh: a right taken away still goes within the hour', async ($, on) => {
  const h = hubOn(on, watch({ [LOCAL]: DEV('2026-12-16T20:10:00Z', f => (f.projectRight = true)) }))
  h.at[LIST_AT] = { status: 503 }
  h.refresh = x => made(() => clockIso(x), f => (f.projectRight = false))(x)
  await begin($)
  expect((await look($)).tabs.includes('project')).toBe(true)
  await pass(h, 10000)
  expect([(await look($)).tabs.includes('project'), refreshes(h)]).toEqual([false, 1])
})

test('LIVE-PANELS §6 few calls left: said, and GitHub read each five minutes until there are more', async ($, on) => {
  const h = hubOn(on, project())
  posted(h, VIDC('2026-12-16T21:11:00Z', 'There'))
  h.at[LIST_AT] = { body: '[]' }
  h.left = 999
  await begin($)
  await pass(h, 5000)
  expect((await look($)).line).toBe('GitHub read 21:20 UTC, now every 5 minutes: few calls are left this hour')
  const n = h.calls.length
  await pass(h, 4 * MIN + 50000)
  expect(h.calls.length).toBe(n)
  h.left = 1000
  await pass(h, 15000)
  expect([h.calls.length, (await look($)).line]).toEqual([n + 2, 'GitHub read 21:25 UTC · ViD posted 21:11'])
  await pass(h, 65000)
  expect(h.calls.length).toBe(n + 4)
})

test('LIVE-PANELS §6 no repository named, or one that is no repository’s name: said, and nothing read', async ($, on) => {
  const h = hubOn(on, project({ [`${ROOT}/.vid/tw/settings`]: `repo: ${CODE}\nstate-repo: ../../user?x=/y\n` }))
  await begin($)
  await pass(h, 2 * MIN)
  expect([(await look($)).line, h.calls]).toEqual([`This project names no repository for ViD's records. ${COPY}`, []])
  expect([repoName('a/..'), repoName('a/b/c'), repoName('a/b?ref=x'), repoName('-X/b'), repoName('a-b/c.d_e')]).toEqual(['', '', '', '', 'a-b/c.d_e'])
})

test('LIVE-PANELS §6 with no state-repo: the spec repository holds the records, one rule with the scripts', async ($, on) => {
  const h = hubOn(on, project({ [`${ROOT}/.vid/tw/settings`]: `repo: ${CODE}\nspec-repo: owner/spec\n` }))
  posted(h, VIDC('2026-12-16T21:11:00Z', 'There'), '"c1"', 'owner/spec')
  await begin($)
  await pass(h, 5000)
  expect([h.asked()[0], (await look($)).has('There')]).toEqual([LOCK_AT('owner/spec'), true])
})

test('LIVE-PANELS §6 the repository itself is asked for at the first "not found" alone, then each ten minutes', async ($, on) => {
  const h = hubOn(on, project())
  h.at[`repos/${REC}`] = { body: '{}' }
  h.at[LIST_AT] = { body: '[]' }
  await begin($)
  await pass(h, 9 * MIN)
  const times = () => h.asked().filter(p => p === `repos/${REC}`).length
  expect(times()).toBe(1)
  await pass(h, 3 * MIN)
  expect(times()).toBe(2)
})

test('LIVE-PANELS §6 one read after another, never a second round while one runs, however long it takes', async ($, on) => {
  const h = hubOn(on, project())
  posted(h, VIDC('2026-12-16T21:11:00Z', 'There'))
  h.at[LIST_AT] = { hang: true }
  await begin($)
  await pass(h, 20000)
  // ticks passed while the list hung: the round under way alone; what it read first is drawn already
  expect([h.asked(), h.most, (await look($)).has('There')]).toEqual([[LOCK_AT(), CONSOLE_AT(), LIST_AT], 1, true])
  await pass(h, 5 * MIN)
  expect(h.most).toBe(1)
})

const silent = (name: string, files: () => Record<string, string>, surfaces = ['desktop'], closed = false) => test(`LIVE-PANELS §6 nothing is read ${name}`, async ($, on) => {
  const h = hubOn(on, files(), {}, surfaces)
  posted(h, VIDC('2026-12-16T21:11:00Z', 'There'))
  await begin($)
  if (closed) h.panes.length = 0
  else if (!h.panes.length) h.panes.push({ id: 'vid', title: 'ViD' })
  await pass(h, 3 * MIN)
  expect(h.calls).toEqual([])
})
silent('with the pane closed', () => project(), ['desktop'], true)
silent('outside the desktop app', () => project(), ['terminal'])
silent('in GitHub manual', () => project({}, 'setup-answered key=github-mode value="manual"\n'))
silent('in local develop', () => ({ [`${ROOT}/PRD.md`]: '# A product\n' }))
silent('in a folder that is neither a project nor a watch folder', () => ({}))
silent('in a watch folder with no note', () => ({ [LOCAL]: DEV('2026-12-16T21:00:00Z') }))

test('LIVE-PANELS §6 records that moved are followed, also while the old place still answers; asked again each ten minutes', async ($, on) => {
  const h = hubOn(on, project())
  posted(h, VIDC('2026-12-16T21:11:00Z', 'Old place'))
  posted(h, VIDC('2026-12-16T21:18:00Z', 'New place'), '"n1"', 'owner/moved')
  h.at[LIST_AT] = { body: '[]' }
  await begin($)
  await pass(h, 5000)
  expect((await look($)).has('Old place')).toBe(true)
  h.at[LOCK_AT()] = { body: 'session: the-records-moved-to-owner/moved\nmachine: -\nat: 4102444800\nafter: -\n' }
  await pass(h, 9 * MIN)
  expect((await look($)).has('Old place')).toBe(true)
  const n = h.calls.length
  await pass(h, 2 * MIN)
  expect([(await look($)).has('New place'), h.asked().slice(n).filter(p => p.startsWith('repos/owner/moved/'))[0]]).toEqual([true, LOCK_AT('owner/moved')])
  const m = h.calls.length
  await pass(h, 3 * MIN)
  expect(h.asked().slice(m).some(p => p.startsWith(`repos/${REC}/`))).toBe(false)
})

test('LIVE-PANELS §6 a lock that names no repository, or another session, moves nothing', async ($, on) => {
  const h = hubOn(on, project())
  posted(h, VIDC('2026-12-16T21:11:00Z', 'There'))
  h.at[LIST_AT] = { body: '[]' }
  h.at[LOCK_AT()] = { body: 'session: the-records-moved-to-../../user\n' }
  await begin($)
  await pass(h, 5000)
  expect([(await look($)).has('There'), h.asked()]).toEqual([true, [LOCK_AT(), CONSOLE_AT(), LIST_AT]])
})

test('LIVE-PANELS §6 gh is tried by name, then where a desktop app finds it, then through Windows’ Linux; the one that started is kept', async ($, on) => {
  const h = hubOn(on, project())
  posted(h, VIDC('2026-12-16T21:11:00Z', 'There'))
  h.at[LIST_AT] = { body: '[]' }
  h.bins = ['/usr/local/bin/gh']
  await begin($)
  await pass(h, 5000)
  expect(h.calls.map(c => c.argv[0])).toEqual(['gh', '/opt/homebrew/bin/gh', '/usr/local/bin/gh', '/usr/local/bin/gh', '/usr/local/bin/gh'])
  expect((await look($)).has('There')).toBe(true)
  h.bins = ['wsl']
  const n = h.calls.length
  await pass(h, MIN)
  expect(h.calls.slice(n).map(c => c.argv.slice(0, c.argv.indexOf('api')).join(' '))).toEqual(['/usr/local/bin/gh', 'gh', '/opt/homebrew/bin/gh', 'wsl -e gh', 'wsl -e gh'])
})

test('LIVE-PANELS §6 one DevAgent’s view in ViD’s console: the latest by when GitHub was read, of its own post, ViD’s read and this folder’s; one with no view says so', async ($, on) => {
  const lost = (n: number) => (f: any) => (f.counts.lost = n)
  const own = DEV('2026-12-16T21:09:00Z', lost(901)), vids = DEV('2026-12-16T21:05:00Z', lost(902)), here = DEV('2026-12-16T20:00:00Z', lost(903))
  const h = hubOn(on, project({ [`${ROOT}/.vid/face/console.json`]: VIDC('2026-12-16T20:01:00Z', 'Here', f => (f.devagents = [DA('core-a', here)])) }))
  posted(h, VIDC('2026-12-16T21:11:00Z', 'There', f => (f.devagents = [DA('core-a', vids, '2026-12-16T21:05:00Z'), DA('core-c', vids, '2026-12-16T17:02:00Z'), DA('core-d', null)])))
  views(h, { 'core-a': { sha: 's1', body: own } })
  await begin($)
  await press($, 'tab-devagents')
  const which = async () => {
    const s = await look($)
    return ['901', '902', '903'].filter(n => s.has(n))
  }
  expect(await which()).toEqual(['903'])
  await pass(h, 5000)
  let s = await look($)
  expect([await which(), s.has('As DevAgent core-a last posted it on GitHub, 21:09 · read 21:09')]).toEqual([['901'], true])
  // ViD read it later than it was posted
  posted(h, VIDC('2026-12-16T21:21:00Z', 'There', f => (f.devagents = [DA('core-a', DEV('2026-12-16T21:20:30Z', lost(902))), DA('core-c', vids, '2026-12-16T17:02:00Z'), DA('core-d', null)])), '"c2"')
  await pass(h, MIN)
  expect(await which()).toEqual(['902'])
  // this folder's own copy holds a later read
  h.files[`${ROOT}/.vid/face/console.json`] = VIDC('2026-12-16T21:22:00Z', 'Here', f => (f.devagents = [DA('core-a', DEV('2026-12-16T21:22:00Z', lost(903)))]))
  await pass(h, 5000)
  s = await look($)
  expect([await which(), s.has('ViD · ViD console · There')]).toEqual([['903'], true])
  await press($, 'da-core-c')
  expect((await look($)).has('core-c: no view posted yet; ViD read it at 17:02 UTC')).toBe(true)
  await press($, 'da-core-d')
  expect((await look($)).has('No view of DevAgent core-d yet: nothing posted.')).toBe(true)
})

const CARDS_AT = (written: string, fn: (f: any) => void = () => undefined) => DEV(written, fn)
test('LIVE-PANELS §6 a posted view gives an engineer the DevAgent’s part alone: never a right, lanes, next, cards or login, both ways', async ($, on) => {
  const other = (right: boolean) => (f: any) => Object.assign(f, { login: 'someone', lanes: ['elsewhere'], keeps: 'someone', next: ['S9.9 another’s next'], projectRight: right, cards: [], log: [{ day: '16 Dec', time: '21:15', text: 'the newest entry' }] })
  const h = hubOn(on, watch({ [LOCAL]: CARDS_AT('2026-12-16T21:16:00Z', f => (f.projectRight = false)) }))
  views(h, { s: { sha: 's1', body: DEV('2026-12-16T21:18:00Z', other(true)) } })
  await begin($)
  const before = await look($)
  await pass(h, 5000)
  let s = await look($)
  expect(s.line).toBe('GitHub read 21:20 UTC · s 21:18')
  expect([s.has('the newest entry'), before.has('the newest entry')]).toEqual([true, false])
  expect([s.tabs, s.has('elsewhere'), s.has('another’s next'), s.has('someone')]).toEqual([['devagent', 'today', 'decisions'], false, false, false])
  expect([s.has(CONSOLE_DATA.lanes[0]!), s.has(CONSOLE_DATA.next[0]!.slice(0, 12)), s.has('· ben')]).toEqual([true, true, true])
  await press($, 'tab-decisions', 'preset-all')
  expect((await look($)).has(`${CONSOLE_DATA.cards.length} of ${CONSOLE_DATA.cards.length}`)).toBe(true)
  // the other way: the reader's right stands where the view has none
  h.files[LOCAL] = CARDS_AT('2026-12-16T21:17:00Z', f => (f.projectRight = true))
  views(h, { s: { sha: 's2', body: DEV('2026-12-16T21:19:00Z', other(false)) } })
  await pass(h, 65000)
  s = await look($)
  expect(s.tabs).toEqual(['devagent', 'today', 'decisions', 'project'])
  // this folder's own file read later than the post: it is drawn
  h.files[LOCAL] = CARDS_AT('2026-12-16T21:21:30Z', f => (f.log = [{ day: '16 Dec', time: '21:21', text: 'read here' }]))
  await pass(h, 5000)
  await press($, 'tab-devagent')
  s = await look($)
  expect([s.has('read here'), s.has('the newest entry')]).toEqual([true, false])
})

test('LIVE-PANELS §6 a DevAgent’s name gives its token as ViD derives it; its view is found by it', async () => {
  expect(['s', 'Core A', 'née', 'DA_1', '--', '', 'x'.repeat(50)].map(tokenOf)).toEqual(['s', 'core-a', 'n--e', 'da-1', '', '', 'x'.repeat(40)])
})

test('LIVE-PANELS §6 the code repository not opened: the DevAgent console says so and draws this folder’s file', async ($, on) => {
  const h = hubOn(on, watch({ [LOCAL]: DEV('2026-12-16T21:16:00Z') }))
  await begin($)
  await pass(h, 5000)
  expect((await look($)).line).toBe("Your GitHub sign-in cannot open the code repository. Ask the project's owner. Shown: this folder's copy of 21:16 UTC.")
  // a view read before stays drawn when the repository no longer opens
  views(h, { s: { sha: 's1', body: DEV('2026-12-16T21:18:00Z', f => (f.log = [{ day: '16 Dec', time: '21:18', text: 'the posted entry' }])) } })
  await pass(h, MIN)
  expect((await look($)).has('the posted entry')).toBe(true)
  h.at = {}
  await pass(h, MIN)
  const s = await look($)
  expect([s.has('the posted entry'), s.line]).toEqual([true, "Your GitHub sign-in cannot open the code repository. Ask the project's owner. Shown: what was read at 21:21 UTC."])
})

test('LIVE-PANELS §6 /vid-panel with a name draws that project’s console from GitHub in a folder that is no project, read only; the name is kept; without one as before', async ($, on) => {
  const h = hubOn(on, {})
  posted(h, VIDC('2026-12-16T21:11:00Z', 'There'))
  h.at[LIST_AT] = { body: '[]' }
  await begin($)
  expect(h.opens).toEqual([])
  expect((await $.command.run({ command: 'vid-panel', args: 'no repository' })).text).toBe("Type it as /vid-panel <owner>/<repository>, the repository that holds ViD's records.")
  expect((await $.command.run({ command: 'vid-panel', args: ` ${REC} ` })).text).toBe("ViD's panel opened.")
  expect((await look($)).has(`The panel of ${REC}, from GitHub, is drawn here once it is read.`)).toBe(true)
  await pass(h, 10000)
  let s = await look($)
  expect([s.has('There'), s.line, h.writes, h.submits]).toEqual([true, 'GitHub read 21:20 UTC · ViD posted 21:11', [], []])
  expect(h.panes[0]!.title).toBe('ViD · There')
  // without a name: the one kept for the folder
  expect((await $.command.run({ command: 'vid-panel', args: '' })).text).toBe("ViD's panel opened.")
  s = await look($)
  expect(s.has('There')).toBe(true)
  // a folder the name was not given in has none of it
  expect(h.store.records).toEqual({ [ROOT]: REC })
})
// eight tests accepted a day for the thirty days up to 11 December, 240 left
const EIGHT = (() => {
  const days = Array.from({ length: 31 }, (_, i) => [new Date(Date.UTC(2026, 10, 11 + i)).toISOString().slice(0, 10), i * 8, 480, i ? 8 : 0, 0, 0, 0, 0])
  return { from: '2026-11-11', noDay: 0, toPlace: 0, days, releases: [{ n: 0, days: days.map(x => x.slice(0, 4)) }] }
})()
const PAST = (title: string) => VIDC('2026-12-11T21:00:00Z', title, f => (f.pace = EIGHT))
test('PACE-TAB this folder’s copy of five days ago, GitHub not signed in: counted up to the day it was written, which the tab says; the days after it are no days without a test', async ($, on) => {
  const h = hubOn(on, project({ [`${ROOT}/.vid/face/console.json`]: PAST('Here') }))
  h.all = { exit: 4 }
  await begin($)
  await pass(h, 5000)
  await press($, 'tab-progress', 'pace-3')
  let s = await look($)
  for (const t of ['This computer is not signed in to GitHub', 'These figures count up to 11 Dec: what came after is not known here.', 'About 10 January 2027', '24 tests accepted in the 3 days before 11 Dec, 8 a day; 248 left when 11 Dec began: 31 days.', 'A week earlier it was the same date.', 'In the 7 days up to 11 Dec: 56 accepted', 'to 11 Dec: the tests in the plan']) expect([t, s.has(t)]).toEqual([t, true])
  await press($, 'pace-7')
  s = await look($)
  expect([s.has('About 10 January 2027'), s.has('for the pace'), s.has('No test was accepted')]).toEqual([true, false, false])
})
test('PACE-TAB GitHub’s copy read well just now, posted five days ago: the days up to today had no accepted test, and today is the clock’s', async ($, on) => {
  const h = hubOn(on, project({ [`${ROOT}/.vid/face/console.json`]: PAST('Here') }))
  posted(h, PAST('There'))
  h.at[LIST_AT] = { body: '[]' }
  await begin($)
  await pass(h, 5000)
  await press($, 'tab-progress', 'pace-3')
  const s = await look($)
  expect([s.line, s.has('No test was accepted in the 3 days before today, so there is no date.'), s.has('In the last 7 days, today included: 16 accepted'), s.has('These figures count')]).toEqual(['GitHub read 21:20 UTC · ViD posted 11 Dec 21:00', true, true, false])
})
test('PACE-TAB the day the tab counts to: the last whole read’s for GitHub’s copy, the clock’s while the reading goes well, the day it was written for this folder’s', () => {
  const t = (s: string) => Date.parse(s), now = t('2026-12-16T00:00:10Z'), day = (s: string) => Math.floor(t(`${s}T00:00:00Z`) / 86400000)
  const c = JSON.parse(PAST('x')), g = (o: object) => ({ ...blankLive(), console: c, tried: now, ...o })
  const good = t('2026-12-15T23:59:20Z'), past = t('2026-12-13T08:00:00Z')
  // [the reading, GitHub's copy drawn] → its day
  expect([
    countsTo(g({ good }), true, c, now), countsTo(g({ good: past, fault: 'connection' }), true, c, now), countsTo(g({ good: past }), true, c, now),
    // the first round under way; ended with a fault, never whole
    countsTo(g({ busy: now }), true, c, now), countsTo(g({ fault: 'slow' }), true, c, now),
    countsTo(g({ console: null, good }), false, c, now), countsTo(g({ console: null, fault: 'signin' }), false, c, now),
  ]).toEqual(['2026-12-16', '2026-12-13', '2026-12-13', '2026-12-16', '2026-12-11', '2026-12-11', '2026-12-11'].map(day))
})
test('PACE-TAB two projects named one after the other in one folder: the finish date is turned on and off in each alone', async ($, on) => {
  const h = hubOn(on, {}), other = 'owner/other-records'
  const pace = { from: '2026-11-01', noDay: 0, toPlace: 0, days: [['2026-11-01', 1, 90, 1, 0, 0, 0, 0], ['2026-12-15', 60, 90, 59, 0, 0, 0, 0]], releases: [{ n: 0, days: [['2026-11-01', 1, 90, 1], ['2026-12-15', 60, 90, 59]] }] }
  for (const r of [REC, other]) posted(h, VIDC('2026-12-16T21:11:00Z', r, f => (f.pace = pace)), '"c1"', r)
  h.at[LIST_AT] = { body: '[]' }
  await begin($)
  const named = async (r: string) => {
    await $.command.run({ command: 'vid-panel', args: r })
    await pass(h, 10000)
    await press($, 'tab-progress')
    const s = await look($)
    return [s.has(r), s.has('Finish date: off'), s.has('if the pace holds')]
  }
  expect(await named(REC)).toEqual([true, true, false])
  await press($, 'pace-7')
  expect((await look($)).has('if the pace holds')).toBe(true)
  expect(await named(other)).toEqual([true, true, false])
  await press($, 'pace-14')
  await press($, 'pace-off')
  expect(await named(REC)).toEqual([true, false, true])
  expect(h.store).toEqual({ records: { [ROOT]: REC }, [`pace ${REC}`]: 7, [`pace ${other}`]: null })
})
test('LIVE-PANELS §6 /vid-panel with a name in a project or a watch folder says whose panel is drawn there, and keeps nothing', async ($, on) => {
  const h = hubOn(on, project())
  await begin($)
  expect((await $.command.run({ command: 'vid-panel', args: REC })).text.startsWith('This folder is a ViD project')).toBe(true)
  for (const k of Object.keys(h.files)) delete h.files[k]
  Object.assign(h.files, watch())
  expect((await $.command.run({ command: 'vid-panel', args: REC })).text.startsWith('This is a watch folder')).toBe(true)
  expect(h.store.records).toBeUndefined()
})
test('LIVE-PANELS §6 a project folder with no console of its own draws GitHub’s once read; while GitHub gives none, the owner’s panel says why', async ($, on) => {
  const f = project({ [`${ROOT}/.vid/face/standing.json`]: JSON.stringify({}) })
  delete f[`${ROOT}/.vid/face/console.json`]
  const h = hubOn(on, f)
  h.panes.push({ id: 'vid', title: 'ViD' })
  posted(h, VIDC('2026-12-16T21:11:00Z', 'There'))
  h.at[LIST_AT] = { body: '[]' }
  await begin($)
  expect((await look($)).has('ViD console')).toBe(false)
  await pass(h, 5000)
  expect((await look($)).has('ViD · ViD console · There')).toBe(true)
})

// --- §7: the engineer's cards ------------------------------------------------------------------------------------------------------

const refreshes = (h: Hub) => h.calls.filter(c => c.argv[0] === 'sh').length
const made = (written: () => string, fn: (f: any) => void = () => undefined) => (h: Hub) => {
  h.files[LOCAL] = DEV(written(), fn)
  return { exit: 0 }
}
const clockIso = (h: Hub) => new Date(h.clock.now()).toISOString()

test('LIVE-PANELS §7 a folder with its note alone: opens for its DevAgent, the posted view’s tab alone until the first refresh, then every tab', async ($, on) => {
  const h = hubOn(on, watch())
  views(h, { s: { sha: 's1', body: DEV('2026-12-16T21:18:00Z', f => Object.assign(f, { login: 'someone', projectRight: true })) } })
  let finish: (() => void) | null = null
  h.refresh = async x => {
    await new Promise<void>(r => (finish = r))
    return made(() => clockIso(x))(x)
  }
  await begin($)
  expect(h.opens).toEqual(['DevAgent s'])
  expect((await look($)).has('The decisions are being made from GitHub for the first time.')).toBe(true)
  await pass(h, 5000)
  let s = await look($)
  expect([s.tabs, s.has('New for you'), s.has('someone'), s.line]).toEqual([['devagent'], false, false, 'GitHub read 21:20 UTC · s 21:18'])
  expect(refreshes(h)).toBe(1)
  const r = h.calls.find(c => c.argv[0] === 'sh')!
  expect([r.argv[1]!.endsWith('/checks/watch.sh'), r.argv.slice(2), r.init.cwd, r.init.timeoutMs]).toEqual([true, ['refresh'], ROOT, 300000])
  finish!()
  await pass(h, 5000)
  s = await look($)
  expect(s.tabs).toEqual(['devagent', 'today', 'decisions', 'project'])
})

test('LIVE-PANELS §7 a folder with its note alone, no view posted and the first refresh failed: the console says what to type, and tries again', async ($, on) => {
  const h = hubOn(on, watch())
  h.at[LIST_AT] = { body: '[]' }
  h.refresh = () => ({ exit: 1 })
  await begin($)
  await pass(h, 10000)
  expect([(await look($)).has('The decisions could not be made here yet. Type watch refresh in the chat.'), refreshes(h)]).toEqual([true, 1])
  h.refresh = x => made(() => clockIso(x))(x)
  await pass(h, 5 * MIN + 10000)
  expect([refreshes(h), (await look($)).tabs]).toEqual([2, ['devagent', 'today', 'decisions', 'project']])
})

test('LIVE-PANELS §7 the refresh goes by age and by the tab shown: each five minutes on Today and Decisions, not on another with a posted view', async ($, on) => {
  const h = hubOn(on, watch({ [LOCAL]: DEV('2026-12-16T21:17:00Z') }))
  views(h, { s: { sha: 's1', body: DEV('2026-12-16T21:18:00Z') } })
  h.refresh = x => made(() => clockIso(x))(x)
  await begin($)
  await pass(h, 10 * MIN)
  expect(refreshes(h)).toBe(0)
  await press($, 'tab-today')
  expect((await look($)).has('Decisions made at 21:17 UTC')).toBe(true)
  await pass(h, 5000)
  expect([refreshes(h), (await look($)).has('Decisions made at 21:30 UTC')]).toEqual([1, true])
  await pass(h, 4 * MIN)
  expect(refreshes(h)).toBe(1)
  await pass(h, 70000)
  expect(refreshes(h)).toBe(2)
  await press($, 'tab-decisions')
  expect((await look($)).has('Decisions made at 21:35 UTC')).toBe(true)
  await press($, 'tab-project')
  await pass(h, 6 * MIN)
  expect(refreshes(h)).toBe(2)
})
test('LIVE-PANELS §7 the refresh on another tab, with a posted view: none before the hour, one past it', async ($, on) => {
  // what is shown was made 54 minutes ago
  const h = hubOn(on, watch({ [LOCAL]: DEV('2026-12-16T20:26:00Z') }))
  views(h, { s: { sha: 's1', body: DEV('2026-12-16T20:27:00Z') } })
  h.refresh = x => made(() => clockIso(x))(x)
  await begin($)
  await press($, 'tab-project')
  await pass(h, 4 * MIN)
  expect(refreshes(h)).toBe(0)
  await pass(h, 8 * MIN)
  expect(refreshes(h)).toBe(1)
})

test('LIVE-PANELS §7 with no posted view the refresh goes on whichever tab is shown, and the tab says none is posted', async ($, on) => {
  const h = hubOn(on, watch({ [LOCAL]: DEV('2026-12-16T21:17:00Z') }))
  h.at[LIST_AT] = { body: '[]' }
  h.refresh = x => made(() => clockIso(x))(x)
  await begin($)
  await pass(h, 5000)
  expect((await look($)).has('s: no view posted yet; this folder read it at 21:17 UTC')).toBe(true)
  await pass(h, 12 * MIN)
  expect(refreshes(h)).toBe(3)
})

test('LIVE-PANELS §7 never two refreshes at once; none with few calls left, none while GitHub is not read; one that cannot run gives the cards’ age', async ($, on) => {
  const h = hubOn(on, watch({ [LOCAL]: DEV('2026-12-16T18:17:00Z') }))
  h.at[LIST_AT] = { body: '[]' }
  h.left = 10
  await begin($)
  await pass(h, 6 * MIN)
  h.left = 4000
  h.all = { none: true }
  await pass(h, 6 * MIN)
  expect(refreshes(h)).toBe(0)
  h.all = null
  h.refresh = async x => {
    await x.clock.sleep(299000)
    return { exit: 1 }
  }
  await pass(h, 4 * MIN + 30000)
  expect(refreshes(h)).toBe(1)
  h.refresh = null
  await pass(h, 8 * MIN)
  await press($, 'tab-today')
  const s = await look($)
  expect(s.has('Decisions made at 18:17 UTC, 3 hours ago: this computer cannot make them again by itself')).toBe(true)
})

test('LIVE-PANELS §7 the Project right taken away goes at the hour’s refresh, with a posted view and Project on show', async ($, on) => {
  const h = hubOn(on, watch({ [LOCAL]: DEV('2026-12-16T20:30:00Z', f => (f.projectRight = true)) }))
  views(h, { s: { sha: 's1', body: DEV('2026-12-16T21:18:00Z', f => (f.projectRight = true)) } })
  h.refresh = x => made(() => clockIso(x), f => (f.projectRight = false))(x)
  await begin($)
  await press($, 'tab-project')
  await pass(h, 5 * MIN)
  expect([(await look($)).tabs.includes('project'), refreshes(h)]).toEqual([true, 0])
  await pass(h, 6 * MIN)
  expect([(await look($)).tabs, refreshes(h)]).toEqual([['devagent', 'today', 'decisions'], 1])
})

test('LIVE-PANELS §7 a card’s trail is read from its own file when it is opened; what cannot be read says so; a file of the earlier form is drawn as it was', async ($, on) => {
  const split = (dir: string) => DEV('2026-12-16T21:17:00Z', f => {
    f.cardsDir = dir
    f.cardsMore = 40
    f.cards.forEach((c: any, i: number) => Object.assign(c, { k: String(i + 1), trace: [], questions: [] }))
  })
  const h = hubOn(on, watch({ [LOCAL]: split('cards-20261216T211700Z'), [`${ROOT}/.vid-watch/cards-20261216T211700Z/1.json`]: JSON.stringify({ trace: ['the first link', 'the second link'], questions: [{ q: 'Is it so?', a: 'It is.' }] }) }))
  const ids = CONSOLE_DATA.cards.map(c => c.id)
  await begin($)
  await press($, 'tab-decisions', 'preset-all')
  expect((await look($)).has('40 decisions more are not shown: the list is too long')).toBe(true)
  await press($, `row-${ids[0]}`)
  let s = await look($)
  expect([s.has('the first link'), s.has('the second link'), s.has('Is it so?'), s.has('could not be read')]).toEqual([true, true, true, false])
  await press($, 'back', `row-${ids[1]}`)
  s = await look($)
  expect([s.has('its trail could not be read: type watch refresh'), s.has('the first link')]).toEqual([true, false])
  // the file comes: read at the next look; a folder's name that is no cards folder is never opened
  h.files[`${ROOT}/.vid-watch/cards-20261216T211700Z/2.json`] = JSON.stringify({ trace: ['found now'], questions: [] })
  await pass(h, 5000)
  expect((await look($)).has('found now')).toBe(true)
  h.files[LOCAL] = split('../elsewhere')
  h.files[`${ROOT}/.vid-watch/../elsewhere/2.json`] = JSON.stringify({ trace: ['not ours'], questions: [] })
  await pass(h, 5000)
  expect((await look($)).has('not ours')).toBe(false)
  h.files[LOCAL] = DEV('2026-12-16T21:17:00Z', f => (f.cards[1].trace = ['in the file itself']))
  await pass(h, 5000)
  s = await look($)
  expect([s.has('in the file itself'), s.has('could not be read')]).toEqual([true, false])
})

// --- §10: a panel never writes, and never takes the lock -----------------------------------------------------------------------------

const onlyReads = (h: Hub) => {
  for (const c of h.calls) {
    const a = c.argv
    const reads = a.slice(0, 2).join(' ') === 'gh api' || /^\/(opt\/homebrew|usr\/local)\/bin\/gh api$/.test(a.slice(0, 2).join(' ')) || a.slice(0, 4).join(' ') === 'wsl -e gh api'
    const makes = a[0] === 'sh' && a[1]!.endsWith('/checks/watch.sh') && a.length === 3 && a[2] === 'refresh'
    expect([a.join(' '), reads || makes]).toEqual([a.join(' '), true])
    expect(a.filter(x => /^(-X|--method|-f|-F|--field|--raw-field|--input)/.test(x))).toEqual([])
    expect(c.init.stdin).toBeUndefined()
  }
  expect(h.writes).toEqual([])
  expect(h.logs.some(x => x.includes(SECRET)) || h.submits.some(x => x.includes(SECRET))).toBe(false)
}
const failures: Reply[] = [{ hang: true }, { none: true }, { status: 502 }, { status: 403, head: ['Retry-After: 60'] }, { status: 401 }, { exit: 4 }, { status: 404 }, { status: 200, body: 'not a file' }]
const pressEvery = async ($: any, h: Hub) => {
  for (const t of (await look($)).tabs) {
    await press($, `tab-${t}`)
    let s = await look($)
    for (const k of s.keys.filter(k => !k.startsWith('tab-'))) {
      // the tab pressed again where the last press left it
      if (!s.keys.includes(k)) {
        await press($, `tab-${t}`)
        s = await look($)
      }
      if (!s.keys.includes(k)) continue
      await press($, k)
      s = await look($)
    }
    await pass(h, 5000)
  }
}
test('panel-never-writes: ViD’s console, over every tab, press and failure: every program started is a read, no file written, nothing of gh’s own words drawn or sent', async ($, on) => {
  const h = hubOn(on, project())
  // its Progress tab too, a period to press in it
  const pace = { from: '2026-11-01', noDay: 0, toPlace: 0, days: [['2026-11-01', 1, 90, 1, 0, 0, 0, 0], ['2026-12-15', 60, 90, 59, 0, 0, 0, 0]], releases: [{ n: 0, days: [['2026-11-01', 1, 90, 1], ['2026-12-15', 60, 90, 59]] }] }
  posted(h, VIDC('2026-12-16T21:11:00Z', 'There', f => { f.devagents = [DA('core-a', DEV('2026-12-16T21:05:00Z'))]; f.pace = pace }))
  views(h, { 'core-a': { sha: 's1', body: DEV('2026-12-16T21:09:00Z') } })
  await begin($)
  await pass(h, 5000)
  await press($, 'tab-progress', 'pace-7')
  expect((await look($)).all).toContain('if the pace holds')
  await pressEvery($, h)
  for (const f of failures) {
    h.all = f
    await pass(h, 6 * MIN)
    await look($)
  }
  expect(h.calls.length > 20).toBe(true)
  onlyReads(h)
})
test('panel-never-writes: the DevAgent console, over every tab, press and failure', async ($, on) => {
  const h = hubOn(on, watch({ [LOCAL]: DEV('2026-12-16T21:17:00Z') }))
  views(h, { s: { sha: 's1', body: DEV('2026-12-16T21:18:00Z') } })
  h.refresh = x => made(() => clockIso(x))(x)
  await begin($)
  await pass(h, 5000)
  await pressEvery($, h)
  for (const f of failures) {
    h.all = f
    await pass(h, 6 * MIN)
    await look($)
  }
  h.all = null
  h.refresh = null
  await press($, 'tab-today')
  await pass(h, 12 * MIN)
  await look($)
  expect(refreshes(h) > 1).toBe(true)
  onlyReads(h)
})
