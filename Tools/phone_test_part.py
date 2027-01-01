#!/usr/bin/env python3
"""The iPhone screen tests in parts, so they finish in time (1 January 2027).

Prints the -skip-testing arguments for one part:  phone_test_part.py <part> <parts>
Every part skips what belongs to another part, so a new test always lands in exactly one.
Only the first part runs the other test classes. `phone_test_part.py --check` proves it.
"""
import pathlib, re, sys

HERE = pathlib.Path(__file__).resolve().parent.parent / "Tests/ParagonUITests"
TARGET = "ParagonUITests"
# Seconds on GitHub's machines, only to share the slow ones out evenly. Anything else counts 45.
SLOW = {
    "testAPomodoroStartsFromATaskAndItsTimeComesBack": 370, "testAFocusTimerStartsPausesAndStops": 230,
    "testAProjectHasAClockAndAWeeklyGoal": 170, "testTodayListsRunningProjectsWithTheirNextTask": 200,
    "testTheReviewFoldsStepByStep": 170, "testTheWeekCanBeLookedBackAt": 140,
    "testFileItHasASearchPageThatFilesTheLine": 100, "testAHandOverGoesIntoTheProjectHePicksAndShowsInMaterial": 97,
}

def names():
    found = sorted(set(re.findall(r"func (test\w+)\(", (HERE / "ScreenTests.swift").read_text())))
    if len(found) < 50:
        sys.exit("Too few tests found in ScreenTests.swift: the split cannot be trusted.")
    return found

def split(parts):
    load, out = [120] + [0] * (parts - 1), [[] for _ in range(parts)]
    for n in sorted(names(), key=lambda n: (-SLOW.get(n, 45), n)):
        i = load.index(min(load))
        out[i].append(n); load[i] += SLOW.get(n, 45)
    return out, load

def others():
    found = set()
    for f in HERE.glob("*.swift"):
        found |= set(re.findall(r"class (\w+)\s*:\s*XCTestCase", f.read_text()))
    return sorted(found - {"ScreenTests"})

if __name__ == "__main__":
    if sys.argv[1] == "--check":
        for parts in (1, 2, 3, 4):
            out, load = split(parts)
            assert sorted(sum(out, [])) == names(), "a test is missing or runs twice"
        out, load = split(3)
        print([len(p) for p in out], [round(s / 60) for s in load], "minutes; other classes:", others())
        sys.exit()
    part, parts = int(sys.argv[1]), int(sys.argv[2])
    out, _ = split(parts)
    skip = [f"{TARGET}/ScreenTests/{n}" for i, p in enumerate(out, 1) if i != part for n in p]
    if part != 1:
        skip += [f"{TARGET}/{c}" for c in others()]
    print("\n".join("-skip-testing:" + s for s in skip))
