'use strict';
// E2E HARNESS: Azure Functions HTTP trigger (v3 programming model, no npm
// dependencies) for the azure-functions branch.
module.exports = async function (context) {
  context.res = { status: 200, headers: { 'content-type': 'text/plain' }, body: 'ok' };
};
