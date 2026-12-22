/* Befristungsrechner (§ 29 Abs. 1 Z 3 und Abs. 3 lit. a, § 49k Abs. 4 MRG).
   Die Mindestfristen je Zeitraum stammen aus Lean (lake exe legal-demo --mietrechner).
   Hier stehen nur die Suche des Zeitraums und der Vergleich; scripts/check_mietrechner.js prüft beides
   im Gesamtlauf gegen die Auswertung in Lean. Nutzt rechner.js (auf der Seite davor geladen). */
"use strict";
if (typeof module !== "undefined") Object.assign(globalThis, require("./rechner.js"));

const OFFENE_TATSACHEN = [
  ["written", "Schriftform der Befristung"],
  ["dwelling", "Mietgegenstand eine Wohnung oder nicht"],
  ["entrepreneur", "Vermieter Unternehmer im Sinn des KSchG oder nicht"]];

/** Ergebnis: "expires", "indefinite", "open" oder "invalid"; bei "open" die Tatsachen, auf die es ankommt. */
function bewerteMiete(daten, fall) {
  const zeitraum = daten.periods.filter((p) => p.from <= fall.agreedOn).pop();
  if (!kalendertag(fall.agreedOn) || !zeitraum || !(fall.months >= 1)) return { status: "invalid", offen: [] };
  const werte = (angabe) => (angabe === "yes" ? [true] : angabe === "no" ? [false] : [true, false]);
  const wirkungen = (f) => werte(f.written).flatMap((schriftlich) => werte(f.dwelling).flatMap((wohnung) =>
    werte(f.entrepreneur).map((unternehmer) => {
      const mindestens = wohnung ? zeitraum.minimumMonths[unternehmer ? "entrepreneur" : "other"] : 0;
      return schriftlich && mindestens <= f.months ? "expires" : "indefinite";
    })));
  const alle = wirkungen(fall);
  if (alle.every((w) => w === alle[0])) return { status: alle[0], offen: [], zeitraum };
  const offen = OFFENE_TATSACHEN.filter(([name]) => werte(fall[name]).length > 1
    && String(wirkungen({ ...fall, [name]: "yes" })) !== String(wirkungen({ ...fall, [name]: "no" })));
  return { status: "open", offen: offen.map(([, text]) => text), zeitraum };
}

/** Ganze Zahl ab 0 lesen; leer gilt als 0, alles andere ergibt null. */
function ganzzahl(text) {
  const rein = text.trim();
  return rein === "" ? 0 : /^\d{1,3}$/.test(rein) ? Number(rein) : null;
}

if (typeof module !== "undefined") module.exports = { bewerteMiete, ganzzahl };

if (typeof document !== "undefined") (function () {
  const daten = JSON.parse(document.getElementById("mietrechner-daten").textContent);
  const form = document.getElementById("mietrechner-form");
  const ausgabe = document.getElementById("mietrechner-ergebnis");
  const wert = (name) => form.elements[name].value;
  const NAMEN = { expires: "endet mit Ablauf der Zeit", indefinite: "gilt als unbefristet", open: "Offen" };
  const FARBEN = { expires: "unter", indefinite: "ober", open: "open" };
  const dauer = (monate) => {
    const jahre = Math.floor(monate / 12), rest = monate % 12;
    return [jahre ? jahre + (jahre === 1 ? " Jahr" : " Jahre") : "", rest ? rest + (rest === 1 ? " Monat" : " Monate") : ""]
      .filter(Boolean).join(" und ");
  };

  function gruende(fall, zeitraum) {
    const { entrepreneur: gewerblich, other: privat } = zeitraum.minimumMonths;
    const liste = [];
    liste.push(fall.written === "yes" ? "Die Befristung ist schriftlich vereinbart."
      : fall.written === "no" ? "Die Befristung ist nicht schriftlich vereinbart. Sie lässt sich daher nicht durchsetzen."
      : "Nur eine schriftlich vereinbarte Befristung lässt sich durchsetzen.");
    if (fall.written === "no") return liste;
    if (fall.dwelling !== "yes") liste.push("Für Geschäftsräume gibt es keine Mindestdauer.");
    if (fall.dwelling === "no") return liste;
    const neu = zeitraum.from !== daten.periods[0].from;
    const grenze = tag(daten.periods[daten.periods.length - 1].from);
    const frist = (monate) => "mindestens " + dauer(monate) + "; vereinbart sind " + dauer(fall.months)
      + (fall.months < monate ? ", also zu wenig." : ", das genügt.");
    if (!neu) liste.push("Vereinbart vor dem " + grenze + ", gleich für alle Vermieter: " + frist(privat));
    else {
      if (fall.entrepreneur !== "no") liste.push("Vereinbart ab dem " + grenze + ", Vermieter ist Unternehmer: " + frist(gewerblich));
      if (fall.entrepreneur !== "yes") liste.push("Vereinbart ab dem " + grenze + ", Vermieter ist kein Unternehmer: " + frist(privat));
    }
    return liste;
  }

  function zeige() {
    document.getElementById("feld-unternehmer").hidden = wert("dwelling") === "no";
    ausgabe.replaceChildren();
    const jahre = ganzzahl(wert("years")), monate = ganzzahl(wert("months"));
    const fehler = jahre === null || monate === null ? "Bitte die Dauer in ganzen Jahren und Monaten angeben."
      : jahre * 12 + monate === 0 ? "Bitte die vereinbarte Dauer angeben."
      : !kalendertag(wert("agreedOn")) ? "Bitte angeben, wann die Befristung vereinbart wurde."
      : wert("agreedOn") < daten.periods[0].from ? "Vereinbarungen vor dem " + tag(daten.periods[0].from) + " kennt der Rechner nicht." : null;
    if (fehler) {
      ausgabe.append(el("p", fehler, "rechner-fehler"));
      return;
    }
    const fall = { written: wert("written"), dwelling: wert("dwelling"), entrepreneur: wert("entrepreneur"),
      agreedOn: wert("agreedOn"), months: jahre * 12 + monate };
    const ergebnis = bewerteMiete(daten, fall);
    const kopf = el("p", ergebnis.status === "open" ? "" : "Der Mietvertrag ", "rechner-kopf");
    kopf.append(el("span", NAMEN[ergebnis.status], "badge " + FARBEN[ergebnis.status]));
    ausgabe.append(kopf);
    if (fall.dwelling !== "no" && fall.written !== "no") {
      const { entrepreneur: gewerblich, other: privat } = ergebnis.zeitraum.minimumMonths;
      const marken = gewerblich === privat ? [{ wert: privat, name: "mindestens " + dauer(privat) }]
        : [["no", privat, "sonst: "], ["yes", gewerblich, "Unternehmer: "]].filter(([angabe]) => ["unknown", angabe].includes(fall.entrepreneur))
          .map(([, wert, wer]) => ({ wert, name: wer + "mindestens " + dauer(wert) }));
      ausgabe.append(skala(marken, fall.months, fall.months, dauer(fall.months)));
    }
    if (ergebnis.status === "open") {
      ausgabe.append(el("p", "Mit diesen Angaben steht das Ergebnis nicht fest. Es kommt darauf an: " + ergebnis.offen.join("; ") + "."));
    } else if ([fall.written, fall.dwelling, fall.dwelling === "no" ? "no" : fall.entrepreneur].includes("unknown")) {
      ausgabe.append(el("p", "Das Ergebnis steht fest, obwohl nicht alles geklärt ist: Die offene Angabe ändert daran nichts."));
    }
    const liste = el("ul");
    for (const grund of gruende(fall, ergebnis.zeitraum)) liste.append(el("li", grund));
    ausgabe.append(liste);
    if (fall.dwelling !== "yes" && fall.months <= 6) ausgabe.append(el("p",
      "Geschäftsmieten bis zu einem halben Jahr, die durch Zeitablauf enden, nimmt § 1 Abs. 2 Z 3 MRG vom Gesetz aus. Für sie gilt § 29 nicht.", "reason"));
    if (fall.agreedOn > daten.fassungVom) ausgabe.append(el("p", "Das Datum liegt nach unserem Rechtsstand vom " + tag(daten.fassungVom)
      + ". Spätere Änderungen kennt der Rechner nicht.", "reason"));
    const belege = el("details");
    belege.append(el("summary", "Wortlaut und Fundstellen im RIS"));
    const quellen = el("ul");
    for (const id of ergebnis.zeitraum.sources) quellen.append(quelle(daten.quellen[id]));
    belege.append(quellen);
    ausgabe.append(belege);
  }

  form.elements.agreedOn.value = heute();
  form.addEventListener("input", zeige);
  form.addEventListener("submit", (ereignis) => ereignis.preventDefault());
  form.hidden = false;
  zeige();
})();
