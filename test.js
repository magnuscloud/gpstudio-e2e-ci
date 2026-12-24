'use strict';
const assert = require('assert');
const { handler } = require('./server');
let body = '';
handler({ url: '/healthz' }, { writeHead: (c) => assert.strictEqual(c, 200), end: (b) => { body = b; } });
assert.strictEqual(body, 'ok');
console.log('tests passed');
