// Copies the ABIs of the published contracts from forge's out/ into abis/<Contract>.json.
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";

const contracts = ["AlmaAnchorRegistry", "AtlasRegistry"];
mkdirSync("abis", { recursive: true });
for (const name of contracts) {
  const { abi } = JSON.parse(readFileSync(`out/${name}.sol/${name}.json`, "utf8"));
  writeFileSync(`abis/${name}.json`, `${JSON.stringify(abi, null, 2)}\n`);
  console.log(`abis/${name}.json`);
}
