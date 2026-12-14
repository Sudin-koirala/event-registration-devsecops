#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

rm -f dist/event-demo.zip reports/bandit.json
mkdir -p reports dist
export DJANGO_SECRET_KEY="$(python -c 'import secrets; print(secrets.token_urlsafe(48))')"

echo '$ python manage.py check'
python manage.py check
echo '$ python manage.py test event_demo -v 2'
python manage.py test event_demo -v 2

echo '$ python -m bandit -r event_demo manage.py --severity-level medium --confidence-level medium'
set +e
python -m bandit -r event_demo manage.py --severity-level medium \
    --confidence-level medium -f json -o reports/bandit.json
scan_status=$?
set -e
python -m json.tool reports/bandit.json > /dev/null
python - <<'PY'
import json
from pathlib import Path

report = json.loads(Path("reports/bandit.json").read_text())
for match in report["results"]:
    print(f"{match['test_id']} {match['issue_severity']}/{match['issue_confidence']} "
          f"{match['filename']}:{match['line_number']} {match['test_name']}")
print(f"Bandit findings at gate threshold: {len(report['results'])}")
if report["errors"]:
    raise SystemExit(f"Bandit scan errors: {report['errors']}")
PY
echo "Bandit exit code: $scan_status"
if (( scan_status != 0 )); then
    echo "Security gate failed. Package skipped."
    exit "$scan_status"
fi

echo "Packaging Django source with module paths"
python - <<'PY'
import os, subprocess, sys, tempfile, zipfile
from pathlib import Path
with tempfile.TemporaryDirectory() as tmp:
    package = Path(tmp)/"event-demo.zip"
    with zipfile.ZipFile(package,"w",zipfile.ZIP_DEFLATED) as archive:
        for name in ["manage.py","requirements.txt","event_demo/__init__.py",
                     "event_demo/settings.py","event_demo/urls.py"]:
            archive.write(name)
            print(name, flush=True)
    with zipfile.ZipFile(package) as archive:
        if archive.testzip() is not None:
            raise SystemExit("ZIP integrity failure")
        archive.extractall(tmp)
    env = dict(os.environ)
    env.pop("PYTHONPATH", None)
    subprocess.run([sys.executable,"manage.py","check"],cwd=tmp,env=env,check=True)
    Path("dist/event-demo.zip").write_bytes(package.read_bytes())
    print("Extracted Django check passed. Package ready.")
PY
