#!/usr/bin/env bash
# Kotlin unit tests: the payment parser and capture rules.
cd "$(dirname "$0")/../android"
export JAVA_HOME="${JAVA_HOME:-C:/Program Files/Android/Android Studio2/jbr}"
./gradlew.bat :app:testDebugUnitTest --console=plain > ../build/kotlin_tests.log 2>&1
code=$?
grep -E "^e: |FAILED|AssertionError|ParserTest|tests completed|BUILD|not read|expected|What went wrong" -A1 ../build/kotlin_tests.log | grep -vE "^--|^w:" | head -60 | cut -c1-260
python - <<'P'
import glob, xml.etree.ElementTree as E
for f in glob.glob("../build/app/test-results/testDebugUnitTest/*.xml"):
    r = E.parse(f).getroot()
    print(r.get("name"), "tests", r.get("tests"), "failures", r.get("failures"), "errors", r.get("errors"))
    for c in r.iter("testcase"):
        for x in c.findall("failure"):
            print("  ", c.get("name"), ":", (x.get("message") or "")[:300])
P
exit $code
