// Minimal static file server for locally testing the Flutter web build.
const http = require('http');
const fs = require('fs');
const path = require('path');

const root = process.argv[2] || '.';
const port = Number(process.argv[3] || 8099);

const types = {
  '.html': 'text/html',
  '.js': 'text/javascript',
  '.mjs': 'text/javascript',
  '.json': 'application/json',
  '.css': 'text/css',
  '.png': 'image/png',
  '.ico': 'image/x-icon',
  '.wasm': 'application/wasm',
  '.ttf': 'font/ttf',
  '.otf': 'font/otf',
  '.woff': 'font/woff',
  '.woff2': 'font/woff2',
  '.symbols': 'text/plain',
  '.bin': 'application/octet-stream',
};

http
  .createServer((req, res) => {
    const rootDir = path.resolve(root);
    const urlPath = decodeURIComponent(req.url.split('?')[0]);
    const requested = path.join(rootDir, urlPath === '/' ? 'index.html' : urlPath);
    const filePath = path.resolve(requested);
    if (filePath !== rootDir && !filePath.startsWith(rootDir + path.sep)) {
      res.writeHead(403);
      return res.end('forbidden');
    }
    fs.readFile(filePath, (err, data) => {
      if (err) {
        res.writeHead(404);
        return res.end('not found: ' + urlPath);
      }
      res.writeHead(200, {
        'Content-Type': types[path.extname(filePath)] || 'application/octet-stream',
        'Cross-Origin-Opener-Policy': 'same-origin',
        'Cross-Origin-Embedder-Policy': 'require-corp',
      });
      res.end(data);
    });
  })
  .listen(port, () => console.log('serving ' + path.resolve(root) + ' on ' + port));
