#!/usr/bin/env python3
"""Gegenprobe: rechnet Schwellenwerte, Fälle, Lose und Mietfälle unabhängig von Lean nach.

Die Beträge und Stichtage werden hier aus den Quellausschnitten des Manifests gelesen,
nicht aus dem Lean-Bericht. Aus dem Bericht stammen nur die Tatsachen der Fälle
(Auftragsart, Beleglage, Stichtag, Werte, Lose). Die Regeln der §§ 12, 14 bis 16 sind
hier ein zweites Mal geschrieben, in anderer Form als in Lean. Verglichen wird mit
den Ergebnissen, die Lean für dieselben Fälle ausgibt.

Die Gegenprobe findet Fehler beim Abschreiben und beim Rechnen. Sie findet keinen
Fehler, den beide Fassungen teilen, etwa eine falsche Lesart des Gesetzes.

Verwendung: python3 scripts/gegenprobe.py [demo.json]
"""
import calendar
import datetime
import itertools
import json
import re
import sys
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
INKRAFTTRETEN = datetime.date(2018, 8, 21)
FUSSNOTE = re.compile(r"ab (\d{1,2})\.(\d{1,2})\.(\d{4}): ([\d ]+) Euro$")
BETRAG = re.compile(r"mindestens ([\d ]+) Euro")
ZIFFERN = {
    "central": ("bvergg2018.12.1.z1.central-supply-and-service-threshold", "anm1"),
    "other": ("bvergg2018.12.1.z3.other-supply-and-service-threshold", "anm2"),
    "works": ("bvergg2018.12.1.z4.works-threshold", "anm3"),
}
SOZIAL = "bvergg2018.12.1.z2.social-services-threshold"


def euro(text):
    return int(text.replace(" ", ""))


def read_manifest():
    """Beträge des Gesetzestextes und der Fußnoten, je Ziffer nach Stichtag geordnet."""
    manifest = json.loads((ROOT / "sources/manifest.json").read_text())
    excerpts = {s["id"]: " ".join(s["excerpt"].split())
                for section in manifest["sections"] for s in section["statements"]}
    table = {}
    for name, (statute_id, note) in ZIFFERN.items():
        steps = [(INKRAFTTRETEN, euro(BETRAG.search(excerpts[statute_id]).group(1)), True)]
        for statement_id, text in excerpts.items():
            if statement_id.startswith(f"bvergg2018.12.fn.{note}-"):
                day, month, year, amount = FUSSNOTE.search(text).groups()
                steps.append((datetime.date(int(year), int(month), int(day)), euro(amount), False))
        table[name] = sorted(steps)
    social = euro(BETRAG.search(excerpts[SOZIAL]).group(1))
    return table, social


def threshold(table, name, on):
    """Der letzte am Stichtag geltende Betrag."""
    return [amount for since, amount, _ in table[name] if since <= on][-1]


def candidates(table, social, kind, annex_xvi, annex_iii, on):
    if kind == "works":
        return {threshold(table, "works", on)}
    by_authority = set()
    if annex_iii != "no":
        by_authority.add(threshold(table, "central", on))
    if annex_iii != "yes":
        by_authority.add(threshold(table, "other", on))
    if kind == "supplies" or annex_xvi == "no":
        return by_authority
    if annex_xvi == "yes":
        return {social}
    return by_authority | {social}


def usable_date(text):
    try:
        on = datetime.date.fromisoformat(text)
    except ValueError:
        return None
    return on if on >= INKRAFTTRETEN else None


def expect_case(table, social, case):
    on = usable_date(case["on"])
    low, high = case["valueLow"], case["valueHigh"]
    if on is None or low > high:
        return None, None
    amounts = candidates(table, social, case["kind"], case["annexXVI"], case["annexIII"], on)
    if low >= max(amounts):
        return amounts, "ober"
    if high < min(amounts):
        return amounts, "unter"
    return amounts, None


def expect_lot(amounts, works, lots, lot):
    """Bereich eines Loses, wenn er für jeden in Betracht kommenden Schwellenwert gleich ist."""
    limit = 1_000_000 if works else 80_000
    total = sum(item["value"] for item in lots)
    chosen = sum(item["value"] for item in lots if item["selected"] and item["value"] < limit)
    excepted = lot["selected"] and lot["value"] < limit and chosen * 5 <= total
    results = {"unter" if total < amount or excepted else "ober" for amount in amounts}
    return (results.pop() if len(results) == 1 else None), total, chosen, limit


WORTZAHL = {"drei": 3, "fünf": 5}


def lease_rules():
    """Mindestjahre beider Fassungen des § 29 MRG und letzter Tag des alten Rechts, aus dem Wortlaut gelesen."""
    manifest = json.loads((ROOT / "sources/manifest.json").read_text())
    excerpts = {s["id"]: s["excerpt"] for section in manifest["sections"] for s in section["statements"]}
    def years(identity):
        return [WORTZAHL[word] for word in re.findall(r"(drei|fünf) Jahre", excerpts[identity])]
    new, old = years("mrg.29.1.z3.b.minimum"), years("mrg2009.29.1.z3.b.minimum")
    if years("mrg.29.4.renewal") != new or years("mrg.29.3.b.statutory-renewal") != new:
        raise SystemExit("MRG § 29: Abs. 1, 3 und 4 nennen verschiedene Fristen")
    day, year = re.search(r"nach dem (\d+)\. Dezember (\d{4})", excerpts["mrg.49k.4.new-law"]).groups()
    return {"business": new[0], "private": new[1], "old": old[0]}, datetime.date(int(year), 12, int(day))


def expect_lease(rules, last_old_day, case):
    """Alle Belegungen der offenen Tatsachen durchspielen; ein Ergebnis gilt nur, wenn es einheitlich ist."""
    try:
        agreed = datetime.date.fromisoformat(case["agreedOn"])
    except ValueError:
        return None
    if case["applies"] != "yes" or agreed < datetime.date(2009, 4, 1) or not case["months"]:
        return None
    values = {"yes": (True,), "no": (False,)}
    results = set()
    for written in values.get(case["written"], (True, False)):
        for dwelling in values.get(case["dwelling"], (True, False)):
            for business in values.get(case["entrepreneur"], (True, False)):
                years = 0
                if dwelling:
                    years = rules["old"] if agreed <= last_old_day else rules["business" if business else "private"]
                results.add("expires" if written and case["months"] >= 12 * years else "indefinite")
    return results.pop() if len(results) == 1 else None


def excerpt_index():
    manifest = json.loads((ROOT / "sources/manifest.json").read_text())
    return {s["id"]: s["excerpt"] for section in manifest["sections"] for s in section["statements"]}


def shift(day, months):
    """Monate verschieben; fehlt der Tag im Zielmonat, gilt dessen letzter Tag."""
    index = day.year * 12 + day.month - 1 + months
    year, month = index // 12, index % 12 + 1
    return datetime.date(year, month, min(day.day, calendar.monthrange(year, month)[1]))


def certificate_rules():
    """Höchstalter und Verweise der §§ 81 und 82 BVergG 2018, aus dem Wortlaut gelesen."""
    excerpts = excerpt_index()
    months = {re.search(r"nicht älter als (\w+) Monate", excerpts[i])[1] for i in
              ("bvergg2018.81.2.six-months", "bvergg2018.82.3.six-months", "bvergg2018alt.82.3.six-months")}
    if months != {"sechs"}:
        raise SystemExit("BVergG 2018 §§ 81 und 82 nennen verschiedene Höchstalter")
    for i in ("bvergg2018.46.1.exclusive", "bvergg2018.47.1.exclusive"):
        listed = excerpts[i].split("4. Teil")[0]
        numbers = [int(n) for n in re.findall(r"(?<![\d.])\d+(?= Abs|, |$)", listed)]
        if any(78 <= n <= 87 for n in numbers):
            raise SystemExit(f"{i}: die §§ 78 bis 87 gelten auch für Direktvergaben")
    if "Befugnis" in excerpts["bvergg2018.79.2.reliability-and-capacity"]:
        raise SystemExit("§ 79 Abs. 2 nennt die Befugnis")
    return 6


def expect_certificate(statutory, case):
    """Jede Beleglage in jeder Lesart durchspielen; ein Ergebnis gilt nur, wenn es einheitlich ist."""
    try:
        day = {key: datetime.date.fromisoformat(case[key]) if case[key] else None
               for key in ("initiatedOn", "eventOn", "laterOn", "checkedOn", "awardOn", "issued", "limitOn")}
    except ValueError:
        return None
    direct = case["procedure"].startswith("directAward")
    obtained = not direct and case["kind"] in ("wageRecord", "penaltyRecord")
    decisive = day["eventOn"]
    if day["laterOn"] and day["initiatedOn"] >= datetime.date(2026, 3, 1) and not direct \
            and case["kind"] not in ("authorization", "wageRecord"):
        decisive = day["laterOn"]
    if decisive.isoformat() != case["decisiveDay"]:
        return "maßgeblicher Tag weicht ab"
    issued = day["issued"]
    if issued is None or day["initiatedOn"] < datetime.date(2020, 1, 1) or day["eventOn"] < day["initiatedOn"] \
            or (day["laterOn"] and day["laterOn"] < day["eventOn"]) or (day["awardOn"] and day["awardOn"] < decisive) \
            or (obtained and not (day["checkedOn"] and day["awardOn"])):
        return None
    def young(months, on):
        return {shift(on, -months) <= issued, on <= shift(issued, months)}
    if obtained:
        results = {ok and issued <= day["awardOn"] for on in (decisive, day["checkedOn"], day["awardOn"])
                   for ok in young(statutory, on)}
        return results.pop() if len(results) == 1 else None
    values = {"yes": {True}, "no": {False}}
    either = {True, False}
    age = young(case["limitMonths"], day["limitOn"] or decisive) if case["limitMonths"] is not None else {True}
    timely = {True} if issued <= decisive else {False} | values.get(case["covers"], either)
    latest = {True}
    if not direct and case["kind"] in ("socialInsurance", "taxArrears"):
        latest = values.get(case["newest"], either) | values.get(case["accurate"], either)
    results = {a and t and n for a in age for t in timely for n in latest}
    return results.pop() if len(results) == 1 else None


def certificate_outcomes(statutory, case):
    """Bei auswertbaren Fällen: jede Antwort auf jede offene Frage einzeln, mit ihrem Ergebnis."""
    day = {key: datetime.date.fromisoformat(case[key]) if case[key] else None
           for key in ("checkedOn", "awardOn", "issued", "limitOn", "decisiveDay")}
    direct = case["procedure"].startswith("directAward")
    obtained = not direct and case["kind"] in ("wageRecord", "penaltyRecord")
    facts = [["yes", "no"] if case[key] not in ("yes", "no") else [case[key]] for key in ("covers", "newest", "accurate")]
    names = ("counting", "ageDay", "lateEvidence", "latest", "covers", "newest", "accurate")
    for values in itertools.product(["backward", "forward"], ["eligibility", "check", "award"], ["date", "content"], ["accurate", "newest"], *facts):
        a = dict(zip(names, values))

        def young(months, on):
            return shift(on, -months) <= day["issued"] if a["counting"] == "backward" else on <= shift(day["issued"], months)
        if obtained:
            on = {"eligibility": day["decisiveDay"], "check": day["checkedOn"], "award": day["awardOn"]}[a["ageDay"]]
            result = young(statutory, on) and day["issued"] <= day["awardOn"]
        else:
            result = case["limitMonths"] is None or young(case["limitMonths"], day["limitOn"] or day["decisiveDay"])
            result = result and (day["issued"] <= day["decisiveDay"] or (a["lateEvidence"] == "content" and a["covers"] == "yes"))
            if not direct and case["kind"] in ("socialInsurance", "taxArrears"):
                result = result and a[a["latest"]] == "yes"
        yield a, result


def signature_rules():
    """Unterlagen und Formen des § 48 Abs. 12 und der §§ 126, 127, 165 BVergG 2018, aus dem Wortlaut gelesen."""
    excerpts = excerpt_index()
    words = {"tenderDocuments": "Ausschreibungs- und Wettbewerbsunterlagen", "request": "Teilnahmeanträgen", "offer": "Angeboten",
             "contestEntry": "Wettbewerbsarbeiten", "orderConfirmation": "Auftragsbestätigungen", "evidence": "Nachweise"}
    listed = {key for key, word in words.items() if word in excerpts["bvergg2018.48.12.documents"]}
    marks = {key for key, word in {"qualifiedSignature": "qualifizierten elektronischen Signatur", "officialSignature": "Amtssignatur",
                                   "qualifiedSeal": "qualifizierten elektronischen Siegel", "simpleElectronic": "einfachen",
                                   "scanned": "eingescannt"}.items() if word in excerpts["bvergg2018.48.12.qualified"]}
    paper = {key: ("Unterschrift" in excerpts[i] or "unterfertig" in excerpts[i].lower(), "Datum" in excerpts[i])
             for key, i in {"offer": "bvergg2018.127.1.z9.paper-offer", "correction": "bvergg2018.126.6.correction",
                            "juryRecord": "bvergg2018.165.6.jury"}.items()}
    if not all(signed for signed, _ in paper.values()):
        raise SystemExit("BVergG 2018: Unterschrift bei Papierunterlagen nicht gefunden")
    for i in ("bvergg2018.46.1.exclusive", "bvergg2018.47.1.exclusive"):
        listed_direct = {int(n) for n in re.findall(r"(?<![\d.])\d+(?= Abs|, |$)", excerpts[i].split("4. Teil")[0])}
        if listed_direct & {48, 126, 127}:
            raise SystemExit(f"{i}: Formvorschriften gelten auch für Direktvergaben")
    return listed, marks, {key: dated for key, (_, dated) in paper.items()}


def expect_form(rules, row):
    listed, _, paper = rules
    if row["procedure"].startswith("directAward"):
        return None
    if row["channel"] == "electronic":
        exempt = row["procedure"].endswith("Contest") and row["belowThreshold"]
        return "qualified" if row["document"] in listed and not exempt else None
    if row["document"] not in paper:
        return None
    return "handwrittenDated" if paper[row["document"]] else "handwritten"


def expect_signature(rules, case):
    """Alle Sachverhalte in beiden Lesarten; das schwerste Übel entscheidet."""
    form = expect_form(rules, case)
    if form != case["statutoryForm"]:
        return "gesetzliche Form weicht ab"
    evidence = case["document"] == "evidence"
    if case["mark"] is None or case["document"] not in ("offer", "request", "evidence"):
        return None
    if evidence:
        return "repairable" if case["signatureRequested"] and case["mark"] == "unsigned" else "satisfied"
    if case["channel"] == "paper" and not case["belowThreshold"] and not case["procedure"].startswith("directAward"):
        return None
    span = {"yes": (True,), "no": (False,)}
    fact = {key: span.get(case[key], (True, False)) for key in ("comparable", "dated", "binding", "registered")}
    results = set()
    for comparable, dated, binding, registered, lenient in itertools.product(*fact.values(), (True, False)):
        level = 0 if binding else 2
        kept = {None: True, "qualified": case["mark"] in rules[1] or comparable,
                "handwritten": case["mark"] == "handwritten",
                "handwrittenDated": case["mark"] == "handwritten" and dated}[form]
        if not kept:
            level = max(level, 1 if lenient else 2)
        if case["proofRule"] != "notRequired" and not registered and not case["proofAttached"]:
            level = max(level, 2 if case["proofRule"] == "requiredOrExcluded" else 1)
        results.add(("satisfied", "repairable", "excluded")[level])
    return results.pop() if len(results) == 1 else None


def holidays(year):
    """Gesetzliche Feiertage, aus dem archivierten § 1 Feiertagsruhegesetz gelesen; Ostern nach Gauß."""
    if not HOLIDAY_NAMES:
        text = re.sub(r"\s+", " ", re.sub(r"<[^>]+>", " ", (ROOT / "sources/originals/fristen/NOR40213432.xml").read_text(encoding="utf-8")))
        HOLIDAY_NAMES.extend(re.split(r", | und ", re.search(r"gelten folgende Tage: (.*?)\. \(2\)", text)[1]))
        if len(HOLIDAY_NAMES) != 13:
            raise SystemExit(f"Feiertagsruhegesetz: {len(HOLIDAY_NAMES)} Feiertage gelesen")
    k = year // 100
    m = (15 + k - k // 4 - (8 * k + 13) // 25) % 30
    n = (4 + k - k // 4) % 7
    d = (19 * (year % 19) + m) % 30
    f = (2 * (year % 4) + 4 * (year % 7) + 6 * d + n) % 7
    offset = 22 + d + f
    if f == 6 and (d == 29 or (d == 28 and (11 * m + 11) % 30 < 19)):
        offset -= 7
    easter = datetime.date(year, 3, 1) + datetime.timedelta(offset - 1)
    movable = {"Ostermontag": 1, "Christi Himmelfahrt": 39, "Pfingstmontag": 50, "Fronleichnam": 60}
    months = {name: i for i, name in enumerate(("Jänner", "Februar", "März", "April", "Mai", "Juni", "Juli", "August",
                                                "September", "Oktober", "November", "Dezember"), 1)}
    days = set()
    for name in HOLIDAY_NAMES:
        fixed = re.match(r"(\d+)\. (\w+)", name)
        days.add(datetime.date(year, months[fixed[2]], int(fixed[1])) if fixed else easter + datetime.timedelta(movable[name]))
    return days, easter - datetime.timedelta(2)


HOLIDAY_NAMES = []


def period_end(day, avg):
    """Ende auf den nächsten Tag verschieben, an dem eine Frist enden kann."""
    while True:
        days, good_friday = holidays(day.year)
        if not (day.weekday() >= 5 or day in days or (avg and (day == good_friday or (day.month, day.day) == (12, 24)))):
            return day
        day += datetime.timedelta(1)


def deadline_rules():
    """Fristlängen der §§ 144, 343 und 354 BVergG 2018 und die geschlossenen Tage, aus dem Wortlaut gelesen."""
    excerpts = excerpt_index()
    lengths = [tuple(int(n) for n in re.findall(r"(\d+) Tage", excerpts[i])) for i in
               ("bvergg2018.144.1.length", "bvergg2018.343.1.period")]
    if lengths[0] != lengths[1]:
        raise SystemExit("§§ 144 und 343 nennen verschiedene Fristen")
    before, minimum = (int(n) for n in re.findall(r"(\d+) Tage", excerpts["bvergg2018.343.3.extension"]))
    paper = int(re.search(r"mehr als (\d+) Tage", excerpts["bvergg2018.343.3.not-electronic"])[1])
    if "binnen sechs Monaten" not in excerpts["bvergg2018.354.2.six-months"]:
        raise SystemExit("§ 354 Abs. 2 nennt keine sechs Monate")
    avg = " ".join(re.sub(r"<[^>]+>", " ", (ROOT / "sources/originals/fristen/NOR40254631.xml").read_text(encoding="utf-8")).split())
    if "auf einen Samstag, Sonntag, gesetzlichen Feiertag, Karfreitag oder 24. Dezember" not in avg:
        raise SystemExit("§ 33 Abs. 2 AVG nennt andere Tage")
    direct = int(re.search(r"(\d+) Tage", excerpts["bvergg2018.343.2.direct-award"])[1])
    return {"electronic": lengths[0][0], "post": lengths[0][1], "direct": direct, "before": before,
            "minimum": {True: minimum, False: paper}, "months": 6}


def deadline_outcomes(rules, case):
    """Je Sachverhalt und Lesart: die Antworten, der letzte Tag (oder keiner) und das Ergebnis; leer, wenn unbrauchbar."""
    try:
        event, act = (datetime.date.fromisoformat(case[key]) for key in ("event", "act"))
        limit = datetime.date.fromisoformat(case["deadline"]) if case["deadline"] else None
    except ValueError:
        return
    question = case["question"]
    if event < datetime.date(2018, 8, 21) or act < event or (question == "tender" and not limit) or (limit and limit < event):
        return
    for electronic in {"yes": [True], "no": [False]}.get(case["electronic"], [True, False]):
        counted = event + datetime.timedelta(rules["electronic" if electronic else "post"])
        for avg in (False, True):
            for backward in ("endpoint", "fullDays", "fullDaysShifted"):
                if question == "award":
                    last = period_end(counted, avg)
                elif question == "review":
                    last = period_end(counted, True)
                elif question == "directAward":
                    last = period_end(event + datetime.timedelta(rules["direct"]), True)
                elif question == "declaration":
                    last = period_end(shift(event, rules["months"]), True)
                else:
                    last = period_end(counted, True)
                    if (limit - event).days > rules["minimum"][electronic]:
                        full = limit - datetime.timedelta(rules["before"] + 1)
                        last = max(last, {"endpoint": full + datetime.timedelta(1), "fullDays": full,
                                          "fullDaysShifted": period_end(full, True)}[backward])
                if question == "award" and (case["exemption"] != "none" or not case["noticed"]):
                    last = None
                result = last is None or (act > last if question == "award" else act <= last)
                yield ({"standstill": "avg" if avg else "regulation", "backward": backward,
                        "electronic": "yes" if electronic else "no"}, last, result)


def expect_deadline(rules, case):
    """Mögliche letzte Tage und das Ergebnis, wenn es in jeder Lesart gleich ist."""
    outcomes = list(deadline_outcomes(rules, case))
    lasts = {last for _, last, _ in outcomes if last}
    results = {result for _, _, result in outcomes}
    return lasts, results.pop() if len(results) == 1 else None


def small_arrears(review):
    """Mögliche Urteile über die Geringfügigkeit; Anteile als Brüche, ein Jahr sind zwölf Monate."""
    owed, month = review["cents"], review["monthlyDueCents"]
    small = {owed <= 100_00 or owed <= Fraction(5, 100) * month, owed <= Fraction(10, 100) * month,
             owed < Fraction(91, 1000) * 12 * month}
    recent = {"yes": (True,), "no": (False,)}.get(review["running"], (True, False))
    return {fits and (new or not strict) for fits, new, strict in itertools.product(small, recent, (True, False))}


def expect_defects(review, others):
    """Fehler einer Prüferentscheidung über einen Rückstand."""
    def share(r):
        return Fraction(r["cents"], r["monthlyDueCents"]) if r["monthlyDueCents"] else float("inf")

    def milder(a, b):
        """a steht nicht schlechter als b."""
        return (a["monthlyDueCents"] > 0 and share(a) <= share(b) and (b["cents"] > 100_00 or a["cents"] <= b["cents"])
                and (a["running"] == "yes" or b["running"] == "no"))

    possible, found = small_arrears(review), set()
    if review["minor"] not in possible:
        found.add("contradictsScales")
    answered = review["running"] in ("yes", "no") and review["originStated"] and review["proportionStated"]
    if len(possible) == 2 and not answered:
        found.add("reasonsMissing")
    exempt = review["settled"] or review["minor"] or review["disproportionate"] or review["cents"] == 0
    if review["excluded"] == exempt:
        found.add("wrongConsequence")
    for other in others:
        strict, mild = (other, review) if review["minor"] else (review, other)
        if review["minor"] != other["minor"] and milder(strict, mild) and not review["distinguished"]:
            found.add("unequalTreatment")
    return found


def expect_suitability(statutory, case):
    """Strittige Punkte der Eignungsprüfung, nur aus den Fallangaben gerechnet; None heißt offen."""
    facts, span = case["facts"], {"yes": (True,), "no": (False,)}
    options = lambda key: span.get(facts[key], (True, False))
    day = lambda text: datetime.date.fromisoformat(text)
    kind = case["question"]
    if kind == "evidence":
        first = facts["certificate"]
        variants = [first] + ([{**first, "issued": facts["signedOn"]}] if facts["signedOn"] else [])
        results = {expect_certificate(statutory, variant) for variant in variants}
    elif kind == "person":
        role, demand = facts["role"], facts["demand"]
        if role in ("manager", "former"):
            results = {role == "manager"}
        elif demand == "managersOnly":
            results = {False}
        elif role == "procuration" or (role == "supervisoryBoard" and demand == "statutory"):
            results = {True}
        else:
            results = {True, False}
    elif kind == "arrears":
        results = {facts["cents"] > 0 and own and proven and not (paid or minor or unfair)
                   for own, proven, paid, minor, unfair in itertools.product(
                       *map(options, ("own", "established", "settled", "minor", "disproportionate")))}
    elif kind == "minor":
        results = small_arrears(facts)
    elif kind == "review":
        defects = expect_defects(facts["review"], facts["others"])
        # Eine abweichende Fehlerliste zählt als falsches Ergebnis.
        results = {bool(defects)} if defects == set(facts["defects"]) else {f"Fehler {sorted(defects)}"}
    elif kind == "minimum":
        results = {facts["offered"] >= least for least in (min(facts["demanded"]), max(facts["demanded"]))}
    elif kind == "database":
        results = {not free or (facts["personal"] and not consent)
                   for free, consent in itertools.product(options("free"), options("consent"))}
    elif kind == "product":
        valid = facts["validUntil"] is None or day(facts["day"]) <= day(facts["validUntil"])
        aged = {False}
        if facts["limitMonths"] is not None:
            months, issued, decisive = facts["limitMonths"], day(facts["issued"]), day(facts["day"])
            aged = {shift(issued, months) < decisive, issued < shift(decisive, -months)}
        results = {matching and valid and not (applies and old)
                   for matching, applies, old in itertools.product(options("matching"), options("limitApplies"), aged)}
    elif kind == "insurance":
        term = day(facts["start"]) <= day(facts["day"]) and (facts["end"] is None or day(facts["day"]) <= day(facts["end"]))
        results = {term and not released for released in options("released")}
    elif kind == "liability":
        when, enough = day(facts["day"]), lambda amount: amount is not None and amount >= facts["demanded"]
        term = day(facts["start"]) <= when and (facts["end"] is None or when <= day(facts["end"]))
        # Nach erfolgloser Aufklärung zählt Ungeklärtes gegen den Bieter.
        known = lambda key, adverse: (adverse,) if facts["clarified"] and facts[key] not in span else options(key)
        promised = facts["commitmentOn"] is not None and day(facts["commitmentOn"]) <= when and enough(facts["commitmentSum"])
        results = {(allowed and promised) or (term and not free and covered and whole and enough(facts["sum"]))
                   for free, covered, whole, allowed in itertools.product(
                       known("released", True), known("covers", False), known("undivided", False), options("commitmentAllowed"))}
    elif kind in ("demandedSum", "sumBinding"):
        stated = facts["demanded"] is not None
        ceilings = [max(facts["statutory"], harm) for harm in (facts["damageLow"], facts["damageHigh"])]
        results = {stated and related and facts["demanded"] <= ceiling
                   for related, ceiling in itertools.product(options("related"), ceilings)}
        if kind == "sumBinding" and not facts["challenged"]:
            results = {stated}
    elif kind == "turnover":
        if "contractValue" in facts:
            bases = [facts["contractValue"]]
        else:
            bases = [v for v in (facts["largestOrder"], facts["simultaneousOrders"]) if v is not None] or [facts["frameworkValue"]]
        results = {Fraction(facts["demanded"], base) <= 2 or (risk and facts["reasonsStated"])
                   for base, risk in itertools.product(bases, options("specialRisk"))}
    elif kind == "capacity":
        # Jede denkbare Verteilung der offenen Zusagen einzeln.
        spans = [[o["amount"] if there else 0 for there in span.get(o["available"], (True, False))] for o in facts["others"]]
        results = {facts["own"] + sum(chosen) >= facts["demanded"] for chosen in itertools.product(*spans)}
    elif kind == "references":
        years, decisive = max({"works": 5}.get(facts["type"], 3), facts["extendedYears"] or 0), day(facts["day"])
        usable = [r for r in facts["references"]
                  if r["complete"] and r["performer"] in ("bidder", "ownShare", "performingOther") and day(r["completed"]) <= decisive]
        results = set()
        for forward in (True, False):
            recent = [r for r in usable if (decisive <= shift(day(r["completed"]), 12 * years) if forward
                                            else shift(decisive, -12 * years) <= day(r["completed"]))]
            for chosen in itertools.product(*[span.get(r["comparable"], (True, False)) for r in recent]):
                results.add(sum(chosen) >= facts["required"])
    elif kind == "municipal":
        where = facts["presence"]
        asked = {"nothing": (), "seatOnly": ({"seat"},), "allSites": (None,), "unspecified": ({"seat"}, None)}[facts["demand"]]
        liable = {"seat": (True,), "branch": (True,), "abroad": (False,)}.get(where) or (
            options("right") if where == "homeOffice" else (facts["months"] > 6,))
        results = {(places is None or where in places) and there and due
                   for places, there, due in itertools.product(asked, liable, options("taxed"))} or {False}
    elif kind == "offered":
        backed = facts["exampleNamed"] and facts["fallback"]
        results = {"blank": {facts["exampleNamed"]}, "named": set(options("clear")) if "clear" in facts else None,
                   "makerOnly": {False, backed}, "openChoice": {False, backed}}[facts["entry"]]
    elif kind == "sheet":
        # Jede Unklarheit wird unabhängig in beide Richtungen aufgelöst.
        cells = [span.get(v["met"], (True, False)) if v["standardShown"] or v["met"] != "yes" else (True, False)
                 for v in facts["values"]]
        results = {fits and all(chosen) for fits in options("matching") for chosen in itertools.product(*cells)}
    elif kind == "equivalence":
        cells = [span.get(c["met"], (True, False)) for c in facts["criteria"] if c["stated"]] or [(True, False)]
        results = {facts["fallback"] or all(chosen) for chosen in itertools.product(*cells)}
    elif kind == "late":
        if facts["document"] in ("changedValues", "otherProduct"):
            results = {False, facts["negotiating"]}
        else:
            clear = options("productClear") if facts["document"] == "missingSheet" else (True,)
            results = {known and not facts["exclusionThreatened"] for known in clear}
    elif kind == "language":
        results = {facts["german"] or allowed for allowed in options("permitted")}
    elif kind == "revision":
        results = set(options("deliverable")) if "deliverable" in facts else {
            "only": {True}, "newerSame": {True}, "newerChanged": {True, False}, "predecessorSheet": {False}}[facts["revision"]]
    elif kind in ("route", "lastCall"):
        routes = facts["routes"]
        pick = lambda route, key: span.get(route[key], (True, False))
        shown = [r for r in routes if r["way"] in ("document", "earlier") or (r["way"] == "register" and r["referred"])]
        declared = [r for r in routes if r["way"] == "declaration"]
        if kind == "lastCall":
            results = {True} if shown or facts["asked"] or not declared else {False, facts["othersSubmitted"]}
        else:
            def outcomes(route):
                way = route["way"]
                if way == "document":
                    return set(pick(route, "fitting"))
                if way == "register":
                    keys = ["reachable", "stored", "found"] + (["consent"] if route["personal"] else [])
                    return {all(chosen) for chosen in itertools.product(*(pick(route, key) for key in keys))}
                if way == "earlier":
                    free = {route["aboveNow"] and route["aboveThen"] and all(chosen)
                            for chosen in itertools.product(pick(route, "sameAuthority"), pick(route, "fitting"))}
                    return free if route["named"] else free | {False}
                simple = not route["european"]
                allowed = pick(route, "admitted") if simple and route["aboveThreshold"] else (True,)
                gap = simple and not route["licencesNamed"]
                whole = (False,) if gap and route["forLicence"] else (True, False) if gap else (True,)
                return {all(chosen) for chosen in itertools.product(allowed, pick(route, "specific"), whole)}
            # Die Eigenerklärung zählt nur, solange kein Nachweis geführt, verlangt oder vor dem Zuschlag nötig ist.
            counts = not (shown or facts["asked"] or facts["beforeAward"])
            relevant = [r for r in routes if r["way"] != "declaration" or counts]
            results = {any(chosen) for chosen in itertools.product(*map(outcomes, relevant))}
            if counts and declared and facts["othersSubmitted"]:
                results.add(False)
    elif kind in ("signing", "clarify", "powerTime"):
        def reached(limit):
            # Jede Sekunde des belegten Zeitraums gilt als möglicher Zeitpunkt; es genügen seine Enden.
            start = facts["time"]["earliest"]
            return {moment <= limit for moment in (start, start + facts["time"]["span"])}
        if kind == "powerTime":
            results = set()
            if True in options("applies"):
                results |= reached(facts["signedAt"] - 1)
            if False in options("applies"):
                results |= reached(0)
        else:
            power = {"none": {False}, "unasked": {True, False}}.get(facts["authority"])
            if power is None:
                power = {valid and there for valid in options("valid") for there in reached(0)}
            second = options("cosigned") if facts["registered"] == "joint" else (facts["registered"] == "sole",)
            results = {full or single for full in second for single in power}
            if kind == "clarify":
                results = {len(results) == 2}
    else:
        raise SystemExit(f"Unbekannte Eignungsfrage {kind}")
    return results.pop() if len(results) == 1 else None


def outcome(finding):
    return finding["range"] if finding["status"] == "certain" else None


def main():
    demo_path = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "reports/demo.json"
    demo = json.loads(demo_path.read_text())
    table, social = read_manifest()
    errors = []

    reported = {(row["name"], row["validFrom"]): row["amount"] for row in demo["thresholds"]}
    expected = {(name, since.isoformat()): amount for name, steps in table.items() for since, amount, _ in steps}
    expected[("socialServices", INKRAFTTRETEN.isoformat())] = social
    if reported != expected:
        errors.append(f"Schwellenwert-Tabelle weicht ab: {sorted(set(reported.items()) ^ set(expected.items()))}")

    for case in demo["cases"]:
        amounts, result = expect_case(table, social, case)
        if amounts is not None and amounts != {c["amount"] for c in case["candidates"]}:
            errors.append(f"Fall {case['id']}: Schwellenwerte {sorted(amounts)} erwartet")
        if result != outcome(case["finding"]):
            errors.append(f"Fall {case['id']}: {result or 'offen'} erwartet, Lean meldet {outcome(case['finding']) or 'offen'}")

    lots_checked = 0
    for case in demo["lotCases"]:
        on = usable_date(case["on"])
        kind = case["kind"]
        amounts = candidates(table, social, kind, case["annexXVI"], case["annexIII"], on) if on else None
        if amounts is not None and amounts != {c["amount"] for c in case["candidates"]}:
            errors.append(f"Losfall {case['id']}: Schwellenwerte {sorted(amounts)} erwartet")
        for index, lot in enumerate(case["lots"], start=1):
            lots_checked += 1
            if amounts is None:
                result = None
            else:
                result, total, chosen, limit = expect_lot(amounts, case["works"], case["lots"], lot)
                if (total, chosen, limit) != (lot["total"], lot["selectedTotal"], lot["limit"]):
                    errors.append(f"Losfall {case['id']}, Los {index}: Summen weichen ab")
            if result != outcome(lot["finding"]):
                errors.append(f"Losfall {case['id']}, Los {index}: {result or 'offen'} erwartet, "
                              f"Lean meldet {outcome(lot['finding']) or 'offen'}")

    rules, last_old_day = lease_rules()
    for case in demo["leaseCases"]:
        result = expect_lease(rules, last_old_day, case)
        if result != case["finding"]["effect"]:
            errors.append(f"Mietfall {case['id']}: {result or 'offen'} erwartet, "
                          f"Lean meldet {case['finding']['effect'] or 'offen'}")

    statutory = certificate_rules()
    for case in demo["certificateCases"]:
        result = expect_certificate(statutory, case)
        if result != case["finding"]["fits"]:
            errors.append(f"Nachweisfall {case['id']}: {result} erwartet, Lean meldet {case['finding']['fits']}")

    form_rules = signature_rules()
    for case in demo["signatureCases"]:
        result = expect_signature(form_rules, case)
        if result != case["finding"]["outcome"]:
            errors.append(f"Signaturfall {case['id']}: {result} erwartet, Lean meldet {case['finding']['outcome']}")

    periods = deadline_rules()
    for case in demo["deadlineCases"]:
        lasts, result = expect_deadline(periods, case)
        if result != case["finding"]["answer"] or {day.isoformat() for day in lasts} != set(case["lastDays"]):
            errors.append(f"Fristfall {case['id']}: {result}, {sorted(map(str, lasts))} erwartet, "
                          f"Lean meldet {case['finding']['answer']}, {case['lastDays']}")

    for case in demo["suitabilityCases"]:
        result = expect_suitability(statutory, case)
        if result != case["finding"]["answer"]:
            errors.append(f"Eignungsfall {case['id']}: {result} erwartet, Lean meldet {case['finding']['answer']}")

    if errors:
        print("\n".join(errors), file=sys.stderr)
        raise SystemExit(1)
    print(f"Gegenprobe: {len(expected)} Tabellenzeilen, {len(demo['cases'])} Fälle, {lots_checked} Lose, {len(demo['leaseCases'])} Mietfälle, {len(demo['certificateCases'])} Nachweisfälle, {len(demo['signatureCases'])} Signaturfälle, {len(demo['deadlineCases'])} Fristfälle und {len(demo['suitabilityCases'])} Eignungsfälle "
          "unabhängig nachgerechnet, alle Ergebnisse stimmen mit Lean überein.")


if __name__ == "__main__":
    main()
