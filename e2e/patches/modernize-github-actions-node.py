#!/usr/bin/env python3
"""Test-harness patch, not part of GP Studio's output.

The sample's own CodeQL and Snyk steps need accounts this throwaway repo does
not have (GitHub Advanced Security on a private repository, a Snyk token).
GP Studio Modernize leaves them as the team wrote them, so this removes them
from the modernized workflow; every line Modernize wrote or changed stays.
It also puts in the Dockerfile fixes Modernize lists for a person to make
(see modernize-github-actions-node.Dockerfile).
"""
import os, shutil
import re, sys
path = sys.argv[1] if len(sys.argv) > 1 else ".github/workflows/build.yml"
s = open(path).read()
s, n1 = re.subn(r"      - uses: github/codeql-action/(init|analyze)@v3\n(        .*\n)*", "", s)
s, n2 = re.subn(r"      - uses: snyk/actions/node@master\n(        .*\n)*", "", s)
assert (n1, n2) == (2, 1), (n1, n2)
s = "# E2E HARNESS: sample's CodeQL and Snyk steps removed by e2e/patches (no GHAS, no Snyk token)\n" + s
open(path, "w").write(s)
shutil.copy(os.path.join(os.path.dirname(os.path.abspath(__file__)), "modernize-github-actions-node.Dockerfile"), "Dockerfile")
print("patched", path, "and Dockerfile")
