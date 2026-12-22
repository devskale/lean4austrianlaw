/* Schwellenwert-Rechner (§ 12 Abs. 1 und 3 BVergG 2018).
   Die Beträge je Zeitraum und Auftragslage stammen aus Lean (lake exe legal-demo --rechner).
   Hier stehen nur die Suche des Zeitraums und der Vergleich; scripts/check_rechner.js prüft beides
   im Gesamtlauf gegen die Auswertung in Lean. */
"use strict";

/** Kalendertag im Format JJJJ-MM-TT? */
function kalendertag(text) {
  const teile = /^(\d{4})-(\d{2})-(\d{2})$/.exec(text);
  if (!teile) return false;
  const [jahr, monat, tag] = teile.slice(1).map(Number);
  const schalt = jahr % 4 === 0 && (jahr % 100 !== 0 || jahr % 400 === 0);
  const tage = [31, schalt ? 29 : 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
  return monat >= 1 && monat <= 12 && tag >= 1 && tag <= tage[monat - 1];
}

/** Ergebnis: "ober", "unter", "open" oder "invalid", dazu die in Betracht kommenden Schwellenwerte. */
function bewerte(daten, fall) {
  const zeitraum = daten.periods.filter((p) => p.from <= fall.on).pop();
  if (!kalendertag(fall.on) || !zeitraum || !(fall.low >= 0 && fall.low <= fall.high)) return { status: "invalid", candidates: [] };
  const lage = zeitraum.situations.find(
    (s) => s.kind === fall.kind && s.annexXVI === fall.annexXVI && s.annexIII === fall.annexIII);
  if (!lage) return { status: "invalid", candidates: [] };
  const candidates = lage.candidates.map((c) => ({
    ...c, status: c.amount <= fall.low ? "ober" : fall.high < c.amount ? "unter" : "open" }));
  const gleich = (status) => candidates.every((c) => c.status === status);
  return { status: gleich("ober") ? "ober" : gleich("unter") ? "unter" : "open", candidates, from: zeitraum.from };
}

/** Eurobetrag lesen: "150 000", "150.000", "150.000,50". Ergebnis in Cent; andere Schreibweisen ergeben null. */
function cent(text) {
  const rein = text.trim().replace(/\s*(€|Euro|EUR)$/i, "");
  if (!/^(\d{1,3}([ .  ]\d{3})+|\d+)(,\d{1,2}|,[-–])?$/.test(rein)) return null;
  const [ganze, bruch = ""] = rein.split(",");
  const zahl = Number(ganze.replace(/\D/g, "") + bruch.replace(/\D/g, "").padEnd(2, "0"));
  return Number.isSafeInteger(zahl) ? zahl : null;
}

/** Wertspanne aus zwei Eingaben; ohne Obergrenze gilt die Untergrenze. Die Grenzen werden in Cent verglichen.
    Danach fallen die Cent weg; das ändert keinen Vergleich mit ganzen Eurobeträgen. */
function spanne(von, bis) {
  const low = cent(von);
  const high = bis.trim() === "" ? low : cent(bis);
  if (low === null || high === null) return { fehler: "Bitte den Wert als Eurobetrag angeben, zum Beispiel 150 000 oder 150.000,50." };
  if (low > high) return { fehler: "Die Obergrenze liegt unter der Untergrenze." };
  return { low: Math.floor(low / 100), high: Math.floor(high / 100) };
}

/** Datum JJJJ-MM-TT als T.M.JJJJ. */
function tag(iso) {
  return iso.split("-").reverse().map(Number).join(".");
}

/** Heutiger Tag im Format JJJJ-MM-TT. */
function heute() {
  const jetzt = new Date();
  return [jetzt.getFullYear(), String(jetzt.getMonth() + 1).padStart(2, "0"), String(jetzt.getDate()).padStart(2, "0")].join("-");
}

function el(name, text, klasse) {
  const knoten = document.createElement(name);
  if (text !== undefined) knoten.textContent = text;
  if (klasse) knoten.className = klasse;
  return knoten;
}

/** Zahlenstrahl: die angegebene Spanne über den Schwellen. Nur Bild, der Text daneben sagt dasselbe. */
function skala(marken, low, high, text) {
  const ende = Math.max(...marken.map((m) => m.wert)) * 1.35;
  const ort = (wert) => Math.min(wert / ende, 1) * 100;
  const bild = el("div", undefined, "skala");
  bild.setAttribute("aria-hidden", "true");
  // Beschriftungen rücken am Rand nach innen: bei 0 % linksbündig, bei 100 % rechtsbündig.
  const setze = (knoten, stelle, schrift) => {
    knoten.style.left = stelle + "%";
    if (schrift) knoten.style.transform = "translateX(-" + stelle + "%)";
    bild.append(knoten);
    return knoten;
  };
  bild.append(el("div", undefined, "achse"));
  let davor = -100, tief = false;
  for (const m of [...marken].sort((a, b) => a.wert - b.wert)) {
    const stelle = ort(m.wert);
    tief = !tief && stelle - davor < 40;
    davor = stelle;
    setze(el("div", undefined, "marke-wert" + (tief ? " tief" : "")), stelle);
    setze(el("span", m.name, "name" + (tief ? " tief" : "")), stelle, true);
  }
  if (bild.querySelector(".tief")) bild.classList.add("zweizeilig");
  const von = ort(low), bis = ort(high);
  const balken = setze(el("div", undefined, low === high ? "spanne punkt" : "spanne"), Math.min(von, 99));
  balken.style.width = Math.min(bis, 100) - von + "%";
  setze(el("span", text + (low > ende ? " →" : ""), "wert"), (von + bis) / 2, true);
  return bild;
}

function quelle(q) {
  const punkt = el("li");
  punkt.append("„" + q.zitat + "“ – ");
  const verweis = el("a", q.stelle.replace(/(§|Abs\.|Z|Nr\.) (?=\d)/g, "$1\u00a0"));
  verweis.href = q.url;
  punkt.append(verweis);
  return punkt;
}

if (typeof module !== "undefined") module.exports = { bewerte, spanne, kalendertag };

if (typeof document !== "undefined") (function () {
  const daten = JSON.parse(document.getElementById("rechner-daten").textContent);
  const form = document.getElementById("rechner-form");
  const ausgabe = document.getElementById("rechner-ergebnis");
  const feld = (name) => form.elements[name];
  const euro = (n) => String(n).replace(/\B(?=(\d{3})+$)/g, " ") + " Euro";
  const NAMEN = { ober: "Oberschwellenbereich", unter: "Unterschwellenbereich", open: "Offen", invalid: "nicht auswertbar" };

  /** Bedingungen, unter denen eine von mehreren in Betracht kommenden Ziffern gilt. */
  function wann(ziffer, fall) {
    if (ziffer === 2) return "wenn die Dienstleistung unter Anhang XVI fällt";
    const teile = [];
    if (fall.kind === "services" && fall.annexXVI !== "no") teile.push("die Dienstleistung nicht unter Anhang XVI fällt");
    if (fall.annexIII !== "yes" && fall.annexIII !== "no") teile.push("der Auftraggeber " + (ziffer === 1 ? "" : "nicht ") + "in Anhang III genannt ist");
    return "wenn " + teile.join(" und ");
  }

  function vergleich(c, fall) {
    const wert = fall.low === fall.high ? euro(fall.low) : euro(fall.low) + " bis " + euro(fall.high);
    if (c.status === "ober") return wert + (fall.low === c.amount && fall.low === fall.high ? " erreicht " : fall.low === fall.high ? " übersteigt " : " erreicht jedenfalls ") + euro(c.amount);
    if (c.status === "unter") return wert + " erreicht " + euro(c.amount) + " nicht";
    return euro(c.amount) + " liegt innerhalb von " + wert;
  }

  function zeige() {
    const kind = feld("kind").value;
    document.getElementById("feld-xvi").hidden = kind !== "services";
    const xvi = kind === "services" ? feld("annexXVI").value : "no";
    const ohneIII = kind === "works" || (kind === "services" && xvi === "yes");
    document.getElementById("feld-iii").hidden = ohneIII;
    const { low, high, fehler: wertfehler } = spanne(feld("low").value, feld("high").value);
    ausgabe.replaceChildren();
    const fehler = wertfehler ? wertfehler
      : !kalendertag(feld("on").value) ? "Bitte einen Stichtag angeben."
      : feld("on").value < daten.periods[0].from ? "Das BVergG 2018 gilt erst ab " + tag(daten.periods[0].from) + "." : null;
    if (fehler) {
      ausgabe.append(el("p", fehler, "rechner-fehler"));
      return;
    }
    const fall = { kind, annexXVI: xvi, annexIII: kind === "works" ? "no" : feld("annexIII").value, on: feld("on").value, low, high };
    const ergebnis = bewerte(daten, fall);
    const kopf = el("p", undefined, "rechner-kopf");
    kopf.append(el("span", NAMEN[ergebnis.status], "badge " + ergebnis.status));
    ausgabe.append(kopf, skala(ergebnis.candidates.map((c) => ({ wert: c.amount, name: "Z " + c.ziffer + ": " + euro(c.amount) })),
      low, high, low === high ? euro(low) : euro(low).replace(/\s*Euro$/, "") + " bis " + euro(high)));
    const viele = ergebnis.candidates.length > 1;
    if (ergebnis.status === "open") {
      ausgabe.append(el("p", "Mit diesen Angaben steht der Bereich nicht fest. Es kommt darauf an:"));
    } else if (viele) {
      ausgabe.append(el("p", "Das Ergebnis steht fest, obwohl nicht alles geklärt ist: Jeder in Betracht kommende Schwellenwert führt dazu."));
    }
    const liste = el("ul");
    for (const c of ergebnis.candidates) {
      const punkt = el("li");
      punkt.append(el("b", "§ 12 Abs. 1 Z " + c.ziffer), ": " + vergleich(c, fall));
      if (viele) punkt.append(" – " + (c.status === "open" ? "offen, " : NAMEN[c.status] + ", ") + wann(c.ziffer, fall));
      punkt.append(".");
      liste.append(punkt);
    }
    ausgabe.append(liste);
    const hinweise = [];
    if (fall.on > daten.fassungVom) hinweise.push("Der Stichtag liegt nach unserem Rechtsstand vom " + tag(daten.fassungVom)
      + ". Spätere Änderungen kennt der Rechner nicht" + (fall.on >= "2028-01-01" ? "; die Beträge wurden bisher alle zwei Jahre neu festgesetzt." : "."));
    if (kind === "supplies" && fall.annexIII !== "no") hinweise.push("Für Lieferaufträge im Bereich des Bundesministeriums für Landesverteidigung gilt Z 1 nur eingeschränkt (Anhang IV). Das prüft der Rechner nicht.");
    for (const h of hinweise) ausgabe.append(el("p", h, "reason"));
    const belege = el("details");
    belege.append(el("summary", "Wortlaut und Fundstellen im RIS"));
    const quellen = el("ul");
    for (const id of new Set(ergebnis.candidates.flatMap((c) => c.sources).concat(daten.regel))) quellen.append(quelle(daten.quellen[id]));
    belege.append(quellen);
    if (ergebnis.from > daten.periods[0].from && ergebnis.candidates.some((c) => c.ziffer !== 2)) {
      belege.append(el("p", "Die Beträge im Gesetzestext sind durch Kundmachung neu festgesetzt. Für den Stichtag zählt der Betrag der Kundmachung.", "reason"));
    }
    ausgabe.append(belege);
  }

  feld("on").value = heute();
  form.addEventListener("input", zeige);
  form.addEventListener("submit", (ereignis) => ereignis.preventDefault());
  form.hidden = false;
  zeige();
})();
