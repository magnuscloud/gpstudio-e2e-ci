#!/usr/bin/env python3
"""Test-harness patch, not part of GP Studio's output.

The sample's own OWASP Dependency-Check step needs the Dependency-Check
plugin with a downloaded NVD feed, which this throwaway Jenkins does not have.
This removes that one line from the modernized Jenkinsfile; every other line
Modernize wrote or changed stays. The shared library, the OpenID Connect
id-token credential and the role variable are set up in Jenkins itself.
"""
import re
s = open("Jenkinsfile").read()
s, n = re.subn(r"\n *dependencyCheck additionalArguments: .*", "", s)
assert n == 1, n
s = "// E2E HARNESS: the sample's dependencyCheck step removed by e2e/patches (no NVD feed)\n" + s
open("Jenkinsfile", "w").write(s)
print("patched Jenkinsfile")
