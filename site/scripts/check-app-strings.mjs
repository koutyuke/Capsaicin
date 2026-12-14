import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

import { strings } from "../src/i18n/strings.ts";

const catalog = (name) => JSON.parse(readFileSync(`../Sources/Capsaicin/${name}/${name}.xcstrings`, "utf8")).strings;
const menuBar = catalog("MenuBar");
const hud = catalog("HUD");

const sources = {
  "menu.headerActive": menuBar["menu.header.active"],
  "menu.headerIdle": menuBar["menu.header.idle"],
  "menu.start": menuBar["menu.start"],
  "menu.startSubtitle": menuBar["menu.start.subtitle.none"],
  "menu.stop": menuBar["menu.stop"],
  off: hud["hud.state.off"],
  on: hud["hud.state.on"],
};

for (const locale of ["en", "ja"]) {
  const mac = strings(locale).mac;
  for (const [path, entry] of Object.entries(sources)) {
    const actual = path.split(".").reduce((value, key) => value[key], mac);
    assert.equal(actual, entry?.localizations?.[locale]?.stringUnit?.value, `mac.${path} (${locale})`);
  }
}
