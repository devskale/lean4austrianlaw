#!/usr/bin/env python3
"""Eingabe von Tatsachen (`legal-demo --nachweispruefung`) testen.

1. Die eingebauten Nachweisfälle ergeben als Eingabe dasselbe wie im Bericht.
2. Zufallsfälle, gehäuft an Monatsenden und Altersgrenzen, stimmen mit der Gegenprobe in Python überein.
3. Unvollständige und fehlerhafte Eingaben werden abgelehnt.
Aufruf: python3 scripts/check_eingabe.py PROGRAMM demo.json [ANZAHL] [STARTWERT]
"""
import datetime
import json
import random
import subprocess
import sys
from collections import Counter

import gegenprobe

KINDS = ["authorization", "wageRecord", "penaltyRecord", "criminalRecord", "insolvencyFile", "companyRegister",
         "socialInsurance", "taxArrears", "capacity"]
PROCEDURES = ["open", "restrictedWithNotice", "restrictedWithoutNotice", "negotiatedWithNotice", "negotiatedWithoutNotice",
              "openContest", "restrictedContest", "invitedContest", "directAward", "directAwardWithNotice"]
FIELDS = ["id", "description", "kind", "procedure", "initiatedOn", "eventOn", "laterOn", "checkedOn", "awardOn", "issued",
          "limitMonths", "limitOn", "covers", "newest", "accurate"]
OPTIONAL = ["id", "description", "checkedOn", "awardOn", "covers", "newest", "accurate"]


def run(program, data, option="--nachweispruefung"):
    text = data if isinstance(data, str) else json.dumps(data, ensure_ascii=False)
    done = subprocess.run([program, option, "-"], input=text, capture_output=True, text=True, timeout=300)
    return done.returncode, json.loads(done.stdout) if done.stdout else None


def citations():
    """Fundstellen der Aussagen aus dem Manifest, unabhängig von der Kennung."""
    manifest = json.loads((gegenprobe.ROOT / "sources/manifest.json").read_text(encoding="utf-8"))
    places = {}
    for section in manifest["sections"]:
        for s in section["statements"]:
            places[s["id"]] = (f"§ {section['paragraph']}" + (f" Abs. {s['absatz']}" if s["absatz"] else "") + (f" Z {s['nummer']}" if s["nummer"] else "")
                               + (f" lit. {s['buchstabe']}" if s.get("buchstabe") else "")
                               + " BVergG 2018" + (" (Fassung bis 28.2.2026)" if s["id"].startswith("bvergg2018alt.") else ""))
    return places


def random_case(rng, number):
    def days(low, high):
        return datetime.timedelta(days=rng.randint(low, high))

    def month_end(day):
        return gegenprobe.shift(day.replace(day=1), 1) - datetime.timedelta(days=1) if rng.random() < 0.3 else day
    initiated = rng.choice([datetime.date(2026, 3, 1) + days(-3, 3), datetime.date(2019, 11, 1) + days(0, 3000)])
    event = month_end(initiated + days(-2, 120) if rng.random() < 0.1 else initiated + days(0, 120))
    later = event + days(-1, 40) if rng.random() < 0.4 else None
    checked = event + days(0, 90) if rng.random() < 0.8 else None
    award = event + days(-1, 200) if rng.random() < 0.8 else None
    limit = rng.choice([None, 0, 1, 3, 6, 12])
    limit_on = rng.choice([None, event, event + days(-60, 60)]) if limit is not None else None
    # Ausstellung nahe an einer Grenze: Bezugstag oder ein Höchstalter davor.
    anchor = rng.choice([d for d in (event, later, checked, award, limit_on) if d])
    issued = month_end(gegenprobe.shift(anchor, -rng.choice([0, 0, limit or 0, 6, 6, 24])) + days(-2, 2))
    case = {"id": f"Z{number}", "kind": rng.choice(KINDS), "procedure": rng.choice(PROCEDURES), "initiatedOn": initiated,
            "eventOn": event, "laterOn": later, "checkedOn": checked, "awardOn": award,
            "issued": issued if rng.random() < 0.97 else None, "limitMonths": limit, "limitOn": limit_on}
    for key in ("covers", "newest", "accurate"):
        value = rng.choice(["yes", "yes", "no", "unknown", "disputed", None])
        if value:
            case[key] = value
    return {key: value.isoformat() if isinstance(value, datetime.date) else value for key, value in case.items()}


def check_alternatives(statutory, name, case, result):
    """Jede Zeile gegen die Gegenprobe; zusammen müssen sie jede Lage genau einmal treffen."""
    rows, finding, sentence = result["alternatives"], case["finding"], result["sentence"]
    if finding["status"] == "certain":
        good = not rows and ("nicht verwendbar" not in sentence) == finding["fits"] and "offen" not in sentence
        return [] if good else [f"{name}: Satz passt nicht zum Ergebnis: {sentence}"]
    if not rows:
        return [] if "lässt sich nicht beurteilen" in sentence else [f"{name}: offen ohne Lesarten: {sentence}"]
    errors = []
    outcomes = list(gegenprobe.certificate_outcomes(statutory, case))
    hits = 0
    for row in rows:
        picked = {c["question"]: c["answer"] for c in row["conditions"]}
        results = {r for a, r in outcomes if all(a[k] == v for k, v in picked.items())}
        hits += sum(all(a[k] == v for k, v in picked.items()) for a, _ in outcomes)
        if results != {row["fits"]}:
            errors.append(f"{name}: {picked} ergibt {results}, Lean meldet {row['fits']}: {json.dumps(case)}")
        part = sentence.split(" Nicht verwendbar ist er, ")[0 if row["fits"] else 1]
        if " und ".join(c["text"] for c in row["conditions"]) not in part:
            errors.append(f"{name}: Lesart {picked} steht falsch im Satz: {sentence}")
    if hits != len(outcomes) or len({row["fits"] for row in rows}) != 2:
        errors.append(f"{name}: Lesarten unvollständig ({hits} von {len(outcomes)})")
    return errors


def main():
    program, demo_path = sys.argv[1:3]
    count = int(sys.argv[3]) if len(sys.argv) > 3 else 5000
    seed = int(sys.argv[4]) if len(sys.argv) > 4 else 20261229
    errors = []
    with open(demo_path, encoding="utf-8") as file:
        built_in = json.load(file)["certificateCases"]
    code, output = run(program, [{key: case[key] for key in FIELDS} for case in built_in])
    if code != 0 or [r["case"] for r in output["results"]] != built_in:
        errors.append("Eingebaute Nachweisfälle ergeben als Eingabe etwas anderes als im Bericht.")

    rng = random.Random(seed)
    cases = [random_case(rng, number) for number in range(count)]
    code, output = run(program, cases)
    statutory = gegenprobe.certificate_rules()
    places = citations()
    tally = Counter()
    if code != 0 or len(output["results"]) != count:
        errors.append("Zufallsfälle wurden nicht vollständig gelesen.")
    else:
        for case, result in zip(cases, output["results"]):
            seen = result["case"]
            full = {**dict.fromkeys(("covers", "newest", "accurate"), "unknown"), **case}
            if any(seen[key] != value for key, value in full.items()):
                errors.append(f"{case['id']}: Angaben falsch gelesen: {json.dumps(case)}")
            expected = gegenprobe.expect_certificate(statutory, {**full, "decisiveDay": seen["decisiveDay"]})
            finding = seen["finding"]
            if expected is not finding["fits"] or (finding["status"] == "open") != (expected is None):
                errors.append(f"{case['id']}: {expected} erwartet, Lean meldet {finding}: {json.dumps(case)}")
            if finding["status"] == "open" and not all(finding["reasons"]):
                errors.append(f"{case['id']}: offen ohne Begründung: {json.dumps(case)}")
            if set(result["citations"]) != {places[source] for source in seen["sources"]}:
                errors.append(f"{case['id']}: Fundstellen {result['citations']} passen nicht zu {seen['sources']}")
            errors += check_alternatives(statutory, case["id"], seen, result)
            tally[finding["text"]] += 1
        if len(tally) != 3 or min(tally.values()) < count // 20:
            errors.append(f"Zufallsfälle decken die drei Ergebnisse nicht ausreichend ab: {dict(tally)}")

    good = {key: built_in[1][key] for key in FIELDS}
    bad = [({k: v for k, v in good.items() if k != key}, key) for key in FIELDS if key not in OPTIONAL]
    bad += [({**good, key: value}, key) for key, value in [
        ("kind", "strafregister"), ("kind", None), ("procedure", "offen"), ("initiatedOn", None), ("eventOn", "15.10.2026"),
        ("eventOn", "2026-1-05"), ("issued", 20260715), ("issued", "２026-07-15"), ("limitMonths", "3"), ("limitMonths", -3),
        ("limitMonths", 2.5), ("limitMonths", 1201), ("covers", True), ("newest", "ja"), ("limitmonths", 3), ("id", 7)]]
    bad += [(value, "JSON-Objekt") for value in (None, "x", 3, [])]
    code, output = run(program, [good] + [case for case, _ in bad])
    results = output["results"] if output else []
    if code != 2 or len(results) != len(bad) + 1 or not results[0]["ok"]:
        errors.append("Fehlerhafte Eingaben müssen einzeln gemeldet werden, ohne die richtigen zu verlieren.")
    for (case, key), result in zip(bad, results[1:]):
        if result["ok"] or not any(key in message for message in result["errors"]):
            errors.append(f"Nicht oder ohne Hinweis auf {key} abgelehnt: {json.dumps(case)}")
    # Fehlt eine Beleglage, darf sie nicht zugunsten des Bieters angenommen werden.
    social = {key: next(c for c in built_in if c["id"] == "N-SV-neueste")[key] for key in FIELDS}
    code, output = run(program, {k: v for k, v in social.items() if k not in ("newest", "accurate")})
    if code != 0 or output["results"][0]["case"]["finding"]["status"] != "open":
        errors.append("Fehlende Beleglage gilt nicht als ungeklärt.")
    code, output = run(program, {**good, "issued": "2026-02-30"})
    if code != 0 or output["results"][0]["case"]["finding"]["reasons"] != ["ein Tag ist kein Kalendertag"]:
        errors.append("30. Februar wird nicht als unmöglicher Tag gemeldet.")
    # Der Exponent ließe den JSON-Leser sonst endlos rechnen; in einer Zeichenkette ist er nur Text.
    for text in ("{", '{"limitMonths":1e999999999}', '{"id":"a\\"1e5\\\\","limitMonths":1E9}'):
        if run(program, text) != (2, None):
            errors.append(f"Nicht abgelehnt: {text}")
    code, output = run(program, {**good, "id": 'a"1e5\\', "description": "Zeile\n§ 1e9"})
    if code != 0 or output["results"][0]["case"]["id"] != 'a"1e5\\':
        errors.append("Kennung mit Sonderzeichen wird falsch gelesen.")

    if errors:
        print("\n".join(errors[:20]), file=sys.stderr)
        raise SystemExit(f"Eingabe: {len(errors)} Fehler (Startwert {seed})")
    print(f"Eingabe: {len(built_in)} eingebaute Fälle gleich, {count} Zufallsfälle wie in der Gegenprobe "
          f"({', '.join(f'{k} {v}' for k, v in sorted(tally.items()))}), {len(bad) + 1} fehlerhafte Eingaben abgelehnt.")


if __name__ == "__main__":
    main()
