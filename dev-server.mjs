import { createServer } from 'node:http';
import { readFile } from 'node:fs/promises';
import { parseArgs } from 'node:util';

const assets = {
  '/': ['index.html', 'text/html; charset=utf-8'],
  '/index.html': ['index.html', 'text/html; charset=utf-8'],
  '/local-demo.js': ['local-demo.js', 'text/javascript; charset=utf-8'],
};

const { values } = parseArgs({
  options: { host: { type: 'string' }, port: { type: 'string' }, strictPort: { type: 'boolean' } },
});
const port = Number(values.port || process.env.PORT || 3000);
const host = values.host || '127.0.0.1';
createServer(async (request, response) => {
  const path = new URL(request.url, 'http://localhost').pathname;
  if (!Object.hasOwn(assets, path)) {
    response.writeHead(404).end('Not found');
    return;
  }
  const [file, contentType] = assets[path];
  try {
    const body = await readFile(new URL(file, import.meta.url));
    response.writeHead(200, { 'Content-Type': contentType, 'Cache-Control': 'no-store' }).end(body);
  } catch {
    response.writeHead(500).end('Unable to load CRM file');
  }
}).listen(port, host, () => {
  console.log('Tierra Stay CRM is available at http://localhost:' + port);
});
