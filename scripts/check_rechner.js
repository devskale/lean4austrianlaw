/* Rechner der Website gegen Lean prüfen: node scripts/check_rechner.js <Ausgabe von legal-demo --rechner> */
"use strict";
const { readFileSync } = require("node:fs");
const { bewerte, betrag } = require("./rechner.js");

const { data, probes } = JSON.parse(readFileSync(process.argv[2], "utf8"));
const falsch = probes.filter((p) => bewerte(data, p).status !== p.expected);
for (const p of falsch.slice(0, 5)) console.error(JSON.stringify(p), "Rechner:", bewerte(data, p).status);
const zaehlung = {};
for (const p of probes) zaehlung[p.expected] = (zaehlung[p.expected] || 0) + 1;
const eingaben = [["150 000", 150000], ["150.000,50", 150000], ["139999,99", 139999], ["150000 €", 150000], ["1.500", 1500],
  ["150.00", null], ["1,5 Mio", null], ["-5", null], ["", null], ["150,000", null]];
const eingabefehler = eingaben.filter(([text, wert]) => betrag(text) !== wert);
for (const [text, wert] of eingabefehler) console.error(`Betrag „${text}“: ${betrag(text)} statt ${wert}`);
if (falsch.length || eingabefehler.length || Object.keys(zaehlung).length !== 4) {
  console.error(`Rechner: ${falsch.length} von ${probes.length} Prüffällen weichen von Lean ab.`);
  process.exit(1);
}
console.log(`Rechner: ${probes.length} Prüffälle wie Lean entschieden (${Object.entries(zaehlung).map(([k, n]) => `${k} ${n}`).join(", ")}).`);
