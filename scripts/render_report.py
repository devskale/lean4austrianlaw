#!/usr/bin/env python3
"""Markdown-Bericht der Fallauswertung aus dem JSON-Bericht ergänzen."""

import json
import sys
from pathlib import Path


def render(demo, text_output):
    decided = [case for case in demo["cases"] if case["finding"]["status"] == "certain"]
    open_cases = [case for case in demo["cases"] if case["finding"]["status"] == "open"]
    lots = [lot for case in demo["lotCases"] for lot in case["lots"]]
    lot_open = [lot for lot in lots if lot["finding"]["status"] == "open"]
    source = demo["source"]
    lines = [
        "# Schwellenwerte nach §§ 12 bis 16 BVergG 2018, Datum von Eignungsnachweisen, Signatur, Stillhalte- und Antragsfristen, Streitfragen der Eignung und Mindestbefristung nach § 29 MRG",
        "",
        f"Quelle: `{source['sourceId']}`, Fassung vom {source['fassungVom']}, "
        f"Sammelhash `{source['fassungAggregateSha256']}`.",
        "",
        demo["scope"],
        "",
        "## Ergebnisse",
        "",
        f"- {len(demo['cases'])} Fälle, davon {len(decided)} sicher entschieden und {len(open_cases)} offen.",
        f"- {len(demo['lotCases'])} Losfälle mit {len(lots)} Losen, davon {len(lot_open)} offen.",
        f"- {len(demo['leaseCases'])} Mietfälle zur Mindestbefristung nach § 29 MRG, davon "
        f"{sum(case['finding']['status'] == 'open' for case in demo['leaseCases'])} offen. {demo['leaseScope']}",
        f"- {len(demo['certificateCases'])} Fälle zum Datum von Eignungsnachweisen, davon "
        f"{sum(case['finding']['status'] == 'open' for case in demo['certificateCases'])} offen. {demo['certificateScope']}",
        f"- {len(demo['signatureCases'])} Fälle zu Signatur und Unterschrift, davon "
        f"{sum(case['finding']['status'] == 'open' for case in demo['signatureCases'])} offen. {demo['signatureScope']}",
        f"- {len(demo['deadlineCases'])} Fälle zu Stillhaltefrist, Zuschlag und Antragsfristen, davon "
        f"{sum(case['finding']['status'] == 'open' for case in demo['deadlineCases'])} offen und "
        f"{sum(case['decided'] is not None for case in demo['deadlineCases'])} aus Entscheidungen. {demo['deadlineScope']}",
        f"- {len(demo['suitabilityCases'])} Fälle zu strittigen Punkten der Eignungsprüfung, davon "
        f"{sum(case['finding']['status'] == 'open' for case in demo['suitabilityCases'])} offen. {demo['suitabilityScope']}",
        f"- {len(demo['thresholds'])} Einträge der Schwellenwert-Tabelle, jeder gestützt auf Fußnote, Betrag und Anwendungstag der Kundmachung.",
        f"- {len(demo['rules'])} Regeln mit {sum(len(rule['theorems']) for rule in demo['rules'])} geprüften Nachweisen.",
        "",
        "## Offene Ergebnisse",
        "",
    ]
    lines += [f"- **{case['id']}**: {'; '.join(case['finding']['reasons'])}." for case in open_cases + [c for c in demo["leaseCases"] + demo["certificateCases"] + demo["signatureCases"] + demo["deadlineCases"] + demo["suitabilityCases"] if c["finding"]["status"] == "open"]]
    lines += [
        "",
        "## Schwellenwerte nach Stichtag",
        "",
        "| Auftragsart | ab | Betrag | Quelle |",
        "|---|---|---|---|",
    ]
    names = {"central": "Liefer- und Dienstleistungsaufträge, in Anhang III genannte Auftraggeber (Z 1)",
             "other": "übrige Liefer- und Dienstleistungsaufträge (Z 3)", "works": "Bauaufträge (Z 4)",
             "socialServices": "Dienstleistungsaufträge gemäß Anhang XVI (Z 2)"}
    for fact in sorted(demo["thresholds"], key=lambda f: (f["name"], f["validFrom"])):
        lines.append(f"| {names[fact['name']]} | {fact['validFrom']} | {fact['text']} | "
                     + ", ".join(f"`{source}`" for source in fact["sources"]) + " |")
    lines += ["", "## Fälle", "", "```", text_output.rstrip(), "```", ""]
    return "\n".join(lines)


def main():
    demo = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
    Path(sys.argv[2]).write_text(render(demo, Path(sys.argv[2]).read_text(encoding="utf-8")), encoding="utf-8")


if __name__ == "__main__":
    main()
