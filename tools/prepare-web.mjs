import {createHash} from 'node:crypto';
import {readdir, readFile, writeFile} from 'node:fs/promises';
import {join} from 'node:path';
import {fileURLToPath} from 'node:url';

const out = fileURLToPath(new URL('../build/web/', import.meta.url));
const template = await readFile(new URL('./offline-worker.template.js', import.meta.url), 'utf8');
const index = join(out, 'index.html');
let html = await readFile(index, 'utf8');
html = html.replace('<script src="install.js"', '<script data-offline src="install.js"');
if (!html.includes('<script data-offline src="install.js"')) throw Error('Missing install script');
await writeFile(index, html);

async function* walk(dir = '') {
  for (const entry of await readdir(join(out, dir), {withFileTypes: true})) {
    const path = dir ? dir + '/' + entry.name : entry.name;
    if (entry.isDirectory()) yield* walk(path);
    else if (entry.isFile()) yield path;
  }
}

const hashes = {};
for await (const path of walk()) {
  if (path.startsWith('.') || path.endsWith('.map') || path.endsWith('.symbols') ||
      ['offline-worker.js', 'flutter_service_worker.js'].includes(path)) continue;
  if (path.startsWith('canvaskit/') && !/^canvaskit\/canvaskit\.(wasm|js)$/.test(path)) continue;
  hashes[path] = 'sha256-' + createHash('sha256').update(await readFile(join(out, path))).digest('base64');
}
for (const path of ['index.html','manifest.webmanifest','main.dart.js','canvaskit/canvaskit.wasm',
  'assets/assets/levels/chapter_24.json','assets/assets/locales/ar.json','assets/assets/locales/tr.json','assets/assets/locales/en.json']) {
  if (!hashes[path]) throw Error('Missing release file: ' + path);
}
const manifest = JSON.stringify(hashes, Object.keys(hashes).sort());
const version = createHash('sha256').update(template).update(manifest).digest('hex').slice(0,24);
await writeFile(join(out, 'offline-worker.js'), template
  .replace('__RELEASE_ID__',version).replace("'__RESOURCE_MAP__'",manifest));
console.log('PWA ' + version + ' ready with ' + Object.keys(hashes).length + ' offline assets.');
