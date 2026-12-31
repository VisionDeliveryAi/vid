"""Purpose: ViD's app, the build of one project behind its chat (docs/specs/DELIVERY-RUN-SPEC.md, E1, E2, E4 to E6, E8, E10): what starts it, whether it is on, whether it is at work, and when the app sends its start line once more.
It goes by what the app saw itself, kept on disk with the chat, and by a few lines of ViD's own records; it decides nothing of ViD's. serves: both"""
import os, re, threading, time
import delivery

PROGRAM = 'claude'   # ViD's planner has run on no other yet (E11)
MINUTE = float(os.environ.get('VID_APP_MINUTE', 60))   # in seconds; the variable is there for the cases
LINES = {'run': 'vid:vid-run', 'develop': 'vid:vid-develop', 'next': 'vid:vid-next'}
# why the start line goes out once more (E5's table), as the chat says it; and those that count as a try
WHY = {'closed': 'the app was closed', 'broke': 'the program had broken off', 'limit': 'your usage limit is free again', 'wake': 'nothing had woken ViD', 'answer': 'an answer was there', 'idle': 'ViD had stopped and named no reason', 'errors': 'ViD had stopped after three errors', 'set': 'it starts with the new setting', 'card': 'what it lacked is there'}
TRIES = ('broke', 'wake', 'idle', 'errors')


class Build:
    def __init__(s, chat): s.c = chat
    m = property(lambda s: s.c.m.get('build'))   # None while there is none; way, line, on, work, waited, next, tries, pausing, base, off
    talk = property(lambda s: s.c.talks.get('build'))
    def keep(s, **k):
        if any(s.m.get(a) != b for a, b in k.items()): s.c.set(build={**s.m, **k})
    def kind(s): return 'manual' if s.m['way'] == 'next' or delivery.reader(s.c.folder) == 'manual' else s.m['way']
    def busy(s): return 'build' in s.c.busy or s.c.sending and s.c.m['to'] == 'build'
    def waits(s): return getattr(s.talk, 'waits', 0)
    def beside(s): return bool(getattr(s.talk, 'helps', 0) or s.m['way'] != 'develop' and s.waits())   # without GitHub a command left running may be a server for tests, and is no work
    def alive(s): return s.busy() or bool(getattr(s.talk, 'helps', 0) or s.waits())
    def landing(s): return os.path.isdir(os.path.join(s.c.folder, *delivery.LANDING.split('/')))
    def awake(s): return bool(s.m and s.m['on'] and s.m['work'])

    def run(s):
        """How ViD's record says the run stands. A hold after a stage whose corrections are still under way, so that the stage is not closed, stops nothing: it stands as any run that is on."""
        r = delivery.state(s.c.folder)['run']; m = s.m['way'] == 'run' and re.match(r'stopped owner asked to hold after stage (\d+)', r); return 'active' if m and not delivery.closed(s.c.folder, m.group(1)) else r
    def word(s):
        """What ViD's record of a build on GitHub says the owner asked for, `to pause` or `to hold after stage <n>`, while no turn runs; '' from the press of "Go on" until its `continue` has gone out, so that nothing holds that back."""
        m = s.m
        if not m or m['way'] != 'run' or s.kind() == 'manual' or s.busy() or m.get('more') or any(h.get('own') and h['t'] == 'continue' for h in s.c.m['held']): return ''
        r = s.run(); return r[len('stopped owner asked '):] if r.startswith('stopped owner asked ') else ''
    def paused(s):
        """The one truth on a pause of ViD's own record, for the page, the box and the press, and for what the app does by itself: nothing."""
        return s.word().startswith('to pause')
    def hold(s):
        """The closed stage after which it stands still as asked. Beside a wait a hold is no stop: ViD still takes what comes back."""
        m = re.match(r'to hold after stage (\S+)', s.word()); return m.group(1) if m and not s.beside() else ''

    # --- what the person presses (E1, E5, E8, E10) ---
    def start(s, way, repo=''):
        c = s.c
        with c.lock:
            if c.busy or c.sending or c.open or c.helps(): return {'no': 'ViD is still at work in the chat, or asks you something there. Start when that is over.'}
            new = not s.m
            for t in [t for k, t in c.talks.items() if k == 'spec']: threading.Thread(target=t.close, daemon=True).start()   # the talk about the spec is over; it goes on from its file
            c.talks.pop('spec', None); c.set(build={'way': way, 'repo': repo, 'on': way != 'next', 'work': False, 'waited': False, 'next': None, 'tries': [], 'pausing': None, 'base': [0, 0], 'off': None})
            if new: c.thin('ViD builds now')
            if c.m['to'] != 'build': c.set(to='build')
            return c.go(s.line(), 'build', None if way == 'next' else '')
    def line(s):
        """What starts it: with the name of the records' repository while the folder is empty (E10), for ViD takes that in an empty one alone."""
        return '/' + LINES[s.m['way']] + (' ' + s.m['repo'] if s.m['repo'] and not os.path.exists(os.path.join(s.c.folder, '.vid')) else '')
    def press(s, what, way='run', repo=''):
        c = s.c
        if what == 'start': return s.start(way, repo) if way in LINES else {'no': 'There is no such way.'}
        if what == 'settle': return s.goon() if s.m else s.start('develop' if delivery.reader(c.folder) == 'local' else 'run')   # "Go on here", "I closed it"
        if what == 'look': return s.start('next') if not s.m or s.m['way'] != 'next' and not s.alive() else {'no': 'ViD is at work already.'} if c.busy or c.sending or c.open else c.go('/' + LINES['next'], 'build')
        if not s.m: return {'no': 'No build is running from this folder.'}
        if what == 'goon' and c.building() == 'elsewhere': return {'no': 'Another conversation has the build. The page Now, under Delivery, brings it here.'}   # two must not build one project (E10)
        return {'goon': s.goon, 'pause': s.pause, 'again': s.again}.get(what, lambda: {'no': 'There is no such press.'})()
    def goon(s):
        c = s.c
        with c.lock:
            if c.busy or c.sending or c.open: return {'no': 'ViD is at work already, or asks you something in the chat.'}
            owner = s.run().startswith('stopped owner asked'); s.keep(on=True, next=None, tries=[], pausing=None, off=None, waited=False, more=owner and s.m['way'] != 'develop')
            return c.go('continue' if owner and s.m['way'] == 'develop' and c.m['conv'].get('build') else s.line(), 'build', '')
    def pause(s):
        c = s.c
        with c.lock:
            s.keep(on=False, next=None, more=False, off={'why': 'you', 'at': time.time()})
            if s.m['way'] != 'develop': s.keep(pausing='pause')
            elif s.busy() or s.beside(): c.set(held=c.m['held'] + [{'t': 'pause', 'to': 'build', 'n': c.m.get('hn', 0) + 1, 'own': True}], hn=c.m.get('hn', 0) + 1); c.into('build') if s.busy() else c.next()
        return {}
    def again(s):
        """With what was set since. Where the owner's word holds it, this press takes that back, as "Go on" does."""
        s.keep(pausing='again', **({'on': True, 'work': True, 'next': None, 'tries': [], 'off': None, 'more': True} if s.paused() or s.hold() else {})); return {}
    def stopped(s):
        """The Stop button: what works ends at once, and the build is paused with it."""
        s.keep(on=False, next=None, more=False, pausing=None, work=False, off={'why': 'you', 'at': time.time()})

    # --- what the app sees (E5) ---
    def heard(s):
        """The person's word, or a start line of the app's own: what ViD's records hold now is what was there before it."""
        s.keep(base=delivery.counts(s.c.folder))
    def began(s): s.keep(work=True, next=None)
    def ended(s, how, empty, until):
        """A turn is over. An empty one, with which the program begins after a reopening, counts for nothing, but that the real one has to follow."""
        if empty: return s.due('wake')
        if how == 'done':
            if s.m.get('more'): s.keep(more=False); s.c.set(held=[{'t': 'continue', 'to': 'build', 'n': s.c.m.get('hn', 0) + 1, 'own': True}] + s.c.m['held'], hn=s.c.m.get('hn', 0) + 1)   # after a pause the owner asked for: behind the start line, once that turn has ended (E5)
            s.keep(work=s.beside(), waited=bool(s.m['waited'] or s.waits()))
            if not s.m['work']: s.due(s.reason())
        elif until is not None: s.due('limit', until or None)
        elif how != 'stopped' and not s.beside(): s.due('broke')   # beside a wait that still runs its end brings the next turn
    def quiet(s):
        """What went on beside the ended turn is over, and no turn has begun."""
        if s.m['work'] and not s.m['next']: s.due('wake')
    def back(s):
        """The app is open again."""
        if not s.m: return
        n = s.m['next']; n = n if n and n['why'] == 'limit' and n['at'] > time.time() else None; s.keep(pausing=None, next=n, **({'work': False} if s.m['pausing'] == 'pause' else {}))
        if n: return   # the limit is not free sooner because the app was closed
        s.due('closed') if s.m['work'] else s.due(s.reason())
    def reason(s):
        """Why a build that ended its turn beside nothing goes on all the same, by ViD's own records: GitHub auto alone; None where it is the person's turn, or ViD's own stop."""
        f, r = s.c.folder, s.run()
        if s.m['way'] != 'run' or delivery.reader(f) != 'auto': return None
        if r.startswith('stopped'): return 'errors' if not r.startswith(('stopped owner asked', 'stopped lost the lock')) and 'lost the lock' not in r and delivery.errors(f) else None
        a, n = delivery.counts(f), s.m['base']
        return 'answer' if r == 'waiting' and a[0] > n[0] and a[1] == n[1] else 'idle' if r == 'active' and s.m['waited'] else None
    def due(s, why, at=None):
        """When the line goes out: at once after an opening, else after a minute; half an hour later within an hour of the last try; after ten tries in a day not at all."""
        if not why or not s.m['on'] or s.paused() or s.hold(): return
        now = time.time(); at = at or now + {'closed': 0, 'limit': 60 * MINUTE}.get(why, MINUTE)
        if why in TRIES:
            l = [t for t in s.m['tries'] if now - t < 1440 * MINUTE]
            if len(l) >= 10: return s.keep(on=False, next=None, off={'why': 'tries', 'at': now})
            if l and now - l[-1] < 60 * MINUTE: at = now + 30 * MINUTE
        s.keep(next={'why': why, 'at': at})
    def tend(s):
        """Each second: what is due goes out, if it still holds and nothing of this conversation works, waits or asks; and what is to be paused is closed once its turn has ended."""
        c, m = s.c, s.m
        if not m or not (m['pausing'] or m['next'] or m['on']): return
        with c.lock:
            m = s.m
            if m['pausing']: return s.close()
            if not m['on']: return
            if s.kind() == 'manual': return s.keep(on=False, next=None)
            if s.paused() or s.hold(): return s.keep(next=None, work=s.beside())
            n = m['next']
            if not n:
                if not m['work'] and not s.alive() and delivery.state(c.folder)['run'] == 'complete': s.keep(on=False)
                return
            if time.time() < n['at'] or c.busy or c.sending or c.open or c.stopping or (c.state or {}).get('k') in ('brings', 'first', 'missing', 'signin', 'plugin'): return
            if delivery.state(c.folder)['run'] == 'complete': return s.keep(on=False, work=False, next=None)
            if s.busy() or s.beside() or c.building() == 'elsewhere' or n['why'] in ('answer', 'idle', 'errors') and s.reason() != n['why']: return s.keep(next=None)
            s.send(n['why'])
    def send(s, why):
        c = s.c; s.keep(next=None, waited=False, tries=s.m['tries'][-19:] + [time.time()] if why in TRIES else s.m['tries']); s.heard()
        l = s.line(); c.go(l, 'build', 'Building goes on: %s. Sent: `%s`' % (WHY[why], l))
    def unsent(s):
        """The program can't work, or something has to be agreed to first: the line waits until that is done."""
        if s.m['on']: s.keep(next={'why': 'card', 'at': time.time()})
    def close(s):
        """Ends the build's program, once its turn has ended and no approval is being written into the spec."""
        t, p = s.talk, s.m['pausing']
        if s.busy() or s.landing() and s.alive() or p == 'again' and getattr(t, 'helps', 0): return
        s.c.talks.pop('build', None); t and threading.Thread(target=t.close, daemon=True).start(); s.c.shut('Closed when the building was paused: nothing was run.', t)
        s.keep(pausing=None)
        if p == 'again' and s.m['on']: return s.send('set')
        s.keep(work=False)

    # --- how it stands, for the box, and for Delivery's pages ---
    def other(s):
        """Whether what the build may do was set anew since its program started."""
        t, a = s.talk, s.c.app; m = a.chosen(PROGRAM, True) or ({} if t and t.found else a.conf['first'].get(PROGRAM) or {}); return bool(t and t.p and t.given != m and not s.m['pausing'])
    def act(s):
        """The one press in the box: "Go on" whenever building is paused, or on and nothing works or waits; not while ViD waits for the answer that stands above."""
        c = s.c
        if not s.m or s.kind() == 'manual' or c.m['to'] == 'design' or c.open or c.stopping: return None
        if s.other(): return ['again', 'Start it again with this']
        if s.busy() or s.m['pausing'] or c.busy or c.sending or (c.state or {}).get('k') in ('brings', 'first') or delivery.state(c.folder)['run'] == 'complete' or c.sitting or c.building() == 'elsewhere': return None
        return ['goon', 'Go on'] if not s.beside() or (not s.m['on'] or s.paused()) and s.m['way'] != 'develop' else None
    def box(s, r, you):
        """What the box says while nothing of the build's turn runs; None: as for the spec."""
        c, m = s.c, s.m
        if not m or c.m['to'] == 'design' or s.kind() == 'manual': return None
        run, k, n, clock = s.run(), (c.state or {}).get('k'), m['next'], lambda t, f='%H:%M': time.strftime(f, time.localtime(t))
        if m['pausing']: return r('work', 'rest', 'Pausing', 'ViD is writing your approval into the spec. Then it stops.' if s.landing() else 'One moment.')
        if m['way'] == 'develop' and not m['on'] and s.beside(): return r('work', 'rest', 'Pausing', 'ViD stops after the step it is at.')
        if k == 'limit' and m['on'] and n: return r('still', '‖', 'Your usage limit is reached', clock(n['at'], 'Goes on by itself on %a, %H:%M.'), '', 'Usage limit reached')
        if k in ('brings', 'first', 'missing', 'signin', 'plugin') or c.sitting: return None
        if s.paused() and (s.beside() or m['on'] and c.building() != 'elsewhere'): return r('still', '‖', 'Paused', 'ViD still checks what comes back.' if s.beside() else 'You asked ViD to stop. “Go on” takes it up again.')
        if n and m['on']:
            at = 'Next try at %s. ' % clock(n['at']); w = {'errors': 'ViD stopped after three errors.', 'broke': 'The program broke off.', 'wake': 'Nothing has woken ViD.', 'idle': 'ViD stopped and named no reason.', 'answer': 'An answer is there.', 'limit': 'Your usage limit is reached.'}.get(n['why'])
            return r('still', '‖', 'ViD is building', at + w, (c.state or {}).get('why', '')) if w else r('work', 'go', 'ViD is building', 'The app starts it again.')
        if s.beside():
            q = delivery.asks(c.folder) if delivery.reader(c.folder) == 'auto' else 0
            if q: return r('you', '▸', 'ViD is building', '%d for you. The rest goes on.' % q)
            h = getattr(s.talk, 'helps', 0); return r('work', 'go', 'ViD is building', 'It looks again by itself.' if not h else 'A helper goes on without you.' if h == 1 else '%d helpers go on without you.' % h, 'You need not do anything. What comes back wakes ViD, and you can write at any time.')
        if run == 'complete': return None
        if c.building() == 'elsewhere': return r('still', '‖', 'Building in another conversation', 'Now, under Delivery, brings it here.')
        said = run[8:].strip() if run.startswith('stopped ') else ''
        if not m['on']:
            o = m['off'] or {}
            if o.get('why') == 'tries': return r('still', '‖', 'Building is paused', 'Ten tries in a day did not help.', 'The last that was said: ' + s.last())
            return r('still', '‖', 'Building is paused', 'ViD’s reason: %s.' % said.rstrip('.') if said and not said.startswith('owner asked') else clock(o['at'], 'Since %H:%M. “Go on” takes it up again.') if o.get('at') else '“Go on” takes it up again.')
        if k in ('failed', 'gone'): return None
        if s.hold(): return r('still', '‖', 'Stopped after stage %s' % s.hold(), 'As you asked. “Go on” starts the next.')
        return you('ViD stopped: %s.' % said.rstrip('.')) if said and not said.startswith('owner asked') else r('still', '‖', 'Paused', 'You asked ViD to stop. “Go on” takes it up again.') if said else None
    def last(s): return ((s.c.state or {}).get('why') or next((x['t'] for x in reversed(s.c.items) if x['k'] == 'vid' and x['t'].strip()), 'nothing')).strip().split('\n')[-1][:300]
    def view(s):
        """For Delivery's pages: None while there is no build."""
        m = s.m
        if not m: return None
        k, away = s.kind(), s.c.building() == 'elsewhere'; return {'way': m['way'], 'on': bool(m['on'] and k != 'manual' and not s.paused() and not s.hold()), 'pausing': m['pausing'] == 'pause' or m['way'] == 'develop' and not m['on'] and (s.busy() or s.beside()), 'over': delivery.state(s.c.folder)['run'] == 'complete', 'manual': k == 'manual', 'why': (m['off'] or {}).get('why', ''), 'at': away and s.alive()}   # at: at work here, though ViD's record still names another conversation
