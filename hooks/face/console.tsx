import type { ConsCard, ConsEntry, ConsFields, Console, Desk, Yes } from './types'
import { FAMILIES, FAMILY, FLAG_WORDS, KINDS, PRESETS, SIZES, TESTS, andList, askLine, asOf, byDay, carried, checkLine, decidable, decideLine, draftLine, fieldsFor, formLines, hoursOf, markOf, mdBlocks, modulesOf, nextProbe, notesChip, openable, pageOf, pathWords, prOf, postedLine, probeLine, probeValue, probeWords, routeOf, spans, stageNo, tabOf, tabsOf, ticketCards, today, underWay } from './consolemodel'
import type { MdBlock } from './consolemodel'
import type { Blk, Font, Pb, Run, Tok } from './consolesvg'
import { barSeg, boxed, chain, chipx, col, donel, dot, down, dsec, empty, fade, filterChip, fixed, flow, flRow, font, framed, grid, h4, kv, label, line, mono, nchip, ovl, pbtn, pbtnFont, pill2, pre, preFont, row, rule, sans, sc, stepx, strip, svg, tab, tabFont, table, tagd, tagp, text, tile, wbar, wordsOf } from './consolesvg'
import { MSG_MOST } from './list'
import { WHOLE, drawMessages, fits } from './listdraw'
import { drawPace } from './pacedraw'

// EW-6: the DevAgent console, ported from its approved design: every block the panel's own elements cannot draw as the design does
// is a picture made from the design's markup and CSS (consolesvg.ts), with the desk look's tokens in both themes; what the engineer
// presses is the panel's own Button over that element's picture (a Button holds only words, so the picture is its shape and the
// Button's words sit on it), what they type the panel's Input, what they pick from a list the panel's Select, each where the design
// has it. Each view reads top to bottom, is measured against what the app draws before it is returned and, past it, gives up its
// oldest entries first and says how many are in the chat.

// The window's edge: a Box's border takes one colour for both themes, so the edge is the design's muted token, faint
const EDGE = '#9aa8a159'

type Draw = any
// folder: the folder the file's own paths are from, for the copy read in it; none for a copy read from GitHub (pathWords)
// LIVE-PANELS §6, §7: noView, by a DevAgent's name, what its tab says while it has posted no view; made, when the cards were made
// PACE-TAB: kept, the days the finish date is taken over, as the panel's store holds them for the project; 0 or none for off
export type DeskKit = { kept?: number; upTo?: number; folder?: string; noView?: Record<string, string>; made?: string; Box: Draw; Text: Draw; Button: Draw; Input: Draw; Select: Draw; Link: Draw; pic: (source: string, alt: string) => unknown; cols: number; px: number; now: number }
export type DeskPresses = {
  // a move: the panel's own store, nothing sent
  set: (fn: (d: Desk) => Desk) => Promise<void>
  // an act: one line to the conversation, as the person, then the store as after
  say: (key: string, text: string, after: (d: Desk) => Desk) => Promise<void>
  // PACE-TAB: the finish date's days kept for the project, null for off; nothing sent
  take: (days: number | null) => Promise<void>
}

const famWord = (f: string) => FAMILY[f] ?? f
const cap1 = (s: string) => s.charAt(0).toUpperCase() + s.slice(1)
const flagWords = (k: ConsCard) => k.flags.map(f => ({ s: `${f.n} ${f.words || FLAG_WORDS[f.n] || ''}`.trim(), agent: f.agent }))
// a design colour said in the theme's named colours, for the words the panel's own Text draws
const NAMED: Partial<Record<Tok, string>> = { muted: 'subtle', accent: 'success', ok: 'success', warn: 'warning', hub: 'suggestion' }
const sizeOf = (rem: number) => (rem <= 0.7 ? 'caption' : rem <= 0.84 ? 'footnote' : 'body')

// The lists' budgets (EW-6); at a lean of k each gives up its oldest half, k times over.
const most = (n: number, lean: number) => (lean >= 9 ? 0 : Math.floor(n / 2 ** lean))

// a record page's parts at a width, and each part's picture, kept across draws: a long page is laid out and drawn once, not
// again at every lean and every press that pages it
const PARTS_AT = new Map<string, Blk[]>()
// its tables by what they hold, so a page changed sets again only the tables that changed
const TABLE_AT = new Map<string, Blk>()
const PIC_OF = new WeakMap<Blk, { source: string; alt: string }>()
// a record's part has no id of its own: its words name it, in few characters
const shortOf = (s: string): string => {
  let h1 = 0x811c9dc5
  for (let i = 0; i < s.length; i++) h1 = Math.imul(h1 ^ s.charCodeAt(i), 0x01000193)
  return (h1 >>> 0).toString(36)
}
// the most rows of a record's table one picture holds, and the least before a row may begin the next
const ROWS = 20
const FEWEST = 10
// the most characters one part's picture holds, words and drawing: a part with the panel's frame is well inside one draw
const PART = 100000
const SMALL = 300

export function drawConsole(kit: DeskKit, c: Console, d: Desk, on: DeskPresses): unknown {
  for (let lean = 0; lean <= 9; lean++) {
    const whole = drawAt(kit, c, d, on, lean)
    if (fits(whole, WHOLE)) return whole
  }
  // never blank: the frame, the tabs and one line
  return drawAt(kit, c, d, on, -1)
}

// The one line a console file it cannot draw is said in.
export function drawProblem(kit: DeskKit, problem: string, title = 'ViD · DevAgent console'): unknown {
  const { Box, pic, px } = kit
  const w = Math.max(200, px - 40)
  const b = framed(col([wbar(title, w + 36), framed(line(problem, sans(0.9, 'fg', 600), w, 1.5), { pad: [16, 18, 16, 18] })], 0), { rad: 10, stroke: 'line', fill: 'panel' })
  const source = svg(b, 1)
  return <Box key="problem" flexDirection="column">{pic(source, wordsOf(source).join('\n'))}</Box>
}

function drawAt(kit: DeskKit, c: Console, d: Desk, on: DeskPresses, lean: number): unknown {
  const { Box, Text, Button, Input, Select, pic, px } = kit
  // the window body's width: the pane's, less the body's padding (16px a side) and the edge, with room to spare
  const W = Math.max(240, Math.floor(px - 48))
  const wide = W >= 640
  const auto = c.mode !== 'manual'
  // BL-B5: ViD's console, the same drawing fed from ViD's records; what belongs to one DevAgent alone is left out of it
  const vid = c.vid
  const tabNow = tabOf(c, d)
  const card = d.open ? c.cards.find(k => k.id === d.open) ?? null : null

  // a picture, its alt the words it draws. LIVE-PANELS §8: each piece has a name, its row's or card's own id in it and never its place, so
  // that an entry more above it leaves it the piece it was, and the reader where they were
  const P = (b: Blk, key: string) => {
    const source = svg(b, 0)
    return (
      <Box key={key} flexDirection="row" flexShrink={0}>
        {pic(source, wordsOf(source).join('\n'))}
      </Box>
    )
  }
  // words in the panel's own Text, in a design font
  const words = (s: string, f: Font, key?: string) => (
    <Text key={key} size={sizeOf(f.px / 16)} {...(f.w >= 600 ? { weight: 'semibold' } : {})} {...(f.f === 'm' ? { mono: true } : {})} {...(NAMED[f.c] ? { color: NAMED[f.c] } : {})}>
      {f.up ? s.toUpperCase() : s}
    </Text>
  )
  // a pressable element: its picture, words and all in the design's colours, and over it the panel's plain Button, which holds
  // only words: blank ones (figure spaces, as wide as the picture), so it shows nothing of its own and takes the press
  const unit = (key: string, shape: Blk, press: () => Promise<void>, rows1 = 1) => {
    const source = svg(shape, 0)
    const blank = '\u2007'.repeat(Math.max(1, Math.round(shape.w / 7.5)))
    return (
      <Box key={`u-${key}`} position="relative" flexShrink={0}>
        {pic(source, wordsOf(source).join('\n'))}
        <Box position="absolute" top={0} left={0} right={0} bottom={0} flexDirection="column" alignItems="center" justifyContent="center">
          <Button key={key} plain onPress={press}>
            {Array.from({ length: rows1 }, () => blank).join('\n')}
          </Button>
        </Box>
      </Box>
    )
  }
  // a name for each of a list's entries whose own words name it: the same words again, the second, the third
  const naming = () => {
    const had = new Set<string>()
    return (s: string): string => {
      let name = s
      for (let k = 2; had.has(name); k++) name = `${s}-${k}`
      had.add(name)
      return name
    }
  }
  const moveFn = (fn: (x: Desk) => Desk) => () => on.set(x => ({ ...fn(x), hint: '' }))
  const pb = (key: string, s: string, k: Pb, press: () => Promise<void>) => unit(key, pbtn(s, k), press)
  const pbMove = (key: string, s: string, k: Pb, fn: (x: Desk) => Desk) => pb(key, s, k, moveFn(fn))
  const pbAct = (key: string, s: string, text1: string, after: (x: Desk) => Desk = x => x, k: Pb = '') => pb(key, s, k, () => on.say(d.open || key, text1, after))
  // a press that cannot act yet: it says what is missing and sends nothing
  const pbMissing = (key: string, s: string, why: string, k: Pb = '') => pb(key, s, k, () => on.set(x => ({ ...x, hint: why })))
  const off = (s: string, key: string) => P(pbtn(s, 'off'), key)
  const rowOf = (key: string, xs: unknown[], gap = 1) => (
    <Box key={key} flexDirection="row" flexWrap="wrap" gap={gap} alignItems="center">
      {xs}
    </Box>
  )
  const small = (s: string, tok: Tok = 'fg', rem = 0.85) => text([[s, sans(rem, tok)]], W, 1.55)
  const more = (k: number, how: 'chat' | 'link' = 'chat', rem = 0.8): Blk => (k > 0 ? line(how === 'chat' ? `${k} more in the chat` : `${k} more ›`, sans(rem, how === 'chat' ? 'muted' : 'accent'), W, 1.5) : empty())
  const said = (key: string): Blk => {
    const s = d.said[key]
    if (!s) return empty()
    const first = s.text.split('\n')[0]
    return small(s.how === 'filled' ? `✓ in your message box, for you to send: ${first}` : s.how === 'sending' ? `sending: ${first}` : `✓ sent at ${s.at}: ${first}`, 'muted', 0.8)
  }
  const hint = d.hint ? small(d.hint, 'warn', 0.8) : empty()
  // a line of a box, its leading ticket or step, by its reference and name, in bold as the design draws it
  const bolded = (l: string, names: string[]): Run[] => {
    const hit = names.filter(nm => nm.trim() && l.startsWith(nm)).sort((a, b) => b.length - a.length)[0]
    return hit ? [[hit, sans(0.8, 'fg', 700)], [l.slice(hit.length), sans(0.8)]] : [[l, sans(0.8)]]
  }
  const scope = () => text([[`${c.name ? `DevAgent ${c.name}` : 'DevAgent'} · lanes `, mono(0.74, 'accent')], ...c.lanes.flatMap((l, i): Run[] => [[l, mono(0.74, 'accent', 600)], [i < c.lanes.length - 1 ? ', ' : '', mono(0.74, 'accent')]]), [' · its tickets, plus what reaches every lane (a stand-in, a known limit, a repeated class)', mono(0.74, 'accent')]], W, 1.5)
  // two boxes of one height, side by side (.cols2.eq), or one above the other where narrow
  // the design's tables need 620px (.mock), so two tables sit side by side only where both have it
  const pairs = (a: (w: number) => Blk, b: (w: number) => Blk, eq = true, fr = [1, 1], least = 640): Blk => {
    if (!wide || W < least) return col([a(W), b(W)], 12, W)
    const gap = 18
    const total = fr[0] + fr[1]
    const wa = ((W - gap) * fr[0]) / total, wb = ((W - gap) * fr[1]) / total
    const A = a(wa), B = b(wb)
    if (!eq) return row([fixed(A, wa), fixed(B, wb)], gap)
    return row([fixed(A, wa), fixed(B, wb)], gap)
  }
  const eqBoxes = (items: { title: string; lines: Run[][]; warm?: boolean; more?: string }[], fr: number[]): Blk => {
    const gap = wide ? (items.length > 2 ? 8 : 18) : 12
    const inner = (it: (typeof items)[number], w: number) => col([h4(it.title, w), it.lines.length ? ovl(it.lines, w, it.more) : line('nothing just now', sans(0.8, 'muted'), w)], 0, w)
    if (!wide) return col(items.map(it => boxed(w => inner(it, w), W, it.warm)), gap, W)
    const total = fr.reduce((a, b) => a + b, 0)
    const ws = fr.map(f => ((W - gap * (fr.length - 1)) * f) / total)
    const hs = items.map((it, i) => inner(it, ws[i] - 26).h)
    const H = Math.max(...hs)
    return row(items.map((it, i) => boxed(w => fixed(inner(it, w), w, H), ws[i], it.warm)), gap)
  }

  // the window: its bar, and the tab bar on every view
  const bar = P(wbar((vid ? ['ViD · ViD console', c.project] : ['ViD · DevAgent console', c.name, c.login]).filter(Boolean).join(' · '), W + 38), 'bar')
  const tabs = (
    <Box key="tabs" flexDirection="column">
      <Box key="tab-names" flexDirection="row" flexWrap="wrap" gap={0}>
        {tabsOf(c).map(([k, label1]) => {
          const isOn = k === tabNow
          return unit(`tab-${k}`, tab(label1, isOn), () => on.set(x => ({ ...x, tab: k, open: '', finding: false, addOpen: false, hint: '' })))
        })}
      </Box>
      {P(rule(W), 'tabline')}
    </Box>
  )

  // 1. DevAgent <name>: this console's own DevAgent, or in ViD's console the one chosen in its DevAgents tab (inVid: no Today to open)
  function devagentView(c: Console, inVid = false): unknown[] {
    const nc = notesChip(c)
    const right = col([line(`as of ${asOf(c.written)}`, mono(0.74, 'muted'), 400, 1.5), nchip(nc.words, nc.warm)], 6)
    const leftW = wide ? W - right.w - 12 : W
    const left = col([
      line(c.name ? `DevAgent ${c.name}` : 'DevAgent', font('h', 1.25, 'fg', 600), leftW, 1.3),
      text([['lanes ', mono(0.74, 'accent')], ...c.lanes.flatMap((l, i): Run[] => [[l, mono(0.74, 'accent', 600)], [i < c.lanes.length - 2 ? ', ' : i === c.lanes.length - 2 ? ' and ' : '', mono(0.74, 'accent')]]), [' · kept by ', mono(0.74, 'accent')], [c.keeps, mono(0.74, 'accent', 600)], [` · ${c.project}, stage ${c.stage}`, mono(0.74, 'accent')]], leftW, 1.5),
      c.about ? text([[c.about, sans(1)]], leftW, 1.55) : empty(),
    ], 2, leftW)
    const head = wide ? row([fixed(left, leftW), right], 12) : col([left, right], 8, W)
    const tk = ticketCards(c, most(8, lean))
    const tickNames = c.tickets.map(t => `#${t.ticket} ${t.step} ${t.title.split(':')[0]}`)
    // a done rung says its record as the design does: Tests · 4c2e, Untouched ✓, Fault · caught
    const RUNG: Record<number, string> = { 2: 'Tests', 5: 'Untouched', 7: 'Fault' }
    const rungWords = (r: Console['tickets'][number]['rungs'][number], i: number) => (!r.note ? r.name : r.note === '✓' ? `${(r.done && RUNG[i]) || r.name} ✓` : `${(r.done && RUNG[i]) || r.name} · ${r.note}`)
    const cardB = (t: Console['tickets'][number]) => {
      const cur = t.state !== 'merged'
      const st = col([
        row([col([line(`${t.step} · ticket #${t.ticket}${t.pr ? ` · PR #${t.pr}` : ''}`, font('m', 0.7, 'muted', 400, { up: true, ls: 0.05 }), W - 140, 1.4), text([[t.title, font('h', 1.05, 'fg', 700)]], W - 140, 1.35)], 1), tagp(t.state, !cur)], 10, 'start', W - 30, 'between'),
        empty(1, 4),
        strip(t.rungs.map((r, i) => ({ s: rungWords(r, i), state: r.done ? 'ok' : r.now ? 'now' : '' })), W - 30, 11),
        t.facts ? text([[t.facts, sans(0.8)]], W - 30, 1.5) : empty(),
      ], 4, W - 30)
      return framed(st, { pad: [12, 14, 12, 14], rad: 9, stroke: cur ? 'accent' : 'line', fill: 'panel', w: W, ...(cur ? { ring: 'accent' as Tok } : {}) })
    }
    const agents = c.agents.slice(0, most(5, lean)), runs = c.runs.slice(0, most(5, lean))
    const log = c.log.slice(0, most(8, lean)), qs = c.questions.slice(0, most(5, lean)), notes = c.standIns.slice(0, most(6, lean))
    const tables = pairs(
      w => col([dsec('Agents started', w), table(['Agent', 'Ticket', 'Job', 'Min', 'Outcome'], agents.map(a => ({ cells: [[[a.agent, mono(0.8 * 0.86)]], [[`#${a.ticket}`, sans(0.8)]], [[a.job, sans(0.8)]], [[a.min, sans(0.8)]], [[a.outcome, sans(0.8, a.min === 'running' ? 'muted' : 'fg')]]] })), [1.4, 0.8, 1.8, 0.7, 1.4], w), more(c.agents.length - agents.length)], 0, w),
      w => col([dsec('Reported runs', w), table(['Report', 'Kind', 'Min', 'Result'], runs.map(r => ({ cells: [[[r.report, mono(0.8 * 0.86)]], [[r.kind, sans(0.8)]], [[r.min, sans(0.8)]], [[r.result, sans(0.8)]]] })), [1.5, 1.4, 0.6, 1.4], w), more(c.runs.length - runs.length)], 0, w),
      false, [1.3, 1], 1120,
    )
    const logq = pairs(
      w => col([dsec('Log', w), donel(byDay(log).map(g => ({ day: g.day, items: g.items.map(e => ({ t: e.time, s: e.text })) })), c.logMore + c.log.length - log.length > 0 ? `${c.logMore + c.log.length - log.length} more ›` : '', w)], 0, w),
      w => col([
        dsec('Questions posted', w),
        col(qs.map(q => { const p = pill2(q.state, q.state === 'waiting'); return row([p, text([[`#${q.ticket} · ${q.role} `, sans(0.84, 'fg', 700)], [q.text, sans(0.84)]], w - p.w - 6, 1.5)], 6) }), 7, w),
        c.questionsMore + c.questions.length - qs.length > 0 ? line(`${c.questionsMore + c.questions.length - qs.length} more ›`, sans(0.84, 'accent'), w, 1.5) : empty(),
        empty(1, 6),
        text([['A question the work went on from with a default is also a decision: its review lives in Decisions.', sans(1)]], w, 1.55),
      ], 7, w),
      false, [1.3, 1],
    )
    const stand = col([
      dsec('Stand-in notes and workarounds', W),
      col(notes.map(s => { const t = tagd(s.kind, s.kind !== 'stand-in'); return row([t, text([[s.text, sans(0.84)]], W - t.w - 6, 1.5)], 6) }), 7, W),
      notes.length ? empty() : line('none', sans(0.84, 'muted'), W),
      more(c.standIns.length - notes.length),
    ], 0, W)
    const tiles1 = [
      P(tile('Tickets held', String(c.counts.held), `${c.counts.open} open`), 'tile-Tickets held'),
      P(tile('Merged', String(c.counts.merged), `of ${c.counts.mergedOf}`), 'tile-Merged'),
      P(tile('Agents started', String(c.counts.agents), ''), 'tile-Agents started'),
      P(tile('Reported runs', String(c.counts.runs), `~${c.counts.testMinutes} test min`), 'tile-Reported runs'),
      P(tile('Questions', String(c.counts.questions), `${c.counts.answered} answered`), 'tile-Questions'),
      P(tile('Lost runs', String(c.counts.lost), ''), 'tile-Lost runs'),
      inVid || c.viewOnly ? null : newTile(),
    ]
    return [
      !inVid && kit.noView?.[c.name] ? P(small(kit.noView[c.name], 'muted'), 'da-no-view') : null,
      P(head, 'dhead'),
      rowOf('counts', tiles1),
      P(eqBoxes([{ title: 'Happening now', lines: c.now.slice(0, most(8, lean)).map(l => bolded(l, tickNames)) }, { title: 'Expected next', lines: c.next.slice(0, most(8, lean)).map(l => bolded(l, tickNames)) }], [1, 1]), 'boxes'),
      P(col([dsec('The tickets, from the dev side', W), text([['Each strip is DevAgent’s own order for a ticket: claim, environment, tests first, a run before the product, the builder, the tests-untouched check, the head run, the planted fault, the grade, the ask, the merge.', sans(1)]], W, 1.55)], 4, W), 'tickets-h'),
      ...tk.map(t => P(cardB(t), `ticket-${t.ticket}`)),
      c.tickets.length > tk.length ? P(more(c.tickets.length - tk.length), 'tickets-more') : null,
      P(tables, 'tables'),
      P(logq, 'logq'),
      P(stand, 'standIns'),
    ]
  }
  // ViD's console, its DevAgents tab: a chip for each registered DevAgent, and the one chosen drawn as its own console draws its tab
  function devagentsView(): unknown[] {
    const das = vid!.devagents
    const pick = das.find(g => g.name === d.da) ?? das.find(g => g.file) ?? das[0]
    const chips = rowOf('da-chips', das.map(g => unit(`da-${g.name}`, pre(`DevAgent ${g.name}`, g === pick), moveFn(x => ({ ...x, da: g.name })))), 1)
    // BL2-1 D3.6: a view is ViD's read of GitHub: the line above it says when DevAgent last posted it there, and when ViD read it
    if (!pick.file) return [chips, P(small(`No view of DevAgent ${pick.name} yet${pick.why ? `: ${pick.why}` : ''}.`, 'muted'), 'da-none')]
    return [chips, P(small(kit.noView?.[pick.name] ?? postedLine(pick, c.written), 'muted'), 'da-posted'), P(rule(W), 'da-rule'), ...devagentView(pick.file, true)]
  }
  // ViD's console, its Messages tab (the DevAgent communication design §3.8): the list's own drawing of the section
  function messagesView(): unknown[] {
    const at = { all: !!d.msgAll, page: d.msgPage ?? 0, most: lean > 2 ? 5 : MSG_MOST }
    return drawMessages(kit, vid!.messages!, at, { all: moveFn(x => ({ ...x, msgAll: !x.msgAll, msgPage: 0 })), page: k => on.set(x => ({ ...x, msgPage: k, hint: '' })) }, true).body
  }
  // PACE-TAB: the progress over time and the finish date, drawn as in the owner's list; the releases' names are the board's stages'
  function progressView(): unknown[] {
    const names = Object.fromEntries((c.board?.stages ?? []).filter(s => s.n !== null).map(s => [s.n, s.name]))
    return [drawPace({ Box, Text, Button, pic, px: W, now: kit.now }, vid!.pace!, { mode: c.mode === 'manual' ? 'manual' : 'auto', kept: kit.kept, names, upTo: kit.upTo }, on)]
  }
  // New for you, the tile on the accent tint that opens Today
  function newTile(): unknown {
    return unit('tile-today', tile('New for you', String(c.counts.newForYou), 'Today ›', 'mine'), moveFn(x => ({ ...x, tab: 'today', open: '', finding: false })), 3)
  }

  // a table's columns, the panel's Buttons in the first ones and the rest one picture
  const checkedWords = (k: ConsCard) => (k.checkedState === 'none' || !k.checked ? 'none' : k.checked)
  const cellB = (s: string, w: number, f: Font = sans(0.8)) => framed(text([[s, f]], w - 16, 1.5), { pad: [6, 8, 6, 8], w })
  const flagCell = (k: ConsCard, w: number) => framed(k.flags.length ? flRow(flagWords(k), w - 16, 2) : line('none', sans(0.8, 'muted'), w - 16), { pad: [6, 8, 6, 8], w })
  const restOf = (k: ConsCard, cols1: [string, number][], dim: boolean) => {
    const b = row(cols1.map(([what, w]) => (what === 'flags' ? flagCell(k, w) : cellB(what === 'family' ? famWord(k.family) : what === 'module' ? k.module : what === 'who' ? k.who : what === 'size' ? k.size : checkedWords(k), w, what === 'size' ? font('m', 0.8 * 0.86) : sans(0.8)))), 0)
    return dim ? fade(b, 0.62) : b
  }
  // a row's decision: its id in mono (a dot when new), its words under it, the whole cell pressed to open it
  const openRow = (k: ConsCard, dim: boolean, w: number) => {
    const idB = row([line(k.id, mono(0.8 * 0.86), w - 30, 1.5), ...(k.isNew ? [down(dot(3.5, 'accent'), 6)] : [])], 5)
    const cell = framed(col([idB, text([[k.what, sans(0.8)]], w - 16, 1.5)], 0, w - 16), { pad: [6, 8, 6, 8], w })
    return unit(`row-${k.id}`, dim ? fade(cell, 0.62) : cell, moveFn(x => ({ ...x, open: k.id, from: tabNow, finding: false, addOpen: false })), Math.max(1, Math.round(cell.h / 20)))
  }
  const decisionW = (fixedW: number) => Math.max(160, W - fixedW)
  const headRow = (lead: [string, number][], rest: [string, number][]) => {
    const fixedW = lead.reduce((a, [, w]) => a + w, 0) + rest.reduce((a, [, w]) => a + w, 0)
    const cells = [...lead, ['Decision', Math.max(120, W - fixedW)] as [string, number], ...rest]
    return table(cells.map(([s]) => s), [], cells.map(([, w]) => w), cells.reduce((a, [, w]) => a + w, 0))
  }

  // LIVE-PANELS §7: when the engineer's cards were made, on the two tabs drawn from them
  const madeLine = () => (kit.made && !vid ? P(small(kit.made, 'muted', 0.8), 'made') : null)

  // 2. Today
  function todayView(): unknown[] {
    const hrs = hoursOf(c, d)
    const cut = today(c, d)
    const fit = cut.fit.slice(0, most(cut.fit.length, lean))
    const dim = lean > 0 ? cut.dim.slice(0, most(5, lean - 1)) : cut.dim
    const REST: [string, number][] = [['Why check', 160], ['Family', 92], ['Module', 86], ['Size', 58], ['Checked', 84]]
    const restKeys: [string, number][] = REST.map(([s, w]) => [s === 'Why check' ? 'flags' : s.toLowerCase(), w])
    const trow = (k: ConsCard, nth: number, dimmed: boolean) => {
      const rank = fade(cellB(String(nth), 28), dimmed ? 0.62 : 1)
      const inner = wide ? (
        <Box key="cells" flexDirection="row">
          {P(rank, `rank-${k.id}`)}
          {openRow(k, dimmed, decisionW(28 + REST.reduce((a, [, w]) => a + w, 0)))}
          {P(restOf(k, restKeys, dimmed), `rest-${k.id}`)}
        </Box>
      ) : (
        <Box key="cells" flexDirection="column">
          {openRow(k, dimmed, W)}
          {P(fade(col([k.flags.length ? flRow(flagWords(k), W) : empty(), line(`${nth} · ${famWord(k.family)} · ${k.module} · ${k.size} · ${checkedWords(k)}`, sans(0.76, 'muted'), W)], 3, W), dimmed ? 0.62 : 1), `rest-${k.id}`)}
        </Box>
      )
      return (
        <Box key={`trow-${k.id}`} flexDirection="column">
          {inner}
          {P(rule(W), `rule-${k.id}`)}
        </Box>
      )
    }
    const hoursChip = unit('hours', filterChip('I have', `${hrs} hours`), moveFn(x => ({ ...x, hoursOpen: !x.hoursOpen })))
    return [
      P(scope(), 'scope'),
      madeLine(),
      rowOf('today-chips', [hoursChip, P(filterChip('lanes', c.lanes.join(', ')), 'lanes'), P(filterChip('new since I last checked', String(c.counts.newForYou)), 'new-since')]),
      d.hoursOpen ? (
        <Box key="hours-box" flexDirection="column">
          <Input key="hours-words" rows={1} value={String(hrs)} placeholder="Hours, such as 3" submitLabel="Use these hours" onSubmit={(v: string) => {
            const h1 = Number(String(v).trim().replace(',', '.'))
            return on.set(x => (Number.isFinite(h1) && h1 > 0 && h1 <= 1000 ? { ...x, hours: h1, hoursOpen: false, hoursWrong: false } : { ...x, hoursWrong: true }))
          }} />
          {d.hoursWrong ? P(small('A number of hours, such as 3 or 1.5.', 'warn', 0.8), 'hours-wrong') : null}
        </Box>
      ) : null,
      wide ? P(headRow([['#', 28]], REST), 'today-head') : null,
      ...fit.map((k, i) => trow(k, i + 1, false)),
      fit.length < cut.fit.length ? P(more(cut.fit.length - fit.length), 'fit-more') : null,
      P(framed(line(`fits your ${hrs} hours ↑ · below, for when there is more time`, mono(0.7, 'accent'), W - 16, 1.4), { pad: [3, 8, 3, 8], bottom: ['accent', 2], w: W }), 'cut'),
      ...dim.map((k, i) => trow(k, cut.fit.length + i + 1, true)),
      cut.fit.length + cut.dim.length ? null : P(small('Nothing in this DevAgent’s scope just now.', 'muted'), 'today-none'),
      P(small('Today is Decisions with one filter already set: this DevAgent’s tickets, plus what reaches every lane, ranked by flag and cut at your hours. A press on a row opens the decision.', 'muted'), 'cap'),
    ]
  }

  // 3. Decisions
  function decisionsView(): unknown[] {
    const pg = pageOf(c, d)
    const rows = pg.rows.slice(0, most(pg.rows.length, lean))
    const REST: [string, number][] = [['Flags', 140], ['Family', 92], ['Module', 84], ['Who', 96], ['Size', 58], ['Checked', 80]]
    const restKeys: [string, number][] = REST.map(([s, w]) => [s === 'Flags' ? 'flags' : s.toLowerCase(), w])
    const ticked = d.ticks
    const tick = (k: ConsCard) => {
      // BL-B5: ViD's console logs no check: its column kept, empty, so each row draws as the DevAgent console's
      if (vid) return P(empty(30, 1), `gutter-${k.id}`)
      const is = ticked.includes(k.id)
      return unit(`tick-${k.id}`, framed(line(is ? '☑' : '☐', sans(1, is ? 'accent' : 'muted'), 30, 1.5), { pad: [6, 7, 6, 7] }), () => on.set(x => ({ ...x, ticks: is ? x.ticks.filter(t => t !== k.id) : [...x.ticks, k.id] })))
    }
    const drow = (k: ConsCard) => (
      <Box key={`drow-${k.id}`} flexDirection="column">
        {wide ? (
          <Box key="cells" flexDirection="row">
            {tick(k)}
            {openRow(k, false, decisionW(30 + REST.reduce((a, [, w]) => a + w, 0)))}
            {P(restOf(k, restKeys, false), `rest-${k.id}`)}
          </Box>
        ) : (
          <Box key="cells" flexDirection="row">
            {tick(k)}
            <Box key="cell" flexDirection="column" flexGrow={1} flexShrink={1}>
              {openRow(k, false, W - 40)}
              {P(col([k.flags.length ? flRow(flagWords(k), W - 40) : empty(), line(`${famWord(k.family)} · ${k.module} · ${k.who} · ${k.size} · ${checkedWords(k)}`, sans(0.76, 'muted'), W - 40)], 3, W - 40), `rest-${k.id}`)}
            </Box>
          </Box>
        )}
        {P(rule(W), `rule-${k.id}`)}
      </Box>
    )
    // .bulk: the accent bar with its count and its three buttons, drawn in pieces that join, each button its own press
    const bulkBar = () => {
      const BH = 38
      const count = barSeg(line(`${ticked.length} selected`, sans(0.84, 'fg', 700), 300, 1.5), BH, 'first', [0, 8, 0, 10])
      const seg = (key: string, s: string, press: () => Promise<void>) => unit(key, barSeg(pbtn(s), BH, 'mid', [0, 4, 0, 4]), press)
      const none = () => on.set(x => ({ ...x, hint: 'Tick a decision first.' }))
      const used = count.w + ['Log fine', 'Log doubt', 'Clear'].reduce((a, s) => a + barSeg(pbtn(s), BH, 'mid', [0, 4, 0, 4]).w, 0)
      return (
        <Box key="bulk" flexDirection="row">
          {P(count, 'bulk-count')}
          {seg('log-fine', 'Log fine', ticked.length ? () => on.say('bulk', checkLine('fine', ticked, ''), x => ({ ...x, ticks: [] })) : none)}
          {seg('log-doubt', 'Log doubt', ticked.length ? () => on.say('bulk', checkLine('doubt', ticked, ''), x => ({ ...x, ticks: [] })) : none)}
          {seg('clear', 'Clear', moveFn(x => ({ ...x, ticks: [] })))}
          {P(barSeg(empty(Math.max(8, W - used - 8), 1), BH, 'last', [0, 0, 0, 0]), 'bulk-end')}
        </Box>
      )
    }
    const sel = (key: string, lab: string, value: string, options: [string, string][], set: (v: string) => (x: Desk) => Desk) => (
      <Box key={`fb-${key}`} flexDirection="column" gap={0}>
        {P(line(lab, label(0.68, 'muted', 0.04), 200, 1.4), `label-${key}`)}
        <Select key={key} value={value} options={options.map(([v, l]) => ({ value: v, label: l }))} onSelect={(v: string) => on.set(x => ({ ...set(String(v))(x), page: 0, hint: '' }))} />
      </Box>
    )
    return [
      vid ? null : P(scope(), 'scope'),
      madeLine(),
      rowOf('presets', PRESETS.filter(([key]) => !vid || key === 'all').map(([key, w]) => unit(`preset-${key}`, pre(w, d.preset === key), moveFn(x => ({ ...x, preset: key, page: 0 })))), 1),
      <Box key="fbar" flexDirection="row" flexWrap="wrap" gap={2} alignItems="flex-end">
        {sel('family', 'Family', d.family || 'any', [['any', 'any'], ...FAMILIES.map(f => [f, famWord(f)] as [string, string])], v => x => ({ ...x, family: v === 'any' ? '' : v }))}
        {sel('flag', 'Flag', d.flag ? String(d.flag) : 'any', [['any', 'any'], ...Object.keys(FLAG_WORDS).map(k => [k, `${k} ${FLAG_WORDS[Number(k)]}`] as [string, string])], v => x => ({ ...x, flag: v === 'any' ? 0 : Number(v) }))}
        {sel('module', 'Module', d.module || 'any', [['any', 'any'], ...modulesOf(c).map(m => [m, m] as [string, string])], v => x => ({ ...x, module: v === 'any' ? '' : v }))}
        {sel('size', 'Size', d.size || 'any', [['any', 'any'], ...SIZES.map(s => [s, s] as [string, string])], v => x => ({ ...x, size: v === 'any' ? '' : v }))}
        <Box key="fb-search" flexDirection="column" gap={0} flexGrow={1}>
          {P(line('Search', label(0.68, 'muted', 0.04), 200, 1.4), 'label-search')}
          <Input key="search" rows={1} value={d.search} placeholder="words or an id, e.g. D-112" onInput={(v: string) => on.set(x => ({ ...x, search: String(v), page: 0 }))} onSubmit={(v: string) => on.set(x => ({ ...x, search: String(v), page: 0 }))} />
        </Box>
      </Box>,
      P(text([[`${pg.shown} of ${c.cards.length}`, sans(0.78, 'muted')], [' · sorted by strongest flag, then your modules, then newest', sans(0.78, 'muted')]], W, 1.5), 'count'),
      vid ? null : bulkBar(),
      d.hint ? P(hint, 'hint') : null,
      d.said.bulk ? P(said('bulk'), 'said-bulk') : null,
      wide ? P(headRow([['', 30]], REST), 'dec-head') : null,
      ...rows.map(drow),
      rows.length < pg.rows.length ? P(more(pg.rows.length - rows.length), 'rows-more') : null,
      pg.shown ? null : P(small('No decision matches these filters. Clear one to see more.', 'muted'), 'empty'),
      c.cardsMore ? P(small(`${c.cardsMore} decision${c.cardsMore === 1 ? '' : 's'} more ${c.cardsMore === 1 ? 'is' : 'are'} not shown: the list is too long`, 'muted'), 'cards-more') : null,
      pg.pages > 1 ? rowOf('pages', [pg.page > 0 ? pbMove('page-prev', '‹ Previous 25', '', x => ({ ...x, page: pg.page - 1 })) : null, P(line(`page ${pg.page + 1} of ${pg.pages}`, sans(0.78, 'muted'), 200, 1.5), 'page-of'), pg.page < pg.pages - 1 ? pbMove('page-next', 'Next 25 ›', '', x => ({ ...x, page: pg.page + 1 })) : null]) : null,
    ]
  }

  // A decision, opened from its row
  function decisionPage(k: ConsCard): unknown[] {
    const note = d.note[k.id] ?? ''
    const decision = d.decision[k.id] ?? ''
    const trace = k.trace.slice(0, most(12, lean))
    const two = W >= 640
    const gap = 18
    const lw = two ? ((W - gap) * 1.3) / 2.3 : W, rw = two ? W - gap - lw : W
    const left = col([
      kv([['why', k.why], ['binds', k.binds], ['held by', k.held], ['undo', k.undo], ['moved', k.moved], ['struggle', k.struggle]], lw),
      empty(1, 12),
      boxed(w => col([h4(`For a${/^[aeiou]/.test(famWord(k.family)) ? 'n' : ''} ${famWord(k.family)} decision, ask:`, w), k.questions.length ? table([], k.questions.slice(0, most(8, lean)).map(q => ({ cells: [[[q.q, sans(0.8)]], [[q.a || 'not found', sans(0.8, q.a === 'not found' || !q.a ? 'warn' : 'muted')]]] })), [1.2, 1], w) : line(k.trailWhy ? 'not read' : 'none for this family', sans(0.8, 'muted'), w)], 0, w), lw),
    ], 0, lw)
    const right = col([
      boxed(w => col([h4('Where it came from, and what builds on it', w), k.trailWhy ? text([[k.trailWhy, mono(0.74, 'warn')]], w, 1.6) : k.trace.length ? chain(trace, w) : line('missing', mono(0.74, 'warn'), w, 1.6), more(k.trace.length - trace.length, 'chat', 0.74)], 0, w), rw),
      empty(1, 12),
      flow([tile('Rows', String(k.reach.rows), `${k.reach.onStandIn} on a stand-in`), tile('Merged on it', String(k.reach.merged), ''), tile('Steps to come', String(k.reach.toCome), ''), tile('Modules depend', String(k.reach.modules), '')], rw, 8, 8),
    ], 0, rw)
    const decideOn = auto && k.decide.ok
    const fieldLabel = (bold: string, rest: string) => P(text([[bold + ' ', sans(0.8, 'fg', 600)], [rest, sans(0.8)]], W, 1.5), 'note-label')
    const sub = [cap1(famWord(k.family)), k.id, k.who ? `decided by ${k.who}` : '', k.when, k.checkedState === 'none' ? 'not checked' : k.checked].filter(Boolean).join(' · ')
    return [
      rowOf('backrow', [pbMove('back', '‹ Back to the list', '', x => ({ ...x, open: '', finding: false, tab: x.from || x.tab })), P(line(sub, sans(1), W - 160, 1.5), 'backsub')]),
      P(text([[k.what, font('h', 1.25, 'fg', 600)]], W, 1.3), 'dtitle'),
      k.flags.length ? P(flRow(flagWords(k), W), 'flrow') : null,
      P(two ? row([fixed(left, lw), fixed(right, rw)], gap) : col([left, right], 18, W), 'side'),
      // BL-B5: an engineer's check, question, probe and finding are a DevAgent's: ViD's console offers none of them, nor their note
      ...(vid ? [] : [
        decideOn ? fieldLabel('Your decision', `what, and why; it goes to DevAgent ${c.name}`) : fieldLabel('A note, or a question', 'optional for Fine and Doubt; your question for Ask'),
        <Input key={`note-${k.id}`} rows={2} value={note} placeholder="In your own words" onInput={(v: string) => on.set(x => ({ ...x, note: { ...x.note, [k.id]: String(v) } }))} onSubmit={(v: string) => on.set(x => ({ ...x, note: { ...x.note, [k.id]: String(v) } }))} />,
        rowOf('btnrow', [
          pbAct('fine', 'Fine', checkLine('fine', [k.id], note), x => ({ ...x, note: { ...x.note, [k.id]: '' } })),
          pbAct('doubt', 'Doubt', checkLine('doubt', [k.id], note), x => ({ ...x, note: { ...x.note, [k.id]: '' } })),
          note.trim() ? pbAct('ask', 'Ask', askLine(k.id, note), x => ({ ...x, note: { ...x.note, [k.id]: '' } })) : pbMissing('ask', 'Ask', 'Write your question in the box first, then press Ask.'),
          pbAct('probe', 'Probe', probeLine(k.id)),
          !auto ? null : decideOn ? decideButton(k, note, 'warm', true) : off(`Decide · not here: ${k.decide.why || 'not an open ticket of your own DevAgent'}`, 'decide-off'),
          pbMove('raise', 'Raise a finding', decideOn ? '' : 'warm', x => ({ ...x, finding: true, addOpen: false })),
        ]),
      ]),
      d.hint ? P(hint, 'hint') : null,
      d.said[k.id] && !carried(k, d.said[k.id].text) ? P(said(k.id), 'said') : null,
      ...posted(k),
      vid ? null : P(small('Fine and Doubt log your check with the note. Ask sends your question to your Claude, which answers from the spec, the tickets and the code. Probe starts an experiment in the chat. Decide is offered only on an open ticket your own DevAgent holds. Raise a finding opens the form.', 'muted'), 'cap'),
    ]
  }

  // The engineer's decisions posted on the card's ticket, the newest five, and the DevAgent's reply once it took one (DR-4)
  function posted(k: ConsCard): unknown[] {
    const shown = k.decisions.slice(0, most(5, lean))
    const pr = prOf(k)
    const named = naming()
    return [
      ...shown.map(x =>
        P(
          pairs(
            w => boxed(v => col([h4(pr ? `Posted on PR #${pr}` : 'Posted on the ticket', v), chain([`EN: decision ${x.key}`, x.text, `by: ${x.by}`], v)], 0, v), w),
            w => (x.reply === 'taken' ? boxed(v => col([h4(`DevAgent ${c.name} replied`, v), chain([`DM: taken "EN: decision ${x.key}"`], v), text([[`At the merge, ViD records it in DECISIONS.md; it shows in Decisions with “decided by ${x.by}”, open to anyone’s check.`, sans(1)]], v, 1.55)], 6, v), w) : empty()),
          ),
          named(`posted-${x.key}`),
        ),
      ),
      k.decisions.length > shown.length ? P(more(k.decisions.length - shown.length), 'posted-more') : null,
    ]
  }

  // Decide sends its line only with a decision that says what and why; pressed without one, it says so and sends nothing
  function decideButton(k: ConsCard, decision: string, kind: Pb, fromNote = false): unknown {
    return decidable(decision) ? pbAct('decide', 'Decide', decideLine(k.id, decision), x => (fromNote ? { ...x, note: { ...x.note, [k.id]: '' } } : { ...x, decision: { ...x.decision, [k.id]: '' } }), kind) : pbMissing('decide', 'Decide', 'Write the decision first, as: what you decide | why: the reason.', kind)
  }

  // A finding, opened from the decision's Raise
  function findingPage(k: ConsCard): unknown[] {
    const picks: Yes[] = d.who[k.id] ?? ['', '', '', '']
    const route = routeOf(picks)
    const f = fieldsFor(c, d, k)
    const form = c.form && c.form.id === k.id ? c.form : null
    const edit = (patch: Partial<ConsFields>) => (x: Desk) => ({ ...x, edits: { ...x.edits, [k.id]: { ...(x.edits[k.id] ?? {}), ...patch } } })
    const mark = (field: keyof ConsFields): Blk => {
      const m = markOf(c, k.id, field)
      if (!m) return empty()
      return line(m.ok ? '✓' : `✗ ${m.why}`, sans(0.76, m.ok ? 'ok' : 'warn'), W, 1.5)
    }
    const markP = (field: keyof ConsFields, key: string) => (markOf(c, k.id, field) ? P(mark(field), key) : null)
    const stage = f.stage || c.board?.counts.stage || c.stage
    const lbl = (s: string) => P(line(s, label(0.7, 'muted', 0.04), 200, 1.4), `label-${s}`)
    const fw = wide ? (W - 24) / 2 : W
    const textField = (field: 'saw' | 'promise' | 'breaksIf' | 'proposal', bold: string, help: string) => (
      <Box key={`fld-${field}`} flexDirection="column" gap={0} {...(wide ? { width: Math.floor(fw / 8) } : {})} flexGrow={1} flexShrink={1}>
        {P(text([[bold + ' ', sans(0.8, 'fg', 600)], [help, sans(0.8)]], fw, 1.5), `label-${field}`)}
        <Input key={`field-${field}`} rows={2} value={f[field]} placeholder="In your own words" onInput={(v: string) => on.set(edit({ [field]: String(v) }))} onSubmit={(v: string) => on.set(edit({ [field]: String(v) }))} />
        {markP(field, `mark-${field}`)}
      </Box>
    )
    const strip1 = form ? row([stepx('drafted', form.state === 'drafted' || form.state === 'checked' ? 'ok' : ''), stepx('checked', form.state === 'checked' ? 'ok' : ''), stepx(`${form.toFix} field${form.toFix === 1 ? '' : 's'} to fix`, form.toFix ? 'on' : 'ok')], 6) : row([stepx('new', '')], 6)
    const stripAlt = form ? `The form: drafted, ${form.state === 'checked' ? 'checked' : 'not checked'}, ${form.toFix} field${form.toFix === 1 ? '' : 's'} to fix` : 'The form: new'
    const about = Array.from(new Set([k.id, ...(form ? form.fields.about : []), ...f.about]))
    const open = openable(c, d, k)
    const decideHere = route.decide && auto
    const yesNo = (i: number, v: 'yes' | 'no') => pbMove(`t${i + 1}-${v}`, v, picks[i] === v ? 'on2' : '', x => ({ ...x, who: { ...x.who, [k.id]: picks.map((p, j) => (j === i ? v : p)) as Yes[] } }))
    const who = [
      P(text([['Who decides this? ', sans(0.86, 'fg', 600)], ['the decision rights: the first "yes" decides', sans(0.86, 'muted')]], W, 1.5), 'whoh'),
      ...TESTS.map((t, i) => (
        <Box key={`whor-${i}`} flexDirection="column">
          <Box key="cells" flexDirection="row" flexWrap="wrap" gap={1} alignItems="center">
            {P(text([[t, sans(0.82)]], wide ? W - 130 : W, 1.5), `test-${i}`)}
            {yesNo(i, 'yes')}
            {yesNo(i, 'no')}
          </Box>
          {P(rule(W, 'line', 1, '3 3'), `rule-${i}`)}
        </Box>
      )),
      P(text([[route.line, sans(0.82, 'fg', 600)]], W, 1.5), 'route'),
      decideHere && k.decide.ok ? <Input key={`decision-${k.id}`} rows={2} value={d.decision[k.id] ?? ''} placeholder="What, then | why: the reason" onInput={(v: string) => on.set(x => ({ ...x, decision: { ...x.decision, [k.id]: String(v) } }))} onSubmit={(v: string) => on.set(x => ({ ...x, decision: { ...x.decision, [k.id]: String(v) } }))} /> : null,
      decideHere && k.decide.ok ? rowOf('decide-row', [decideButton(k, d.decision[k.id] ?? '', 'warm')]) : decideHere ? rowOf('decide-row', [off(`Decide · not here: ${k.decide.why || 'not an open ticket of your own DevAgent'}`, 'decide-off')]) : null,
    ]
    const evidenceChip = () => {
      const p = k.probes.find(x => probeValue(x) === f.evidence)
      return P(chipx(p ? probeWords(p) : f.evidence || (k.probes.length ? 'none chosen' : 'none yet: a probe on a log, from the chat')), 'evidence')
    }
    const formBody = decideHere && k.decide.ok ? [] : [
      <Box key="state" flexDirection="row">{pic(svg(strip1, 0), stripAlt)}</Box>,
      rowOf('kindrow', [lbl('Kind'), ...KINDS.map(x => pbMove(`kind-${x}`, x, f.kind === x ? 'on2' : '', edit({ kind: x }))), markP('kind', 'mark-kind'), lbl('Stage'), pbMove(`stage-${stage}`, stage, f.stage === stage ? 'on2' : '', edit({ stage })), lbl('Hold'), pbMove('hold-no', 'no', f.hold === 'no' ? 'on2' : '', edit({ hold: 'no' })), pbMove('hold-ask', `ask for stage ${stage}`, f.hold === `asked for stage ${stage}` ? 'on2' : '', edit({ hold: `asked for stage ${stage}` })), markP('hold', 'mark-hold')]),
      <Box key="ff" flexDirection={wide ? 'row' : 'column'} flexWrap="wrap" gap={2}>
        {textField('saw', 'What you saw', 'in your own words')}
        {textField('promise', 'Promise', 'what it must do, in product words')}
        {textField('breaksIf', 'Breaks if', 'the harm, in product words')}
        {f.kind === 'decision' ? textField('proposal', 'Proposal', 'for a decision: the change you propose') : null}
      </Box>,
      rowOf('about', [lbl('About'), ...about.map(a => unit(`about-${a}`, f.about.includes(a) ? chipx(a) : fade(chipx(a), 0.55), moveFn(edit({ about: f.about.includes(a) ? f.about.filter(y => y !== a) : [...f.about, a] })))), pbMove('about-add', '+ add', '', x => ({ ...x, addOpen: !x.addOpen })), markP('about', 'mark-about')]),
      d.addOpen ? <Input key="about-new" rows={1} value="" placeholder="an id, such as D-020, ROW-33 or ticket #41" submitLabel="Add" onSubmit={(v: string) => on.set(x => ({ ...edit({ about: String(v).trim() && !f.about.includes(String(v).trim()) ? [...f.about, String(v).trim()] : f.about })(x), addOpen: false }))} /> : null,
      rowOf('evidence-row', [lbl('Evidence'), evidenceChip(), k.probes.length ? pbMove('evidence-next', k.probes.some(p => probeValue(p) === f.evidence) ? 'choose another' : 'choose', '', edit({ evidence: nextProbe(k, f.evidence) })) : null, markP('evidence', 'mark-evidence')]),
      rowOf('where-row', [lbl('Where'), P(chipx(f.where ? (/^[0-9a-f]{4,40}$/.test(f.where) ? `commit ${f.where}` : f.where) : 'not found', f.where ? 'fg' : 'warn'), 'where'), P(line('carried, never read by ViD', sans(0.8, 'muted'), 300, 1.5), 'where-note'), markP('where', 'mark-where')]),
      rowOf('same-row', [lbl('Same as'), P(chipx(f.sameAs || 'none'), 'same-as'), markP('sameAs', 'mark-sameAs')]),
      rowOf('fbtns', [
        pbAct('draft', 'Draft it for me', draftLine(k.id), x => { const e = { ...x.edits }; delete e[k.id]; return { ...x, edits: e } }),
        pbAct('check', 'Check', formLines('check', k.id, f)),
        open.ok ? pbAct('open-issue', 'Open the issue', formLines('open-issue', k.id, f)) : off(`Open the issue · ${open.why}`, 'open-off'),
      ]),
      d.hint ? P(hint, 'hint') : null,
      d.said[k.id] ? P(said(k.id), 'said') : null,
      P(small('The text boxes are the panel’s own; what you type stays in the panel until you press a button. Draft it for me, Check and Open the issue each send one short line to your Claude, which does the work and updates this page.', 'muted'), 'cap'),
    ]
    // the about chips' words: the picture draws them; the Button says them too
    return [
      rowOf('backrow', [pbMove('back-finding', '‹ Back to the decision', '', x => ({ ...x, finding: false, addOpen: false })), P(line(`New finding · from ${k.id}`, sans(1), W - 200, 1.5), 'backsub')]),
      ...who,
      ...formBody,
    ]
  }

  // 4. Project, from the board alone
  function projectView(): unknown[] {
    const b = c.board
    if (!b) return [P(small('The board could not be read at the last refresh.', 'muted'), 'no-board')]
    const cn = b.counts
    // LIVE-PANELS §8: each stage building or closing draws its steps and the accent, and "Stage now" names them all; with none under
    // way, the one the counts name, as before. A stage whose number is not known is drawn with its steps, whatever its state
    const begun = b.stages.filter(s => s.state !== 'later' || s.n === null), later = b.stages.filter(s => s.state === 'later' && s.n !== null)
    const way = underWay(b.stages), cur = way.length ? way : b.stages.filter(s => String(s.n) === cn.stage)
    const stepNames = b.stages.flatMap(s => s.waves.flatMap(w => w.steps.map(x => `${x.id} ${x.name}`)))
    const qs = b.questions.slice(0, most(10, lean)), done = b.done.slice(0, most(15, lean))
    const SEG = ['Steps merged', 'Full run', 'Test site', 'Staging run', 'Walk', 'Closed']
    const SHIP: [string, string][] = [['1 · Steps', 'built, decided, merged'], ['2 · Full run', 'every row, on main'], ['3 · Test site', 'deployed to staging'], ['4 · Staging run and walk', 'rows on staging, then an AI walks it'], ['5 · Closed', 'a one-page summary'], ['6 · Live', 'only on the owner’s yes']]
    const right = line(`as of ${b.asOf}`, mono(0.74, 'muted'), 300, 1.5)
    const lw = wide ? W - right.w - 12 : W
    const left = col([line(b.title, font('h', 1.25, 'fg', 600), lw, 1.3), line('the whole project · all lanes and DevAgents', mono(0.74, 'accent'), lw, 1.5), b.run ? text([[b.run, sans(1)]], lw, 1.55) : empty()], 2, lw)
    const tiles1 = flow([
      tile('Stage now', way.length ? andList(way.map(stageNo)) : cn.stage, `of ${cn.stageOf}`), tile('Stages closed', String(cn.stagesClosed), `of ${cn.stages}`), tile('Steps closed', String(cn.stepsClosed), `of ${cn.steps}`),
      tile('Tickets published', String(cn.tickets), `${cn.ticketsOpen} open`), tile('Pull requests merged', String(cn.merged), ''), tile('Rows accepted', String(cn.rowsAccepted), ''),
      tile('Waiting on the owner', String(cn.waiting), cn.waitingFirst ? `${cn.waitingFirst} ›` : '', 'own'), tile('DevAgents', String(cn.devagents.length), cn.devagents.join(', '), 'mine'),
    ], W, 8, 8)
    const ship = grid(wide ? [1, 1, 1, 1, 1, 1] : [1, 1], 6, W, SHIP.map(([t, w], i) => (cw: number) => framed(col([line(t, sans(0.82, i === 5 ? 'warn' : 'fg', 700), cw - 20, 1.4), text([[w, sans(0.78, 'muted')]], cw - 20, 1.4)], 2), { pad: [8, 10, 8, 10], rad: 7, stroke: i === 5 ? 'warn' : 'line', fill: 'panel', w: cw })))
    const stageCard = (s: (typeof b.stages)[number]) => {
      const isCur = cur.includes(s), steps = isCur || s.n === null
      const iw = W - 30
      const waves = steps ? s.waves.slice(0, most(s.waves.length, lean)) : []
      const segs = SEG.map((w, i) => ({ s: i === 0 && isCur && s.facts[0] ? w : w, state: (i < s.rung ? 'ok' : i === s.rung && s.state !== 'closed' ? 'now' : '') as 'ok' | 'now' | '' }))
      const inner = col([
        row([col([line(`Stage ${stageNo(s)} · ${s.steps} steps`, font('m', 0.7, 'muted', 400, { up: true, ls: 0.05 }), iw - 120, 1.4), text([[s.name, font('h', 1.05, 'fg', 700)]], iw - 120, 1.35)], 1), tagp(s.state, s.state === 'closed')], 10, 'start', iw, 'between'),
        empty(1, 4),
        strip(segs, iw, 6, 0.72),
        s.facts.length ? text(s.facts.flatMap((x, i): Run[] => [[x, sans(0.76, 'muted')], [i < s.facts.length - 1 ? '   ' : '', sans(0.76)]]), iw, 1.5) : empty(),
        ...(() => {
          // the steps in three groups: done, ongoing, not started; a step held by a DevAgent names it, a step not started says why it waits
          const gw = iw - 92
          const per = Math.max(1, Math.floor((gw + 5) / 205))
          const cw = (gw - 5 * (per - 1)) / per
          const all = waves.flatMap(w => w.steps)
          return ([['done', 'Done'], ['ongoing', 'Ongoing'], ['not started', 'Not started']] as const).flatMap(([g, label]) => {
            const chips = all.filter(x => x.group === g).map(x => sc(`${x.id} ${x.name}${x.ticket ? ` · #${x.ticket}` : ''}`, `${g === 'not started' ? x.waits || 'waiting to start' : x.state}${x.devagent ? ` · ${x.devagent}` : ''}`, g === 'done' ? 'ok' : g === 'ongoing' ? 'on' : '', cw))
            if (!chips.length) return []
            const rows: Blk[] = []
            for (let i = 0; i < chips.length; i += per) rows.push(row(chips.slice(i, i + per), 5))
            return [row([fixed(down(line(label, font('m', 0.68, 'muted', 400, { up: true }), 84, 1.4), 6), 84), col(rows, 5, gw)], 8)]
          })
        })(),
        steps && s.waves.length > waves.length ? more(s.waves.slice(waves.length).reduce((k, w) => k + w.steps.length, 0)) : empty(),
      ], 6, iw)
      return framed(inner, { pad: [12, 14, 12, 14], rad: 9, stroke: isCur ? 'accent' : 'line', fill: 'panel', w: W, ...(isCur ? { ring: 'accent' as Tok } : {}) })
    }
    const laterB = later.length ? grid(Array.from({ length: wide ? Math.min(4, later.length) : 1 }, () => 1), 6, W, later.map(s => (cw: number) => framed(col([line(`Stage ${s.n} · ${s.steps} steps`, mono(0.72, 'muted', 500), cw - 20, 1.4), text([[s.name, sans(0.82)]], cw - 20, 1.4)], 0), { pad: [7, 10, 7, 10], rad: 7, stroke: 'line', fill: 'panel', w: cw }))) : empty()
    const qd = pairs(
      w => col([dsec('The owner’s questions', w), table(['Q', 'What it asked', 'Ruling'], qs.map(q => ({ cells: [[[q.q, sans(0.8, q.open ? 'warn' : 'fg')]], [[q.asked, sans(0.8, q.open ? 'warn' : 'fg')]], [[q.ruling, sans(0.8, q.open ? 'warn' : 'fg', q.open ? 700 : 400)]]] })), [0.5, 2.2, 1.6], w), more(b.questions.length - qs.length)], 0, w),
      w => col([dsec('What has been done', w), donel(byDay(done).map(g => ({ day: g.day, items: g.items.map(e => ({ t: e.time, s: e.text })) })), b.doneMore + b.done.length - done.length > 0 ? `${b.doneMore + b.done.length - done.length} more ›` : '', w)], 0, w),
      false, [1.3, 1], 1120,
    )
    const named = naming()
    return [
      P(wide ? row([fixed(left, lw), right], 12) : col([left, right], 6, W), 'phead'),
      P(tiles1, 'pcounts'),
      P(eqBoxes([{ title: 'Happening now', lines: b.now.slice(0, most(8, lean)).map(l => bolded(l, stepNames)) }, { title: 'Expected next', lines: b.next.slice(0, most(8, lean)).map(l => bolded(l, stepNames)) }, { title: 'Waiting on the owner', lines: b.waitingWords.slice(0, most(8, lean)).map(l => [[l, sans(0.8)]]), warm: true }], [1, 1, 1]), 'pboxes'),
      P(col([dsec('How each stage ships', W), ship], 0, W), 'ship'),
      P(dsec('Stages and their steps', W), 'stages-h'),
      ...begun.map(s => P(stageCard(s), named(`stage-${s.n ?? `not-known-${s.name}`}`))),
      later.length ? P(laterB, 'later') : null,
      P(qd, 'pq'),
    ]
  }

  // BL-B5: ViD's own records, its one tab of its own: what waits on the owner, the completion report, each stage's summary, newest
  // first; each record's Markdown drawn with this console's parts (a heading as a section's or a box's head, a line as the view's text,
  // an item as a box's bullet, a table as its tables), cut at its oldest blocks first as every list here is, with the page's path
  function recordsView(): unknown[] {
    const v = vid!
    const pages: { key: string; title: string; md: string; path: string; tag: string }[] = []
    if (v.findings) pages.push({ key: 'findings', title: 'What waits on the owner', md: v.findings.md, path: v.findings.path, tag: '' })
    if (v.completion) pages.push({ key: 'completion', title: 'The completion report', md: v.completion.md, path: v.completion.path, tag: v.completion.outcome })
    for (const g of v.stages) pages.push({ key: `summary-${g.n}`, title: `Stage ${g.n}${g.name ? ` · ${g.name}` : ''} · candidate ${g.candidate}`, md: g.md, path: g.path, tag: '' })
    if (!pages.length) return [P(small('Nothing waits on the owner, and no stage has closed yet.', 'muted'), 'no-records')]
    const runsOf = (s: string, base: Font): Run[] => spans(s).map((x): Run => [x.t, x.b ? { ...base, w: 700 } : x.code ? mono(0.8 * 0.86) : base])
    // a line too long for one picture in pieces of whole words, one under the other
    const pieces = (s: string): string[] => {
      const out: string[] = []
      let rest = s
      while (rest.length > 3000) {
        const at = rest.lastIndexOf(' ', 3000)
        const cut1 = at > 0 ? at : 3000
        out.push(rest.slice(0, cut1))
        rest = rest.slice(cut1)
      }
      out.push(rest)
      return out
    }
    // a part is drawn only if its picture holds at most PART characters, well inside what one draw holds; its picture kept for the draw
    const drawable = (b: Blk): boolean => {
      const source = svg(b, 0)
      const alt = wordsOf(source).join('\n')
      if (source.length + alt.length > PART) return false
      PIC_OF.set(b, { source, alt })
      return true
    }
    const blocksB = (bl: MdBlock[]): Blk[] => {
      const out: Blk[] = []
      // words as one part, or, past what one part holds, as two, each cut again until it fits (a single character always drawn)
      const fit = (s1: string, make: (t: string) => Blk) => {
        const b = make(s1)
        // few words are far inside one part whatever their looks: their picture is made when it is drawn
        if (s1.length < SMALL || drawable(b)) {
          out.push(b)
          return
        }
        const sp = s1.lastIndexOf(' ', Math.floor(s1.length / 2))
        const cut1 = sp > 0 ? sp : Math.floor(s1.length / 2)
        fit(s1.slice(0, cut1), make)
        fit(s1.slice(cut1), make)
      }
      for (let i = 0; i < bl.length; i++) {
        const b = bl[i]
        if (b.kind === 'h') for (const s of pieces(b.text)) fit(s, t => (b.level <= 2 ? dsec(t, W) : h4(t, W)))
        else if (b.kind === 'li') {
          const pad = Math.min(Math.floor(W / 2), 18 * b.level)
          for (const s of pieces(b.text)) fit(s, t => (pad ? row([empty(pad, 1), ovl([runsOf(t, sans(0.85))], W - pad)], 0) : ovl([runsOf(t, sans(0.85))], W)))
        } else if (b.kind === 'th' || b.kind === 'tr') {
          // a table: its head and up to twenty of its rows a picture, every cell as its tables draw one. Which row begins the next
          // picture goes by the row's own words, so a row more changes the picture it comes in, and those after it stay
          const head = b.kind === 'th' ? b.cells : []
          let j = b.kind === 'th' ? i + 1 : i
          const rows: string[][] = []
          while (j < bl.length && bl[j].kind === 'tr') rows.push(bl[j++].cells)
          const n1 = Math.max(1, head.length, ...rows.map(r => r.length))
          const fr = Array.from({ length: n1 }, () => 1)
          const cellOf = (t: string): Run[] => runsOf(t, sans(0.8))
          // a row too big for one part is drawn as its cells, one under the other, each under its column's head and in pieces of whole
          // words, every word of it drawn; the rows around it in their tables, a table halved until it fits in one part
          const cellsOf = (x: string[]) => {
            // every column of the table, a cell the row has not drawn empty under its head
            for (let k = 0; k < n1; k++) {
              if (head[k]) for (const s1 of pieces(head[k])) fit(s1, t => h4(t, W))
              for (const s1 of pieces(x[k] ?? '')) fit(s1, t => text(cellOf(t), W, 1.5))
            }
          }
          let headDone = false
          const tableOf = (rs: string[][]) => {
            const k1 = JSON.stringify([W, n1, headDone ? [] : head, rs])
            const t1 = TABLE_AT.get(k1) ?? table(headDone ? [] : head, rs.map(x => ({ cells: Array.from({ length: n1 }, (_, k) => cellOf(x[k] ?? '')) })), fr, W)
            if (PIC_OF.has(t1) || drawable(t1)) {
              if (TABLE_AT.size >= 200) TABLE_AT.clear()
              TABLE_AT.set(k1, t1)
              out.push(t1)
              headDone = true
            } else if (rs.length > 1) {
              const half = Math.ceil(rs.length / 2)
              tableOf(rs.slice(0, half))
              tableOf(rs.slice(half))
            } else cellsOf(rs[0])
          }
          let run: string[][] = []
          const flush = () => {
            if (run.length) tableOf(run)
            run = []
          }
          if (!rows.length) {
            const t0 = table(head, [], fr, W)
            if (drawable(t0)) out.push(t0)
            else for (const h of head) for (const s1 of pieces(h)) fit(s1, t => h4(t, W))
          }
          for (const x of rows) {
            if (x.some(t => t.length > 3000)) {
              flush()
              cellsOf(x)
              continue
            }
            if (run.length >= ROWS || (run.length >= FEWEST && parseInt(shortOf(x.join('|')), 36) % 4 === 0)) flush()
            run.push(x)
          }
          flush()
          i = j - 1
        } else for (const s of pieces(b.text)) fit(s, t => text(runsOf(t, sans(0.85)), W, 1.55))
      }
      return out
    }
    const partsOf = (md: string): Blk[] => {
      const k = `${W}\n${md}`
      let got = PARTS_AT.get(k)
      if (!got) {
        if (PARTS_AT.size >= 32) PARTS_AT.clear()
        got = blocksB(mdBlocks(md))
        PARTS_AT.set(k, got)
      }
      return got
    }
    const picOf = (b: Blk): { source: string; alt: string } => {
      let p = PIC_OF.get(b)
      if (!p) {
        const source = svg(b, 0)
        p = { source, alt: wordsOf(source).join('\n') }
        PIC_OF.set(b, p)
      }
      return p
    }
    const partP = (b: Blk, named: (s: string) => string) => {
      const p = picOf(b)
      return (
        <Box key={named(shortOf(p.alt))} flexDirection="row" flexShrink={0}>
          {pic(p.source, p.alt)}
        </Box>
      )
    }
    return pages.flatMap(pg0 => {
      const same = naming(), named = (s: string) => same(`${pg0.key}-${s}`)
      const pg = { ...pg0, path: pathWords(pg0.path, kit.folder) }
      const all = partsOf(pg.md)
      // each page is paged in the panel's own store: its start, the first part drawn (none kept, or past the page's end: its
      // first); from it as many parts as fit, never none while one is left; its "more parts" line a press to the part after the last
      // drawn, and, once moved on, a press back to its start; nothing sent
      const kept = d.parts?.[pg.key] ?? 0
      const at = kept > 0 && kept < all.length ? kept : 0
      const shown: Blk[] = []
      // past what one draw holds no more is made: that draw is given up whatever follows
      for (let k = at, room = WHOLE.chars; k < Math.min(all.length, at + Math.max(1, most(all.length, lean))) && room >= 0; k++) {
        shown.push(all[k]!)
        room -= picOf(all[k]!).source.length
      }
      const left = all.length - at - shown.length
      const startAt = (k: number) => (x: Desk): Desk => ({ ...x, parts: { ...(x.parts ?? {}), [pg.key]: k } })
      const headB = col([row([dsec(pg.title, W - (pg.tag ? 120 : 0)), ...(pg.tag ? [down(tagp(pg.tag, pg.tag === 'met'), 12)] : [])], 10, 'start', W, 'between'), line(pg.path, mono(0.74, 'muted'), W, 1.5)], 0, W)
      return [
        P(headB, `${pg.key}-head`),
        at > 0 ? rowOf(`${pg.key}-from`, [pbMove(`${pg.key}-start`, '‹ Back to the start', '', startAt(0)), P(line(`parts ${at + 1} to ${at + shown.length} of ${all.length}`, sans(0.78, 'muted'), 220, 1.5), `${pg.key}-range`)]) : null,
        ...shown.map(b => partP(b, named)),
        left > 0 ? unit(`${pg.key}-more`, small(`${left} more parts · the whole page: ${pg.path}`, 'accent', 0.8), moveFn(startAt(at + shown.length))) : null,
      ]
    })
  }

  let body: unknown[]
  if (lean < 0) body = [P(small('This view is too long for the app to draw. Ask for it in the chat.', 'muted'), 'too-long')]
  else if (card && d.finding) body = findingPage(card)
  else if (card) body = decisionPage(card)
  else if (tabNow === 'devagent') body = devagentView(c)
  else if (tabNow === 'devagents' && vid && vid.devagents.length) body = devagentsView()
  else if (tabNow === 'messages' && vid && vid.messages) body = messagesView()
  else if (tabNow === 'progress' && vid && vid.pace) body = progressView()
  else if (tabNow === 'today') body = todayView()
  else if (tabNow === 'decisions') body = decisionsView()
  else if (tabNow === 'records' && vid) body = recordsView()
  else body = projectView()
  return (
    <Box key="console" flexDirection="column" borderStyle="round" borderColor={EDGE}>
      {bar}
      <Box key="body" flexDirection="column" gap={1} paddingX={2} paddingY={2}>
        {tabs}
        {body}
      </Box>
    </Box>
  )
}
