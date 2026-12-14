# Event catalog CI prototype

This coursework prototype uses the open-source Django framework. It has one
read-only catalog route at /events/ and two Django tests. Its data are synthetic.

## Run locally

Use Python 3.12 and Bash from this directory.

```bash
python3.12 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements-ci.txt
bash scripts/ci.sh
```

The script runs Django checks and tests, saves Bandit results to
`reports/bandit.json`, and creates `dist/event-demo.zip` only after the gate
passes. The ZIP contains runtime source files and the Django requirement.

## Run on GitHub

Put the extracted files at the root of a GitHub repository, including the
hidden .github directory. Push a commit or open a pull request, then open
the Django CI with Bandit run in the Actions tab. The workflow uploads the
scan report when available and publishes the application package after success.
Use the test-scan-package job as a required check on the protected branch.

## Evidence

The evidence directory contains captured local logs, corresponding Bandit JSON
and screenshots of the captured logs. The blocked run used a temporary file
with an MD5 call on a synthetic constant to exercise rule B324. The passing
run followed removal of that file. The same Bash script is invoked by GitHub
Actions. Local verification covers the test, scan and packaging steps.
