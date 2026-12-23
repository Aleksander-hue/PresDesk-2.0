import fs from 'node:fs';
import vm from 'node:vm';

const html = fs.readFileSync(new URL('../index.html', import.meta.url), 'utf8');
const scripts = [...html.matchAll(/<script\\b([^>]*)>([\\s\\S]*?)<\\/script\\s*>/gi)];
let checked = 0;

for (let i = 0; i < scripts.length; i += 1) {
  const [, attributes, source] = scripts[i];
  if (/\\bsrc\\s*=/.test(attributes)) continue;
  if (!source.trim()) continue;
  new vm.Script(source, { filename: `index.html:inline-script-${i + 1}` });
  checked += 1;
}

if (!checked) throw new Error('No inline JavaScript blocks were found.');
console.log(`Validated ${checked} inline JavaScript block(s).`);
