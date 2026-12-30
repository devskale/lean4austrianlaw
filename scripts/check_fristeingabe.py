#!/usr/bin/env python3
"""Eingabe von Tatsachen zu Stillhaltefrist, Zuschlag und Anträgen (`legal-demo --fristpruefung`) testen.

1. Die eingebauten Fristfälle ergeben als Eingabe dasselbe wie im Bericht.
2. Zufallsfälle, gehäuft an Feiertagen und Fristenden, stimmen mit der Gegenprobe in Python überein:
   letzte Tage, Ergebnis, Ergebnis je Lesart, sicherer Tag, Fundstellen und Satz.
3. Unvollständige und fehlerhafte Eingaben werden abgelehnt.
Aufruf: python3 scripts/check_fristeingabe.py PROGRAMM demo.json [ANZAHL] [STARTWERT]
"""
import datetime
import json
import random
import sys
from collections import Counter

import check_eingabe
import gegenprobe

QUESTIONS = ["award", "review", "directAward", "tender", "declaration"]
FIELDS = ["id", "description", "question", "event", "electronic", "deadline", "exemption", "noticed", "act"]
DAY = datetime.timedelta(1)


def run(program, data):
    return check_eingabe.run(program, data, "--fristpruefung")


def short(day):
    return f"{day.day}.{day.month}.{day.year}"


def random_case(rng, rules, number):
    year = rng.randint(2018, 2032)
    good_friday = gegenprobe.holidays(year)[1]
    question = rng.choice(QUESTIONS)
    # Beginn so legen, dass das Fristende oft auf Feiertage, Karfreitag oder den 24. Dezember fällt.
    target = rng.choice([good_friday, datetime.date(year, 12, 24), datetime.date(year, 5, 1),
                         datetime.date(year, 1, 1) + rng.randint(0, 364) * DAY]) + rng.randint(-2, 2) * DAY
    back = rng.choice([rules["electronic"], rules["post"]]) * DAY
    event = gegenprobe.shift(target, -rules["months"]) if question == "declaration" else target - back
    if rng.random() < 0.97:
        event = max(event, datetime.date(2018, 8, 21))
    case = {"id": f"Z{number}", "question": question, "event": event, "act": event}
    electronic = rng.choice(["yes", "yes", "no", "unknown", "disputed", None])
    if electronic:
        case["electronic"] = electronic
    if question == "tender":
        case["deadline"] = event + rng.choice([rng.randint(14, 25), rng.randint(20, 60)]) * DAY
        if rng.random() < 0.3:
            case["deadline"] = max(event, target + rng.randint(6, 9) * DAY)
    if question == "award":
        case["exemption"] = rng.choice(["none"] * 9 + ["singleBidder", "negotiated", "callOff"])
        case["noticed"] = rng.random() < 0.93
    full = {"electronic": "unknown", "deadline": None, "exemption": "none", "noticed": True, **case}
    text = {key: value.isoformat() if isinstance(value, datetime.date) else value for key, value in full.items()}
    lasts = sorted(gegenprobe.expect_deadline(rules, text)[0])
    act = rng.choice(lasts) + rng.randint(-1, 2) * DAY if lasts else event + rng.randint(-1, 30) * DAY
    kind = rng.random()
    case["act"] = None if kind < 0.2 else act
    if question == "award" and not case["noticed"] and 0.2 <= kind < 0.6:
        case["event"] = None
    return {key: value.isoformat() if isinstance(value, datetime.date) else value for key, value in case.items()}


def check_result(rules, places, case, result):
    """Ein gelesener Fall gegen die Gegenprobe. Fehlende Tage vertritt der jeweils andere Tag."""
    name, seen, sentence, errors = case["id"], result["case"], result["sentence"], []
    full = {"electronic": "unknown", "deadline": None, "exemption": "none", "noticed": True, **case}
    if any(seen[key] != value for key, value in full.items()):
        errors.append("Angaben falsch gelesen")
    pending = case["act"] is None
    known = {**full, "act": case["act"] or case["event"], "event": case["event"] or case["act"]}
    outcomes = list(gegenprobe.deadline_outcomes(rules, known))
    lasts, expected = gegenprobe.expect_deadline(rules, known)
    award, finding = case["question"] == "award", seen["finding"]
    if set(seen["lastDays"]) != {day.isoformat() for day in lasts}:
        errors.append(f"letzte Tage {sorted(map(str, lasts))} erwartet")
    status = "open" if not outcomes else "pending" if pending else "certain" if expected is not None else "open"
    if finding["status"] != status or finding["answer"] is not (expected if status == "certain" else None):
        errors.append(f"{status}, {expected} erwartet")
    if status == "open" and not all(finding["reasons"] or [""]):
        errors.append("offen ohne Begründung")
    safe = (max(lasts) + DAY if award else min(lasts)) if lasts else None
    if result["safeDay"] != (safe and safe.isoformat()):
        errors.append(f"sicherer Tag {safe} erwartet")
    if set(result["citations"]) != {places[source] for source in seen["sources"]}:
        errors.append("Fundstellen passen nicht zu den Aussagen")
    if any(short(day) not in sentence for day in lasts):
        errors.append("Satz nennt nicht jeden möglichen letzten Tag")
    if pending and safe and (award or len(lasts) > 1) and not sentence.endswith(
            f" Ab dem {short(safe)} ist sie in jedem Fall abgelaufen." if award else f" ein Antrag bis {short(safe)}."):
        errors.append("Satz nennt den sicheren Tag nicht")
    marks = {True: ("nach Ablauf der Stillhaltefrist erteilt.", "ist nicht nach § 144", "ist nicht schon nach § 144") if award else ("ist rechtzeitig.",),
             False: ("ist absolut nichtig.",) if award else ("ist verspätet.",)}
    said = {value for value, texts in marks.items() if any(text in sentence for text in texts)}
    if said != ({expected} if status == "certain" else set()):
        errors.append("Satz passt nicht zum Ergebnis")
    rows = result["alternatives"]
    if status != "open" or not outcomes:
        if rows:
            errors.append("Lesarten ohne offenes Ergebnis")
        if not outcomes and "lässt sich nicht beurteilen" not in sentence:
            errors.append("unbrauchbarer Fall ohne Hinweis")
    else:
        hits = 0
        for row in rows:
            picked = {c["question"]: c["answer"] for c in row["conditions"]}
            matching = [r for answers, _, r in outcomes if all(answers[k] == v for k, v in picked.items())]
            hits += len(matching)
            if set(matching) != {row["result"]}:
                errors.append(f"{picked} ergibt {set(matching)}, Lean meldet {row['result']}")
            parts = sentence.split(" Absolut nichtig ist er, " if award else " Verspätet ist er, ")
            if len(parts) != 2 or " und ".join(c["text"] for c in row["conditions"]) not in parts[0 if row["result"] else 1]:
                errors.append(f"Lesart {picked} steht falsch im Satz")
        if hits != len(outcomes) or {row["result"] for row in rows} != {True, False}:
            errors.append(f"Lesarten unvollständig ({hits} von {len(outcomes)})")
    if any("Uhrzeit" in text for text in result["warnings"]) != (
            not award and not pending and case["act"] in {day.isoformat() for day in lasts}):
        errors.append("Hinweis auf die Uhrzeit fehlt oder ist falsch")
    if any("verlängert" in text for text in result["warnings"]) != (case["question"] == "tender"):
        errors.append("Hinweis auf die verlängerte Angebotsfrist fehlt oder ist falsch")
    return [f"{name}: {error}: {json.dumps(case)} → {sentence}" for error in errors], "unbrauchbar" if not outcomes else status


def main():
    program, demo_path = sys.argv[1:3]
    count = int(sys.argv[3]) if len(sys.argv) > 3 else 5000
    seed = int(sys.argv[4]) if len(sys.argv) > 4 else 20261230
    errors = []
    with open(demo_path, encoding="utf-8") as file:
        built_in = json.load(file)["deadlineCases"]
    code, output = run(program, [{key: case[key] for key in FIELDS} for case in built_in])
    if code != 0 or [r["case"] for r in output["results"]] != [{**case, "decided": None} for case in built_in]:
        errors.append("Eingebaute Fristfälle ergeben als Eingabe etwas anderes als im Bericht.")

    rng, rules, places = random.Random(seed), gegenprobe.deadline_rules(), check_eingabe.citations()
    cases = [random_case(rng, rules, number) for number in range(count)]
    code, output = run(program, cases)
    tally = Counter()
    if code != 0 or len(output["results"]) != count:
        errors.append(f"Zufallsfälle wurden nicht vollständig gelesen: {[r for r in output['results'] if not r['ok']][:3]}")
    else:
        for case, result in zip(cases, output["results"]):
            found, status = check_result(rules, places, case, result)
            errors += found
            tally[(case["question"], status)] += 1
            tally[status] += 1
        wanted = [(q, s) for q in QUESTIONS for s in ("certain", "pending")] + [("award", "open"), ("tender", "open"), ("review", "open")]
        if min(tally[key] for key in wanted) < count // 100:
            errors.append(f"Zufallsfälle decken die Ergebnisse nicht ausreichend ab: {dict(tally)}")

    award = {"question": "award", "event": "2026-12-14", "electronic": "yes", "exemption": "none", "noticed": True, "act": "2026-12-28"}
    tender = {"question": "tender", "event": "2026-09-01", "electronic": "yes", "deadline": "2026-10-16", "act": "2026-10-09"}
    review = {"question": "review", "event": "2026-12-14", "electronic": "yes", "act": None}
    bad = [({k: v for k, v in award.items() if k != key}, key) for key in ("question", "event", "exemption", "noticed", "act")]
    bad += [({k: v for k, v in tender.items() if k != "deadline"}, "deadline")]
    bad += [({**award, key: value}, key) for key, value in [
        ("question", "zuschlag"), ("question", None), ("event", None), ("event", "14.12.2026"), ("act", "2026-1-05"), ("act", 20261228),
        ("electronic", True), ("exemption", "keine"), ("exemption", None), ("noticed", "yes"), ("noticed", None),
        ("deadline", "2026-12-24"), ("Act", None), ("id", 7)]]
    bad += [({**award, "noticed": False, "event": None, "act": None}, "null"), ({**tender, "deadline": None}, "deadline"),
            ({**review, "exemption": "callOff"}, "exemption"), ({**review, "noticed": False}, "noticed"),
            ({**review, "event": None, "act": "2026-12-28"}, "event")]
    bad += [(value, "JSON-Objekt") for value in (None, "x", 3, [])]
    code, output = run(program, [award] + [case for case, _ in bad])
    results = output["results"] if output else []
    if code != 2 or len(results) != len(bad) + 1 or not results[0]["ok"]:
        errors.append("Fehlerhafte Eingaben müssen einzeln gemeldet werden, ohne die richtigen zu verlieren.")
    for (case, key), result in zip(bad, results[1:]):
        if result["ok"] or not any(key in message for message in result["errors"]):
            errors.append(f"Nicht oder ohne Hinweis auf {key} abgelehnt: {json.dumps(case)}")
    code, output = run(program, {**award, "act": "2026-02-30"})
    if code != 0 or output["results"][0]["case"]["finding"]["reasons"][0] != "ein Tag ist kein Kalendertag" or output["results"][0]["safeDay"]:
        errors.append("30. Februar wird nicht als unmöglicher Tag gemeldet.")
    if run(program, "{") != (2, None):
        errors.append("Unlesbares JSON wird nicht abgelehnt.")

    if errors:
        print("\n".join(errors[:20]), file=sys.stderr)
        raise SystemExit(f"Fristen-Eingabe: {len(errors)} Fehler (Startwert {seed})")
    print(f"Fristen-Eingabe: {len(built_in)} eingebaute Fälle gleich, {count} Zufallsfälle wie in der Gegenprobe "
          f"(sicher {tally['certain']}, offen {tally['open']}, nur Frist {tally['pending']}, unbrauchbar {tally['unbrauchbar']}), "
          f"{len(bad) + 1} fehlerhafte Eingaben abgelehnt.")


if __name__ == "__main__":
    main()
