// Purpose: makes panel.js, the rules of ViD's panel for Delivery's pages in ViD's app: hooks/face/pace.ts, list.ts and consolemodel.ts whole, and the
// step box (listdraw.tsx) and the chart (pacedraw.tsx), their types taken out and one pattern written another way, which the web view of macOS 13.0
// to 13.2 cannot read (a table's row, split at each | without a \ before it). panel.js is never edited by hand; its first
// lines hold a checksum of each source and of its own text, which the self-test case delivery-panel-current looks at.
// Usage: node templates/overview-page/panel-make.mjs [<file to write>]   (node 22.13 or newer; anywhere)
import { readFileSync, writeFileSync } from 'node:fs'
import { createHash } from 'node:crypto'
import { stripTypeScriptTypes } from 'node:module'
const HERE = new URL('.', import.meta.url), FACE = new URL('../../hooks/face/', HERE), sha = s => createHash('sha256').update(s).digest('hex')
// the function a .tsx is taken for: the file from its start to that function's end, where no markup stands yet
const MODS = [['pace', 'pace.ts'], ['list', 'list.ts'], ['consolemodel', 'consolemodel.ts'], ['box', 'listdraw.tsx', 'boxSvg'], ['chart', 'pacedraw.tsx', 'chartSvg']]
const sums = [], out = []
for (const [name, file, fn] of MODS) {
  const text = readFileSync(new URL(file, FACE), 'utf8'); sums.push(`// ${sha(text)}  hooks/face/${file}`)
  let src = text
  if (fn) { const at = src.indexOf(`export function ${fn}(`), end = src.indexOf('\n}\n', at); if (at < 0 || end < 0) throw Error(`${file} has no ${fn}`); src = src.slice(0, end + 3).replace(/^import \{[^}]*\} from '\.\/(pacedraw)'\n/gm, '') }
  const names = []
  const js = stripTypeScriptTypes(src).replace(/^export (?:async )?(function|const|let|class) (\w+)/gm, (m, k, n) => { names.push(n); return m.slice(7) })
    .replace(/^import (\{[^}]*\}) from '\.\/(\w+)'/gm, (_, w, m) => `const ${w.replace(/ as /g, ': ')} = load('${m}')`).replace(/[ \t]+$/gm, '').replace(/\n{3,}/g, '\n\n').trim()
    .replace("t.split(/(?<!\\\\)\\|/)", "t.split('|').reduce((a, x) => (a.length && a[a.length - 1].endsWith('\\\\') ? a[a.length - 1] += '|' + x : a.push(x), a), [])")
  const left = js.match(/^(import|export)\b.*$/m); if (left) throw Error(`${file}: not understood: ${left[0]}`)
  out.push(`MODS.${name} = () => {\n${js}\nreturn {${names.join(', ')}};\n};`)
}
const body = `{\nconst MODS = {}, have = {}, load = n => have[n] ??= MODS[n]();\n${out.join('\n')}\nwindow.PANEL = {load};\n}\n`
writeFileSync(process.argv[2] || new URL('panel.js', HERE), `// Purpose: the rules of ViD's panel (hooks/face/), for Delivery's pages in ViD's app. Made by panel-make.mjs, never edited by hand.\n// The checksums (sha256) of what it was made from, and of its own text below them:\n${sums.join('\n')}\n// ${sha(body)}  this file's own text\n${body}`)
