---
name: build-house
description: Build or improve a house in the CSS Nyhavn from its reference photo. Use when asked to add, start, finish or add details to a house (house 7, "the next house", a chimney, a sign, windows), or to match something on a house to the photo.
---

# Build a Nyhavn house

Each house is drawn in plain HTML and SCSS, with no images, and measured from its photo in `images/house<N>.png`. Houses 1, 3, 5, 7, 9, 11, 13, 15 and 17 are finished: read `scss/_house1.scss`, `scss/_house3.scss`, `scss/_house5.scss`, `scss/_house7.scss`, `scss/_house9.scss`, `scss/_house11.scss`, `scss/_house13.scss`, `scss/_house15.scss`, `scss/_house17.scss` and their markup in `index.html` first, and match their style.

## How things fit together

- **One photo pixel is one unit.** Every photo is 1488px high, the same as `#nyhavn`, so a position in the photo is a position in the CSS.
- **Every length is multiplied by `$zoom`** (`12px * $zoom`), including shadows, blurs, gradient stops, `perspective()` and `clip-path` points. The only exceptions are percentages.
- **Everything inside `.house` is `position: absolute`**, and every `::before` and `::after` already has `content: ""`. Inline elements in text, such as a `<span>` in a sign, need `position: static`.
- **Positions are relative to the parent's padding box.** Subtract the parent's `top` and `left`, plus its border. For example, a window at y 881 in the photo, on a wall with `top: 689px`, gets `top: 192px`.
- **`box-sizing` is `content-box`**, so take the borders off `width` and `height`.
- **Walls end at 1418** (`top` + `height`), where the pavement begins. On 17 the dark base below the wall ends there.
- **`$house<N>width` is the photo's width.** That can be wider than the front: 17's photo is 1076 wide, but its wall is 782, because the photo includes the side street.

## Steps

1. **Check the starting point.** Run `git status`, and leave the user's own changes and staged files alone. Run `npm ci` if `node_modules` is missing.
2. **Look at the photo**, first whole, then zoomed in on the roof, each row of windows, the sign and the ground floor. Note the x, y, width and height of each part.

       .claude/skills/build-house/scripts/photo.sh crop images/house7.png 20 670 400 300 3 /tmp/rows.png
       .claude/skills/build-house/scripts/photo.sh colour images/house7.png 140 820

   Sample the colours, don't judge them by eye: the photos look more vivid than their pixel values.

3. **Add the house to the page.** Houses go in number order, so a new one goes before its higher-numbered neighbour in `index.html`.
   - Replace the photo `background-image` in `scss/_house<N>.scss`. The file is already imported in `style.scss`.
   - In `scss/_nyhavn.scss`, add `$house<N>width` to both the `#nyhavn` width and `$pageMinWidth`.
   - In `scss/_canal.scss`, add its wall colour and width to the reflection (`.canal::before`).
4. **Build from the big shapes to the small ones:** roof, gutter, wall, windows, door and ground floor, sign, then details.
5. **Build the CSS** (it is committed, uncompressed, together with its source map):

       npx sass scss:css --quiet

   Don't use `npm run build` for this: it makes the finished site in `dist` and leaves `css` as it was.

6. **Look at the result** and compare it with the photo, both the whole page and a close-up. Fix what looks wrong, then look again.

       .claude/skills/build-house/scripts/screenshot.sh /tmp/page.png
       .claude/skills/build-house/scripts/screenshot.sh /tmp/close.png 1500 1200 2
       .claude/skills/build-house/scripts/screenshot.sh /tmp/overlay.png 1500 1200 2 50

   The last one has the CSS at 50% over the photos, to check that everything lines up. In the browser, `?debug` gives a slider for it.

   `$zoom` is normally `0.5`. Set it to `1` in `scss/style.scss` to see small details, then set it back and rebuild.

## How each part is drawn

- **Colours:** variables at the top of the file, such as `$house15green`, with `darken()` and `lighten()` for shading.
- **Roof tiles:** a vertical line gradient and a radial gradient in an 18 by 15 tile. Copy them from 15 and change the colour. Use even numbers for the roof's height, to avoid a gap at zoom 0.5.
- **Roof windows:** a bordered box, with a wide flat triangle made of borders in `::before` for the gable.
- **Gutter and cornice:** the gutter is its own element, and the pale strip under it is the wall's `::before`.
- **Windows:** one `.window` each, with the border as the frame, the background colour as the glass, and two hard-stop gradients as the bars. Place columns with `:nth-child(5n + 1)` and so on, and rows with `:nth-child(-n + 5)`. Put the windows first in the wall so the counting works, and add other elements after them.
- **Open windows:** a dark opening in `::before`, plus a child element turned with `perspective() rotateY()` around its hinge.
- **Signs:** real text in Times New Roman, or whatever fits the lettering. Compare the letter heights: in HEERING the H and G are bigger than the rest.
- **Bricks:** a repeating gradient for the courses and two offset `conic-gradient` layers for the joints. Full-height joint lines make a grid instead of staggered bricks.
- **Gables:** the outline of the wall is a `clip-path` on its `::after`, with a slightly bigger, darker copy in `::before` as the edge. See the `gable` mixin in 9.
- **Odd outlines** (chimneys, flags, lampshades): `clip-path: polygon()`, or `mask-image` for wavy edges.

## What to include

- Include what belongs to the building: signs, lamps, menu boards, drainpipes, aerials, flags.
- Let bushes overlap the houses on both sides, as `.bush` on 13 does. Cutting one off at the edge of its house leaves a hard line.
- Draw every house straight on, as if seen from directly in front. The photos show some sides, chimneys, blinds and window frames at an angle: make those straight and even.
- Keep each house to its own plot. Leave out the sides and roofs of the houses next door and behind, even where the photo shows them.
- Keep walls and roofs clean: no blotches, stains or worn paint.
- Leave out people, boats and parked things. Parasols, tables and chairs are in `scss/_terrace.scss`, about as many as in the photos, but placed so they don't hide signs or lamps. No food or drinks on the tables, only a pot of flowers on some of them.
- A string of flags needs something to hold it at both ends: use the `flagpole()` mixin where the photo doesn't show the other end.
- Keep the glass in each row of windows the same colour, even where the photo has curtains or reflections. Use the shared colours in `scss/_house.scss`: `$glassHigh`, `$glassMiddle`, `$glassLow` and `$glassStreet`, from the top of the house to the pavement. An open window is the exception.
- For a roller blind, put `$blind` last in the window's `background-image`, and set `--blind` to how far down it is. Let it end in the middle of a pane, never on a bar or all the way down, even if the photo does.
- Where something is hidden, estimate it from what is visible, and tell the user which parts are guesses. Don't make up lettering you can't read.
- Add the small characterful details. They are what make a house look like the real one.

## Finishing

Run `npm run format`, then build the CSS once more, so the source map matches. Pull requests check the formatting.

Say what was added, what was guessed and what was left out. Don't commit: suggest a commit message in a fenced code block, in the style of the git log (`feat: Add ...`).
