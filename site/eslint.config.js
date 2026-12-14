import js from "@eslint/js";
import astro from "eslint-plugin-astro";
import perfectionist from "eslint-plugin-perfectionist";
import tseslint from "typescript-eslint";

export default [
  { ignores: [".astro/**", "dist/**", "storybook-static/**"] },
  js.configs.recommended,
  ...tseslint.configs.recommended,
  ...astro.configs.recommended,
  ...astro.configs["jsx-a11y-recommended"],
  {
    plugins: { perfectionist },
    rules: {
      "perfectionist/sort-imports": [
        "error",
        {
          sortSideEffects: true,
          newlinesBetween: 0,
          groups: [
            ["side-effect-style", "side-effect", "style"],
            { newlinesBetween: 1 },
            "value-builtin",
            "type-builtin",
            { newlinesBetween: 1 },
            "value-external",
            "type-external",
            { newlinesBetween: 1 },
            ["value-internal", "value-parent", "value-sibling", "value-index"],
            ["type-internal", "type-parent", "type-sibling", "type-index"],
            "unknown",
          ],
        },
      ],
    },
  },
];
