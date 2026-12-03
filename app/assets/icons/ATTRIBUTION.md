# Icons

The icons in this folder are **original work of this project**, drawn by hand for the app, and are
distributed under the same licence as the rest of the repository. They do not come from any
third-party collection, so they require no additional attribution.

Common format:

- SVG with `viewBox="0 0 24 24"`, stroke only (`fill="none"`), `stroke="currentColor"`,
  `stroke-width="2"`, rounded caps and joins.
- "Stone carving" style: straight segments and sharp corners, legible at 20 px.
- The file name matches the `AppIcons` member (`lib/core/theme/icons.dart`); the app tints them with
  `ColorFilter.mode(color, BlendMode.srcIn)`.

To add an icon: draw it with the same rules, save it here as `<name>.svg` and add the matching member
to `AppIcons` with a Material fallback icon.
