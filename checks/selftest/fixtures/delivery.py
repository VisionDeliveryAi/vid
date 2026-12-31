"""Purpose: selftest fixture — a made-up project (a job board) with the files ViD writes for its pages of delivery, for the cases of Delivery in ViD's app (docs/specs/DELIVERY-PAGES-SPEC.md, section 5). Read in after app.py, and after app-chrome.py where a page is looked at. The data is delivery-data.json: made, no real project's."""
MADE = json.load(open(os.environ['CHECKS'] + '/selftest/fixtures/delivery-data.json', encoding='utf-8')); again = lambda x: json.loads(json.dumps(x))
ASKED = lambda q, key, **k: {'q': q, 'key': key, 'open': False, 'asked': '2026-11-20T09:00:00Z', 'title': '', 'ask': '', 'words': '', 'choice': '', 'answer': '', 'result': '', 'who': '', 'when': '', **k}
ASKS = [ASKED('Q9', 'draft:9', title='Two new tests for mail', words='Draft 9 adds two tests for mail to applicants.', answer='yes, land it', who='You', when='2026-11-20T10:00:00Z'),
    ASKED('Q10', 'held:ROW-031', title='A search over 500 results is slow', ask='Known limit, or a fix?', words='A search over 500 results is slow on test data: a known limit?', choice='Known limit', who='ViD, by the spec', when='2026-11-25T09:20:00Z'),
    ASKED('Q11', 'question:72:1', title='Posts of a closed company', ask='Keep them visible?', words='A post whose company closed its account: keep it visible?', choice='Hide them at once', answer='hidden at once', who='ViD, in your place', when='2026-11-19T12:00:00Z'),
    ASKED('Q12', 'question:70:1', words='How often is a job alert sent? The spec names no number. It could be daily.', answer='once a day', who='You', when='2026-11-26T08:00:00Z'),
    ASKED('Q13', 'held:ROW-012', words=''),
    ASKED('Q14', 'question:81:1', open=True, asked='2026-11-28T05:50:00Z', title='Reports over 500 rows', ask='Cut them, or page them?', words='A report with over 500 rows takes 9 seconds to open. Cut them, or page them?')]
def delivery_(folder, face, plan=False, **change):
    """The project as ViD leaves it for one reader; `change`: console, list, asked: a dict to take instead, a text to write as it is, or None for no file. Returns what was written."""
    face_ = '.vid-watch' if face == 'engineer' else '.vid/face'; f = {'console': None, 'list': None, 'asked': None}
    if face == 'engineer': f['console'] = again(MADE['eng'])
    else: write(folder + '/.vid/plan/setup', 'setup-answered key=github-mode value="%s"\n' % face)
    if face == 'auto':
        l = again(MADE['list']); l.update(todo=l['todo'][:1], pace=None, messages=None, teams=[]); l['rest'].update(holds=[]); f.update(console=again(MADE['vid']), list=l, asked={'format': 1, 'written': '2026-11-28T06:10:00Z', 'asked': again(ASKS)})
    if face == 'manual': f['list'] = again(MADE['list'])
    f.update(change)
    for k, x in f.items():
        p = '%s/%s/%s.json' % (folder, face_, k)
        if x is None: os.path.exists(p) and os.remove(p)
        else: write(p + '.new', x); os.replace(p + '.new', p)   # whole, or not yet there
    os.path.isdir(folder + '/.vid') or os.makedirs(folder + ('/.vid-watch' if face == 'engineer' else '/.vid'), exist_ok=True); return f
