# design (any UI)

- Tokens: colour, type, spacing, radius as variables; no hard-coded hex in components. 4/8 spacing, 4–6 type sizes, one accent. Light + dark, explicit page background.
- Reuse project components/tokens first.
- RTL: `dir="rtl"`, logical properties only, mirror directional icons (not logos/media controls), no letter-spacing on Arabic, line-height 1.6–1.8, check bidi of numbers and Latin words.
- Accessibility (never cut): contrast 4.5:1 text, 3:1 large/UI; 44×44 targets; keyboard + visible focus; real labels; alt text; semantic HTML before ARIA; `prefers-reduced-motion`.
- States: empty, loading, error, disabled, success, long content, overflow. Errors say what happened and what to do.
- Mobile first: 360 px, 16 px gutter, no horizontal scroll; translations ~30% longer.
- Motion: purpose only, 150–300 ms, `transform`/`opacity`.
- Buttons say what they do; no placeholder text shipped.
- Before handoff: render and look (both themes, desktop + mobile, RTL if relevant). Didn't look → say so.
