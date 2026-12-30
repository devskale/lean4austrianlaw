#!/usr/bin/env python3
"""Fristenden aus Lean (`legal-demo --fristentabelle`) für jeden Tag von 2018 bis 2040 in Python nachrechnen.

Python rechnet mit `datetime`, liest die Feiertage aus dem archivierten Feiertagsruhegesetz und bestimmt
Ostern nach einem anderen Verfahren. Geprüft wird außerdem, was über alle diese Tage gilt:
Höchstens fünf geschlossene Tage folgen aufeinander, und jede Frist enthält zwei Arbeitstage
(Art. 3 Abs. 5 der Verordnung 1182/71), die Stillhaltefrist muss danach also nie länger dauern.
Aufruf: python3 scripts/check_fristen.py PROGRAMM demo.json
"""
import datetime
import json
import subprocess
import sys

from gegenprobe import deadline_rules, period_end, shift

DAY = datetime.timedelta(1)


def main():
    program, demo = sys.argv[1:]
    rules = deadline_rules()
    lines = subprocess.run([program, "--fristentabelle"], capture_output=True, text=True, check=True, timeout=60).stdout.split("\n")
    day, apart, longest, errors = datetime.date(2018, 1, 1), 0, 0, []
    for line in filter(None, lines):
        ends = [day + rules["electronic"] * DAY, day + rules["post"] * DAY]
        full = day - (rules["before"] + 1) * DAY
        expected = [day, *(period_end(end, False) for end in ends), *(period_end(end, True) for end in ends),
                    period_end(shift(day, rules["months"]), True), full + DAY, full, period_end(full, True)]
        if line.split("\t") != [d.isoformat() for d in expected]:
            errors.append(f"{day}: Lean {line}")
        if sum(period_end(day + n * DAY, False) == day + n * DAY for n in range(1, rules["electronic"] + 1)) < 2:
            errors.append(f"{day}: weniger als zwei Arbeitstage in der Frist")
        apart += expected[1] != expected[3]
        longest = max(longest, (period_end(day, True) - day).days)
        day += DAY
    if day != datetime.date(2041, 1, 1):
        errors.append(f"Die Tabelle endet vor {day}")
    if longest > 5:
        errors.append(f"{longest} geschlossene Tage in Folge")
    decided = [case for case in json.load(open(demo, encoding="utf-8"))["deadlineCases"] if case["decided"]]
    for case in decided:
        ruling = case["decided"]
        if case["finding"]["answer"] != ruling["answer"] or (ruling["lastDay"] and case["lastDays"] != [ruling["lastDay"]]):
            errors.append(f"{case['id']}: weicht von {ruling['source']} ab")
    if errors:
        print("\n".join(errors[:20]), file=sys.stderr)
        raise SystemExit(1)
    print(f"Fristen: {(day - datetime.date(2018, 1, 1)).days} Tage nachgerechnet; an {apart} davon endet die Stillhaltefrist nach der "
          f"Verordnung 1182/71 vor der Antragsfrist. {len(decided)} gerichtlich entschiedene Fälle stimmen überein.")


if __name__ == "__main__":
    main()
