/* Befristungsrechner gegen Lean prüfen: node scripts/check_mietrechner.js <Ausgabe von legal-demo --mietrechner> */
"use strict";
const { readFileSync } = require("node:fs");
const { bewerteMiete, ganzzahl } = require("./mietrechner.js");

const { data, probes } = JSON.parse(readFileSync(process.argv[2], "utf8"));
const zaehlung = {};
let falsch = 0;
for (const p of probes) {
  zaehlung[p.expected] = (zaehlung[p.expected] || 0) + 1;
  const { status, offen } = bewerteMiete(data, p);
  if (status === p.expected && offen.join("; ") === (p.reason || "")) continue;
  if (falsch++ < 5) console.error(JSON.stringify(p), "Rechner:", status, offen);
}
const eingaben = [["5", 5], [" 36 ", 36], ["", 0], ["0", 0], ["2,5", null], ["-1", null], ["drei", null], ["1e2", null]];
const eingabefehler = eingaben.filter(([text, wert]) => ganzzahl(text) !== wert);
for (const [text, wert] of eingabefehler) console.error(`Zahl „${text}“: ${ganzzahl(text)} statt ${wert}`);
if (falsch || eingabefehler.length || Object.keys(zaehlung).length !== 4) {
  console.error(`Befristungsrechner: ${falsch} von ${probes.length} Prüffällen weichen von Lean ab.`);
  process.exit(1);
}
console.log(`Befristungsrechner: ${probes.length} Prüffälle wie Lean entschieden (${Object.entries(zaehlung).map(([k, n]) => `${k} ${n}`).join(", ")}).`);
