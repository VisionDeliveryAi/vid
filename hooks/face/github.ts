import type { EngineInterface } from 'claude-code'

import type { Console, Desk, Live, LiveSrc, LiveView, Made, Round } from './types'
import { parseConsole, savedAt } from './consolemodel'
import { readConsole } from './kept'

// LIVE-PANELS §6, §7 and §10: what the panel reads on GitHub, and the only file of the panel's that starts a program. It starts three, each
// a reader: `gh api` with no method, field or input given, so a read; `wsl -e gh api`, the same on Windows; and, in an engineer's watch
// folder, `checks/watch.sh refresh`, which reads GitHub and writes that folder's own .vid-watch. It writes no file, posts nothing and takes
// no lock: ViD's lock branch is only read, to follow records that moved. What gh or the script prints is never shown, kept or logged: an
// answer gives its status, four of its headers and its body, and every word said of a failure is this file's own.

// each read's limit; the minute between rounds, and five with few calls left or no sign-in; the lock and the repository itself are asked
// each ten; a round that never ended (the module loaded again under it) is given up
const LIMIT = 20000
const MINUTE = 60000
const FIVE = 300000
const TEN = 600000
const FEW = 1000
const REFRESH = 300000
const HOUR = 3600000
// gh by name, then where an app started from the desktop, with no shell's path, finds it; then Windows' Linux
const GH = [['gh'], ['/opt/homebrew/bin/gh'], ['/usr/local/bin/gh'], ['wsl', '-e', 'gh']]
const CONSOLE = 'vid-state/console'
const LOCK = 'vid-state/lock'
const VIEW = 'vid-dev/view-'

export const blankLive = (): Live => ({
  of: '', from: '', bin: 0, busy: 0, tried: 0, good: 0, next: 0, fault: '', wait: 0, few: false, lockAt: 0, repoAt: 0, repoOk: false,
  consoleTag: '', console: null, code: '', listTag: '', list: null, views: {},
})
export const blankMade = (): Made => ({ at: 0, state: '' })

// a repository's name, the one thing from a settings file, a note, a posted file or the person that goes in a call
export const repoName = (s: string): string => {
  const m = /^([A-Za-z0-9][A-Za-z0-9-]*)\/([A-Za-z0-9._-]+)$/.exec(s)
  return m && m[2] !== '.' && m[2] !== '..' ? s : ''
}
// a DevAgent's token from its name, as ViD derives it: its bytes lower-cased, each but a letter, a digit or - as -, forty of them; none
// for a name with no letter or digit
export function tokenOf(name: string): string {
  let t = ''
  for (const ch of name) {
    if (/[A-Za-z0-9-]/.test(ch)) t += ch.toLowerCase()
    else {
      const p = ch.codePointAt(0) ?? 0
      t += '-'.repeat(p < 0x80 ? 1 : p < 0x800 ? 2 : p < 0x10000 ? 3 : 4)
    }
  }
  t = t.slice(0, 40)
  return /[a-z0-9]/.test(t) ? t : ''
}
// a key's first line in a settings file or a watch note, as the scripts read it
export const keyIn = (text: string, key: string): string => new RegExp(`^${key}:[ \\t]*(.*)$`, 'm').exec(text)?.[1]!.trim() ?? ''

export const sourceOf = (s: LiveSrc): string => `${s.kind} ${s.records} ${s.code}`
// what was read stands for this source alone
export const liveFor = (s: LiveSrc | null | undefined, g: Live): Live => (s && g.of === sourceOf(s) ? g : blankLive())

// LIVE-PANELS §8: a round's own marks, which nothing draws: kept as it goes, beside what is drawn of it, and put together again for the next
export const roundOf = (g: Live): Round => ({
  of: g.of, from: g.from, bin: g.bin, busy: g.busy, tried: g.tried, next: g.next, lockAt: g.lockAt, repoAt: g.repoAt, repoOk: g.repoOk, consoleTag: g.consoleTag, code: g.code, listTag: g.listTag, list: g.list,
})
export const blankRound = (): Round => roundOf(blankLive())
export function wholeOf(s: LiveSrc, drawn: Live, r: Round): Live {
  const g = drawn.of === sourceOf(s) ? drawn : { ...blankLive(), bin: drawn.bin, of: sourceOf(s), from: s.records }
  return r.of === g.of ? { ...g, ...r } : { ...g, busy: 0 }
}
// whether one state of the reading is drawn otherwise than another: each time of it by the minute it is said in
export function drawsOther(a: Live, b: Live): boolean {
  const min = (t: number) => Math.floor(t / MINUTE)
  const views = (g: Live) => Object.entries(g.views)
  const said = (g: Live) => [g.of, !g.tried, !g.good, min(g.good || (g.console ? g.tried : 0)), g.fault, min(g.wait), g.few, Object.keys(g.list ?? { none: 1 }).join()].join('|')
  // the same words answered again make another value of the same copy
  const copy = a.console !== b.console && JSON.stringify(a.console) !== JSON.stringify(b.console)
  return said(a) !== said(b) || copy || views(a).length !== views(b).length || views(a).some(([t, v]) => v.file !== b.views[t]?.file || v.sha !== b.views[t]?.sha || v.bad !== b.views[t]?.bad)
}

type Answer = { kind: 'ok' | 'same' | 'missing' | 'shut' | 'empty' | 'slow' | 'connection' | 'github' | 'wait' | 'signin'; body: string; tag: string; left: number; until: number }
const ended = (kind: Answer['kind'], left = -1, until = 0): Answer => ({ kind, body: '', tag: '', left, until })

// gh api -i prints the answer's first line, its headers, a blank line and its body: the first line decides, not the exit code, which is
// the same for "not changed", a refusal and no connection
export function answerOf(out: string, exit: number, now: number): Answer {
  const m = /^HTTP\/[0-9.]+ (\d{3})/.exec(out)
  if (!m) return ended(exit === 4 ? 'signin' : 'connection')
  const gap = /\r?\n\r?\n/.exec(out)
  const head = gap ? out.slice(0, gap.index) : out
  const of = (k: string): string => new RegExp(`^${k}:[ \\t]*(.*?)\\r?$`, 'im').exec(head)?.[1] ?? ''
  const num = (k: string): number => (/^\d+$/.test(of(k)) ? Number(of(k)) : -1)
  const status = Number(m[1]), left = num('x-ratelimit-remaining'), reset = num('x-ratelimit-reset')
  // the last call there was: what it read counts, and nothing more is read before the time GitHub gives
  const until = left === 0 && reset * 1000 > now ? reset * 1000 : 0
  // an answer that began and did not come whole ends gh with a fault
  if (status === 200 && exit !== 0) return ended('connection', left)
  if (status === 200) return { kind: 'ok', body: gap ? out.slice(gap.index + gap[0].length) : '', tag: /^[\x20-\x7e]+$/.test(of('etag')) ? of('etag') : '', left, until }
  if (status === 304) return ended('same', left, until)
  if (status === 401) return ended('signin', left)
  if (status === 403 || status === 429) {
    const after = of('retry-after')
    // no time given, or one not in seconds: a minute
    if (after) return ended('wait', left, now + (/^\d+$/.test(after) ? Number(after) * 1000 : MINUTE))
    if (left === 0 && reset > 0) return ended('wait', left, Math.max(reset * 1000, now + MINUTE))
    return status === 429 || left === 0 ? ended('wait', left, now + MINUTE) : ended('shut', left)
  }
  if (status === 404) return ended('missing', left)
  if (status === 409) return ended('empty', left)
  return ended('github', left)
}

// one read, at most LIMIT: gh as it was last started, else each way in turn; one that cannot start at all rejects at once, one that does
// not answer in time when its time is up
async function ask($: EngineInterface, g: Live, path: string, accept: string, tag: string): Promise<Answer> {
  const rest = ['api', '-i', '-H', `Accept: ${accept}`, ...(tag ? ['-H', `If-None-Match: ${tag}`] : []), path]
  for (const i of [g.bin, ...GH.map((_, k) => k).filter(k => k !== g.bin)]) {
    const t0 = await $.clock.now()
    try {
      const r = await $.process.run([...GH[i]!, ...rest], { timeoutMs: LIMIT })
      const a = answerOf(r.stdout, r.exitCode, await $.clock.now())
      // a shell's "no such program", from the one way that goes through another
      if (GH[i]!.length > 1 && a.kind === 'connection' && r.exitCode === 127) continue
      g.bin = i
      if (a.left >= 0) g.few = a.left < FEW
      g.wait = a.until
      // an answer cut short is no answer
      return a.kind === 'ok' && r.isStdoutTruncated ? { ...a, body: '', tag: '' } : a
    } catch {
      if ((await $.clock.now()) - t0 >= LIMIT - 1000) {
        g.bin = i
        return ended('slow')
      }
    }
  }
  return ended('signin')
}
const RAW = 'application/vnd.github.raw+json'
const JSON_ = 'application/vnd.github+json'
async function fileAt($: EngineInterface, g: Live, repo: string, name: string, branch: string, tag: string): Promise<Answer> {
  return ask($, g, `repos/${repo}/contents/${name}?ref=${branch}`, RAW, tag)
}

// a kind that ends the round: nothing more is asked of GitHub until the next
const stops = (a: Answer): a is Answer & { kind: 'slow' | 'connection' | 'github' | 'wait' | 'signin' } => ['slow', 'connection', 'github', 'wait', 'signin'].includes(a.kind)

// the DevAgents whose views are read: those ViD's console names, or the reader's own
const wanted = (s: LiveSrc, c: Console | null): string[] => (s.kind === 'dev' ? [s.name] : c?.vid ? c.vid.devagents.map(x => x.name) : []).map(tokenOf).filter(Boolean)

// One round, one read after another: ViD's console (the records' lock, each ten minutes; the posted file), then the list of the DevAgents'
// view branches in the code repository and each view whose commit moved. `local` is this folder's own copy, for the code repository and the
// DevAgents it names while GitHub gives no console. What was read before stays through every failure. `keep` stores the round as it goes, told
// whether it is drawn otherwise than when last told so, or than it was drawn before the round.
export async function readRound($: EngineInterface, s: LiveSrc, was: Live, local: Console | null, keep: (g: Live, draws: boolean) => Promise<void>): Promise<void> {
  const now = await $.clock.now()
  const g: Live = { ...was }
  let drawn = was
  const kept = async () => {
    const draws = drawsOther(drawn, g)
    if (draws) drawn = { ...g }
    await keep({ ...g }, draws)
  }
  g.tried = now
  g.wait = 0
  let fault: Live['fault'] = ''
  // kept as it goes: still under way, as of now
  const hold = async () => {
    g.busy = await $.clock.now()
    await kept()
  }
  const end = async (a?: Answer) => {
    if (a) fault = a.kind as Live['fault']
    if (!fault) g.good = now
    g.fault = g.wait ? 'wait' : fault
    g.next = g.wait || (fault === 'signin' || g.few ? now + FIVE : now + MINUTE)
    g.busy = 0
    await kept()
  }
  if (s.kind !== 'dev') {
    if (now - g.lockAt >= TEN) {
      // at most three places: a lock that says the records moved is read at the new one, also while a console stands at the old
      for (let hop = 0; hop < 3; hop++) {
        const a = await fileAt($, g, g.from, 'lock', LOCK, '')
        if (stops(a)) return end(a)
        const to = a.kind === 'ok' ? repoName(/^session: the-records-moved-to-(\S+)[ \t\r]*$/m.exec(a.body)?.[1] ?? '') : ''
        if (!to || to === g.from) break
        Object.assign(g, { from: to, consoleTag: '', repoAt: 0 })
      }
      g.lockAt = now
    }
    const a = await fileAt($, g, g.from, 'console.json', CONSOLE, g.consoleTag)
    if (stops(a)) return end(a)
    if (a.kind === 'ok') {
      const p = readConsole(a.body)
      if (p.value?.vid) Object.assign(g, { console: p.value, consoleTag: a.tag })
      else fault = 'form'
    } else if (a.kind !== 'same') {
      g.consoleTag = ''
      if (a.kind === 'shut') fault = 'closed'
      else {
        // not found: is it the branch, or the repository?
        if (!g.repoAt || now - g.repoAt >= TEN) {
          const b = await ask($, g, `repos/${g.from}`, JSON_, '')
          if (stops(b)) return end(b)
          Object.assign(g, { repoAt: now, repoOk: b.kind === 'ok' })
        }
        fault = g.repoOk ? 'unposted' : 'closed'
      }
    }
    if (a.kind === 'ok' || a.kind === 'same') g.repoAt = 0
    await hold()
  }
  const shown = g.console ?? local
  const code = repoName(shown?.vid?.repo ?? '') || s.code
  if (code !== g.code) Object.assign(g, { code, listTag: '', list: null, views: {} })
  if (!code) return end()
  const l = await ask($, g, `repos/${code}/git/matching-refs/heads/${VIEW}`, JSON_, g.list ? g.listTag : '')
  if (stops(l)) return end(l)
  if (l.kind === 'ok') {
    const list = listOf(l.body)
    if (!list) return end(ended('github'))
    Object.assign(g, { list, listTag: l.tag })
  } else if (l.kind === 'empty') Object.assign(g, { list: {}, listTag: '' })
  else if (l.kind !== 'same') {
    // the repository not found or not opened: what was read of it before stays
    g.listTag = ''
    if (s.kind === 'dev') fault = 'closed'
    return end()
  }
  const list = g.list
  if (list) g.views = Object.fromEntries(Object.entries(g.views).filter(([t]) => list[t]))
  for (const t of list ? wanted(s, shown) : []) {
    const had = g.views[t]
    if (!list![t] || had?.sha === list![t]) continue
    const a = await fileAt($, g, code, 'view.json', `${VIEW}${t}`, '')
    if (stops(a)) return end(a)
    if (a.kind !== 'ok') {
      await hold()
      continue
    }
    const p = readConsole(a.body)
    const good = p.value && !p.value.vid ? p.value : null
    g.views = { ...g.views, [t]: { sha: list![t]!, file: good ?? had?.file ?? null, bad: !good } }
    await hold()
  }
  return end()
}

// the view branches by their DevAgent's token, or null for an answer that is no list
function listOf(body: string): Record<string, string> | null {
  try {
    const xs: unknown = JSON.parse(body)
    if (!Array.isArray(xs)) return null
    const out: Record<string, string> = {}
    for (const x of xs) {
      const m = /^refs\/heads\/vid-dev\/view-([a-z0-9-]+)$/.exec(String(x?.ref ?? ''))
      if (m && typeof x?.object?.sha === 'string') out[m[1]!] = x.object.sha
    }
    return out
  } catch {
    return null
  }
}

// --- which copy is drawn --------------------------------------------------------------------------------------------------------

const at = (c: Console | null | undefined): number => (c ? Date.parse(c.written) || 0 : -1)
const viewOf = (g: Live, name: string): LiveView | null => {
  const t = tokenOf(name)
  return t && g.list?.[t] ? g.views[t] ?? null : null
}

// ViD's console: GitHub's copy, always, once one was read; this folder's own only while GitHub gives none. Each DevAgent in it by the latest
// time GitHub was read: its own post, ViD's read in the posted console, or the one in this folder's
export function vidShown(g: Live, local: Console | null): { file: Console | null; github: boolean } {
  const c = g.console ?? local
  if (!c?.vid) return { file: c, github: false }
  const devagents = c.vid.devagents.map(x => {
    const own = viewOf(g, x.name)?.file ?? null
    const here = g.console ? local?.vid?.devagents.find(y => y.name === x.name) : undefined
    const best = Math.max(at(own), at(x.file), at(here?.file))
    if (best < 0 || (x.file && at(x.file) === best && at(own) < best)) return x
    if (own && at(own) === best) return { ...x, file: own, why: '', posted: own.notes.saved, read: own.written }
    return here!.file && at(here!.file) === best ? here! : x
  })
  return { file: { ...c, vid: { ...c.vid, devagents } }, github: g.console !== null }
}

// A DevAgent console: the posted view gives the DevAgent's part alone, and only where it was read later than this folder's own file; the
// reader's name, login, lanes, next, cards and form, and above all the right to the Project tab, are the reader's own file's. With no such
// file yet, the DevAgent tab alone
export function devShown(g: Live, s: LiveSrc, local: Console | null): Console | null {
  const v = viewOf(g, local?.name || s.name)?.file ?? null
  if (!v || (local && at(local) >= at(v))) return local
  const me = local ?? { ...parseConsole('{"format":1}').value!, name: s.name, login: s.login, keeps: s.login, lanes: ['not read here yet'], project: s.code, viewOnly: true }
  return {
    ...me, written: v.written, notes: v.notes, stage: v.stage, about: v.about, now: v.now, tickets: v.tickets, agents: v.agents, runs: v.runs, log: v.log, logMore: v.logMore,
    questions: v.questions, questionsMore: v.questionsMore, standIns: v.standIns, board: v.board, counts: { ...v.counts, newForYou: me.counts.newForYou },
  }
}

// PACE-TAB §5: the day the history drawn is known to. ViD posts its console only when it changed, so an old `written` on GitHub's copy is no age:
// that copy is known to the last whole read, the clock's day while the reading goes well. This folder's own, drawn while GitHub gives none, and a
// copy of GitHub's no round read whole, to the day it was written
export function countsTo(g: Live, github: boolean, drawn: Console | null, now: number): number {
  const well = !g.fault && (g.good ? now - g.good < TEN : g.tried > 0)
  return Math.floor((github && well ? now : (github && g.good) || Math.max(0, at(drawn))) / 86400000)
}
// the time a console could not be posted since, as this folder's note says, while its own copy is newer than GitHub's or GitHub has none now; else ""
export const unpostedSince = (g: Live, d: Desk): string => (d.unposted && (g.fault === 'unposted' || at(d.file) > at(g.console)) ? d.unposted : '')

// --- the words ------------------------------------------------------------------------------------------------------------------

const iso = (ms: number): string => new Date(ms).toISOString()
// the console's times are UTC, said as its own are: the minute, with its day when that is another
const when = (t: string | number, now: number): string => `${savedAt(typeof t === 'number' ? iso(t) : t, iso(now))} UTC`

// what a DevAgent's tab says when the list was read and gives no view to draw, by its name; none where there is one
export function noViewWords(g: Live, names: { name: string; read: string }[], now: number, who: string): Record<string, string> {
  const out: Record<string, string> = {}
  for (const x of g.list ? names : []) {
    const v = viewOf(g, x.name)
    if (!x.name || (v && !v.bad) || (!v && g.list![tokenOf(x.name)])) continue
    out[x.name] = `${x.name}: ${v ? 'the view it posted could not be read here' : 'no view posted yet'}${x.read ? `; ${who} read it at ${when(x.read, now)}` : ''}`
  }
  return out
}

// The panel's first line: when GitHub was read and when each part was posted, or why it was not read and what is shown
export function firstLine(g: Live, s: LiveSrc, o: { now: number; local: string; github: boolean; parts: { name: string; at: string }[]; unposted?: string }): { text: string; warm: boolean } {
  const t = (x: string | number) => when(x, o.now)
  const here = o.local ? ` Shown: this folder's copy of ${t(o.local)}.` : ''
  const shown = o.github ? ` Shown: what was read at ${t(g.good || g.tried)}.` : here
  const not = (why: string) => `GitHub could not be read${g.good ? ` since ${t(g.good)}` : ''}: ${why}.${o.github && g.good ? ' Shown: what was read then.' : shown}`
  const warm = (text: string) => ({ text, warm: true })
  if (s.kind !== 'dev' && !s.records) return warm(`This project names no repository for ViD's records.${here}`)
  if (!g.tried || (g.busy && !g.good && !g.fault)) return { text: `GitHub is being read.${shown}`, warm: false }
  switch (g.fault) {
    case 'slow':
      return warm(not('it did not answer in 20 seconds'))
    case 'connection':
      return warm(not('no connection to GitHub'))
    case 'github':
      return warm(not('GitHub has a fault of its own'))
    case 'wait':
      return warm(`GitHub asks this account to wait until ${t(g.wait)}.${shown}`)
    case 'signin':
      return warm(`This computer is not signed in to GitHub (gh).${shown}`)
    case 'closed':
      return warm(`Your GitHub sign-in cannot open ${s.kind === 'dev' ? 'the code repository' : "ViD's records"}. Ask the project's owner.${shown}`)
    case 'unposted':
      if (o.unposted) return warm(`ViD's panel could not be posted to GitHub since ${t(o.unposted)}.${shown}`)
      return warm(`ViD has not posted its panel to GitHub yet.${shown}`)
    case 'form':
      return warm(`ViD's panel on GitHub is of a form this panel cannot read.${shown}`)
  }
  if (o.unposted && g.console) return warm(`ViD's panel could not be posted to GitHub since ${t(o.unposted)}. Shown: GitHub's older copy, of ${t(g.console.written)}.`)
  if (g.few) return { text: `GitHub read ${t(g.good)}, now every 5 minutes: few calls are left this hour`, warm: true }
  const short = (x: string) => (x.length > 40 ? `${x.slice(0, 39)}…` : x)
  const parts = o.parts.slice(0, s.kind === 'dev' ? 1 : 4).map(x => `${short(x.name)} ${savedAt(x.at, iso(o.now))}`)
  const more = o.parts.length - parts.length
  return { text: [`GitHub read ${t(g.good)}`, ...parts, ...(more > 0 ? [`+${more}`] : [])].join(' · '), warm: false }
}
// each part posted on GitHub and when: ViD's console, then each DevAgent's view, in the console's order
export function partsOf(g: Live, s: LiveSrc, c: Console | null): { name: string; at: string }[] {
  const names = s.kind === 'dev' ? [c?.name || s.name] : (c?.vid?.devagents ?? []).map(x => x.name)
  const views = names.map(n => ({ name: n, at: viewOf(g, n)?.file?.written ?? '' })).filter(x => x.at)
  return [...(g.console ? [{ name: 'ViD posted', at: g.console.written }] : []), ...views]
}

// --- the engineer's decision cards (§7) -----------------------------------------------------------------------------------------

// whether the panel makes the cards again now, by age alone: the last made, or started, five minutes ago or more, none running, and GitHub
// asked already, with calls to spare, no wait, a sign-in and a connection (a fault of the panel's own read bars none); and Today or Decisions on show, or no posted view of this DevAgent, or no file yet, or one an hour old
export function dueRefresh(m: Made, g: Live, s: LiveSrc, local: Console | null, tab: string, now: number): boolean {
  if (s.kind !== 'dev' || !(g.good || g.fault) || ['wait', 'signin', 'connection'].includes(g.fault) || g.few) return false
  if (m.at && now - m.at < (m.state === 'running' ? REFRESH + MINUTE : REFRESH)) return false
  const age = local ? now - at(local) : Infinity
  if (age < REFRESH) return false
  return tab === 'today' || tab === 'decisions' || !viewOf(g, local?.name || s.name)?.file || age >= HOUR
}
// the refresh itself, in the watch folder: what it prints is dropped; cannot: no sh here, or it would not start
export async function runRefresh($: EngineInterface, folder: string): Promise<Made['state']> {
  const t0 = await $.clock.now()
  try {
    const r = await $.process.run(['sh', `${$.plugin.root}/checks/watch.sh`, 'refresh'], { cwd: folder, timeoutMs: REFRESH })
    return r.exitCode === 0 ? 'done' : 'failed'
  } catch {
    return (await $.clock.now()) - t0 >= REFRESH - 1000 ? 'failed' : 'cannot'
  }
}
// when the cards were made, on Today and Decisions; where they cannot be made here, their age too
export function madeWords(how: Desk['made'], local: Console, now: number): string {
  const said = `Decisions made at ${when(local.written, now)}`
  if (how !== 'cannot') return said
  const min = Math.max(0, Math.floor((now - at(local)) / MINUTE))
  const [n, w] = min < 60 ? [min, 'minute'] : min < 1440 ? [Math.floor(min / 60), 'hour'] : [Math.floor(min / 1440), 'day']
  return `${said}, ${n} ${w}${n === 1 ? '' : 's'} ago: this computer cannot make them again by itself`
}
