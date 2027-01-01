// site.mjs <port> : the site's dev server for winplay.sh, run in brain/frontend. Its node_modules is a link to another
// checkout's, which vite won't serve files from unless it's told to (a blank page then).
import { realpathSync } from 'node:fs'; import { pathToFileURL } from 'node:url'; import { homedir } from 'node:os';
const mods = realpathSync('node_modules'); const { createServer } = await import(pathToFileURL(mods + '/vite/dist/node/index.js').href);
const s = await createServer({ configFile: 'vite.config.ts', cacheDir: homedir() + '/qwl-menuqc/run/devsrv/vite', server: { port: +process.argv[2], strictPort: true, fs: { allow: [mods] } } });
await s.listen(); s.printUrls();
