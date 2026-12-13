import assert from "node:assert/strict";

import { check, LinkState } from "linkinator";

import config from "../astro.config.mjs";

// hreflang などの絶対 URL も公開前の HTML で検査するため、書き換え先のポートを指定する。
const port = 4322;
const local = `http://127.0.0.1:${port}/`;
const published = new RegExp(`^${RegExp.escape(config.site)}/`);
const { links, passed } = await check({
  path: "**/*.html",
  serverRoot: "dist",
  port,
  urlRewriteExpressions: [{ pattern: published, replacement: local }],
  linksToSkip: async (url) => !url.startsWith(local) && !published.test(url),
  checkFragments: true,
  checkCss: true,
});

assert(
  links.some((link) => link.state === LinkState.OK),
  "No pages checked",
);
const broken = links.filter((link) => link.state === LinkState.BROKEN);
assert(passed, broken.map((link) => `[${link.status}] ${link.url} (from ${link.parent})`).join("\n"));
