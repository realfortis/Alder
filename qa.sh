#!/bin/zsh
set -eu
cd "${0:A:h}"
app="$(cat build/latest)"
testdir=$(mktemp -d "$PWD/build/qa.XXXXXXXX")
qa="$testdir/Alder QA.app"
mkdir -p "$qa/Contents/MacOS"
cp "$app/Contents/Info.plist" "$qa/Contents/"
cp "$app/Contents/MacOS/Alder" "$qa/Contents/MacOS/"
cp -R "$app/Contents/Resources" "$qa/Contents/"
/usr/libexec/PlistBuddy -c "Set :CFBundleIdentifier local.alder.intel.qa" "$qa/Contents/Info.plist"
xattr -cr "$qa"
codesign -f -s - "$qa"
codesign --verify --strict "$qa"
"$qa/Contents/MacOS/Alder" --selftest
for attempt in 1 2; do
    "$qa/Contents/MacOS/Alder" >"$testdir/run$attempt.log" 2>&1 &
    pid=$!
    for i in {1..60}; do
        if ! kill -0 "$pid" 2>/dev/null; then break; fi
        if pmset -g assertions | grep "pid $pid(" | grep PreventUserIdle >>"$testdir/assertions$attempt.log"; then
            echo held >>"$testdir/states$attempt"
        elif kill -0 "$pid" 2>/dev/null; then
            echo clear >>"$testdir/states$attempt"
        fi
        sleep 0.4
    done
    if kill -0 "$pid" 2>/dev/null; then
        kill -TERM "$pid"
        echo "Alder QA timeout"
        tail "$testdir/run$attempt.log"
        exit 1
    fi
    wait "$pid" || { tail "$testdir/run$attempt.log"; exit 1; }
    grep 'Alder QA menu=true settings=true timer=true stopped=true blocked=true' "$testdir/run$attempt.log"
    if pmset -g assertions | grep "pid $pid("; then exit 1; fi
    head -2 "$testdir/assertions$attempt.log"
    awk '/held/{seen=1} /clear/ && seen{released=1} END {exit !(seen && released)}' "$testdir/states$attempt"
    echo "Sleep assertions observed and released before exit"
done
