#!/bin/sh
# Purpose: selftest case — the plan by team, the team's copy (FP-P1 F-45, design 1, 2 and 7). On the toy of the board
# (fixtures/plan-page.sh) in GitHub manual, with two teams, a lane no team holds (S05's), a ticket of a step the plan no longer holds
# (#4, its step `S9|old`: the planner cuts a step's name at `|`, so the step holding one is this one), pull requests on two cards (#12
# a draft), notes (the team's blocked label, and one `Since your last call:`), a step named with `your` (S04), a `who` holding `|`
# and the sort's release words: `next-page.sh write` makes .vid/face/team-plan.md beside the list, and .vid/pages/team-plan.html from
# it. Convicts: a release, step, hold row, team, release of a team, track or card of list.json's plan and teams that the copy lacks,
# or a field of one not in the copy in its shown form (a number as written, a ticket as its link, `none` with no ticket, `draft`
# after a draft pull request; an empty value, no line), but `kind` (it places the section, named here as not shown); a `Since your
# last call:` note or `plan.releases[].words` in the copy; a value holding `|` split or changed, in the copy or on the page; `you` or
# `your` as a word in ViD's own words (every value of the list taken out first); a table in the copy; the page naming an outside
# address; a plan that cannot be read changing the copy or the page; GitHub auto writing either. Last, a field of `ListCard`
# (hooks/face/types.d.ts) neither shown nor named here: that part is skipped (exit 77) with checks/ alone. Env: CHECKS.
set -eu
command -v python3 >/dev/null 2>&1 || { echo 'needs python3 to read the JSON'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/plan-page.sh"
fail() { echo "team-plan-copy: $*" >&2; cat "$T/pw" >&2 2>/dev/null; exit 1; }
w_() { pp_write "$T/trig"; [ "$PP_RC" = 0 ] || fail "next-page.sh write failed ($PP_RC)"; }
TP=.vid/face/team-plan.md; TH=.vid/pages/team-plan.html
pp_toy "$T/toy"; pp_scene; mkdir -p .vid/decide/queue
printf 'step-1-abc 1 abc at=2026-11-12T09:00:00Z\n' > .vid/decide/accepted-at
pt_rs 's/^\(step S05 .*lane:\) beta-2/\1 solo-1/; s/^\(step S04 | name:\) limits/\1 your limits/'
# the read before this call: no #4, no pull request #12; at this call, #4 (a step the plan no longer holds) and #12, a draft, for #3
cp .vid/round/read .vid/round/read.prev
printf 'published 4 kind=step step=S9|old rows=ROW-020 plan=p1 base=b1 export=e1 parts=1 at=2026-11-12T09:00:00Z words="go"\n' >> .vid/tw/log
printf 'ticket\t4\tOPEN\t-\t2026-11-12T09:00:00Z\nopen\t12\t3\tabd\ttrue\t-\t0\t0\t2026-11-18T09:00:00Z\t-\tbo\n' >> .vid/round/read
sed -i.bak 's/^issue	3	-/issue	3	vid:blocked/' .vid/round/read
printf 'sorted 2026-11-19T09:00:00Z\nstate sorted\nline changed - -\nwhat A thing moved\nrelease 1 The daily digest waits on your feeds\nname ana Ana | B.\n' > "$T/sorted"
w_
[ -f "$TP" ] && [ -f "$TH" ] || fail 'write made no team copy or no page'
[ "$(cat "$T/pw")" = "list $LJ" ] || fail 'write prints more than the list'"'"'s path'
cat > "$T/tp.py" <<'PY'
import json, re, sys
d = json.load(open(sys.argv[1])); text = open(sys.argv[2]).read(); types = sys.argv[3]
errs = []
def bad(m): errs.append(m)
SAY = {'accepted': 'Accepted', 'building': 'Being built', 'taken': 'Taken', 'nobody': 'Nobody has it', 'unsent': 'Not sent yet'}
def pl(n, w): return '%d %s%s' % (n, w, '' if n == 1 else 's')
# the copy as a tree: headings (# to ####) and a card's bold line (a level of its own, 5), each with its labelled lines
root = {'level': 0, 'head': '', 'fields': [], 'kids': []}; stack = [root]
for l in text.split('\n'):
    if l.startswith('|'): bad('a table line: ' + l)
    m = re.match(r'^(#{1,4}) (.*)$', l); c = re.match(r'^\*\*(.*)\*\*$', l); f = re.match(r'^- ([^:]+): (.*)$', l)
    if m or c:
        lv = len(m.group(1)) if m else 5; h = m.group(2) if m else c.group(1)
        while stack[-1]['level'] >= lv: stack.pop()
        n = {'level': lv, 'head': h, 'fields': [], 'kids': []}; stack[-1]['kids'].append(n); stack.append(n)
    elif f: stack[-1]['fields'].append((f.group(1), f.group(2)))
def vals(node, k): return [v for (x, v) in node['fields'] if x == k]
def eq(node, k, want, what):
    got = vals(node, k)
    if got != ([] if want in ('', None) else [want]): bad('%s, %s: %r, not %r' % (what, k, got, want))
def rel_n(h):
    m = re.match(r'^Release (\d+)( · |$)', h)
    return int(m.group(1)) if m else (-1 if h == 'In no release' else None)
def rel_head(r): return r['name'] if r['n'] < 0 else 'Release %d%s' % (r['n'], ' · ' + r['name'] if r['name'] else '')
def known(o, keys, what):
    if set(o) - keys: bad('%s: fields the case does not know: %s' % (what, sorted(set(o) - keys)))
def find(kids, lv, key, what):
    m = [k for k in kids if k['level'] == lv and key(k)]
    if len(m) != 1: bad('%s: %d entries in the copy' % (what, len(m))); return None
    return m[0]
if len(root['kids']) != 1 or root['kids'][0]['head'] != d['title'] + ': the plan by team': bad('the head: ' + repr([k['head'] for k in root['kids']]))
doc = root['kids'][0] if root['kids'] else root
lines = text.split('\n')
if len(lines) < 3 or lines[2] != 'Drawn at %s.' % d['written']: bad('the drawn-at line: ' + repr(lines[2:3]))
secs = [k for k in doc['kids'] if k['level'] == 2]
# the plan
p = secs[0] if secs else {'head': '', 'kids': [], 'fields': []}
if p['head'] != 'The plan': bad('the first section: ' + p['head'])
rk = [k for k in p['kids'] if k['level'] == 3 and rel_n(k['head']) is not None]
if len(rk) != len(d['plan']['releases']): bad('the plan: %d releases, not %d' % (len(rk), len(d['plan']['releases'])))
for r in d['plan']['releases']:
    known(r, {'n', 'name', 'accepted', 'steps', 'say', 'stuck', 'words'}, 'a release'); w = 'release %d' % r['n']
    node = find(p['kids'], 3, lambda k: rel_n(k['head']) == r['n'], w)
    if not node: continue
    if node['head'] != rel_head(r): bad('%s: its heading %r' % (w, node['head']))
    eq(node, 'accepted', '%d of %s' % (r['accepted'], pl(len(r['steps']), 'step')), w); eq(node, 'where it stands', r['say'], w); eq(node, 'stuck', r['stuck'], w)
    if len([k for k in node['kids'] if k['level'] == 4]) != len(r['steps']): bad(w + ': its steps, counted')
    for s in r['steps']:
        known(s, {'id', 'name', 'state', 'fill', 'flag'}, 'a step'); ws = w + ', box ' + s['id']
        b = find(node['kids'], 4, lambda k: k['head'].split(' · ', 1)[0] == s['id'], ws)
        if not b: continue
        if b['head'] != s['id'] + ' · ' + s['name']: bad(ws + ': its heading ' + b['head'])
        eq(b, 'state', SAY[s['state']], ws); eq(b, 'pieces done', '%d%%' % s['fill'], ws); eq(b, 'flag', s['flag'], ws)
h = d['plan']['hold']; known(h, {'open', 'others', 'built', 'rows'}, 'the hold')
hn = find(p['kids'], 3, lambda k: k['head'] == 'What holds the rest up', 'what holds the rest up')
if hn:
    eq(hn, 'steps not accepted', str(h['open']), 'the hold'); eq(hn, 'other steps not accepted', str(h['others']), 'the hold')
    eq(hn, 'of those, building on the steps below', str(h['built']), 'the hold')
    if len([k for k in hn['kids'] if k['level'] == 4]) != len(h['rows']): bad('the hold rows, counted')
    for x in h['rows']:
        known(x, {'flag', 'id', 'name', 'who', 'done', 'pieces', 'state', 'days', 'by'}, 'a hold row'); wh = 'hold row ' + x['id']
        b = find(hn['kids'], 4, lambda k: k['head'] == '%s · %s · %s' % (x['flag'], x['id'], x['name']), wh)
        if not b: continue
        eq(b, 'who', x['who'], wh); eq(b, 'pieces', '%d of %d done' % (x['done'], x['pieces']), wh); eq(b, 'state', SAY[x['state']], wh)
        eq(b, 'days since sent', str(x['days']), wh); eq(b, 'steps that build on it', str(x['by']), wh)
# each team, in the panel's order; a card's every field
CARD = {'id', 'name', 'flag', 'state', 'ticket', 'url', 'done', 'pieces', 'who', 'ready', 'drafts', 'pulls', 'sent', 'days', 'buildsOn', 'holdsUp', 'tests', 'testIds', 'notes'}
NOT_SHOWN = {'team': {'kind'}, 'card': set()}
def card(kids, c, where):
    known(c, CARD, 'a card'); w = where + ', card ' + c['id']
    b = find(kids, 5, lambda k: k['head'].split(' · ', 1)[0] == c['id'], w)
    if not b: return
    if b['head'] != c['id'] + ' · ' + c['name']: bad(w + ': its line ' + b['head'])
    eq(b, 'flag', c['flag'], w); eq(b, 'state', SAY[c['state']], w)
    eq(b, 'ticket', 'none' if not c['ticket'] else ('[#%d](%s)' % (c['ticket'], c['url']) if c['url'] else '#%d' % c['ticket']), w)
    eq(b, 'pieces', '%d of %d done' % (c['done'], c['pieces']), w); eq(b, 'who', c['who'], w)
    eq(b, 'pull requests ready', str(c['ready']), w); eq(b, 'pull requests in draft', str(c['drafts']), w)
    eq(b, 'pull requests', ', '.join(('[#%d](%s)' % (x['n'], x['url']) if x['url'] else '#%d' % x['n']) + (' draft' if x['draft'] else '') for x in c['pulls']) or 'none', w)
    eq(b, 'sent', c['sent'], w); eq(b, 'days since sent', str(c['days']), w)
    eq(b, 'builds on', '; '.join(c['buildsOn']) or 'nothing that is not accepted', w); eq(b, 'holds up', pl(c['holdsUp'], 'later step'), w)
    eq(b, 'tests', str(c['tests']) + (': ' + ' '.join(c['testIds']) if c['testIds'] else ''), w)
    if vals(b, 'note') != [x for x in c['notes'] if not x.startswith('Since your last call:')]: bad(w + ': its notes ' + repr(vals(b, 'note')))
if len(secs) != 1 + len(d['teams']): bad('%d sections, not the plan and %d teams' % (len(secs), len(d['teams'])))
for i, t in enumerate(d['teams']):
    known(t, {'name', 'kind', 'area', 'words', 'releases'}, 'a team'); w = 'team ' + t['name']
    if i + 1 >= len(secs): break
    s = secs[i + 1]
    if s['head'] != (t['name'] if t['kind'] == 'other' else 'Team ' + t['name']): bad('%s: its heading %r' % (w, s['head']))
    eq(s, 'area', t['area'], w); eq(s, 'in all', t['words'], w)
    for r in t['releases']:
        known(r, {'n', 'name', 'words', 'tracks'}, 'a release of a team'); wr = '%s, release %d' % (w, r['n'])
        if r['n'] < 0 and r['name'] == '':
            # the section of tickets of no step: one release and one track, no name; its cards under the section's own heading
            for k in r['tracks']:
                for c in k['cards']: card(s['kids'], c, wr)
            continue
        rn = find(s['kids'], 3, lambda k: rel_n(k['head']) == r['n'], wr)
        if not rn: continue
        if rn['head'] != rel_head(r): bad('%s: its heading %r' % (wr, rn['head']))
        eq(rn, 'in all', r['words'], wr)
        for k in r['tracks']:
            known(k, {'name', 'cards'}, 'a track'); wk = wr + ', ' + k['name']
            kn = find(rn['kids'], 4, lambda x: x['head'] == k['name'], wk)
            if not kn: continue
            if len([x for x in kn['kids'] if x['level'] == 5]) != len(k['cards']): bad(wk + ': its cards, counted')
            for c in k['cards']: card(kn['kids'], c, wk)
# the owner's alone, left out
if 'Since your last call' in text: bad('a Since your last call note is in the copy')
for r in d['plan']['releases']:
    if r['words'] and r['words'] in text: bad('the release words are in the copy: ' + r['words'])
# ViD's own words: every value of the list taken out, the longest first (a flag's one letter left, so it splits no word); none of
# the rest holds you or your
vs = []
def walk(o):
    if isinstance(o, dict): [walk(v) for v in o.values()]
    elif isinstance(o, list): [walk(v) for v in o]
    elif isinstance(o, str) and len(o) > 1: vs.append(o)
walk(d['plan']); walk(d['teams']); vs.append(d['title'])
own = text
for v in sorted(set(vs), key=len, reverse=True): own = own.replace(v, '\x00')
m = re.search(r'\b(you|your)\b', own, re.I)
if m: bad("ViD's own words hold " + repr(own[max(0, m.start() - 40):m.end() + 20]))
# the ListCard part: each field of the panel's card type shown, or named here as not shown
if types:
    t = open(types).read(); m = re.search(r'export type ListCard = \{(.*?)\n\}', t, re.S)
    fs = set(re.findall(r'^\s*(\w+)\??:', m.group(1), re.M)) if m else set()
    if not fs: bad('no ListCard in ' + types)
    if fs - CARD - NOT_SHOWN['card']: bad('ListCard fields neither shown nor named: %s' % sorted(fs - CARD - NOT_SHOWN['card']))
for e in errs: print(e)
sys.exit(1 if errs else 0)
PY
python3 "$T/tp.py" "$LJ" "$TP" '' > "$T/pw" 2>&1 || fail 'the copy and the list differ'
# the scene's own: each kind of section is there, and the values holding | stand as they are, in the copy and on the page
pj_is "[[t['name'], t['kind']] for t in d['teams']]" '[["alpha", "team"], ["beta", "team"], ["Lanes no team of the setup holds", "other"], ["Tickets of no step in the plan", "other"]]' 'the sections'
pj_is "[c('S03')['who'], [p['draft'] for p in c('S03')['pulls']], c('S02')['who'], c('S9|old')['ticket']]" '["bo", [true], "Ana | B.", 4]' 'the scene'
pj_is "[x for x in c('S03')['notes'] if x.startswith('Since your last call:')]" '["Since your last call: pull request #12 opened"]' 'the note left out'
grep -qxF -- '- who: Ana | B.' "$TP" && grep -qxF '**S9|old · a ticket of no step in the plan**' "$TP" || fail 'a value holding | was changed in the copy'
grep -qF '<li>who: Ana | B.</li>' "$TH" && grep -qF 'S9|old · a ticket of no step in the plan' "$TH" || fail 'a value holding | was changed on the page'
grep -qF '<li>ticket: #2</li>' "$TH" && grep -qF '<li>pull requests: #12 draft</li>' "$TH" || fail 'the page does not show the links as their words'
! grep -q 'https\{0,1\}://' "$TH" || fail 'the page names an outside address'
grep -qF '<h4>S04 · your limits, backups, failures and the data move</h4>' "$TH" || fail 'the page lacks the step named with your'
# a plan that cannot be read: the copy and the page as they were, though the sort changed
cp "$TP" "$T/was.md"; cp "$TH" "$T/was.html"; sed -i.bak 's/^name ana Ana | B\./name ana Ana | C./' "$T/sorted"
rm "$T/ck/planner.sh"; printf '#!/bin/sh\necho broken >&2\nexit 2\n' > "$T/ck/planner.sh"; pp_write "$T/trig"
[ "$PP_RC" = 1 ] || fail "a plan that cannot be read exits $PP_RC"
cmp -s "$TP" "$T/was.md" && cmp -s "$TH" "$T/was.html" || fail 'a plan that cannot be read changed the copy or the page'
rm "$T/ck/planner.sh"; ln -s "$CHECKS/planner.sh" "$T/ck/planner.sh"
# GitHub auto writes neither
rm -f "$TP" "$TH"; sed -i.bak '/github-mode/d' .vid/plan/setup; w_
[ ! -e "$TP" ] && [ ! -e "$TH" ] || fail 'GitHub auto wrote a team copy or its page'
# the ListCard part: needs the plugin's hooks/face/
TY="$CHECKS/../hooks/face/types.d.ts"
[ -f "$TY" ] || { echo 'team-plan-copy: the copy ok; the ListCard part needs the plugin'"'"'s hooks/face/'; exit 77; }
printf 'setup-answered key=github-mode value="manual" words="the toy, manual" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup; w_
python3 "$T/tp.py" "$LJ" "$TP" "$TY" > "$T/pw" 2>&1 || fail 'a ListCard field is neither shown in the copy nor named'
echo 'team-plan-copy: ok'
