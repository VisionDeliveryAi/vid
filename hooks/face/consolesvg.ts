// EW-6: the DevAgent console's pictures, drawn from its design (the approved console page): the desk look's tokens, light by
// default and dark under prefers-color-scheme as the page itself does, its type (body sans, ids, labels and counts mono, view
// titles serif) and each class the design uses, measured here since a picture lays out its own words. A block is a size and a
// drawing at a place; blocks stack, sit side by side, wrap and frame as the design's flex and grid do. Nothing here presses,
// types or sends: console.tsx puts Buttons, Inputs and Selects where the design has them.

export type Tok = 'bg' | 'panel' | 'fg' | 'muted' | 'line' | 'accent' | 'accent-soft' | 'warn' | 'warn-soft' | 'ok' | 'ok-soft' | 'hub' | 'hub-soft'
export const LIGHT: Record<Tok, string> = {
  bg: '#f6f7f5', panel: '#ffffff', fg: '#1d2420', muted: '#5b6660', line: '#d9dfdb', accent: '#1f6f5c', 'accent-soft': '#e3f0ec',
  warn: '#9a5b00', 'warn-soft': '#fbf0de', ok: '#2e7d4f', 'ok-soft': '#e2f2e8', hub: '#2b4a7a', 'hub-soft': '#e6ecf6',
}
export const DARK: Record<Tok, string> = {
  bg: '#141917', panel: '#1b221f', fg: '#e4ebe7', muted: '#9aa8a1', line: '#2f3a35', accent: '#5fc2a6', 'accent-soft': '#1d332c',
  warn: '#e0a54a', 'warn-soft': '#3a2d17', ok: '#6fcf97', 'ok-soft': '#1b3326', hub: '#8fb0e6', 'hub-soft': '#1e2a3d',
}
const TOKS = Object.keys(LIGHT) as Tok[]
const ID: Record<Tok, string> = { bg: 'b', panel: 'p', fg: 'g', muted: 'u', line: 'l', accent: 'a', 'accent-soft': 'A', warn: 'w', 'warn-soft': 'W', ok: 'o', 'ok-soft': 'O', hub: 'h', 'hub-soft': 'H' }
export const SANS = '"IBM Plex Sans",system-ui,-apple-system,"Segoe UI",sans-serif'
export const MONO = '"IBM Plex Mono",ui-monospace,Menlo,Consolas,monospace'
export const HEAD = '"Fraunces",Georgia,"Times New Roman",serif'
const vars = (t: Record<Tok, string>) => TOKS.map(k => `--${k}:${t[k]}`).join(';')
// f<id> fills, s<id> strokes; zs, zm, zh the three families. LIVE-PANELS §8: a picture holds the fills and strokes it uses and no other: a tab
// draws a hundred pictures, and what each could leave out is what brings a long list past the app's bound
const INKS: Record<string, string> = Object.fromEntries(TOKS.flatMap(k => [[`f${ID[k]}`, `{fill:var(--${k})}`], [`s${ID[k]}`, `{stroke:var(--${k})}`]]))
const THEMES = `svg{${vars(LIGHT)}}@media (prefers-color-scheme: dark){svg{${vars(DARK)}}}`
const FAMILIES = `.zs{font-family:${SANS}}.zm{font-family:${MONO}}.zh{font-family:${HEAD}}`
const styleOf = (drawing: string): string => {
  const used = new Set(Array.from(drawing.matchAll(/ class="([^"]*)"/g)).flatMap(m => m[1]!.split(' ')))
  return `<style>${THEMES}${Object.entries(INKS).map(([k, v]) => (used.has(k) ? `.${k}${v}` : '')).join('')}${FAMILIES}</style>`
}

// A run of words in one look: family, size in px, weight, colour, upper case, letter spacing (em), opacity
export type Font = { f: 's' | 'm' | 'h'; px: number; w: number; c: Tok; up?: boolean; ls?: number; o?: number }
const REM = 16
export const font = (f: Font['f'], rem: number, c: Tok = 'fg', w = 400, more: Partial<Font> = {}): Font => ({ f, px: rem * REM, w, c, ...more })
export const mono = (rem: number, c: Tok = 'fg', w = 400) => font('m', rem, c, w)
export const sans = (rem: number, c: Tok = 'fg', w = 400) => font('s', rem, c, w)
export const label = (rem: number, c: Tok = 'muted', ls = 0.05, w = 500) => font('m', rem, c, w, { up: true, ls })

// Widths, from the fallbacks' metrics (a system sans, Georgia, a monospace), a little wide so words never overrun their box
function charW(ch: string, f: Font): number {
  if (f.f === 'm') return 0.62
  if (ch === ' ') return f.f === 'h' ? 0.27 : 0.29
  if ('il.,:;\'|!’`'.includes(ch)) return 0.3
  if ('fjtrI()[]'.includes(ch)) return 0.38
  if ('mwMW'.includes(ch)) return 0.9
  if (/[0-9]/.test(ch)) return 0.6
  if (ch !== ch.toLowerCase()) return f.f === 'h' ? 0.76 : 0.7
  return f.f === 'h' ? 0.58 : 0.56
}
export function widthOf(s: string, f: Font): number {
  const t = f.up ? s.toUpperCase() : s
  let n = 0
  for (const ch of t) n += charW(ch, f)
  return n * f.px * (f.w >= 600 ? (f.f === 'h' ? 1.1 : 1.07) : 1) + (f.ls ?? 0) * f.px * t.length
}

const esc = (s: string) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;')
const r1 = (n: number) => Math.round(n * 10) / 10
const tspan = (s: string, f: Font) =>
  `<tspan class="z${f.f} f${ID[f.c]}" font-size="${r1(f.px)}"${f.w !== 400 ? ` font-weight="${f.w}"` : ''}${f.ls ? ` letter-spacing="${r1(f.ls * f.px)}"` : ''}${f.o !== undefined ? ` opacity="${f.o}"` : ''}>${esc(f.up ? s.toUpperCase() : s)}</tspan>`

// A block: its size and its drawing at a place
export type Blk = { w: number; h: number; d: (x: number, y: number) => string }
export const empty = (w = 0, h = 0): Blk => ({ w, h, d: () => '' })
export const space = empty

// Words that wrap at a width, as the design's text flows; runs keep their looks
export type Run = [string, Font]
export function text(runs: Run[], max: number, lh = 1.5, opts: { nowrap?: boolean; align?: 'start' | 'end' } = {}): Blk {
  const words: Run[] = []
  for (const [s, f] of runs) for (const w of s.split(/(?<= )/)) if (w) words.push([w, f])
  const lines: Run[][] = [[]]
  let x = 0
  const put = (w: string, f: Font) => {
    const last = lines[lines.length - 1]
    if (last.length && last[last.length - 1][1] === f) last[last.length - 1] = [last[last.length - 1][0] + w, f]
    else last.push([w, f])
    x += widthOf(w, f)
  }
  for (const [w, f] of words) {
    const bare = widthOf(w.trimEnd(), f)
    if (!opts.nowrap && x > 0 && x + bare > max) {
      lines.push([])
      x = 0
    }
    if (!opts.nowrap && x === 0 && bare > max) {
      // a word longer than the line is broken where it must
      let part = ''
      for (const ch of w) {
        if (part && widthOf(part + ch, f) > max) {
          put(part, f)
          lines.push([])
          x = 0
          part = ''
        }
        part += ch
      }
      put(part, f)
      continue
    }
    put(w, f)
  }
  const size = Math.max(...runs.map(r => r[1].px), 1)
  const step = size * lh
  const widths = lines.map(l => l.reduce((n, [s, f], i) => n + widthOf(i === l.length - 1 ? s.trimEnd() : s, f), 0))
  const w = opts.nowrap ? Math.max(...widths, 0) : Math.min(max, Math.max(...widths, 0))
  return {
    w, h: lines.length * step,
    d: (x0, y0) =>
      lines.map((l, i) => {
        if (!l.length) return ''
        const x1 = opts.align === 'end' ? x0 + w - widths[i] : x0
        return `<text x="${r1(x1)}" y="${r1(y0 + i * step + step / 2 + size * 0.35)}" xml:space="preserve">${l.map(([s, f]) => tspan(s, f)).join('')}</text>`
      }).join(''),
  }
}
export const line = (s: string, f: Font, max = 4000, lh = 1.5) => text([[s, f]], max, lh)

// The design's box model: padding, a border (round, or one side), a fill, a radius, a dash, an opacity
export type Frame = { pad?: [number, number, number, number] | number; fill?: Tok | 'none'; stroke?: Tok; sw?: number; rad?: number; dash?: string; top?: [Tok, number]; left?: [Tok, number]; bottom?: [Tok, number]; o?: number; w?: number; minW?: number; ring?: Tok }
export function framed(inner: Blk, fr: Frame): Blk {
  const [pt, pr, pb, pl] = typeof fr.pad === 'number' ? [fr.pad, fr.pad, fr.pad, fr.pad] : fr.pad ?? [0, 0, 0, 0]
  const sw = fr.stroke ? fr.sw ?? 1 : 0
  const tb = fr.top?.[1] ?? 0, lb = fr.left?.[1] ?? 0, bb = fr.bottom?.[1] ?? 0
  const w = Math.max(fr.w ?? 0, fr.minW ?? 0, inner.w + pl + pr + 2 * sw + lb), h = inner.h + pt + pb + 2 * sw + tb + bb
  return {
    w, h,
    d: (x, y) => {
      let s = ''
      const rad = Math.min(fr.rad ?? 0, h / 2)
      const fill = fr.fill && fr.fill !== 'none' ? fr.fill : ''
      if (fill || fr.stroke)
        s += `<rect x="${r1(x + sw / 2)}" y="${r1(y + sw / 2)}" width="${r1(w - sw)}" height="${r1(h - sw)}" rx="${r1(rad)}" class="${fill ? `f${ID[fill]}` : ''}${fr.stroke ? ` s${ID[fr.stroke]}` : ''}"${fill ? '' : ' fill="none"'}${fr.stroke ? ` stroke-width="${sw}"` : ''}${fr.dash ? ` stroke-dasharray="${fr.dash}"` : ''}/>`
      if (fr.ring) s += `<rect x="${r1(x + 0.5)}" y="${r1(y + 0.5)}" width="${r1(w - 1)}" height="${r1(h - 1)}" rx="${r1(rad)}" fill="none" class="s${ID[fr.ring]}" stroke-width="2"/>`
      if (fr.top && tb) s += `<rect x="${r1(x)}" y="${r1(y)}" width="${r1(w)}" height="${tb}" class="f${ID[fr.top[0]]}"/>`
      if (fr.left && lb) s += `<rect x="${r1(x)}" y="${r1(y)}" width="${lb}" height="${r1(h)}" rx="${Math.min(rad, lb)}" class="f${ID[fr.left[0]]}"/>`
      if (fr.bottom && bb) s += `<rect x="${r1(x)}" y="${r1(y + h - bb)}" width="${r1(w)}" height="${bb}" class="f${ID[fr.bottom[0]]}"/>`
      s += inner.d(x + sw + pl + lb, y + sw + pt + tb)
      return fr.o !== undefined ? `<g opacity="${fr.o}">${s}</g>` : s
    },
  }
}
// side by side, top aligned (or centred), with a gap
export function row(blks: Blk[], gap: number, align: 'start' | 'center' | 'end' = 'start', w?: number, justify: 'start' | 'between' = 'start'): Blk {
  const sum = blks.reduce((n, b) => n + b.w, 0) + gap * Math.max(0, blks.length - 1)
  const W = Math.max(w ?? 0, sum), h = Math.max(0, ...blks.map(b => b.h))
  const extra = justify === 'between' && blks.length > 1 ? (W - sum) / (blks.length - 1) : 0
  return {
    w: W, h,
    d: (x, y) => {
      let at = x
      return blks.map(b => {
        const s = b.d(at, y + (align === 'center' ? (h - b.h) / 2 : align === 'end' ? h - b.h : 0))
        at += b.w + gap + extra
        return s
      }).join('')
    },
  }
}
// one above the other
export function col(blks: Blk[], gap: number, w?: number): Blk {
  const live = blks.filter(b => b.h > 0)
  const W = Math.max(w ?? 0, ...live.map(b => b.w), 0), h = live.reduce((n, b) => n + b.h, 0) + gap * Math.max(0, live.length - 1)
  return {
    w: W, h,
    d: (x, y) => {
      let at = y
      return live.map(b => {
        const s = b.d(x, at)
        at += b.h + gap
        return s
      }).join('')
    },
  }
}
// flex-wrap: items in rows at a width
export function flow(blks: Blk[], max: number, gx: number, gy: number, align: 'start' | 'center' = 'start'): Blk {
  const rows: Blk[][] = [[]]
  let x = 0
  for (const b of blks) {
    if (x > 0 && x + b.w > max) {
      rows.push([])
      x = 0
    }
    rows[rows.length - 1].push(b)
    x += b.w + gx
  }
  return col(rows.filter(r => r.length).map(r => row(r, gx, align)), gy)
}
// a grid of columns in fractions of the width; a row as tall as its tallest cell
export function grid(fr: number[], gap: number, w: number, cells: ((w: number) => Blk)[], gy = gap): Blk {
  const total = fr.reduce((a, b) => a + b, 0)
  const ws = fr.map(f => ((w - gap * (fr.length - 1)) * f) / total)
  const rows: Blk[][] = []
  cells.forEach((c, i) => {
    if (i % fr.length === 0) rows.push([])
    rows[rows.length - 1].push(c(ws[i % fr.length]))
  })
  return col(rows.map(r => row(r.map((b, i) => fixed(b, ws[i])), gap)), gy, w)
}
// a rule across, as a border-bottom
export const rule = (w: number, tok: Tok = 'line', sw = 1, dash = ''): Blk => ({ w, h: sw, d: (x, y) => `<path d="M${r1(x)} ${r1(y + sw / 2)}H${r1(x + w)}" class="s${ID[tok]}" stroke-width="${sw}"${dash ? ` stroke-dasharray="${dash}"` : ''}/>` })
export const dot = (r: number, tok: Tok): Blk => ({ w: 2 * r, h: 2 * r, d: (x, y) => `<circle cx="${r1(x + r)}" cy="${r1(y + r)}" r="${r}" class="f${ID[tok]}"/>` })
export const fixed = (b: Blk, w: number, h = b.h): Blk => ({ w, h, d: b.d })
export const down = (b: Blk, dy: number): Blk => ({ w: b.w, h: b.h + dy, d: (x, y) => b.d(x, y + dy) })
export const fade = (b: Blk, o: number): Blk => ({ w: b.w, h: b.h, d: (x, y) => `<g opacity="${o}">${b.d(x, y)}</g>` })

// The whole picture: its size, the design's tokens in both themes, the drawing; under the app's 131,072 characters
export const MAX_SOURCE = 128000
export function svg(b: Blk, pad = 1): string {
  const w = Math.max(1, Math.ceil(b.w + 2 * pad)), h = Math.max(1, Math.ceil(b.h + 2 * pad))
  const drawing = b.d(pad, pad)
  return `<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}">${styleOf(drawing)}${drawing}</svg>`
}

// The words a picture says, for its alt: every text in it, in order, a line each
export function wordsOf(source: string): string[] {
  const out: string[] = []
  for (const m of source.matchAll(/<text[^>]*>(.*?)<\/text>/g)) {
    const s = m[1].replace(/<[^>]+>/g, '').replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&quot;/g, '"').replace(/&amp;/g, '&')
    if (s.trim()) out.push(s.trimEnd())
  }
  return out
}

// ---- the design's elements, class by class (its CSS in rem at 16px) ----

// .fl a flag chip (hub-soft), .fl.ag the agent's reading (dashed warm outline)
export const flChip = (s: string, agent: boolean): Blk =>
  framed(line(s, mono(0.68, agent ? 'warn' : 'hub'), 4000, 1.45), { pad: [1, 6, 1, 6], rad: 4, fill: agent ? 'none' : 'hub-soft', ...(agent ? { stroke: 'warn' as Tok, dash: '3 2' } : {}) })
export const flRow = (flags: { s: string; agent: boolean }[], max: number, gap = 4): Blk => flow(flags.map(f => flChip(f.s, f.agent)), max, gap, 3)
// .tagp a state pill: ok (merged, closed) or on (building, asking)
export const tagp = (s: string, ok: boolean): Blk => framed(line(s, mono(0.7, ok ? 'ok' : 'accent'), 4000, 1.45), { pad: [2, 8, 2, 8], rad: 999, fill: ok ? 'ok-soft' : 'accent-soft' })
// .pill2 a question's state
export const pill2 = (s: string, wait: boolean): Blk => framed(line(s, font('m', 0.66, wait ? 'warn' : 'ok', 400, { up: true }), 4000, 1.4), { pad: [1, 7, 1, 7], rad: 999, fill: wait ? 'warn-soft' : 'ok-soft' })
// .tagd a stand-in's kind: warm, or (.wk) accent
export const tagd = (s: string, wk: boolean): Blk => framed(line(s, mono(0.68, wk ? 'accent' : 'warn'), 4000, 1.4), { pad: [1, 6, 1, 6], rad: 4, fill: wk ? 'accent-soft' : 'warn-soft' })
// .nchip the notes chip: ok, or (.behind) warm
export const nchip = (s: string, behind: boolean): Blk => framed(line(s, mono(0.72, behind ? 'warn' : 'ok'), 4000, 1.45), { pad: [2, 9, 2, 9], rad: 999, fill: behind ? 'warn-soft' : 'ok-soft' })
// .filters span: a bordered chip on the page's background, its first words bold
export const filterChip = (bold: string, rest: string, withText = true): Blk => {
  const t = text([[bold + ' ', sans(0.75, 'fg', 600)], [rest, sans(0.75)]], 4000, 1.45, { nowrap: true })
  return framed(withText ? t : fixed(empty(), t.w, t.h), { pad: [3, 9, 3, 9], rad: 6, fill: 'bg', stroke: 'line' })
}
// .chipx a picked value
export const chipx = (s: string, tok: Tok = 'fg', withText = true): Blk => framed(withText ? line(s, sans(0.78, tok), 4000, 1.45) : fixed(empty(), widthOf(s, sans(0.78)), 0.78 * 16 * 1.45), { pad: [3, 9, 3, 9], rad: 6, fill: 'bg', stroke: 'line' })
// .stepsx span: the form's state, plain, ok or on
export const stepx = (s: string, kind: '' | 'ok' | 'on'): Blk =>
  framed(line(s, mono(0.7, kind === 'ok' ? 'ok' : kind === 'on' ? 'accent' : 'muted', kind === 'on' ? 600 : 400), 4000, 1.45), { pad: [2, 9, 2, 9], rad: 999, fill: kind === 'ok' ? 'ok-soft' : kind === 'on' ? 'accent-soft' : 'none', ...(kind === 'ok' ? {} : { stroke: (kind === 'on' ? 'accent' : 'line') as Tok }) })

// The pressable elements: drawn with their words for the preview, or as the shape alone under the panel's own Button label
// .pbtn a pill button: plain, warm (the main action), on2 (picked), off (drawn off)
export type Pb = '' | 'warm' | 'on2' | 'off'
export const pbtnFont = (k: Pb): Font => sans(0.76, k === 'warm' ? 'warn' : k === 'on2' ? 'accent' : 'fg', k === 'warm' || k === 'on2' ? 600 : 400)
const shape = (s: string, f: Font, lh: number, withText: boolean): Blk => (withText ? line(s, f, 4000, lh) : fixed(empty(), widthOf(s, f), f.px * lh))
export const pbtn = (s: string, k: Pb = '', withText = true): Blk =>
  framed(shape(s, pbtnFont(k), 1.45, withText), { pad: [4, 10, 4, 10], rad: 7, stroke: k === 'warm' ? 'warn' : k === 'on2' ? 'accent' : 'line', fill: k === 'warm' ? 'warn-soft' : k === 'on2' ? 'accent-soft' : 'bg', ...(k === 'off' ? { o: 0.55 } : {}) })
// .pre a saved filter, or picked (.on): the accent fill, its words in the panel's colour
export const preFont = (on: boolean): Font => sans(0.8, on ? 'panel' : 'fg', on ? 600 : 400)
export const pre = (s: string, on: boolean, withText = true): Blk => framed(shape(s, preFont(on), 1.5, withText), { pad: [5, 12, 5, 12], rad: 999, fill: on ? 'accent' : 'bg', stroke: on ? 'accent' : 'line' })
// .tabs span: a tab, the current one over its accent line
export const tabFont = (on: boolean): Font => sans(0.8, on ? 'fg' : 'muted', on ? 600 : 400)
export const tab = (s: string, on: boolean, withText = true): Blk => framed(shape(s, tabFont(on), 1.5, withText), { pad: [6, 10, 4, 10], ...(on ? { bottom: ['accent' as Tok, 2] } : { pad: [6, 10, 6, 10] }) })
// the tab bar's line under the tabs
export const tabLine = (w: number): Blk => rule(w)

// .dsec a section heading; .box h4 a box's heading
export const dsec = (s: string, w: number, first = false): Blk => col([empty(w, first ? 0 : 12), line(s, label(0.72, 'muted', 0.06), w, 1.4), empty(w, 4)], 0, w)
export const h4 = (s: string, w: number): Blk => col([line(s, label(0.78), w, 1.4), empty(w, 2)], 0, w)
// .box a framed box on the page's background (.warmbox warm)
export const boxed = (inner: (w: number) => Blk, w: number, warm = false): Blk => framed(inner(w - 26), { pad: [10, 12, 10, 12], rad: 8, fill: warm ? 'warn-soft' : 'bg', stroke: warm ? 'warn' : 'line', w })
// .ovl a box's bullet list
export function ovl(lines: Run[][], w: number, more = ''): Blk {
  const items = lines.map(l => {
    const t = text(l, w - 18, 1.5)
    const size = Math.max(...l.map(r => r[1].px), 1)
    return { w, h: t.h, d: (x: number, y: number) => `<circle cx="${r1(x + 7)}" cy="${r1(y + size * 0.78)}" r="2" class="fg"/>` + t.d(x + 18, y) }
  })
  return col([...items, ...(more ? [line(more, sans(0.8, 'accent'), w, 1.5)] : [])], 3, w)
}
// .counts div a count tile: its label, the number in mono, a small line under; mine (accent) or own (warm)
export function tile(lab: string, n: string, sub: string, kind: '' | 'mine' | 'own' = '', withSub = true): Blk {
  const f = sans(0.76)
  const subB = sub ? (withSub ? line(sub, f, 4000, 1.55) : fixed(empty(), widthOf(sub, f), f.px * 1.55)) : empty(1, f.px * 1.55)
  const inner = col([line(lab, f, 4000, 1.55), n ? line(n, font('m', 0.95, 'fg', 700), 4000, 1.5) : empty(), subB], 0)
  return framed(inner, { pad: [6, 10, 6, 10], rad: 8, minW: 96, stroke: kind === 'mine' ? 'accent' : kind === 'own' ? 'warn' : 'line', fill: kind === 'mine' ? 'accent-soft' : kind === 'own' ? 'warn-soft' : 'bg' })
}
// .strip11 / .seg: rungs, each a top border by its state, its words under
export function strip(rungs: { s: string; state: 'ok' | 'now' | 'iss' | '' }[], w: number, per: number, rem = 0.68, gap = 3): Blk {
  const cols = w < 520 && per > 6 ? 4 : per
  const cw = (w - gap * (cols - 1)) / cols
  const cells = rungs.map(r =>
    framed(text([[r.s, sans(rem, r.state === 'now' ? 'accent' : r.state === '' ? 'muted' : 'fg', r.state === 'now' ? 600 : 400)]], cw, 1.25), { pad: [4, 0, 0, 0], top: [r.state === 'ok' ? 'ok' : r.state === 'now' ? 'accent' : r.state === 'iss' ? 'warn' : 'line', 4], w: cw }),
  )
  const rows: Blk[] = []
  for (let i = 0; i < cells.length; i += cols) rows.push(row(cells.slice(i, i + cols).map(c => fixed(c, cw)), gap))
  return col(rows, 8, w)
}
// .sc a step chip: a left border by its state, its state in small capitals under
export const sc = (name: string, state: string, kind: 'ok' | 'on' | '', w: number): Blk =>
  framed(col([text([[name, sans(0.74)]], w - 20, 1.4), line(state, font('s', 0.66, kind === 'ok' ? 'ok' : kind === 'on' ? 'accent' : 'muted', 400, { up: true, ls: 0.04 }), w - 20, 1.4)], 0), { pad: [4, 7, 4, 7], rad: 5, stroke: 'line', fill: 'panel', left: [kind === 'ok' ? 'ok' : kind === 'on' ? 'accent' : 'line', 4], w })
// a table (.mock): th on the page's background, every cell's bottom border, cells top aligned
export type Cell = Run[] | Blk
export function table(head: string[], rows: { cells: Cell[]; o?: number }[], fr: number[], w: number, pad: [number, number] = [6, 8]): Blk {
  const [py, px] = pad
  const total = fr.reduce((a, b) => a + b, 0)
  const ws = fr.map(f => (w * f) / total)
  const cell = (c: Cell, cw: number) => framed(Array.isArray(c) ? text(c, cw - 2 * px, 1.5) : c, { pad: [py, px, py, px], w: cw })
  const lineRow = (cells: Blk[], o?: number, th = false) => {
    const h = Math.max(...cells.map(c => c.h))
    const r = row(cells.map((c, i) => fixed(c, ws[i], h)), 0)
    const b = col([framed(r, th ? { fill: 'bg' } : {}), rule(w)], 0, w)
    return o !== undefined ? fade(b, o) : b
  }
  const headRow = head.length ? [lineRow(head.map((t, i) => cell([[t, font('s', 0.8, 'muted', 600, { ls: 0.03 })]], ws[i])), undefined, true)] : []
  return col([...headRow, ...rows.map(r => lineRow(r.cells.map((c, i) => cell(c, ws[i])), r.o))], 0, w)
}
// .donel a list by day: a line down the left, a dot an entry, the day in small capitals, the time in mono
export function donel(days: { day: string; items: { t: string; s: string }[] }[], more: string, w: number): Blk {
  const parts: Blk[] = []
  for (const d of days) {
    parts.push(col([empty(1, 6), line(d.day, font('m', 0.7, 'muted', 400, { up: true }), w - 16, 1.4)], 0))
    for (const it of d.items) {
      const b = text([[it.t + '  ', mono(0.82, 'muted')], [it.s, sans(0.82)]], w - 16, 1.5)
      parts.push({ w: b.w, h: b.h, d: (x, y) => `<circle cx="${r1(x - 15)}" cy="${r1(y + 10)}" r="4" class="fo"/>` + b.d(x, y) })
    }
  }
  if (more) parts.push(line(more, sans(0.82, 'accent'), w - 16, 1.5))
  const inner = col(parts, 5, w - 16)
  return { w, h: inner.h, d: (x, y) => `<rect x="${r1(x)}" y="${r1(y)}" width="2" height="${r1(inner.h)}" class="fl"/>` + inner.d(x + 16, y) }
}
// .kv a key and value list: the key in mono, muted; a value not found in the warm colour
export const kv = (pairs: [string, string][], w: number): Blk =>
  col(pairs.map(([k, v]) => row([fixed(down(line(k, mono(0.76, 'muted'), 84, 1.5), 2), 84), empty(12, 1), text([[v || 'not found', sans(0.84, v === 'not found' || v === 'not given' || !v ? 'warn' : 'fg')]], w - 96, 1.5)], 0)), 5, w)
// .chain the trace: mono lines as written
export const chain = (lines: string[], w: number): Blk => col(lines.map(l => text([[l, mono(0.74)]], w, 1.6)), 0, w)
// .bulk drawn in pieces that join: each piece the bar's tint and its top and bottom border, the first and last its round ends
export function barSeg(inner: Blk, h: number, part: 'first' | 'mid' | 'last', pad: [number, number, number, number]): Blk {
  const w = inner.w + pad[1] + pad[3]
  return {
    w, h,
    d: (x, y) => {
      const x0 = part === 'first' ? x + 0.5 : x - 30, x1 = part === 'last' ? x + w - 0.5 : x + w + 30
      return `<rect x="${r1(x0)}" y="${r1(y + 0.5)}" width="${r1(x1 - x0)}" height="${r1(h - 1)}" rx="8" class="fA sa" stroke-width="1"/>` + inner.d(x + pad[3], y + (h - inner.h) / 2)
    },
  }
}
// the window's bar: three dots and its line, on the page's background, its bottom border
export function wbar(title: string, w: number): Blk {
  const t = line(title, mono(0.74, 'muted'), w - 80, 1.5)
  const inner = row([row([dot(4.5, 'line'), dot(4.5, 'line'), dot(4.5, 'line')], 10, 'center'), t], 10, 'center')
  return col([framed(inner, { pad: [7, 12, 7, 12], fill: 'bg', w }), rule(w)], 0, w)
}
