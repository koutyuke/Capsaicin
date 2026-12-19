import assert from "node:assert/strict";
import { readdirSync, readFileSync } from "node:fs";

import { strings } from "../src/shared/i18n/strings.ts";

const catalog = (path) => JSON.parse(readFileSync(`../Sources/Capsaicin/${path}.xcstrings`, "utf8")).strings;
const menuBar = catalog("MenuBar/MenuBar");
const hud = catalog("HUD/HUD");
const settingsControls = catalog("Settings/SettingsControls");
const settingsSleep = catalog("Settings/SettingsSleep");

const sources = {
  "controls.cli": settingsControls["cli.group.title"],
  "controls.hotkey.title": settingsControls["hotkey.group.title"],
  "displayClosed.choices.keepOn.label": settingsSleep["lidClose.keepOn"],
  "displayClosed.choices.turnOff.label": settingsSleep["lidClose.turnOff"],
  "displayClosed.choices.zeroBrightness.label": settingsSleep["lidClose.zeroBrightness"],
  "displayClosed.setting": settingsSleep["lidClose.label"],
  "mac.menu.headerActive": menuBar["menu.header.active"],
  "mac.menu.headerIdle": menuBar["menu.header.idle"],
  "mac.menu.start": menuBar["menu.start"],
  "mac.menu.startSubtitle": menuBar["menu.start.subtitle.none"],
  "mac.menu.stop": menuBar["menu.stop"],
  "mac.off": hud["hud.state.off"],
  "mac.on": hud["hud.state.on"],
  "shutoff.choices.manual": menuBar["menu.noTimeLimit"],
};

for (const locale of ["en", "ja"]) {
  const site = strings(locale);
  for (const [path, entry] of Object.entries(sources)) {
    const actual = path.split(".").reduce((value, key) => value[key], site);
    assert.equal(actual, entry?.localizations?.[locale]?.stringUnit?.value, `${path} (${locale})`);
  }
}

// FAQ の回答が引用する項目名（“…” と「…」）は、どれかの String Catalog に同じ値がなければならない。
const catalogs = readdirSync("../Sources/Capsaicin", { recursive: true })
  .filter((path) => path.endsWith(".xcstrings"))
  .map((path) => catalog(path.replace(/\.xcstrings$/, "")));

for (const locale of ["en", "ja"]) {
  const names = new Set(
    catalogs.flatMap((entries) =>
      Object.values(entries).map((entry) => entry.localizations?.[locale]?.stringUnit?.value),
    ),
  );
  for (const { answer } of strings(locale).faq.items) {
    for (const [, name] of answer.matchAll(/[“「]([^”」]+)[”」]/g)) {
      assert.ok(names.has(name), `faq: “${name}” (${locale}) is not in the app's String Catalogs`);
    }
  }
}
