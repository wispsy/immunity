#!/usr/bin/env bash
set -euo pipefail

ev=$1
reports=$2
mkdir -p "$reports"

"$ev" install --group native --locked-wheels .github/locks/native-python-3.14.lock
cp evok.lock "$reports/evok.lock"
"$ev" sync
cmp evok.lock "$reports/evok.lock"
"$ev" env verify
"$ev" exec peaches verify --json > "$reports/verification.json"

"$ev" exec python - "$reports" <<'PY'
import json
import sys
import unittest
from pathlib import Path


class ReferenceResult(unittest.TextTestResult):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.passed = []

    def addSuccess(self, test):
        super().addSuccess(test)
        self.passed.append(test.id())


suite = unittest.defaultTestLoader.discover("tests")
result = unittest.TextTestRunner(resultclass=ReferenceResult).run(suite)
reports = Path(sys.argv[1])
verification = json.loads((reports / "verification.json").read_bytes())
stages = {stage["name"]: stage["evidence"] for stage in verification["stages"]}
native = stages["tests"]
coverage = stages["coverage"]
assert result.wasSuccessful() and native["passed"]
assert sorted(native["test_ids"]) == sorted(result.passed)
assert native["counts"]["passed"] == result.testsRun == len(result.passed) > 0
assert coverage["status"]["state"] == "complete"
assert coverage["measurement"]["statements"] >= coverage["measurement"]["covered"] > 0
(reports / "reference.json").write_text(json.dumps({"passed": sorted(result.passed)}))
PY

"$ev" build --cache --dist "$reports/dist" --receipt "$reports/build.json"
for format in whl tar.gz; do
  uv venv --python 3.14 "$reports/installed-$format"
  interpreter="$reports/installed-$format/bin/python"
  uv pip install --python "$interpreter" "$reports/dist/"*."$format"
  uv pip check --python "$interpreter"
  "$interpreter" -I - <<'PY'
from importlib.metadata import distribution
from immunity import PluginLock

assert PluginLock.from_dict({"name": "x", "url": "local", "commit": "a"}).name == "x"
metadata = distribution("immunity")
assert metadata.metadata["Requires-Python"] == ">=3.11"
assert not metadata.requires
PY
  "$reports/installed-$format/bin/immunity" --help
done
