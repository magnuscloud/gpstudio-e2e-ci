'use strict';
// E2E HARNESS: Lambda entry point (Function URL events) for the aws-lambda branch.
exports.handler = async (event) => {
  if (event.rawPath === '/healthz') {
    return { statusCode: 200, headers: { 'content-type': 'text/plain' }, body: 'ok' };
  }
  return {
    statusCode: 200,
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ app: 'gpstudio-e2e-ci', target: 'lambda', commit: process.env.GIT_COMMIT || 'dev' }),
  };
};
