'use strict';
// E2E HARNESS: "build" of the static site test: copy site/ to public/.
const fs = require('fs');
fs.rmSync('public', { recursive: true, force: true });
fs.cpSync('site', 'public', { recursive: true });
console.log('built public/');
