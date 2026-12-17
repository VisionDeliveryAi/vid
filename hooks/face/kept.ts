import type { Console, Desk, KeptDesk, KeptLive, Live } from './types'
import { parseConsole } from './consolemodel'

// The consoles' files in the panel's state. A large project's console is a million characters, and the app takes every value of the state
// apart at each read and each write: as parts, one read of it is some tens of milliseconds and a quiet five seconds made many. So the
// state holds its words, one string, and the parts are made of them once and kept here: the same words give the very same console.
type Read = { value: Console | null; problem: string }
let now = new Map<string, Read>()
let before = new Map<string, Read>()
const WORDS = new WeakMap<Console, string>()

// a console's file read, once for the same words
export function readConsole(words: string): Read {
  let r = now.get(words)
  if (r) return r
  r = before.get(words) ?? parseConsole(words)
  now.set(words, r)
  if (r.value) WORDS.set(r.value, words)
  return r
}
// those asked for neither since the last call nor since the one before are let go
export function letGo(): void {
  before = now
  now = new Map()
}

// every console of a desk or of what was read on GitHub came from readConsole: its words are known
const wordsOf = (c: Console | null): string => (c ? WORDS.get(c) ?? '' : '')
export const sameFile = (a: Console | null, b: Console | null): boolean => a === b || wordsOf(a) === wordsOf(b)
const fileOf = (words: string): Console | null => (words ? readConsole(words).value : null)
export const deskOut = (d: Desk): KeptDesk => ({ ...d, file: wordsOf(d.file) })
export const deskIn = (k: KeptDesk): Desk => ({ ...k, file: fileOf(k.file) })
export const liveOut = (g: Live): KeptLive => ({ ...g, console: wordsOf(g.console), views: Object.fromEntries(Object.entries(g.views).map(([t, v]) => [t, { ...v, file: wordsOf(v.file) }])) })
export const liveIn = (k: KeptLive): Live => ({ ...k, console: fileOf(k.console), views: Object.fromEntries(Object.entries(k.views).map(([t, v]) => [t, { ...v, file: fileOf(v.file) }])) })
