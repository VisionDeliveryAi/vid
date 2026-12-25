import { atom, read, update } from 'claude-code'
import type { EngineInterface, Register } from 'claude-code'

import type { Console, Desk, FaceItem, FaceSection, List, ListMarks, ListTodo, Live, LiveSrc, Made, Marks, Round, Run, Said, Sitting, Standing, View } from './types'
import { waiting, aloneLine, answerable, asRecommended, atStart, besides, blankMarks, compose, counts, cut, filterList, footLine, isAlone, keyOf, live, marked, merged, mk, modeOf, needsAnswer, parseRun, parseSitting, parseStanding, presetMarks, restorable, running, sendable, shown, startOf, tally, versionNote, waitLines, stuckOn, active, githubMode } from './model'
import { answersOf, blankList, dayTime, lineKey, messageAges, parseList, receipts, sayLine } from './list'
import { goTo } from './go'
import { WHOLE, drawList as drawOwners, fits, onProgress } from './listdraw'
import { recordStop } from './recorder'
import { drawConsole, drawProblem } from './console'
import type { DeskPresses } from './console'
import { blankDesk, blankVidDesk, parseTrail, tabOf, titleOf, trailPath, vidTitle, withTrail } from './consolemodel'
import { deskIn, deskOut, letGo, liveIn, liveOut, readConsole, sameFile } from './kept'
import { blankLive, blankMade, blankRound, countsTo, devShown, dueRefresh, firstLine, keyIn, liveFor, madeWords, noViewWords, partsOf, readRound, repoName, roundOf, runRefresh, unpostedSince, vidShown, wholeOf } from './github'

// ViD's face, step 1a (0.26.10.29): the panel in the Claude desktop app for
// the map of the nine stops and the four PRD sittings. It reads the two
// files checks/face.sh writes (.vid/face/), keeps marks not yet sent in the
// store Claude Code gives it, and sends the person's words; it writes no
// file. LIVE-PANELS: while it is open it reads GitHub each minute through gh,
// and in an engineer's watch folder has that folder's own read made again;
// github.ts starts both, and nothing else here starts a program. Its look is the panel's design (ViD's own repository),
// drawn with the desktop panel's own elements only: the fast "Client" part
// draws with a terminal's elements, so it is used for nothing. The panel
// cannot learn the theme: words use the theme's named colours; tints, lines
// and fills the design's "either theme" colours; drawings mid colours.

const PANE = 'vid'
const TITLE = 'ViD'
const DIR = '.vid/face'

// From the design's vid-tokens.css, the either-theme values.
const LINE = '#8a887f33'
const FILL = '#8a887f12'
const TINT = { claude: '#d0734f22', success: '#4f9c6c22' }
const INK = { claude: '#d0734f', success: '#4f9c6c', warning: '#c08a34', subtle: '#8a887f' }
const SHORT = ['Describe', 'Interview', 'Summary', 'Gaps', 'Final wording', 'Tech hints', 'Design', 'Test list', 'Releases']
const TONE: Record<string, string> = { keep: 'success', ok: 'success', in: 'success', fix: 'success', accept: 'success', apart: 'success', cut: 'error', out: 'warning', decline: 'warning', overrule: 'warning', merge: 'suggestion', change: 'suggestion', answer: 'suggestion' }

// usability (P4, P5): the view holds its conversation's run file and the minute it was read, so the wait is redrawn
// when the minute changes
const blankView: View = { standing: null, sitting: null, run: null, active: false, list: null, listProblem: '', problem: '', project: false, here: '', version: '', opened: '', ranOpen: '', minute: 0, now: 0, moved: { from: 0, to: 0, at: 0 } }
const view = atom({ plugin: 'vid', key: 'view' } as const, blankView, { shape: 'face-view-7' })
// usability (P11): how long a new stretch of the map's line is drawn moving after the stop moved on
const MOVING_MS = 4000
const marks = atom({ plugin: 'vid', key: 'marks' } as const, {}, { shape: 'face-marks-1' })
// FB-5 A1: what the owner pressed on the list
const pressed = atom({ plugin: 'vid', key: 'list' } as const, blankList(), { shape: 'face-list-1' })
// EW-6: the DevAgent console's own: the file as read and everything the engineer moves or types, never written to a file
const desk = atom({ plugin: 'vid', key: 'desk' } as const, deskOut(blankDesk()), { shape: 'face-desk-2' })
const WATCH = '.vid-watch/console.json'
// BL-B5: ViD's own console, in a ViD project in GitHub auto: the DevAgent console's drawing of the file next-page.sh console writes, with
// a store of its own (the same shape as the DevAgent console's)
const vdesk = atom({ plugin: 'vid', key: 'vdesk' } as const, deskOut(blankVidDesk()), { shape: 'face-vdesk-3' })
const VCONSOLE = '.vid/face/console.json'
const POST_FAILED = '.vid/console-post.failed'
// LIVE-PANELS §6: what this conversation read on GitHub, as it is drawn. §8: and what no drawing reads, so that writing it draws nothing
// again: how far the reading is, the last refresh of the watch folder it started (§7), and the title ViD's console last opened with
const gitHub = atom({ plugin: 'vid', key: 'live' } as const, liveOut(blankLive()), { shape: 'face-live-2' })
const round = atom({ plugin: 'vid', key: 'round' } as const, blankRound(), { shape: 'face-round-1' })
const titled = atom({ plugin: 'vid', key: 'titled' } as const, '', { shape: 'face-titled-1' })
const made = atom({ plugin: 'vid', key: 'made' } as const, blankMade(), { shape: 'face-made-1' })
// PACE-TAB §6: the days the finish date is taken over, 0 for off, as the panel's own store holds them for this project (paceKey)
const pace = atom({ plugin: 'vid', key: 'pace' } as const, 0, { shape: 'face-pace-1' })
// a round that never ended, the module loaded again under it, is given up after this
const STALE = 300000

async function exists($: EngineInterface, path: string): Promise<boolean> {
  try {
    return await $.fs.exists(path)
  } catch {
    return false
  }
}

// Reads its files. A missing file is "nothing yet"; one that cannot be
// read is said in one line, never drawn half. usability (P4): with no run file for its conversation the session
// is taken as stopped.
async function refresh($: EngineInterface): Promise<View> {
  letGo()
  const root = await $.session.root()
  const dir = `${root}/${DIR}`
  const project = (await exists($, `${root}/.vid`)) || (await exists($, `${root}/PRD.md`))
  let standing: Standing | null = null
  let sitting: Sitting | null = null
  let problem = ''
  if (await exists($, `${dir}/standing.json`)) {
    try {
      const p = parseStanding(String(await $.fs.read(`${dir}/standing.json`)))
      standing = p.value
      problem = p.problem
    } catch {
      problem = 'The standing file could not be read.'
    }
  }
  if (!problem && (await exists($, `${dir}/sitting.json`))) {
    try {
      const p = parseSitting(String(await $.fs.read(`${dir}/sitting.json`)))
      sitting = p.value
      problem = p.problem
    } catch {
      problem = 'The sitting file could not be read.'
    }
  }
  // FB-5 A1: the owner's list; one it cannot read is said where the list is drawn, the rest of the panel as it stands
  let list: List | null = null
  let listProblem = ''
  if (await exists($, `${dir}/list.json`)) {
    try {
      const p = parseList(String(await $.fs.read(`${dir}/list.json`)))
      list = p.value
      listProblem = p.problem
    } catch {
      listProblem = 'Your list could not be read.'
    }
  }
  let here = ''
  let version = ''
  try {
    here = await $.session.id()
  } catch {
    here = ''
  }
  try {
    version = (await $.session.version()).base ?? ''
  } catch {
    version = ''
  }
  let run: Run | null = null
  if (/^[A-Za-z0-9_-]+$/.test(here) && (await exists($, `${dir}/run.${here}`))) {
    try {
      run = parseRun(String(await $.fs.read(`${dir}/run.${here}`)))
    } catch {
      run = null
    }
  }
  // FB-7 B6: RUN-STATE.md and the setup are read in ticket mode alone, for this conversation's run
  let on = false
  if (standing?.backlog && run && (await exists($, `${root}/.vid/RUN-STATE.md`))) {
    try {
      const setup = (await exists($, `${root}/.vid/plan/setup`)) ? String(await $.fs.read(`${root}/.vid/plan/setup`)) : ''
      on = active(String(await $.fs.read(`${root}/.vid/RUN-STATE.md`)), setup, here)
    } catch {
      on = false
    }
  }
  // usability (P5): the time from the engine's clock, so a test's clock moves it
  let nowMs = Date.now()
  try {
    nowMs = await $.clock.now()
  } catch {
    nowMs = Date.now()
  }
  const before = await read($, view)
  // usability (P11): the stop moved on since the panel last read the standing
  const moved = before.standing && standing && standing.current > before.standing.current ? { from: before.standing.current, to: standing.current, at: nowMs } : before.moved
  const next: View = { standing, sitting, run, active: on, list, listProblem, problem, project, here, version, opened: before.opened, ranOpen: before.ranOpen, minute: Math.floor(nowMs / 60000), now: nowMs, moved }
  // LIVE-PANELS §8: while a console is drawn, before and after, nothing of these is drawn but the time: kept below, once the console's file is read
  const inConsole = await consoleDrawn($, before, next)
  // FB-5 A1: a long list is not drawn again every few seconds: only when something it reads changed, or a movement ends
  if (!inConsole && (nowMs - moved.at < 4 * MOVING_MS || JSON.stringify({ ...before, now: 0 }) !== JSON.stringify({ ...next, now: 0 }))) await update($, view, () => next)
  if (list) await refreshPressed($, list)
  // EW-6: the console's file, in a folder that is no ViD project alone
  await readDesk($, root, project)
  // BL-B5: ViD's console's file, in a ViD project whose setup's newest github-mode answer is auto alone
  await readVid($, root, project)
  // another sitting too: the marks of the one kept are dropped below, and without them it would ask again
  const other = (before.sitting ? keyOf(before.sitting) : '') !== (sitting ? keyOf(sitting) : '')
  if (list || (await read($, vdesk)).src) await readPace($, root)
  if (inConsole && (before.here !== here || other || !(await consoleDrawn($, before, next)) || (await timeDraws($, before, nowMs)))) await update($, view, () => next)
  // marks made on one sitting never appear on another: a new sitting drops the rest
  if (sitting) {
    const key = keyOf(sitting)
    const all = await read($, marks)
    if (Object.keys(all).some(k => k !== key)) {
      const kept: Record<string, Marks> = all[key] ? { [key]: all[key] } : {}
      await update($, marks, () => kept)
      await save($, kept)
    }
  }
  return next
}

// EW-6: the console's file, read whole; one it cannot draw is said in one line. In a ViD project's folder none is read.
async function readDesk($: EngineInterface, root: string, project: boolean): Promise<void> {
  let file: Console | null = null
  let problem = ''
  if (!project && (await exists($, `${root}/${WATCH}`))) {
    try {
      const p = readConsole(String(await $.fs.read(`${root}/${WATCH}`)))
      file = p.value
      problem = p.problem
    } catch {
      problem = 'The console’s file could not be read.'
    }
  }
  const src = project ? null : await noteSource($, root)
  const cur = deskIn(await read($, desk))
  if (!sameFile(cur.file, file) || cur.problem !== problem || otherSource(cur.src, src)) await update($, desk, d => deskOut({ ...deskIn(d), file, problem, src }))
  await readTrail($, root)
}

const otherSource = (a: LiveSrc | null | undefined, b: LiveSrc | null): boolean => JSON.stringify(a ?? null) !== JSON.stringify(b)

// LIVE-PANELS §6: a watch folder's note, repo: and login: in it as checks/watch.sh asks: where its console is read on GitHub
async function noteSource($: EngineInterface, root: string): Promise<LiveSrc | null> {
  try {
    if (!(await exists($, `${root}/watch-note.txt`))) return null
    const note = String(await $.fs.read(`${root}/watch-note.txt`))
    const code = repoName(keyIn(note, 'repo')), login = keyIn(note, 'login')
    return code && login ? { kind: 'dev', records: '', code, login, name: keyIn(note, 'devagent') } : null
  } catch {
    return null
  }
}

// LIVE-PANELS §7: the opened card's own file, read when the card is opened and again when the cards are made again
async function readTrail($: EngineInterface, root: string): Promise<void> {
  const d = deskIn(await read($, desk))
  const key = trailPath(d)
  if (!key || (d.trail?.key === key && d.trail.ok)) return
  let got = null
  try {
    got = parseTrail(String(await $.fs.read(`${root}/.vid-watch/${key}`)))
  } catch {
    got = null
  }
  const trail = { key, ok: got !== null, trace: got?.trace ?? [], questions: got?.questions ?? [] }
  if (JSON.stringify(d.trail) !== JSON.stringify(trail)) await update($, desk, cur => ({ ...cur, trail }))
}

const consoleHere = (v: View, d: Desk): boolean => !v.project && (d.file !== null || d.problem !== '' || !!d.src)
// a watch folder with its note alone is titled for the DevAgent the note names
const deskTitle = (d: Desk): string => (d.file ? titleOf(d.file) : d.src?.name ? `DevAgent ${d.src.name}` : titleOf(null))

// BL-B5: ViD's console's file, read whole by the DevAgent console's reader, only in a ViD project whose setup's newest github-mode answer
// is exactly auto (one rule with its writer, lib.sh ghmode); one it cannot draw, or not of kind vid, is said in one line
async function readVid($: EngineInterface, root: string, project: boolean): Promise<void> {
  let file: Desk['file'] = null
  let problem = ''
  let auto = false
  if (project) {
    try {
      auto = (await exists($, `${root}/.vid/plan/setup`)) && githubMode(String(await $.fs.read(`${root}/.vid/plan/setup`))) === 'auto'
    } catch {
      auto = false
    }
  }
  if (auto && (await exists($, `${root}/${VCONSOLE}`))) {
    try {
      const p = readConsole(String(await $.fs.read(`${root}/${VCONSOLE}`)))
      file = p.value && p.value.vid ? p.value : null
      problem = p.value && !p.value.vid ? 'ViD’s console file is not of kind vid.' : p.problem
    } catch {
      problem = 'ViD’s console file could not be read.'
    }
  }
  // LIVE-PANELS §6: the post that failed, by when it first did
  let unposted = ''
  try {
    if (auto && (await exists($, `${root}/${POST_FAILED}`))) unposted = /^20\d\d-\d\d-\d\dT\d\d:\d\d:\d\dZ(?= )/.exec(String(await $.fs.read(`${root}/${POST_FAILED}`)))?.[0] ?? ''
  } catch {
    unposted = ''
  }
  const src = project ? (auto ? await settingsSource($, root) : null) : await namedSource($, root)
  const cur = deskIn(await read($, vdesk))
  if (sameFile(cur.file, file) && cur.problem === problem && (cur.unposted ?? '') === unposted && !otherSource(cur.src, src)) return
  // LIVE-PANELS §8: while GitHub's copy is drawn, this folder's own, made again at each save of a run here, is kept only where something
  // of it is drawn
  const git = liveIn(await read($, gitHub))
  const drawn = (f: Desk['file'], p: string, s: LiveSrc | null, u: string): string => {
    const g = liveFor(s, git), x = vidShown(g, f)
    return JSON.stringify([s, x.file, x.github || [p, f?.written], unpostedSince(g, { ...cur, file: f, unposted: u })])
  }
  if (drawn(cur.file, cur.problem, cur.src ?? null, cur.unposted ?? '') !== drawn(file, problem, src, unposted)) await update($, vdesk, d => deskOut({ ...deskIn(d), file, problem, src, unposted }))
}
// LIVE-PANELS §6: the records' repository and the code repository as the project's settings name them, the records' one rule with the
// scripts (github.sh stloc): state-repo:, else the spec repository
async function settingsSource($: EngineInterface, root: string): Promise<LiveSrc> {
  let set = ''
  try {
    if (await exists($, `${root}/.vid/tw/settings`)) set = String(await $.fs.read(`${root}/.vid/tw/settings`))
  } catch {
    set = ''
  }
  return { kind: 'vid', records: repoName(keyIn(set, 'state-repo') || keyIn(set, 'spec-repo')), code: repoName(keyIn(set, 'repo')), login: '', name: '' }
}
// LIVE-PANELS §6: the records named with /vid-panel in a folder that is no project, kept by folder in the panel's own store
async function namedRecords($: EngineInterface): Promise<Record<string, string>> {
  try {
    const kept = await $.store.get('records')
    return kept && typeof kept === 'object' && !Array.isArray(kept) ? (kept as Record<string, string>) : {}
  } catch {
    return {}
  }
}
async function namedSource($: EngineInterface, root: string): Promise<LiveSrc | null> {
  const records = repoName(String((await namedRecords($))[root] ?? ''))
  return records ? { kind: 'named', records, code: '', login: '', name: '' } : null
}
const vidHere = (v: View, d: Desk, g: Live): boolean => (v.project ? d.file !== null || d.problem !== '' || liveFor(d.src, g).console !== null : d.src?.kind === 'named')
// ViD's console's title, from the copy drawn
const vidTitled = (d: Desk, g: Live): string => vidTitle(vidShown(liveFor(d.src, g), d.file).file)
const vidNamed = (d: Desk, g: Live): boolean => vidShown(liveFor(d.src, g), d.file).file !== null
// a sitting waits on the owner: the owner's panel is drawn, the console again once nothing waits
const sittingWaits = (v: View, m: Marks): boolean => !!v.sitting && !!v.standing && !v.problem && modeOf(v.standing, v.sitting, m, v.problem, v.project, v.run, v.list !== null) === 'sitting'
// LIVE-PANELS §8: which console the panel draws, "" for neither: one rule for the drawing and for what is kept while one is drawn
const consoleOf = (v: View, dk: Desk, vd: Desk, g: Live, all: Record<string, Marks>): '' | 'watch' | 'vid' => {
  if (consoleHere(v, dk)) return 'watch'
  if (!vidHere(v, vd, g)) return ''
  const m = v.sitting ? marksOf(v.sitting, all[keyOf(v.sitting)]) : blankMarks()
  return modeOf(v.standing, v.sitting, m, v.problem, v.project, v.run, v.list !== null) === 'sitting' ? '' : 'vid'
}
async function consoleDrawn($: EngineInterface, before: View, next: View): Promise<boolean> {
  const dk = deskIn(await read($, desk)), vd = deskIn(await read($, vdesk)), g = liveIn(await read($, gitHub)), all = await read($, marks)
  const was = consoleOf(before, dk, vd, g, all)
  return was !== '' && was === consoleOf(next, dk, vd, g, all)
}
// the time a console is drawn at: the one last kept, or its last round's
const drawnAt = (v: View, g: Live): number => Math.max(v.now, g.tried)
// what a console draws of its source and the time: the copy, its first line, what a DevAgent with no view says, when the cards were made.
// What the time alone changes in a tab is said in `ages`: the day, for what is said by the day, and the messages' ages on their tab
const watchSays = (dk: Desk, src: LiveSrc, git: Live, now: number) => {
  const g = liveFor(src, git), file = devShown(g, src, dk.file), local = dk.file?.written ?? ''
  return {
    file, line: firstLine(g, src, { now, local, github: !!file && file.written !== dk.file?.written, parts: partsOf(g, src, file) }),
    noView: noViewWords(g, [{ name: dk.file?.name || src.name, read: local }], now, 'this folder'), made: dk.file ? madeWords(dk.made, dk.file, now) : '', ages: agesOf(file, dk, now),
  }
}
const vidSays = (vd: Desk, git: Live, now: number) => {
  const g = liveFor(vd.src, git), { file, github } = vidShown(g, vd.file)
  const reads = (file?.vid?.devagents ?? []).map(x => ({ name: x.name, read: x.file ? x.read || x.file.written : '' }))
  return { file, github, upTo: countsTo(g, github, file, now), line: vd.src ? firstLine(g, vd.src, { now, local: vd.file?.written ?? '', github, parts: partsOf(g, vd.src, file), unposted: unpostedSince(g, vd) }) : null, noView: noViewWords(g, reads, now, 'ViD'), ages: agesOf(file, vd, now) }
}
const agesOf = (c: Console | null, d: Desk, now: number): string[] => [String(Math.floor(now / 86400000)), ...(c?.vid?.messages && tabOf(c, d) === 'messages' ? messageAges(c.vid.messages.all, now) : [])]
// whether the console, as its files and GitHub now stand, says anything otherwise at this time than at the one it is drawn at
async function timeDraws($: EngineInterface, v: View, now: number): Promise<boolean> {
  const at = drawnAt(v, liveIn(await read($, gitHub)))
  if (Math.floor(at / 60000) === Math.floor(now / 60000)) return false
  const dk = deskIn(await read($, desk)), vd = deskIn(await read($, vdesk)), git = liveIn(await read($, gitHub))
  const says = (t: number): string => {
    const { file: _, ...x } = consoleHere(v, dk) ? (dk.src ? watchSays(dk, dk.src, git, t) : { file: null }) : vidSays(vd, git, t)
    return JSON.stringify(x)
  }
  return says(at) !== says(now)
}

// EW-6: a press that moves keeps it in the store; one that acts sends its one line as the person's, and, refused, puts it in the
// message box; refused there too, the line is not kept as sent and the press says so.
// BL-B5: ViD's console's presses keep to its own store, the same shape (the kit reads each store's name where it is updated)
function deskPresses($: EngineInterface, vid = false): DeskPresses {
  const up = async (fn: (d: Desk) => Desk) => {
    if (vid) await update($, vdesk, d => deskOut(fn(deskIn(d))))
    else await update($, desk, d => deskOut(fn(deskIn(d))))
  }
  return {
    take: days => keepPace($, days),
    set: async fn => {
      await up(fn)
      // LIVE-PANELS §7: a card just opened has its trail read at once
      if (!vid) await readTrail($, await $.session.root())
    },
    say: async (key, text, after) => {
      const t = new Date()
      const at = String(t.getHours()).padStart(2, '0') + ':' + String(t.getMinutes()).padStart(2, '0')
      await up(d => ({ ...after(d), hint: '', said: { ...d.said, [key]: { at, text, how: 'sending' } } }))
      let how = 'sent'
      try {
        const r = await $.prompt.submit({ text, asUser: true })
        if (r && typeof r === 'object' && 'drop' in r && r.drop !== undefined) how = ''
      } catch {
        how = ''
      }
      if (!how) {
        try {
          const r = await $.prompt.fill({ text, mode: 'append' })
          how = r && typeof r === 'object' && 'isFilled' in r && (r as { isFilled: unknown }).isFilled === false ? '' : 'filled'
        } catch {
          how = ''
        }
      }
      await up(d => {
        const said = { ...d.said }
        if (how) said[key] = { at, text, how }
        else delete said[key]
        return { ...d, said, hint: how ? '' : 'The app did not take the line. Press again, or say it in the chat.' }
      })
    },
  }
}

// The store is shared by every conversation in the project: a send any of them
// recorded is kept, never overwritten by another's unsent marks.
async function stored($: EngineInterface): Promise<Record<string, Marks>> {
  try {
    const kept = await $.store.get('marks')
    return kept && typeof kept === 'object' ? (kept as Record<string, Marks>) : {}
  } catch {
    return {}
  }
}

// A send the app refused clears its receipt in the store too, as it stands.
async function unsend($: EngineInterface, key: string, refused: string): Promise<void> {
  let mine = blankMarks()
  await update($, marks, cur => {
    mine = { ...(cur[key] ?? blankMarks()), sentAt: '', sentText: '', sentHow: '', refused }
    return { ...cur, [key]: mine }
  })
  try {
    const before = await stored($)
    await $.store.set('marks', { ...before, [key]: mine })
  } catch {
    // the store refused: the panel still shows the sitting unsent
  }
}

// FB-5 A1: what was sent and asked of the list, as the store holds it for every conversation; null when the store cannot say.
async function storedList($: EngineInterface): Promise<{ sent: Record<string, Said>; asked: Record<string, Said> } | null> {
  try {
    const kept = await $.store.get('list')
    const o = kept && typeof kept === 'object' ? (kept as { sent?: Record<string, Said>; asked?: Record<string, Said> }) : {}
    return { sent: o.sent ?? {}, asked: o.asked ?? {} }
  } catch {
    return null
  }
}

async function refreshPressed($: EngineInterface, list: List): Promise<void> {
  const kept = await storedList($)
  if (!kept) return
  const now = await read($, pressed)
  const sent = receipts(list, kept.sent, now.sent), asked = receipts(list, kept.asked, now.asked)
  if (JSON.stringify([sent, asked]) === JSON.stringify([now.sent, now.asked])) return
  await update($, pressed, cur => ({ ...cur, sent: receipts(list, kept.sent, cur.sent), asked: receipts(list, kept.asked, cur.asked) }))
}

// One receipt in the store, set, or taken back (null), keeping the others of its sort.
async function keepReceipt($: EngineInterface, list: List, kind: 'sent' | 'asked', key: string, said: Said | null): Promise<void> {
  const kept = await storedList($)
  if (!kept) return
  const one = { sent: receipts(list, kept.sent, {}), asked: receipts(list, kept.asked, {}) }
  if (said) one[kind][key] = said
  else delete one[kind][key]
  try {
    await $.store.set('list', one)
  } catch {
    // the store refused: the panel still knows it for this session
  }
}

// PACE-TAB §6: the store is the plugin's, one for every project on the computer, so the key names the project: its folder, or the records'
// repository where a folder that is no project shows one named with /vid-panel, for it may show another next. What any conversation
// on the project pressed is taken at the next read; a store that cannot say leaves what is drawn
async function paceKey($: EngineInterface, root: string): Promise<string> {
  const src = (await read($, vdesk)).src
  return `pace ${src?.kind === 'named' ? src.records : root}`
}
async function readPace($: EngineInterface, root: string): Promise<void> {
  let days = 0
  try {
    const kept = await $.store.get(await paceKey($, root))
    days = typeof kept === 'number' ? kept : 0
  } catch {
    return
  }
  if ((await read($, pace)) !== days) await update($, pace, () => days)
}
async function keepPace($: EngineInterface, days: number | null): Promise<void> {
  try {
    await $.store.set(await paceKey($, await $.session.root()), days)
  } catch {
    // the store refused: what is drawn stays what it holds
    return
  }
  await update($, pace, () => days ?? 0)
}

// FB-5 A1: a press on a line, said in the chat as the owner's words, once: claimed first here and in the store, so neither a
// second press nor another conversation sends it again. Refused there, the words go in the message box, after what is in it;
// refused there too, the line takes an answer again.
async function sayIt($: EngineInterface, list: List, t: ListTodo, kind: 'sent' | 'asked', answers: string[]): Promise<void> {
  const key = lineKey(list, t)
  const kept = await storedList($)
  const other = kept?.[kind][key] ?? kept?.sent[key]
  if (other) {
    await update($, pressed, cur => ({ ...cur, [kept!.sent[key] ? 'sent' : kind]: { ...cur[kept!.sent[key] ? 'sent' : kind], [key]: other } }))
    return
  }
  const t0 = new Date()
  const at = String(t0.getHours()).padStart(2, '0') + ':' + String(t0.getMinutes()).padStart(2, '0')
  const said: Said = { at, how: 'sending', words: answers.join('; ') }
  let mine = false
  let boxed = false
  await update($, pressed, cur => {
    mine = !cur[kind][key] && !cur.sent[key]
    boxed = [...Object.values(cur.sent), ...Object.values(cur.asked)].some(x => x.how === 'filled')
    return mine ? { ...cur, [kind]: { ...cur[kind], [key]: said }, open: kind === 'sent' && cur.open === key ? '' : cur.open, shut: kind === 'sent' ? false : cur.shut, refused: { ...cur.refused, [key]: '' } } : cur
  })
  if (!mine) return
  await keepReceipt($, list, kind, key, { ...said, how: 'sent' })
  const text = sayLine(t, answers)
  let how = 'sent'
  let refused = ''
  try {
    const r = await $.prompt.submit({ text, asUser: true })
    if (r && typeof r === 'object' && 'drop' in r && r.drop !== undefined) refused = String(r.drop || 'the app did not take it')
  } catch (err) {
    refused = err instanceof Error ? err.message : 'the app did not take it'
  }
  if (refused) {
    try {
      const r = await $.prompt.fill({ text: boxed ? `\n${text}` : text, mode: 'append' })
      if (!(r && typeof r === 'object' && 'isFilled' in r && (r as { isFilled: unknown }).isFilled === false)) how = 'filled'
      else how = ''
    } catch {
      how = ''
    }
  }
  if (how) {
    if (how === 'filled') await keepReceipt($, list, kind, key, { ...said, how })
    await update($, pressed, cur => ({ ...cur, [kind]: { ...cur[kind], [key]: { ...said, how } } }))
    return
  }
  await keepReceipt($, list, kind, key, null)
  await update($, pressed, cur => {
    const left = { ...cur[kind] }
    delete left[key]
    return { ...cur, [kind]: left, open: key, refused: { ...cur.refused, [key]: refused } }
  })
}

// A press on a choice: kept until every question of the line has one, then all said together.
async function pickIt($: EngineInterface, list: List, t: ListTodo, ask: number, words: string): Promise<void> {
  const key = lineKey(list, t)
  let picks: Record<string, string> = {}
  await update($, pressed, cur => {
    picks = { ...(cur.picks[key] ?? {}), [String(ask)]: words }
    return { ...cur, picks: { ...cur.picks, [key]: picks } }
  })
  const answers = answersOf(t, picks)
  if (answers) await sayIt($, list, t, 'sent', answers)
}

async function mark($: EngineInterface, fn: (m: ListMarks) => ListMarks): Promise<void> {
  await update($, pressed, fn)
}

async function save($: EngineInterface, all: Record<string, Marks>): Promise<void> {
  try {
    const before = await stored($)
    const out: Record<string, Marks> = {}
    for (const [k, m] of Object.entries(all)) out[k] = merged(before[k], m)
    await $.store.set('marks', out)
  } catch {
    // the store refused (over its size): the marks stay for this session
  }
}

async function restore($: EngineInterface): Promise<void> {
  const now = await read($, marks)
  if (Object.keys(now).length) return
  try {
    const kept = await $.store.get('marks')
    if (kept && typeof kept === 'object') await update($, marks, () => kept as Record<string, Marks>)
  } catch {
    // nothing kept
  }
}

async function onDesktop($: EngineInterface): Promise<boolean> {
  try {
    return (await $.session.surfaces()).includes('desktop')
  } catch {
    return false
  }
}

// PD §11: the project is in GitHub manual, by the setup's newest github-mode answer; not with no answer or none readable
async function manual($: EngineInterface): Promise<boolean> {
  try {
    const path = `${await $.session.root()}/.vid/plan/setup`
    return (await exists($, path)) && githubMode(String(await $.fs.read(path))) === 'manual'
  } catch {
    return false
  }
}

// Opens the panel by itself once per sitting that waits; never with the keys. FB-3 D1: and once a conversation for the backlog,
// PD §11: in GitHub manual alone.
async function openIfWaiting($: EngineInterface, v: View): Promise<void> {
  // EW-6: in a watch folder the console opens by itself once a conversation, titled for its DevAgent
  const d = deskIn(await read($, desk))
  if (consoleHere(v, d)) {
    const here = v.here || '-'
    if (d.opened !== here && (await onDesktop($))) {
      await update($, desk, cur => ({ ...cur, opened: here }))
      await $.ui.open({ id: PANE, title: deskTitle(d) })
    }
    return
  }
  // BL-B5: in GitHub auto ViD's console opens by itself once a conversation, unless a sitting waits (the owner's panel opens for it)
  const vd = deskIn(await read($, vdesk))
  const g = liveIn(await read($, gitHub))
  // LIVE-PANELS §6: a folder that is no project, with records named in it, opens its console at /vid-panel alone
  if (v.project && vidHere(v, vd, g) && !sittingWaits(v, blankMarks())) {
    const here = v.here || '-'
    if (vd.opened !== here && (await onDesktop($))) {
      await update($, vdesk, cur => ({ ...cur, opened: here }))
      await openVid($, vd, g)
    }
    return
  }
  if (v.standing && !v.problem && v.here && v.ranOpen !== v.here && modeOf(v.standing, v.sitting, blankMarks(), '', v.project, v.run, v.list !== null) === 'run' && (await manual($)) && (await onDesktop($))) {
    await update($, view, cur => ({ ...cur, ranOpen: v.here }))
    await $.ui.open({ id: PANE, title: TITLE })
    return
  }
  if (!v.sitting || !v.standing || v.problem) return
  if (modeOf(v.standing, v.sitting, blankMarks(), '', v.project, v.run, v.list !== null) !== 'sitting') return
  const key = keyOf(v.sitting)
  if (v.opened === key || !(await onDesktop($))) return
  await update($, view, cur => ({ ...cur, opened: key }))
  // usability (P12): the sitting's phrase as the pane's title; the same phrase is the panel's first line
  await $.ui.open({ id: PANE, title: v.sitting.ready || TITLE })
}

// LIVE-PANELS §8: ViD's console opened under its title, which is kept: none while the project's name is not known yet
async function openVid($: EngineInterface, vd: Desk, g: Live): Promise<void> {
  const title = vidTitled(vd, g)
  await $.ui.open({ id: PANE, title })
  await update($, titled, () => (vidNamed(vd, g) ? title : ''))
}

// usability (P12): when no sitting waits on the person (none written, or this one sent), an open pane is titled ViD
async function retitle($: EngineInterface, v: View): Promise<void> {
  try {
    if (consoleHere(v, deskIn(await read($, desk)))) return
    const m = v.sitting ? marksOf(v.sitting, (await read($, marks))[keyOf(v.sitting)]) : blankMarks()
    if (modeOf(v.standing, v.sitting, m, v.problem, v.project, v.run, v.list !== null) === 'sitting') return
    // BL-B5: ViD's console keeps its own title. LIVE-PANELS §8: the one it opened with, also once its project's name is another, for a new
    // title opens the pane again: the new one is taken when the console is next opened
    const vd = deskIn(await read($, vdesk))
    const g = liveIn(await read($, gitHub))
    const ours = vidHere(v, vd, g)
    const want = ours ? vidTitled(vd, g) : TITLE
    const pane = (await $.ui.panes()).find(x => x.id === PANE)
    if (!pane || pane.title === want || (ours && pane.title === (await read($, titled)))) return
    if (ours) await openVid($, vd, g)
    else await $.ui.open({ id: PANE, title: want })
  } catch {
    // the next read titles it
  }
}

// A read after a tool call or a turn never fails what it follows.
// The working state's foot: when the person's answers went, else when the sitting ended, in local time.
function lastWent(s: Sitting | null, all: Record<string, Marks>): string {
  if (!s || s.state !== 'ended') return ''
  const sent = all[keyOf(s)]?.sentAt
  if (sent) return `Your answers to ${s.title.charAt(0).toLowerCase() + s.title.slice(1)} went at ${sent}.`
  const t = new Date(s.ended)
  if (Number.isNaN(t.getTime())) return ''
  return `The last sitting ended at ${String(t.getHours()).padStart(2, '0')}:${String(t.getMinutes()).padStart(2, '0')}.`
}

async function settle($: EngineInterface): Promise<void> {
  try {
    const v = await refresh($)
    await openIfWaiting($, v)
    await retitle($, v)
  } catch {
    // the next event reads again
  }
}

// LIVE-PANELS §6: while the pane is open on the desktop, GitHub is read each minute, one round at a time; nothing is read in GitHub manual's
// own panel, in local develop, or with the pane closed
async function readGitHub($: EngineInterface): Promise<void> {
  try {
    if (!(await onDesktop($)) || !(await $.ui.panes()).some(x => x.id === PANE && x.isPlaced !== false)) return
    const d = deskIn(await read($, desk))
    const vd = deskIn(await read($, vdesk))
    if (!d.src && !vd.src) return
    const v = await read($, view)
    const watch = consoleHere(v, d)
    const src = watch ? d.src : vd.src
    if (!src) return
    const now = await $.clock.now()
    if (src.kind === 'dev' || src.records) {
      const drawn = liveIn(await read($, gitHub))
      const due = (r: Round): boolean => !(r.busy && now - r.busy < STALE) && now >= wholeOf(src, drawn, r).next
      let mine = false
      let was = drawn
      if (due(await read($, round))) await update($, round, r => {
        mine = due(r)
        if (!mine) return r
        was = wholeOf(src, drawn, r)
        return { ...roundOf(was), busy: now }
      })
      // what is drawn is kept first: marks with nothing beside them would pass for a copy read
      if (mine) await readRound($, src, was, watch ? d.file : vd.file, async (g, draws) => {
        if (draws) await update($, gitHub, () => liveOut(g))
        await update($, round, () => roundOf(g))
      })
    }
    if (src.kind === 'dev') await makeCards($, src)
  } catch {
    // the next tick reads again
  }
}

// LIVE-PANELS §7: the engineer's cards made again, when due, in the watch folder; never while one runs
async function makeCards($: EngineInterface, src: LiveSrc): Promise<void> {
  const d = deskIn(await read($, desk))
  const g = liveFor(src, liveIn(await read($, gitHub)))
  const shown = devShown(g, src, d.file)
  const now = await $.clock.now()
  const due = (m: Made): boolean => dueRefresh(m, g, src, d.file, shown ? tabOf(shown, d) : '', now)
  let mine = false
  if (due(await read($, made))) await update($, made, m => {
    mine = due(m)
    return mine ? { at: now, state: 'running' as const } : m
  })
  if (!mine) return
  const state = await runRefresh($, await $.session.root())
  await update($, made, m => ({ ...m, state }))
  // a failure is drawn only where there are no cards at all
  const said = state === 'cannot' || (state === 'failed' && !shown) ? state : ''
  if (((await read($, desk)).made ?? '') !== said) await update($, desk, x => ({ ...x, made: said }))
  await settle($)
}

// usability (P1): a sitting with no marks yet starts at its presets
const marksOf = (s: Sitting, kept: Marks | undefined): Marks => kept ?? presetMarks(s)

async function mutate($: EngineInterface, s: Sitting, fn: (m: Marks) => Marks): Promise<void> {
  const key = keyOf(s)
  let saved: Record<string, Marks> = {}
  await update($, marks, all => {
    saved = { ...all, [key]: fn(marksOf(s, all[key])) }
    return saved
  })
  await save($, saved)
}

async function sendIt($: EngineInterface): Promise<void> {
  const v = await read($, view)
  const s = v.sitting
  if (!s) return
  const key = keyOf(s)
  const all = await read($, marks)
  const m = merged((await stored($))[key], marksOf(s, all[key]))
  if (m.sentAt) {
    await update($, marks, cur => ({ ...cur, [key]: m }))
    return
  }
  // usability (P7): never while a question asked on its own has no answer
  if (tally(s, m).alone > 0) return
  const { text } = compose(s, m)
  const t = new Date()
  const at = String(t.getHours()).padStart(2, '0') + ':' + String(t.getMinutes()).padStart(2, '0')
  const can = sendable(s, v.here)
  await mutate($, s, cur => ({ ...cur, sentAt: at, sentText: text, sentHow: can.ok ? 'sent' : 'filled', refused: '' }))
  let refused = ''
  try {
    const r = can.ok ? await $.prompt.submit({ text, asUser: true }) : await $.prompt.fill({ text, mode: 'replace' })
    if (r && typeof r === 'object' && 'drop' in r) refused = String((r as { drop: unknown }).drop || 'the app did not take it')
    else if (r && typeof r === 'object' && 'isFilled' in r && (r as { isFilled: unknown }).isFilled === false) refused = 'the message box could not take the words just now'
  } catch (err) {
    refused = err instanceof Error ? err.message : 'the app did not take it'
  }
  // a send the app refused is not a send: the sitting takes an answer again
  if (refused) await unsend($, key, refused)
  else await retitle($, await read($, view))
}

// usability (P11): the map as a journey, one piece a stop, so a done stop can show what was agreed there on hover.
// A done stop is filled and the line runs on from it; the stretch into the current stop, just moved on to, is drawn
// moving once (a CSS animation, which reduced motion turns off).
function stopSvg(i: number, n: number, states: string[], width: number, wide: boolean, grow: 'left' | 'right' | ''): string {
  const W = Math.max(24, Math.floor(width)), H = wide ? 54 : 30, cy = 15, x = W / 2, k = i + 1
  const style = grow ? `<style>@keyframes vidgrow{from{stroke-dashoffset:${W}}to{stroke-dashoffset:0}}.grow{stroke-dasharray:${W};animation:vidgrow .5s ease-out both${grow === 'left' ? ' .5s' : ''}}@media (prefers-reduced-motion: reduce){.grow{animation:none;stroke-dasharray:none}}</style>` : ''
  let s = `<svg xmlns="http://www.w3.org/2000/svg" width="${W}" height="${H}" viewBox="0 0 ${W} ${H}">${style}`
  const line = (x1: number, x2: number, on: boolean, cls: boolean) =>
    `<line${cls ? ' class="grow"' : ''} x1="${x1}" y1="${cy}" x2="${x2}" y2="${cy}" stroke="${INK.subtle}" stroke-opacity="${on ? 1 : 0.4}" stroke-width="1.5" stroke-linecap="round"/>`
  if (i > 0) s += line(0, x - 11, states[i - 1] === 'done', grow === 'left')
  if (i < n - 1) s += line(x + 11, W, states[i] === 'done', grow === 'right')
  if (states[i] === 'done') {
    s += `<circle cx="${x}" cy="${cy}" r="9" fill="${INK.subtle}"/><path d="M${x - 4} ${cy + 0.2} L${x - 1.2} ${cy + 3} L${x + 4.2} ${cy - 2.8}" fill="none" stroke="#ffffff" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/>`
  } else if (states[i] === 'here') {
    s += `<circle cx="${x}" cy="${cy}" r="13.5" fill="${INK.claude}" fill-opacity="0.18"/><circle cx="${x}" cy="${cy}" r="9" fill="${INK.claude}"/><text x="${x}" y="${cy + 3.6}" text-anchor="middle" font-family="-apple-system,system-ui,sans-serif" font-size="10" font-weight="700" fill="#ffffff">${k}</text>`
  } else {
    s += `<circle cx="${x}" cy="${cy}" r="8.25" fill="none" stroke="${INK.subtle}" stroke-opacity="0.75" stroke-width="1.5"/><text x="${x}" y="${cy + 3.5}" text-anchor="middle" font-family="-apple-system,system-ui,sans-serif" font-size="10" font-weight="500" fill="${INK.subtle}">${k}</text>`
  }
  if (wide) {
    s += `<text x="${x}" y="47" text-anchor="middle" font-family="-apple-system,system-ui,sans-serif" font-size="11" font-weight="${states[i] === 'here' ? 600 : 400}" fill="${states[i] === 'here' ? INK.claude : INK.subtle}">${SHORT[i] ?? k}</text>`
  }
  return s + '</svg>'
}

const ICON = {
  sent: `<svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 20 20"><circle cx="10" cy="10" r="10" fill="${INK.success}"/><path d="M5.5 10.2 L8.6 13.2 L14.5 7" fill="none" stroke="#ffffff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>`,
  idle: `<svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 20 20"><circle cx="10" cy="10" r="9" fill="none" stroke="${INK.success}" stroke-width="1.8"/><path d="M6 10.2 L8.8 13 L14 7.4" fill="none" stroke="${INK.success}" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/></svg>`,
  working: `<svg xmlns="http://www.w3.org/2000/svg" width="36" height="20" viewBox="0 0 36 20">${[0, 1, 2].map(i => `<circle cx="${6 + i * 12}" cy="10" r="3.5" fill="${INK.claude}"><animate attributeName="opacity" values="1;0.25;1" dur="1.2s" repeatCount="indefinite" begin="${i * 0.2}s"/></circle>`).join('')}</svg>`,
  problem: `<svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 20 20"><circle cx="10" cy="10" r="9" fill="none" stroke="${INK.warning}" stroke-width="1.8"/><path d="M10 5.5 L10 11" stroke="${INK.warning}" stroke-width="2" stroke-linecap="round"/><circle cx="10" cy="14.2" r="1.2" fill="${INK.warning}"/></svg>`,
}

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    await $.command.register({ name: 'vid-panel', description: "Open ViD's panel: the map of the nine stops and the sitting that waits on you; in an empty folder, a project's panel from GitHub", argumentHint: '[<owner>/<records repository>]' })
    await restore($)
    const v = await refresh($)
    await openIfWaiting($, v)
    await retitle($, v)
    void $.clock.every(5000, async () => {
      void settle($).then(() => readGitHub($))
    })
    return next(e)
  })

  on('session.attach', async ($, e, next) => {
    const ran = await next(e)
    if (e.surface === 'desktop') void settle($)
    return ran
  })

  // face.sh runs as a tool call: read the files again as soon as it ends
  on('tool.call', async ($, e, next) => {
    const ran = await next(e)
    void settle($)
    return ran
  })

  // usability (P4): the end of every turn, an interrupted one too, goes to the recorder first
  on('turn.complete', async ($, e, next) => {
    const ran = await next(e)
    await recordStop($, e)
    void settle($)
    return ran
  })

  on('command.run', { command: 'vid-panel' }, async ($, e) => {
    if (!(await onDesktop($))) return { text: "ViD's panel is in the Claude desktop app only. Here, everything ViD asks is in the chat." }
    let v = await refresh($)
    const d = deskIn(await read($, desk))
    // LIVE-PANELS §6: a project's console named by its records' repository, read only, in a folder that is no project
    const named = (e.args ?? '').trim()
    if (named) {
      if (v.project) return { text: "This folder is a ViD project: its own panel is drawn here. Type /vid-panel alone, or name the repository in a folder that is no project." }
      if (consoleHere(v, d)) return { text: 'This is a watch folder: its DevAgent console is drawn here. Type /vid-panel alone, or name the repository in another folder.' }
      if (!repoName(named)) return { text: "Type it as /vid-panel <owner>/<repository>, the repository that holds ViD's records." }
      const root = await $.session.root()
      try {
        await $.store.set('records', { ...(await namedRecords($)), [root]: named })
      } catch {
        return { text: 'The panel could not keep the name. Type it again.' }
      }
      v = await refresh($)
    }
    if (consoleHere(v, d)) {
      await $.ui.open({ id: PANE, title: deskTitle(d) })
      return { text: "ViD's panel opened." }
    }
    const waiting = v.sitting && modeOf(v.standing, v.sitting, marksOf(v.sitting, (await read($, marks))[keyOf(v.sitting)]), v.problem, v.project, v.run, v.list !== null) === 'sitting'
    // BL-B5: in GitHub auto with the console's file, the console, not GitHub manual's list
    const vd = deskIn(await read($, vdesk))
    const g = liveIn(await read($, gitHub))
    if (!(waiting && v.sitting?.ready) && vidHere(v, vd, g)) await openVid($, vd, g)
    else await $.ui.open({ id: PANE, title: waiting && v.sitting?.ready ? v.sitting.ready : TITLE })
    return { text: "ViD's panel opened." }
  })

  on('ui.render', { component: 'Pane', requestId: PANE }, async ($, e, next) => {
    if (e.surface !== 'desktop') return next(e)
    const { Box, Text, Button, Input, Link } = $.ui.resolve(e)
    const Svg = $.ui.resolve(e).Svg as unknown as (p: { source: string; alt: string }) => unknown
    const pic = (source: string, alt: string) => <Svg source={source} alt={alt} />
    const v = await read($, view)
    // EW-6: in a watch folder the console alone, nothing of the owner's panel
    const dk = deskIn(await read($, desk))
    const git = liveIn(await read($, gitHub))
    // LIVE-PANELS §6: the panel's first line, one Text of one row, cut at the pane's width, above the console as it is drawn
    const under = (line: { text: string; warm: boolean }, body: unknown) => (
      <Box flexDirection="column">
        <Text size="caption" wrap="truncate-end" color={line.warm ? 'warning' : 'subtle'}>
          {line.text}
        </Text>
        {body}
      </Box>
    )
    const all = await read($, marks)
    const vd = deskIn(await read($, vdesk))
    const which = consoleOf(v, dk, vd, git, all)
    const now = drawnAt(v, git)
    if (which === 'watch') {
      const dc = e.props.bodyColumns ?? 44
      const Select = $.ui.resolve(e).Select as unknown
      const kit0 = { Box, Text, Button, Input, Select, Link, now, pic, cols: dc, px: Math.max(240, Math.min(848, (dc - 4) * 8)) }
      // a folder with no note of its own is read nowhere: its file alone, as it stands
      if (!dk.src) return dk.file ? drawConsole(kit0, withTrail(dk.file, dk), dk, deskPresses($)) : drawProblem(kit0, dk.problem)
      const { file: c, line, noView, made: madeAt } = watchSays(dk, dk.src, git, now)
      const kit = { ...kit0, noView, made: madeAt }
      if (c) return under(line, drawConsole(kit, withTrail(c, dk), dk, deskPresses($)))
      const none = dk.made ? 'The decisions could not be made here yet. Type watch refresh in the chat.' : 'The decisions are being made from GitHub for the first time. It can take some minutes.'
      return under(line, drawProblem(kit, dk.problem || none))
    }
    const s = v.sitting
    const key = s ? keyOf(s) : ''
    const m: Marks = s ? marksOf(s, all[key]) : blankMarks()
    const mode = modeOf(v.standing, s, m, v.problem, v.project, v.run, v.list !== null)
    // BL-B5: ViD's console in GitHub auto, but while a sitting waits on the owner: the DevAgent console's drawing, its presses as there
    if (which === 'vid') {
      const Select = $.ui.resolve(e).Select as unknown
      const vc = e.props.bodyColumns ?? 44
      const { file, github, line, noView, upTo } = vidSays(vd, git, now)
      // a path in GitHub's copy is where ViD runs, not in this folder
      const kit = { ...(github ? {} : { folder: await $.session.root() }), kept: await read($, pace), upTo, noView, Box, Text, Button, Input, Select, Link, now, pic, cols: vc, px: Math.max(240, Math.min(848, (vc - 4) * 8)) }
      const body = file ? drawConsole(kit, file, vd, deskPresses($, true)) : drawProblem(kit, vd.problem || `The panel of ${vd.src?.records ?? ''}, from GitHub, is drawn here once it is read.`, 'ViD · ViD console')
      return line ? under(line, body) : body
    }
    const cols = e.props.bodyColumns ?? 44
    const wide = cols >= 90
    const px = Math.max(240, Math.min(848, (cols - 4) * 8))
    const set = (fn: (x: Marks) => Marks) => {
      if (s) void mutate($, s, fn)
    }
    const subtle = (words: string, size: 'footnote' | 'caption' = 'footnote') => (
      <Text size={size} color="subtle">
        {words}
      </Text>
    )
    const dot = (tone: string, filled = true) => <Text color={tone}>{filled ? '●' : '○'}</Text>

    const st = v.standing
    const lm = await read($, pressed)
    const days = await read($, pace)
    const pages = st && st.pages.length ? (
      <Box flexDirection="column">
        <Text size="caption" weight="semibold" color="subtle">
          To read:
        </Text>
        {st.pages.map(p => (
          <Box key={`page-${p.id}`}>{p.link ? <Link href={p.link} label={p.title} /> : <Text size="footnote">{`${p.title}: ${p.file}`}</Text>}</Box>
        ))}
      </Box>
    ) : null
    const stops = st ? st.stops : []
    const cur = st ? st.current : 1
    const here = stops[cur - 1]
    const movingNow = v.moved.to === cur && v.moved.to > 0 && v.now - v.moved.at < MOVING_MS
    const turn = mode === 'sitting' || (mode === 'sent' && m.sentHow === 'filled') ? (mode === 'sitting' ? 'Your turn' : 'Your turn, in the chat') : mode === 'stopped' ? 'ViD has stopped' : mode === 'idle' ? 'Your turn, in the chat' : mode === 'done' ? 'All done' : "ViD's turn"
    const head = st ? (
      <Box flexDirection="column" gap={1}>
        {/* FB-3 D1: a run is past the map, which says nothing of it */}
        {mode === 'run' ? null : <Box flexDirection="row">
          {stops.map((x, i) => {
            const states = stops.map(y => y.state)
            const grow = movingNow ? (i === cur - 2 ? 'right' : i === cur - 1 ? 'left' : '') : ''
            return (
              // usability (P11): the hover sits on the visible piece; its hidden line joins the same scope
              <Box key={`stop-${x.n}`} position="relative" hover={{ scope: `vid-stop-${x.n}` }}>
                {pic(stopSvg(i, stops.length, states, px / stops.length, wide, grow), `Step ${x.n}, ${x.name}: ${x.state === 'done' ? 'done' : x.state === 'here' ? 'here' : 'to come'}`)}
                {x.state === 'done' && x.agreed ? (
                  <Box position="absolute" top={wide ? 4 : 2} left={0} display="none" hover={{ scope: `vid-stop-${x.n}`, display: 'flex' }} paddingX={1} backgroundColor={FILL} borderStyle="round" borderColor={LINE}>
                    <Text size="caption">
                      {x.agreed}
                    </Text>
                  </Box>
                ) : null}
              </Box>
            )
          })}
        </Box>}
        {/* usability (P9): what there is to read, under the map and above everything else */}
        {mode === 'run' ? null : pages}
        <Box flexDirection="column">
          <Text size="title" weight="semibold">
            {mode === 'run' ? (v.list?.title || TITLE) : mode === 'done' ? 'Defining the project is done' : (here?.name ?? '')}
          </Text>
          <Text size="footnote" color="subtle" tabular>
            {mode === 'run' ? (v.list?.sortedAt ? `sorted ${dayTime(v.list.sortedAt)}` : '') : mode === 'done' ? `All ${stops.length} steps done` : `Step ${cur} of ${stops.length} · ${turn}${st.next ? ` · Next: ${st.next}` : ''}`}
          </Text>
        </Box>
      </Box>
    ) : null
    const vnote = versionNote(v.version)

    const state = (icon: string, title: string, line: string, foot: string) => (
      <Box flexDirection="column" gap={1} padding={2} borderStyle="round" borderColor={LINE}>
        {pic(icon, title)}
        <Text size="heading" weight="semibold">
          {title}
        </Text>
        <Text color="subtle">{line}</Text>
        {foot ? subtle(foot) : null}
      </Box>
    )

    // a sitting's lists are drawn whole, or, past what the app draws, per items at a time (FB-5 A1)
    const drawWhole = (per: number): any => {
    let body: unknown = null
    if (mode === 'problem') {
      body = state(ICON.problem, "This panel can't show this sitting", 'Carry on in the chat. ViD has asked the same things there, and nothing is lost.', v.problem)
    } else if (mode === 'none') {
      body = state(ICON.idle, 'No ViD project here', 'This panel shows a ViD project: the map of defining it and what waits on you. Start one in the chat with /vid init or /vid create-prd.', '')
    } else if (mode === 'idle') {
      body = state(ICON.idle, 'Nothing waits on you here', 'Describe the product in the chat, in your own words. When ViD has questions, this panel opens by itself.', '')
    }
    // usability (P5, P6): the wait's time, last step and parts, while the session runs
    // FB-3 D2: fresh, in a run, whether the parts are this turn's
    const waitBits = (fresh = true) => {
      const parts = st && fresh ? st.wait.parts : []
      return [
        ...waitLines(v.run, v.now).map(l => (
          <Text size="footnote" color="subtle" tabular>
            {l}
          </Text>
        )),
        parts.length && running(v.run) ? (
          <Box flexDirection="column" paddingTop={1}>
            {parts.map(p => (
              <Text size="footnote" color={p.state === 'now' ? 'claude' : 'subtle'} weight={p.state === 'now' ? 'semibold' : 'regular'}>
                {`${p.state === 'done' ? '✓' : p.state === 'now' ? '●' : '○'} ${p.name}`}
              </Text>
            ))}
          </Box>
        ) : null,
        st && fresh && st.wait.now && running(v.run) ? <Text size="footnote">{`Now: ${st.wait.now}`}</Text> : null,
      ]
    }
    if (body !== null) {
      // drawn above
    } else if (mode === 'drafting' && s) {
      // usability (P13): what ViD has drafted so far, its cards with no button and no send
      body = (
        <Box flexDirection="column" gap={2}>
          <Box flexDirection="column" gap={1}>
            {waitBits()}
            <Text size="heading" weight="semibold">{`ViD is drafting ${s.title.charAt(0).toLowerCase() + s.title.slice(1)}. Still changing.`}</Text>
          </Box>
          {s.sections
            .filter(x => !x.empty && x.items.length)
            .map(x => (
              <Box key={`draft-${x.id}`} flexDirection="column" gap={1}>
                <Text size="heading" weight="semibold">
                  {x.title}
                </Text>
                <Box flexDirection="column" borderStyle="round" borderColor={LINE}>
                  {x.items.slice(0, per).map(it => (
                    <Box flexDirection="column" paddingX={2} paddingY={1}>
                      {m.ids ? subtle(it.id, 'caption') : null}
                      <Text>{it.text}</Text>
                      {shown(it.detail, m.ids).map(d => subtle(d))}
                    </Box>
                  ))}
                  {x.items.length > per ? <Box paddingX={2} paddingY={1}>{subtle(`and ${x.items.length - per} more, to see when ViD has finished`)}</Box> : null}
                </Box>
              </Box>
            ))}
        </Box>
      )
    } else if (mode === 'run' && st) {
      // FB-3 D1, D2: the stop of a call, or its parts while the session runs; then the owner's list (FB-5 A1)
      const at = st.wait.parts.find(p => p.state === 'stopped')
      // FB-7 B6: a step over 20 minutes old, or a turn ended with the run not finished, in amber
      const still = v.active ? stuckOn(st, v.run, v.now) : null
      const halted = still ? `Still on ${still.on}, since ${dayTime(still.since)}` : v.active && v.run !== null && !running(v.run) && !waiting(v.run, v.now) ? 'ViD has stopped and its run is not finished. Say continue in the chat.' : ''
      body = (
        <Box flexDirection="column" gap={2}>
          {st.wait.stop ? (
            <Box flexDirection="column" gap={1} padding={2} borderStyle="round" borderColor="warning">
              {pic(ICON.problem, 'Stopped')}
              <Text size="heading" weight="semibold" color="warning">
                {at ? `ViD stopped at: ${at.name}` : 'ViD stopped'}
              </Text>
              <Text>{`It needs: ${cut(st.wait.stop)}`}</Text>
              <Text color="warning">Look at the chat.</Text>
            </Box>
          ) : halted ? (
            <Box flexDirection="column" gap={1} padding={2} borderStyle="round" borderColor="warning">
              {pic(ICON.problem, still ? 'Not moving' : 'Stopped')}
              <Text size="heading" weight="semibold" color="warning">
                {halted}
              </Text>
              {still ? waitBits(live(st, v.run)) : null}
            </Box>
          ) : running(v.run) ? (
            <Box flexDirection="column" gap={1} padding={2} borderStyle="round" borderColor={LINE}>
              {pic(ICON.working, 'Working')}
              <Text size="heading" weight="semibold">
                ViD is working
              </Text>
              {waitBits(live(st, v.run))}
            </Box>
          ) : v.active && waiting(v.run, v.now) ? (
            <Box flexDirection="column" gap={1} padding={2} borderStyle="round" borderColor={LINE}>
              {pic(ICON.working, 'Waiting')}
              <Text size="heading" weight="semibold">
                ViD is waiting for the development side
              </Text>
              <Text color="subtle">It goes on by itself when something is new. You can write in the chat.</Text>
            </Box>
          ) : null}
          {v.listProblem ? <Text color="warning">{v.listProblem}</Text> : null}
          {/* LIVE-PANELS §6: in GitHub auto with no console here nor read: why GitHub gives none */}
          {liveFor(vd.src, git).fault && vd.src ? <Text size="caption" color="warning">{firstLine(liveFor(vd.src, git), vd.src, { now: v.now, local: '', github: false, parts: [] }).text}</Text> : null}
          {v.list
            ? drawOwners({ kept: days, Box, Text, Button, Link, pic, cols, px, now: v.now }, v.list, lm, {
                open: k => mark($, x => ({ ...x, open: k, shut: k === '' })),
                pick: (t, i, words) => pickIt($, v.list!, t, i, words),
                off: t => sayIt($, v.list!, t, 'sent', ['Put it off']),
                explain: t => sayIt($, v.list!, t, 'asked', ['Explain it']),
                show: k => mark($, x => ({ ...x, shown: { ...x.shown, [k]: !x.shown[k] } })),
                page: n => mark($, x => ({ ...x, page: n })),
                go: n => goTo($, PANE, n),
                view: what => mark($, x => ({ ...x, view: what })),
                take: k => keepPace($, k),
              })
            : v.listProblem || !st.backlog
              ? null
              : [<Text weight="semibold">Your list is not written yet. ViD writes it at its next call.</Text>, subtle(counts(st.backlog))]}
          {pages}
          {onProgress(v.list, lm) ? null : subtle('The list is kept in the project. Change it in the chat: what comes first, what waits, what to set aside.', 'caption')}
        </Box>
      )
    } else if (mode === 'working') {
      // usability (P4, P5, P6): the stop, then the time, the last step and the wait's parts
      body = (
        <Box flexDirection="column" gap={1} padding={2} borderStyle="round" borderColor={LINE}>
          {pic(ICON.working, 'Working')}
          <Text size="heading" weight="semibold">
            {here ? `ViD is working on ${here.name.charAt(0).toLowerCase() + here.name.slice(1)}` : 'ViD is working'}
          </Text>
          {here && !here.sitting ? <Text color="subtle">This stop's questions come in the chat, not here.</Text> : <Text color="subtle">Nothing to do until it asks. You can keep talking in the chat.</Text>}
          {waitBits()}
          {lastWent(s, all) ? subtle(lastWent(s, all)) : null}
        </Box>
      )
    } else if (mode === 'stopped') {
      body = state(ICON.idle, 'ViD has stopped. Look at the chat.', 'If it asked you something, the question is there. The next sitting shows here when ViD writes it.', lastWent(s, all))
    } else if (mode === 'done') {
      body = state(ICON.sent, 'Every stop is done', 'The PRD, the technical foundation, the design, the test list and the releases are agreed. What comes next is in the chat.', '')
    } else if (mode === 'sent' && s) {
      const { groups } = compose(s, m)
      const filled = m.sentHow === 'filled'
      body = (
        <Box flexDirection="column" gap={2}>
          <Box flexDirection="row" gap={2} padding={2} backgroundColor={filled ? TINT.claude : TINT.success}>
            {pic(filled ? ICON.problem : ICON.sent, filled ? 'In the message box' : 'Sent')}
            <Box flexDirection="column" flexShrink={1}>
              <Text size="heading" weight="semibold">
                {filled ? `Put in your message box at ${m.sentAt}` : `Sent to ViD at ${m.sentAt}`}
              </Text>
              {subtle(filled ? sendable(s, v.here).why : 'ViD has your answers. This sitting takes no second answer; the panel moves on when ViD asks again.')}
            </Box>
          </Box>
          {/* usability (P4): the sitting still waits and the session has stopped */}
          {!running(v.run) ? <Text weight="semibold">ViD has stopped. Look at the chat.</Text> : null}
          <Text size="heading" weight="semibold">
            {filled ? 'What is in the message box' : 'What was sent'}
          </Text>
          {groups.map(g => (
            <Box flexDirection="column" borderStyle="round" borderColor={LINE}>
              <Box paddingX={2} paddingY={1} backgroundColor={FILL}>
                <Text size="caption" weight="semibold" color="subtle">
                  {g.title}
                </Text>
              </Box>
              {g.rows.map(r => (
                <Box flexDirection="column" paddingX={2} paddingY={1}>
                  {subtle(r.label)}
                  <Text weight="medium">{r.value}</Text>
                </Box>
              ))}
              {g.rest ? (
                <Box paddingX={2} paddingY={1}>
                  {subtle(g.rest)}
                </Box>
              ) : null}
            </Box>
          ))}
          {s.closing ? <Text>{s.closing}</Text> : null}
          <Button key="raw" plain onPress={() => set(x => ({ ...x, raw: !x.raw }))}>
            <Text color="suggestion" weight="medium">
              {m.raw ? 'Hide the message' : 'Show the message exactly as sent'}
            </Text>
          </Button>
          {m.raw ? (
            <Box padding={2} backgroundColor={FILL}>
              <Text size="footnote" mono>
                {m.sentText}
              </Text>
            </Box>
          ) : null}
        </Box>
      )
    } else if (mode === 'sitting' && s) {
      // usability (P1, P2, P7): the foot's counts, the way back to ViD's recommendations, the send held back
      const c = tally(s, m)
      const foot = footLine(c)
      const readSec = s.sections.find(x => x.kind === 'text' && !x.empty)
      const anyBack = s.sections.some(x => restorable(x, m))
      const can = sendable(s, v.here)
      const send = () => {
        void sendIt($)
      }
      const sendOr = (k: string) =>
        c.alone ? (
          <Text key={`${k}-held`} size="footnote" weight="semibold" color="claude">
            {aloneLine(c.alone)}
          </Text>
        ) : (
          <Button key={k} variant="primary" {...(k === 'send' ? { hotkey: 's' } : {})} onPress={send}>
            {s.send}
          </Button>
        )

      // FB-5 A1: an item pressed while all is drawn is on show when that press makes the sitting too long to draw whole
      const keepOn = (sec: FaceSection, it: FaceItem, x: Marks): Marks => (per === Infinity && sec.items.length > 20 ? { ...x, part: { ...x.part, [sec.id]: sec.items.indexOf(it) } } : x)
      const inParts = s.sections.some(x => !x.empty && (answerable(x) || x.kind === 'decided') && x.items.length > per)
      const forAll = inParts ? (
        <Text size="footnote" weight="semibold" color="claude">
          Not every item is on show: each list says which part is. Send is for all of them, the parts not shown too.
        </Text>
      ) : null

      const waits = (
        <Box flexDirection="column" gap={1} padding={2} backgroundColor={TINT.claude}>
          <Box flexDirection="row" gap={1}>
            {dot('claude')}
            <Text size="caption" weight="semibold" color="claude">
              Waits on you
            </Text>
          </Box>
          <Text size="heading" weight="semibold" tabular>
            {foot}
          </Text>
          {readSec ? subtle(`Also to read, below: ${readSec.title.charAt(0).toLowerCase() + readSec.title.slice(1)}.`) : null}
          {forAll}
          <Box flexDirection="row" gap={1} flexWrap="wrap" paddingTop={1}>
            {sendOr('send')}
            {anyBack ? (
              <Button key="as-recommended" hotkey="a" onPress={() => set(x => asRecommended(s, x))}>
                All as recommended
              </Button>
            ) : null}
          </Box>
          {m.refused ? (
            <Text size="footnote" color="warning">
              Not sent: {m.refused}. Press send again when the chat is free.
            </Text>
          ) : null}
          {subtle(can.ok ? 'Nothing is sent until you press send. Each answer starts at ViD’s recommendation; change any you disagree with.' : 'This is not the conversation where ViD asked: send puts your answers in the message box, for you to send.', 'caption')}
        </Box>
      )

      // usability (P1, P7): beside each item, where it stands against what it started at
      const where = (sec: FaceSection, it: FaceItem) => {
        const words: string[] = []
        if (isAlone(sec, it)) words.push('Asked on its own')
        else if (!m.a[mk(sec, it)]) words.push('Needs your answer')
        else if (startOf(sec, it).a && atStart(sec, it, m)) words.push("ViD's recommendation")
        if (it.norecommend) words.push('ViD has no recommendation')
        return words.map(w => (
          <Text size="caption" weight="semibold" color={w === 'Needs your answer' || w === 'Asked on its own' ? 'claude' : 'subtle'}>
            {w}
          </Text>
        ))
      }

      const drawQ = (sec: FaceSection, q: FaceItem) => {
        const k = mk(sec, q)
        const lone = isAlone(sec, q)
        const val = m.a[k] ?? ''
        const open = m.open[k] === true
        const has = (id: string) => sec.acts.some(a => a.id === id)
        return (
          <Box key={`q-${k}`} flexDirection="column" gap={1} padding={2} borderStyle="round" borderColor={LINE}>
            <Box flexDirection="row" gap={1}>
              {dot(val ? 'success' : 'claude')}
              <Box flexDirection="column" flexShrink={1}>
                {m.ids ? subtle(q.id, 'caption') : null}
                <Text weight="semibold">{q.text}</Text>
                {/* usability (P7): which clause of the rule, so two clauses of one rule are told apart with the ids hidden */}
                {sec.kind === 'alone' && /~[0-9]+$/.test(q.id) ? subtle(`Clause ${q.id.replace(/^.*~/, '')} of this rule`) : null}
                {shown(q.detail, m.ids).map(d => subtle(d))}
                {where(sec, q)}
                {lookWhy(q)}
              </Box>
            </Box>
            {critics(sec, q)}
            {has('choose') && q.choices.length ? (
              <Box flexDirection="column" gap={1}>
                {q.choices.map((ch, i) => {
                  const sel = val === 'choose:' + ch
                  return (
                    <Button key={`${k}-c${i}`} variant={sel ? 'primary' : 'secondary'} onPress={() => set(x => marked(x, sec, q, 'choose:' + ch))}>
                      {sel ? '◉' : '○'} {ch}
                      {ch === q.recommend && !lone ? (
                        <Text size="caption" weight="semibold" color={sel ? undefined : 'claude'}>
                          {'  '}Recommended
                        </Text>
                      ) : null}
                    </Button>
                  )
                })}
              </Box>
            ) : null}
            {q.recommend && (lone || !(has('choose') && q.choices.length)) ? (
              <Text size="footnote" color="claude">
                {lone ? `ViD suggests: ${q.recommend}` : `ViD recommends: ${q.recommend}`}
              </Text>
            ) : null}
            {val === 'own' && !open ? (
              <Box flexDirection="column" paddingX={1} paddingY={1} backgroundColor={TINT.claude} borderStyle="round" borderColor="claude">
                <Text size="caption" weight="semibold" color="claude">
                  ✓ Your answer
                </Text>
                <Text>{m.w[k] ?? ''}</Text>
              </Box>
            ) : null}
            {open ? (
              <Input
                key={`${k}-words`}
                rows={2}
                value={m.w[k] ?? ''}
                placeholder="Your answer, in your own words"
                submitLabel="Use this"
                onSubmit={val2 => {
                  if (val2.trim()) set(x => ({ ...x, a: { ...x.a, [k]: 'own' }, w: { ...x.w, [k]: val2 }, open: { ...x.open, [k]: false } }))
                }}
              />
            ) : null}
            <Box flexDirection="row" gap={2} flexWrap="wrap">
              {has('own') ? (
                <Button key={`${k}-write`} plain onPress={() => set(x => keepOn(sec, q, { ...x, open: { ...x.open, [k]: !x.open[k] } }))}>
                  <Text size="footnote" color="subtle">
                    {open ? 'Cancel' : val === 'own' ? 'Change my answer' : 'Write my own answer'}
                  </Text>
                </Button>
              ) : null}
              {sec.acts
                .filter(a => a.id === 'pick' || a.id === 'skip')
                .map(a => (
                  <Button key={`${k}-${a.id}`} plain onPress={() => set(x => marked(x, sec, q, a.id))}>
                    <Text size="footnote" color={val === a.id ? 'claude' : 'subtle'} weight={val === a.id ? 'semibold' : 'regular'}>
                      {val === a.id ? `✓ ${a.id === 'pick' ? 'ViD picks' : 'Skipped'}` : a.label}
                    </Text>
                  </Button>
                ))}
            </Box>
          </Box>
        )
      }

      // usability (P10): a finding about an item is drawn under it, as ViD's critic, with its own buttons
      const bes = besides(s)
      const critics = (sec: FaceSection, it: FaceItem) => (bes.at[mk(sec, it)] ?? []).map(f => drawRow(f.sec, f.item, true))
      const drawRow = (sec: FaceSection, x: FaceItem, note: boolean): unknown => {
                const xk = mk(sec, x)
                const val = m.a[xk] ?? ''
                const act = sec.acts.find(k => k.id === val)
                const struck = val === 'cut'
                return (
                  <Box key={`row-${xk}`} flexDirection="column" gap={1} paddingX={2} paddingY={1} backgroundColor={act ? FILL : undefined}>
                    <Box flexDirection="column">
                      {note ? <Text size="caption" weight="semibold" color="claude">ViD's critic:</Text> : null}
                      {m.ids ? subtle(x.id, 'caption') : null}
                      <Text strikethrough={struck} color={struck ? 'subtle' : undefined}>
                        {x.text}
                      </Text>
                      {shown(x.detail, m.ids).map(d => subtle(d))}
                      {x.recommend ? (
                        <Text size="caption" weight="medium" color="claude">
                          {isAlone(sec, x) ? `ViD suggests: ${x.recommend}` : `ViD suggests ${x.recommend.charAt(0).toLowerCase() + x.recommend.slice(1)}`}
                        </Text>
                      ) : null}
                      {sec.kind === 'decided' ? null : where(sec, x)}
                      {lookWhy(x)}
                    </Box>
                    <Box flexDirection="row" flexWrap="wrap" gap={1}>
                      {sec.acts.map(k => {
                        const sel = val === k.id
                        return (
                          <Button key={`${xk}-${k.id}`} onPress={() => set(y => keepOn(sec, x, marked(y, sec, x, k.id)))}>
                            <Text color={sel ? (TONE[k.id] ?? 'suggestion') : 'inactive'}>{sel ? '●' : '○'}</Text> <Text weight={sel ? 'semibold' : 'regular'}>{k.label}</Text>
                          </Button>
                        )
                      })}
                    </Box>
                    {act?.words ? (
                      <Input key={`${xk}-words`} rows={2} value={m.w[xk] ?? ''} placeholder="In your own words" submitLabel="Use this" onSubmit={val2 => set(y => ({ ...y, w: { ...y.w, [xk]: val2 } }))} />
                    ) : null}
                    {note ? null : critics(sec, x)}
                  </Box>
                )
      }

      // 0.26.10.29.6 (S10): where ViD points, one heading above the pointed items and one above the rest; the sitting's
      // order is kept (the pointed items come first in it) and nothing is folded or hidden
      const pointed = (sec: FaceSection, items: FaceItem[], draw: (x: FaceItem) => unknown): unknown[] => {
        if (!sec.items.some(x => x.look)) return items.map(draw)
        const head = (t: string) => (
          <Box key={`${sec.id}-head-${t}`} paddingX={2} paddingTop={1}>
            <Text size="caption" weight="semibold" color={t === 'Look here first' ? 'claude' : 'subtle'}>
              {t}
            </Text>
          </Box>
        )
        const out: unknown[] = []
        let rest = false
        items.forEach((x, i) => {
          if (i === 0 && x.look) out.push(head('Look here first'))
          if (!x.look && !rest) {
            rest = true
            out.push(head('The rest, as recommended'))
          }
          out.push(draw(x))
        })
        return out
      }
      const lookWhy = (x: FaceItem) =>
        x.look ? (
          <Text size="caption" weight="semibold" color="claude">
            {x.look}
          </Text>
        ) : null

      // the items of a section's part on show, and the way to the others; nothing of it when all are
      const partOf = (sec: FaceSection, all: FaceItem[]) => {
        if (all.length <= per) return { some: all, bar: (_: string): unknown => null }
        const at = Math.min(Math.floor((m.part?.[sec.id] ?? 0) / per), Math.ceil(all.length / per) - 1)
        const some = all.slice(at * per, (at + 1) * per)
        const to = (k: string, words: string, n: number) => (
          <Button key={k} plain onPress={() => set(x => ({ ...x, part: { ...x.part, [sec.id]: n } }))}>
            <Text size="footnote" weight="medium" color="suggestion">
              {words}
            </Text>
          </Button>
        )
        const bar = (k: string): unknown => (
          <Box key={`${sec.id}-part-${k}`} flexDirection="row" flexWrap="wrap" gap={2}>
            <Text size="footnote" weight="semibold" tabular>
              {`${at * per + 1} to ${at * per + some.length} of ${all.length}`}
            </Text>
            {at > 0 ? to(`${sec.id}-earlier-${k}`, 'Earlier', (at - 1) * per) : null}
            {(at + 1) * per < all.length ? to(`${sec.id}-later-${k}`, 'Later', (at + 1) * per) : null}
          </Box>
        )
        return { some, bar }
      }
      const drawList = (sec: FaceSection) => {
        const n = sec.items.length
        const decided = sec.kind === 'decided'
        const left = n - sec.items.filter(x => m.a[mk(sec, x)]).length
        const only = m.only[sec.id] === true
        // usability (P10): "only unmarked" keeps an item whose critic's note still needs an answer
        const open = (x: FaceItem) => !m.a[mk(sec, x)] || (bes.at[mk(sec, x)] ?? []).some(f => !m.a[mk(f.sec, f.item)])
        const vis = sec.items.filter(x => !bes.placed.has(mk(sec, x)) && (!only || open(x)))
        const part = partOf(sec, vis)
        const noteOpen = m.noteOpen[sec.id] === true
        return (
          <Box flexDirection="column" gap={1}>
            {!decided && n >= 4 ? (
              <Box flexDirection="row" flexWrap="wrap" gap={2} justifyContent="space-between">
                <Box flexDirection="row" flexWrap="wrap" gap={2}>
                  {sec.acts.map(a => (
                    <Box flexDirection="row" gap={1}>
                      {dot(TONE[a.id] ?? 'suggestion')}
                      <Text size="footnote" color="subtle" tabular>
                        {a.label} {sec.items.filter(i => m.a[mk(sec, i)] === a.id).length}
                      </Text>
                    </Box>
                  ))}
                  <Box flexDirection="row" gap={1}>
                    {dot('inactive', false)}
                    <Text size="footnote" color="subtle" tabular>
                      Not marked {left}
                    </Text>
                  </Box>
                </Box>
                <Button key={`${sec.id}-only`} plain {...(sec.id === filterList(s) ? { hotkey: 'u' } : {})} onPress={() => set(x => ({ ...x, only: { ...x.only, [sec.id]: !x.only[sec.id] } }))}>
                  <Text size="footnote" weight="medium" color="suggestion">
                    {only ? `Show all ${n}` : `Show only unmarked (${left})`}
                  </Text>
                </Button>
              </Box>
            ) : null}
            {part.bar('top')}
            <Box flexDirection="column" borderStyle="round" borderColor={LINE}>
              {pointed(sec, part.some, x => drawRow(sec, x, false))}
              {vis.length === 0 ? <Box padding={2}>{subtle('Every item is marked.')}</Box> : null}
              {n >= 10 ? (
                <Box flexDirection="row" flexWrap="wrap" justifyContent="space-between" gap={1} paddingX={2} paddingY={1} backgroundColor={FILL}>
                  <Text size="footnote" color="subtle" tabular>
                    {foot}
                  </Text>
                  {forAll}
                  {sendOr(`${sec.id}-send`)}
                </Box>
              ) : null}
            </Box>
            {part.bar('foot')}
            {!noteOpen ? (
              <Button key={`${sec.id}-note`} plain onPress={() => set(y => ({ ...y, noteOpen: { ...y.noteOpen, [sec.id]: true } }))}>
                <Text size="footnote" color="subtle">
                  {m.note[sec.id] ? `Your note: ${m.note[sec.id]}` : sec.id === 'contract' ? 'Merge two, add one, or say anything else about this list' : 'Add a note on this list, in your own words'}
                </Text>
              </Button>
            ) : (
              <Input key={`${sec.id}-note-text`} rows={2} value={m.note[sec.id] ?? ''} placeholder="In your own words" submitLabel="Keep this note" onSubmit={val2 => set(y => ({ ...y, note: { ...y.note, [sec.id]: val2 }, noteOpen: { ...y.noteOpen, [sec.id]: false } }))} />
            )}
          </Box>
        )
      }

      let readSeen = false
      const answers = (x: FaceSection) => answerable(x) || x.kind === 'decided'
      const lastAnswer = s.sections.reduce((at, x, i) => (answers(x) && !x.empty ? i : at), -1)
      const empties = s.sections.filter(x => x.empty)
      const drawSection = (sec: FaceSection, idx: number) => {
        if (sec.empty) return null
        const asked = partOf(sec, sec.items)
        let countLine = ''
        if (sec.kind === 'questions' || sec.kind === 'alone') countLine = `${sec.items.filter(q => m.a[mk(sec, q)]).length} of ${sec.items.length} answered`
        else if (sec.kind === 'decided') {
          const k = sec.items.filter(x => m.a[mk(sec, x)]).length
          countLine = k ? `${k} changed · the rest stand` : 'All stand unless you change one'
        } else if (needsAnswer(sec)) countLine = `${sec.items.filter(x => m.a[mk(sec, x)]).length} of ${sec.items.length} marked`
        // the "To read" line once, after the last thing to answer; a read-only section above it is captioned
        const readOnly = !answers(sec)
        const readStart = readOnly && idx > lastAnswer && !readSeen
        if (readStart) readSeen = true
        const readCaption = readOnly && idx < lastAnswer
        return (
          <Box key={`sec-${sec.id}`} flexDirection="column" gap={1}>
            {readStart ? (
              <Box flexDirection="row" gap={1} paddingBottom={1}>
                <Text size="caption" weight="semibold" color="subtle">
                  To read
                </Text>
                {pic(`<svg xmlns="http://www.w3.org/2000/svg" width="${Math.max(120, px - 80)}" height="12" viewBox="0 0 ${Math.max(120, px - 80)} 12"><line x1="0" y1="6.5" x2="${Math.max(120, px - 80)}" y2="6.5" stroke="${INK.subtle}" stroke-opacity="0.35"/></svg>`, '')}
              </Box>
            ) : null}
            {readCaption ? subtle('To read', 'caption') : null}
            <Box flexDirection="row" flexWrap="wrap" justifyContent="space-between" columnGap={2}>
              <Text size="heading" weight="semibold">
                {sec.kind === 'objections' && sec.items.some(x => bes.placed.has(mk(sec, x))) ? `${sec.title}: ${sec.items.filter(x => !bes.placed.has(mk(sec, x))).length} here, ${sec.items.filter(x => bes.placed.has(mk(sec, x))).length} beside what they are about.` : sec.title}
              </Text>
              {countLine && !sec.empty ? (
                <Text size="footnote" color="subtle" tabular>
                  {countLine}
                </Text>
              ) : null}
            </Box>
            {/* usability (P2): back to ViD's recommendations in one press, while one of them is changed */}
            {restorable(sec, m) ? (
              <Button key={`${sec.id}-as-recommended`} plain onPress={() => set(x => asRecommended(s, x, sec.id))}>
                <Text size="footnote" weight="medium" color="suggestion">
                  As recommended
                </Text>
              </Button>
            ) : null}
            {!sec.empty && (sec.kind === 'questions' || sec.kind === 'alone') ? <Box flexDirection="column" gap={1}>{asked.bar('top')}{pointed(sec, asked.some, q => drawQ(sec, q))}{asked.bar('foot')}</Box> : null}
            {!sec.empty && (sec.kind === 'list' || sec.kind === 'objections' || sec.kind === 'decided') ? drawList(sec) : null}
            {!sec.empty && sec.kind === 'figures' ? (
              <Box flexDirection="column" gap={1} paddingX={2} paddingY={1} backgroundColor={FILL}>
                {sec.items.map(r => {
                  const label = r.text.charAt(0).toUpperCase() + r.text.slice(1)
                  // a short figure sits on the right; a long one reads under its label
                  return r.value.length <= 24 ? (
                    <Box flexDirection="row" justifyContent="space-between" gap={2}>
                      <Text size="footnote" color="subtle">
                        {label}
                      </Text>
                      <Text weight="semibold" tabular>
                        {r.value}
                      </Text>
                    </Box>
                  ) : (
                    <Box flexDirection="column">
                      <Text size="footnote" color="subtle">
                        {label}
                      </Text>
                      <Text size="footnote">{r.value}</Text>
                    </Box>
                  )
                })}
              </Box>
            ) : null}
            {!sec.empty && sec.kind === 'text' ? (
              <Box flexDirection="column" gap={1}>
                {sec.items.map(p => (
                  <Box flexDirection="column">
                    <Text size="caption" weight="semibold" color="subtle">
                      {p.text}
                    </Text>
                    {shown(p.detail, m.ids).map(d => (
                      <Text>{d}</Text>
                    ))}
                  </Box>
                ))}
              </Box>
            ) : null}
          </Box>
        )
      }

      // what waits on the person stands first (R21); the sections keep ViD's order (R9)
      body = (
        <Box flexDirection="column" gap={3}>
          {/* usability (P9): the pages due at this stop, named first */}
          {st && st.pages.some(p => p.stops.includes(s.stop)) ? (
            <Text weight="semibold">{`Read it whole first: ${st.pages.filter(p => p.stops.includes(s.stop)).map(p => p.title).join(', ')}`}</Text>
          ) : null}
          {waits}
          {s.sections.map((x, i) => drawSection(x, i))}
          {empties.length ? subtle(`Nothing at this ${s.sitting === 'interview' ? 'sitting' : 'pause'}: ${empties.map(x => x.title.charAt(0).toLowerCase() + x.title.slice(1)).join('; ')}.`) : null}
          <Button key="ids" plain onPress={() => set(x => ({ ...x, ids: !x.ids }))}>
            <Text size="footnote" color="subtle">
              {m.ids ? "Hide ViD's ids" : "Show ViD's ids"}
            </Text>
          </Button>
        </Box>
      )
    }

    const whole = (
      <Box flexDirection="column" gap={3} padding={2}>
        {/* usability (P12): the sitting's phrase, the panel's first line while it waits */}
        {mode === 'sitting' && s && s.ready ? (
          <Text size="heading" weight="semibold" color="claude">
            {s.ready}
          </Text>
        ) : null}
        {head}
        {body}
        {vnote ? subtle(vnote, 'caption') : null}
      </Box>
    )
    return whole
    }
    // past the app's bounds it would draw nothing and say "nothing to show yet" (FB-5 A1)
    for (const per of mode === 'sitting' || mode === 'drafting' ? [Infinity, 40, 20, 10, 5, 2, 1] : [Infinity]) {
      const whole = drawWhole(per)
      if (fits(whole, WHOLE)) return whole
    }
    const fold = async () => {
      set(x => ({ ...x, open: {}, noteOpen: {}, ids: false, raw: false }))
      await mark($, x => ({ ...x, shown: {}, open: '', shut: true }))
    }
    return (
      <Box flexDirection="column" gap={3} padding={2}>
        {state(ICON.problem, 'This panel is too long for the app to draw', 'Your answers here are kept. What is unfolded can be folded, or carry on in the chat.', '')}
        <Button key="fold" variant="primary" onPress={fold}>
          Fold everything and draw it again
        </Button>
      </Box>
    )
  })
}
