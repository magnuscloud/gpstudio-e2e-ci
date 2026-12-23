'use strict';
const http = require('http');

function handler(req, res) {
  if (req.url === '/healthz') {
    res.writeHead(200, { 'content-type': 'text/plain' });
    return res.end('ok');
  }
  res.writeHead(200, { 'content-type': 'application/json' });
  res.end(JSON.stringify({ app: 'gpstudio-e2e-ci', commit: process.env.GIT_COMMIT || 'dev' }));
}

if (require.main === module) {
  http.createServer(handler).listen(process.env.PORT || 8080);
}
module.exports = { handler };
