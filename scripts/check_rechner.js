/* Rechner der Website gegen Lean prüfen: node scripts/check_rechner.js <Ausgabe von legal-demo --rechner> */
"use strict";
const { readFileSync } = require("node:fs");
const { bewerte, spanne } = require("./rechner.js");

const { data, probes } = JSON.parse(readFileSync(process.argv[2], "utf8"));
const falsch = probes.filter((p) => bewerte(data, p).status !== p.expected);
for (const p of falsch.slice(0, 5)) console.error(JSON.stringify(p), "Rechner:", bewerte(data, p).status);
const zaehlung = {};
for (const p of probes) zaehlung[p.expected] = (zaehlung[p.expected] || 0) + 1;
const eingaben = [["150 000", 150000], ["150.000,50", 150000], ["139999,99", 139999], ["150000 €", 150000], ["1.500", 1500],
  ["150.00", null], ["1,5 Mio", null], ["-5", null], ["", null], ["150,000", null]];
const gelesen = (von, bis) => { const s = spanne(von, bis); return s.fehler ? null : `${s.low}–${s.high}`; };
// Zu jedem Betrag die Spanne ohne Obergrenze; dazu Spannen, deren Grenzen im selben Euro liegen.
const spannen = [...eingaben.map(([text, wert]) => [text, "", wert === null ? null : `${wert}–${wert}`]),
  ["139 999,99", "139 999,50", null], ["139 999,50", "139 999,99", "139999–139999"], ["139 999,5", "139 999,50", "139999–139999"],
  ["200 000", "100 000", null], ["100 000", "200 000,-", "100000–200000"], ["100 000", "viel", null]];
const eingabefehler = spannen.filter(([von, bis, wert]) => gelesen(von, bis) !== wert);
for (const [von, bis, wert] of eingabefehler) console.error(`Wert „${von}“ bis „${bis}“: ${gelesen(von, bis)} statt ${wert}`);
if (bewerte(data, { ...probes.find((p) => p.expected === "unter"), low: -1 }).status !== "invalid") eingabefehler.push("negativ");
if (falsch.length || eingabefehler.length || Object.keys(zaehlung).length !== 4) {
  console.error(`Rechner: ${falsch.length} von ${probes.length} Prüffällen weichen von Lean ab.`);
  process.exit(1);
}
console.log(`Rechner: ${probes.length} Prüffälle wie Lean entschieden (${Object.entries(zaehlung).map(([k, n]) => `${k} ${n}`).join(", ")}).`);
