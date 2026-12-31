// ViD's face (0.26.10.29): the panel's data, as checks/face.sh writes it,
// and the values the panel keeps. Every field is always set (no undefined:
// the desktop app refuses a drawing that hands one on).

// usability (P7): a seventh kind, `alone`: each item one question asked on its own
export type Kind = 'text' | 'questions' | 'list' | 'objections' | 'decided' | 'figures' | 'alone'
export type Act = { id: string; label: string; words: boolean }
// usability (P1, P7): preset is the answer an item starts at (`choose:<choice>`, `<act>` or `<act>:<words>`, "" for
// none), presetBy who set it (`vid`: ViD's recommendation for the item; `standing`: its section's standing act);
// alone, asked on its own; norecommend, ViD said it has none
// usability (P10): about, the <section>/<item> a finding is about, or ""
// 0.26.10.29.6 (S10): look, why ViD points to the item (one of three), or ""; the pointed items come first in their section
export type FaceItem = { id: string; text: string; detail: string[]; recommend: string; choices: string[]; value: string; preset: string; presetBy: string; alone: boolean; norecommend: boolean; about: string; look: string }
export type FaceSection = { id: string; kind: Kind; title: string; source: string; empty: boolean; why: string; acts: Act[]; items: FaceItem[] }
export type Sitting = {
  format: number
  sitting: string
  stop: number
  session: string
  written: string
  state: string
  ended: string
  title: string
  send: string
  closing: string
  // usability (P12): the short phrase for when it waits
  ready: string
  sections: FaceSection[]
}
// usability (P11): agreed, the line of what was agreed at a done stop ("Done" with none), "" for a stop not done
export type Stop = { n: number; name: string; state: string; sitting: boolean; agreed: string }
// usability (P6): the wait's parts, each done, now or to come (FB-3 D2: or stopped), and what ViD is doing; FB-3 D2: stop,
// what a call that stopped needs, "" for none; written, when the parts were last written (UTC), "" where not said
export type WaitPart = { name: string; state: string }
export type Wait = { parts: WaitPart[]; now: string; stop: string; written: string }
// FB-3 D1: an item of the owner's list, its empty fields ""; the list, null outside ticket mode: the open items in order,
// the newest done and how many are done
export type BacklogItem = { id: string; state: string; who: string; words: string; next: string; note: string }
export type Backlog = { items: BacklogItem[]; done: BacklogItem[]; doneCount: number }
// usability (P9): a page of the pages script's index: its id, title, file's full path, link ("" for none), the stops due
export type Page = { id: string; title: string; file: string; link: string; stops: number[] }
export type Standing = { format: number; written: string; current: number; turn: string; sitting: string; session: string; next: string; wait: Wait; backlog: Backlog | null; pages: Page[]; stops: Stop[] }
// usability (P4): .vid/face/run.<session id>, as the hooks and the recorder write it
export type Run = { state: string; since: string; last: string }

// What the person has marked on one sitting, not yet sent; then what was sent. A mark is keyed by its
// section and item (`<section>/<item>`): one item may be in two sections.
export type Marks = {
  a: Record<string, string>
  w: Record<string, string>
  note: Record<string, string>
  open: Record<string, boolean>
  noteOpen: Record<string, boolean>
  only: Record<string, boolean>
  sentAt: string
  sentText: string
  sentHow: string
  raw: boolean
  ids: boolean
  refused: string
  // FB-5 A1: the part on show of a section too long to draw whole, from 0
  part?: Record<string, number>
}

// FB-5 A1: the owner's list, .vid/face/list.json as the list's writer makes it from the last sort, the plan and the read. state:
// sorted, stale (something came or changed since) or none (never sorted). A line's ids are the backlog's; its number means it
// until the next sort. choose is the number of the choice ViD would take, 0 for none.
export type ListAsk = { ask: string; about: string; choose: number; why: string; choices: string[]; message: string }
export type ListTodo = { n: string; ids: string[]; title: string; do: string; isNew: boolean; new: string; what: string; asks: ListAsk[]; then: string; details: string }
export type ListWait = { who: string; what: string; since: string; details: string }
// FP-P1 F-34 panel: an ask of ViD on GitHub as the call's lines held it (a ticket's, with the command that decides it); shown, never
// held: no item and no answer. A list written before them has neither key, read as none.
export type ListGhAsk = { what: string; command: string }
export type ListRest = {
  vid: string[]
  later: { when: string; what: string }[]
  team: string[]
  suggested: string[]
  leftOut: string[]
  holds: { id: string; words: string; where: string }[]
  counts: { n: number; words: string }[]
}
// a step's state: accepted, building, taken, nobody or unsent; fill, its pieces done, 0 to 100; flag, its letter in what
// holds the rest up, the same on its row, its box and its card, "" for none
export type ListStep = { id: string; name: string; state: string; fill: number; flag: string }
export type ListRelease = { n: number; name: string; accepted: number; steps: ListStep[]; say: string; stuck: string; words: string }
export type ListHold = { flag: string; id: string; name: string; who: string; done: number; pieces: number; state: string; days: number; by: number }
export type ListCard = {
  id: string
  name: string
  flag: string
  state: string
  ticket: number
  url: string
  done: number
  pieces: number
  who: string
  ready: number
  drafts: number
  pulls: { n: number; url: string; draft: boolean }[]
  sent: string
  days: number
  buildsOn: string[]
  holdsUp: number
  tests: number
  testIds: string[]
  notes: string[]
}
export type ListTeam = { name: string; kind: string; area: string; words: string; releases: { n: number; name: string; words: string; tracks: { name: string; cards: ListCard[] }[] }[] }
// The DevAgent communication design §3.8: ViD's messages to the dev side, newest first, as checks/tell.sh json writes them; say its first
// sentence, state in words, the times "" for none, over when it was finished (in GitHub manual, when it was sent: nothing is open there).
// null where none was sent, and in a list written before them
export type ListMessage = { k: number; n: number; kind: string; to: string; say: string; state: string; open: boolean; sent: string; taken: string; done: string; asked: string; over: string; url: string }
export type ListMessages = { manual: boolean; all: ListMessage[] }
export type List = {
  format: number
  written: string
  messages: ListMessages | null
  // PACE-TAB: the history of accepted tests, in GitHub manual alone; null in a list without it, or with one this panel does not read
  pace: Pace | null
  title: string
  state: string
  sortedAt: string
  unsorted: number
  todo: ListTodo[]
  waiting: ListWait[]
  changed: string[]
  asks: ListGhAsk[]
  pieceAsks: string[]
  rest: ListRest
  plan: { releases: ListRelease[]; hold: { open: number; others: number; built: number; rows: ListHold[] } }
  teams: ListTeam[]
}
// PACE-TAB: the history of accepted tests as pace.ts reads it, a day a whole number, the days since 1 January 1970, UTC. A day something moved:
// accepted by its end, in the plan at its end, accepted that day; of the whole also recorded as accepted outside ViD, added, taken out, opened
// again. old: the plan cannot be read now, and these figures are from before that
export type PaceDay = { d: number; done: number; plan: number; got: number; out: number; add: number; gone: number; back: number }
export type PaceRelease = { n: number; days: PaceDay[] }
export type Pace = { from: number; noDay: number; toPlace: number; old: boolean; days: PaceDay[]; releases: PaceRelease[] }
// FB-5 A1: what the owner pressed on the list. A line is known by the sort's time and its ids: sent holds the answers given, asked
// the lines put as a question, both kept in the store for every conversation; picks, refused, open, shut and shown are the
// panel's alone (open "" the first line not sent; shut, all closed by the owner; shown, what is folded out; page, the part of All
// messages on show, from 0, none kept before it).
export type Said = { at: string; how: string; words: string }
export type ListMarks = {
  sent: Record<string, Said>
  asked: Record<string, Said>
  picks: Record<string, Record<string, string>>
  refused: Record<string, string>
  open: string
  shut: boolean
  shown: Record<string, boolean>
  page?: number
  // PACE-TAB: what is on show where the list holds `pace`: 'progress', or none kept: the list
  view?: string
}

// What the panel read last: its files, or why it cannot show them; and the minute it read them in.
export type View = {
  standing: Standing | null
  sitting: Sitting | null
  run: Run | null
  // FB-7 B6: this conversation's run in GitHub auto is on, by RUN-STATE
  active: boolean
  // FB-5 A1: the owner's list, null for none, and why it cannot be drawn, "" for nothing wrong
  list: List | null
  listProblem: string
  problem: string
  project: boolean
  here: string
  version: string
  opened: string
  // FB-3 D1: the conversation it opened by itself in for the backlog, "" for none
  ranOpen: string
  minute: number
  // usability (P5): when it was read, in ms, by the engine's clock
  now: number
  // usability (P11): the stop the map last moved on from and to, and when (ms); to 0 for none
  moved: { from: number; to: number; at: number }
}

// EW-6: the DevAgent console's file, .vid-watch/console.json (format 1), as checks/watch.sh writes it; every field set by the
// panel's reader (consolemodel.ts), every list possibly empty
export type ConsFlag = { n: number; words: string; agent: boolean }
export type ConsRung = { name: string; done: boolean; now: boolean; note: string }
export type ConsTicket = { step: string; ticket: number; pr: number | null; title: string; state: string; rungs: ConsRung[]; facts: string }
export type ConsCard = {
  id: string
  family: string
  what: string
  who: string
  why: string
  when: string
  binds: string
  held: string
  undo: string
  moved: string
  overlaps: string
  struggle: string
  checked: string
  flags: ConsFlag[]
  module: string
  size: string
  isNew: boolean
  mine: boolean
  thisDevAgent: boolean
  allLanes: boolean
  checkedState: string
  decide: { ok: boolean; why: string }
  questions: { q: string; a: string }[]
  trace: string[]
  reach: { rows: number; onStandIn: number; merged: number; toCome: number; modules: number }
  // the engineer's EN: decisions posted on its ticket, with the DevAgent's reply; the probes on the logs, newest first; its commit
  decisions: { key: string; text: string; by: string; reply: string }[]
  probes: { link: string; attempt: number; observed: string; on: string }[]
  commit: string
  // LIVE-PANELS §7: the card's own file in the console's cards folder, which holds its trace and questions; "" in a file of the earlier
  // form, which holds both itself. trailWhy: what is said while that file is not read, set by the panel alone
  k: string
  trailWhy?: string
}
export type ConsEntry = { day: string; time: string; text: string }
export type ConsStep = { id: string; name: string; ticket: number | null; state: string; after: string; group: string; devagent: string; waits: string }
// n: null for a stage whose name is no number (LIVE-PANELS §8)
export type ConsStage = { n: number | null; name: string; state: string; steps: number; rung: number; facts: string[]; waves: { wave: number; steps: ConsStep[] }[] }
export type ConsBoard = {
  title: string
  run: string
  asOf: string
  counts: { stage: string; stageOf: string; stagesClosed: number; stages: number; stepsClosed: number; steps: number; tickets: number; ticketsOpen: number; merged: number; rowsAccepted: number; waiting: number; waitingFirst: string; devagents: string[] }
  now: string[]
  next: string[]
  waitingWords: string[]
  stages: ConsStage[]
  questions: { q: string; asked: string; ruling: string; open: boolean }[]
  done: ConsEntry[]
  doneMore: number
}
export type ConsFields = { kind: string; stage: string; hold: string; about: string[]; saw: string; promise: string; breaksIf: string; proposal: string; evidence: string; where: string; sameAs: string }
export type ConsForm = { id: string; state: string; toFix: number; fields: ConsFields; marks: Record<string, { ok: boolean; why: string }> }
export type Console = {
  format: number
  written: string
  mode: string
  name: string
  login: string
  lanes: string[]
  keeps: string
  project: string
  stage: string
  about: string
  projectRight: boolean
  notes: { saved: string; behind: boolean; why: string }
  counts: { held: number; open: number; merged: number; mergedOf: number; agents: number; runs: number; testMinutes: number; questions: number; answered: number; lost: number; newForYou: number }
  now: string[]
  next: string[]
  tickets: ConsTicket[]
  agents: { agent: string; ticket: number; job: string; min: string; outcome: string }[]
  runs: { report: string; kind: string; min: string; result: string }[]
  log: ConsEntry[]
  logMore: number
  questions: { state: string; ticket: number; role: string; text: string }[]
  questionsMore: number
  standIns: { kind: string; text: string }[]
  hours: number
  cards: ConsCard[]
  board: ConsBoard | null
  form: ConsForm | null
  // BL-B5: ViD's own records beside the console's, in ViD's console alone; null in a DevAgent's
  vid: VidParts | null
  // LIVE-PANELS §7: the folder beside the file that holds each card's own file, "" in a file of the earlier form; how many cards the file
  // left out as too many
  cardsDir: string
  cardsMore: number
  // LIVE-PANELS §6: a DevAgent's posted view alone, with no file of the reader's own yet: its DevAgent tab is the only one
  viewOnly?: boolean
}
// LIVE-PANELS §6: where the panel reads GitHub for this folder, from its own files: ViD's console (vid: a ViD project in GitHub auto; named:
// a folder that is no project, the records named with /vid-panel) or a DevAgent console (dev: the watch note's). records: the repository
// the settings name for ViD's records, "" for none; code: the code repository; login and name: the watch note's
export type LiveSrc = { kind: 'vid' | 'named' | 'dev'; records: string; code: string; login: string; name: string }
// one DevAgent's posted view: the commit its branch was at when it was read, and the view, or that it could not be read here
export type LiveView = { sha: string; file: Console | null; bad: boolean }
// what this conversation last read on GitHub; every time in ms, 0 for never
export type Live = {
  // the source it was read for, and the repository read now: the records' own, or the one its lock says they moved to
  of: string
  from: string
  // the way gh was last started, by its place in github.ts's list
  bin: number
  // a round under way since; the last one begun; the last one that read all it asked; none before
  busy: number
  tried: number
  good: number
  next: number
  // why the last round did not read all it asked, "" for nothing wrong; until when GitHub asks to wait; few calls left this hour
  fault: '' | 'slow' | 'connection' | 'github' | 'wait' | 'signin' | 'closed' | 'unposted' | 'form'
  wait: number
  few: boolean
  // the lock read last, the repository itself asked last after a "not found", and whether it opened
  lockAt: number
  repoAt: number
  repoOk: boolean
  // ViD's posted console
  consoleTag: string
  console: Console | null
  // the code repository the list is of, the list (each view's branch by its DevAgent's token, at which commit; null while it is not
  // known), and each view read
  code: string
  listTag: string
  list: Record<string, string> | null
  views: Record<string, LiveView>
}
// LIVE-PANELS §8: how far the reading is, which nothing draws, kept apart from what is drawn, so that keeping it draws nothing again
export type Round = Pick<Live, 'of' | 'from' | 'bin' | 'busy' | 'tried' | 'next' | 'lockAt' | 'repoAt' | 'repoOk' | 'consoleTag' | 'code' | 'listTag' | 'list'>
// LIVE-PANELS §7: the last refresh of the watch folder this panel started, and how it ended ("" for none yet); nothing draws it
export type Made = { at: number; state: '' | 'running' | 'done' | 'failed' | 'cannot' }
// EW-6: what the console keeps of its own, never written to a file: the tab, the decision open and its finding page, the filters,
// the search, the page, the ticks, the hours and every text typed, by card id; the lines it sent, by card id
export type Yes = '' | 'yes' | 'no'
export type Desk = {
  // the file as last read, null for none; why it cannot be drawn, "" for nothing wrong; the conversation it opened by itself in
  file: Console | null
  problem: string
  opened: string
  tab: string
  open: string
  from: string
  finding: boolean
  preset: string
  family: string
  flag: number
  module: string
  size: string
  search: string
  page: number
  ticks: string[]
  bulk: string
  hours: number
  hoursOpen: boolean
  hoursWrong: boolean
  note: Record<string, string>
  decision: Record<string, string>
  who: Record<string, Yes[]>
  edits: Record<string, Partial<ConsFields>>
  addOpen: boolean
  said: Record<string, { at: string; text: string; how: string }>
  // what a press could not send yet, and why, "" for none
  hint: string
  // ViD's console: the DevAgent chosen in its DevAgents tab, by name; none kept: the first with a console
  da?: string
  // ViD's console: each record page's start in its Findings and summaries tab, the first part drawn, by the page's key; none kept (a
  // store saved before it): 0, the page's first part
  parts?: Record<string, number>
  // ViD's console: All messages open in its Messages tab, and the part of it on show, from 0; none kept: shut, the first
  msgAll?: boolean
  msgPage?: number
  // LIVE-PANELS §6: where this folder's console is read on GitHub, none kept or null for nowhere
  src?: LiveSrc | null
  // LIVE-PANELS §6: when the post of this folder's console first failed, while it stands, "" for none
  unposted?: string
  // LIVE-PANELS §7: the opened card's own file as read, by its folder and name; ok false when it could not be
  trail?: { key: string; ok: boolean; trace: string[]; questions: { q: string; a: string }[] } | null
  // LIVE-PANELS §7: that the last refresh of this folder did not go through, or cannot here; none kept or "": it did, or none was made
  made?: '' | 'failed' | 'cannot'
}

// how the panel's state holds the two above: each console's file as the words it was read in, "" for none (kept.ts)
export type KeptDesk = Omit<Desk, 'file'> & { file: string }
export type KeptLive = Omit<Live, 'console' | 'views'> & { console: string; views: Record<string, Omit<LiveView, 'file'> & { file: string }> }

// BL-B5: ViD's console in GitHub auto, the file checks/next-page.sh console writes (.vid/face/console.json): the DevAgent console's file,
// kind vid, its cards from ViD's decision records, and beside it ViD's records: the title, why the board is null, the findings page, the
// re-plans newest first, each stage's summary from its newest candidate newest first, and the completion report with its outcome (met,
// unmet <n> or unknown), each record's text as it stands
// LIVE-PANELS §4: each path is written from the project's folder; repo, the code repository's name, empty where none is named
export type VidPage = { md: string; path: string }
export type VidParts = {
  title: string
  repo: string
  boardWhy: string
  findings: VidPage | null
  replans: { at: string; what: string; why: string }[]
  stages: { n: number; name: string; candidate: number; md: string; path: string }[]
  completion: { md: string; outcome: string; path: string } | null
  where?: string[]   // beside an outcome `met`: queue.sh addresses' lines for the last closed stage, as they are
  // ViD's messages to the dev side (the DevAgent communication design §3.8), as the owner's list holds them; null while none was sent
  messages: ListMessages | null
  // PACE-TAB: the history of accepted tests (checks/lib/pace.awk), null in a file without it, or with one this panel does not read
  pace: Pace | null
  // the DevAgents registered with the project, in the registry's order: each one's view as ViD last read it from GitHub (the DevAgent
  // console's own file, format 1), null with why when there is none; BL2-1 D3.5: posted, when DevAgent last saved its notes on GitHub (the
  // view's notes.saved), and read, when ViD last read GitHub for the views, each empty when none
  devagents: { name: string; file: Console | null; why: string; posted: string; read: string }[]
}

declare module 'claude-code' {
  interface PluginState {
    vid: {
      view: Shaped<View>
      marks: Shaped<Record<string, Marks>>
      list: Shaped<ListMarks>
      desk: Shaped<KeptDesk>
      vdesk: Shaped<KeptDesk>
      live: Shaped<KeptLive>
      round: Shaped<Round>
      made: Shaped<Made>
      titled: Shaped<string>
      pace: Shaped<number>
    }
  }
}
