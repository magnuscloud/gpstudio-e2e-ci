# E2E HARNESS: the sample's Dockerfile with the fixes Modernize lists as
# "not fixed automatically" made by hand: base image pinned by digest
# (GP-CT-02), non-root user (GP-CT-03). The base moves from node:20 to a
# current slim image: node:20 carries 76 critical CVEs, which the modernized
# Trivy gate rightly fails.
FROM docker.io/library/node:24-trixie-slim@sha256:83079001d4ca6bf276035aa1c7b819b9542fc87a858a4fdc52ccc014bbf92143
WORKDIR /app
COPY . .
RUN npm ci --omit=dev
USER node
HEALTHCHECK CMD node -e "require('http').get('http://127.0.0.1:8080/healthz', r => process.exit(r.statusCode === 200 ? 0 : 1))"
CMD ["node", "server.js"]
