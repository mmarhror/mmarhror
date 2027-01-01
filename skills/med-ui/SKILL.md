---
name: med-ui
description: The user's own approved motion and layout rules for a premium app feel (iOS, Spotify). Use whenever you design, build, change, polish or review any UI - pages, components, forms, menus, modals, checkout, dashboards, CSS, animation, transitions, loading, success or error states.
---

# Med UI

The user tested every motion here by hand and approved it. Copy these instead of inventing new ones.

Order of authority: the user's message, then the project's DESIGN.md and existing tokens, then this skill, then any other design skill.

## Feel

- Smooth, quick, no visible bounce. Movement uses one spring: `--spring` at 518ms (it looks finished after about 350ms).
- `--pop` overshoots by 1.5%. Use it only for small things that change state: icons, digits, checkboxes, hearts.
- Press feedback starts on touch down: scale to 0.96 in 80ms.
- Things leave faster than they arrive: 140ms, ease-in.
- A new tap during an animation continues from the current position. CSS transitions do this already; keyframes do not.
- Anything draggable follows the finger and decides by distance or speed on release.
- Move with `transform`, `opacity`, `clip-path` and small `filter: blur()` only. Never animate width, height, top or left.
- Celebrate with warm light, never with colorful confetti.

## Approved motion

Code: `reference/motion.html`. Search it for the name to get the markup and script, and for the class to get the CSS. Read those parts, not the whole file. The values to copy first are in its `:root`; the shared helpers are `animate`, `enter`, `leave`, `swapText` and `rollNumber`.

| Name | Class | Use for |
|---|---|---|
| 3D tilt | `.tilt` | One hero product or card. Never items in a list. |
| Number pop-in | `.price` | Prices, totals, counters. Equal digit widths; digits slide when the length changes. |
| Text state swaps | `.state`, `.swap` | A button's own progress: Send, Sending, Sent. Keep the button width fixed. |
| Celebration: warm glow | `.glow` | The one big moment, such as order placed. Once per flow. |
| Gooey plus reveal | `.goo` | A floating add button with 2-4 actions. |
| Icon swap | `.icon-swap` | Play/pause, menu/close, show/hide. |
| Success: loader becomes check | `.success` | Waiting for a payment or a save that takes over a second. |
| Avatar group hover | `.avatars` | Overlapping people or logos. |
| Error state shake | `.shake` | A rejected submit, together with a message that says how to fix it. |
| Input clear with dissolve | `.ghost` | Clearing search or a short text field. |
| Skeleton loader and reveal | `.load` | Content that loads into a known shape. |
| Text reveal | `.reveal` | One headline per page. Never body text. |
| Shimmer text | `.shimmer` | A short status while work is running. |
| Organic shimmer | `.organic` | An image being made or loaded. |
| Dropdown menu morph | `.morph` | Sort, filter and action menus. |
| Toast open/close | `.toast` | Confirming a small action. Drag to dismiss. |
| Like button | `.like` | Favorites. Loud when on, quiet when off. |
| Learn more hover | `.learn` | One secondary link per section. |
| Checkbox check | `.check` | Checkboxes and task lists. The strike-through is for tasks only. |

Most screens need two or three of these, not all of them. Tables and daily admin work get only press feedback, text swaps, number changes and toasts.

Rejected by the user, do not bring back: fanning card stack, multicolor confetti, falling gold foil, solid green disc with a white check.

## Screen rules

1. One main action per screen, and only it stands out.
2. Related things sit closer together than unrelated things. Add a box or a line only when space is not enough.
3. Same look means same behavior.
4. Show only what this step needs; the rest is one tap away.
5. Preselect the common choice, except extras that cost money.
6. Show choices and past picks. Never make people remember them.
7. Multi-step flows show progress and keep what was entered.
8. The most important items go first and last in a list.
9. It works without instructions. Remove anything that does no job.
10. The best polish goes to the key moment and the ending, such as order placed.

## Islands

The user likes screens built from islands: separate rounded panels on a plain background. The edges must line up. Exact gap sizes matter less, so use the project's own spacing.

- Columns side by side start on the same line and end on the same line, whatever the number of islands. With 5 islands in 2 columns, the 3 on the left and the 2 on the right share one top edge and one bottom edge.
- The gap between islands is the same number everywhere, across and down.
- First split the islands so both columns are nearly the same height. If more than about 100px is left over, move an island to the other column.
- Then one island in the shorter column grows to fill the rest. Pick the one that looks right with extra room: a list, a history, a note or a total. Short facts such as name and phone stay compact.
- Text stays at the top of an island that grew. A total or a button sits at its bottom.
- A list that could get very long shows its first rows and a "Show all" button, so it cannot stretch the other column.
- Never fake the line with fixed heights. Loading screens follow the same edges.
- On phones the islands stack in one column at their natural height, most important first.

```css
.islands { display: grid; grid-template-columns: 1fr 1fr; gap: var(--gap); } /* no align-items: start */
.column { display: flex; flex-direction: column; gap: var(--gap); min-width: 0; }
.column > .fill { flex-grow: 1; } /* one per column */
```

When islands are added, removed, moved or resized, each one glides to its new place and size while the others make room. The user approved this motion. Use View Transitions, so the browser moves pictures of the islands and the layout itself never animates:

```css
.island { view-transition-name: var(--name); } /* one stable name per island, such as customer */
::view-transition-group(*) { animation-duration: var(--spring-ms); animation-timing-function: var(--spring); }
/* Content keeps its size and is cut at the edge, so text never stretches. */
::view-transition-old(*), ::view-transition-new(*) { animation-duration: 200ms; height: 100%; object-fit: none; object-position: top left; overflow: clip; }
::view-transition-old(root) { display: none; }
::view-transition-new(root) { animation: none; }
@media (prefers-reduced-motion: reduce) {
  ::view-transition-group(*), ::view-transition-old(*), ::view-transition-new(*) { animation: none; }
}
```

```js
if (document.startViewTransition) document.startViewTransition(update);
else update();
```

In React, the update must reach the page inside that callback: wrap the state change in `flushSync`, or use the framework's own view transition support. In right-to-left pages use `object-position: top right`. Use it for changes the user makes, not for live data that refreshes by itself.

Before finishing, measure the top of the first island and the bottom of the last one in each column. The difference must be 0px, with short and with long content.

## Craft details

Type
- Tighten letter spacing only on large headings: about -0.02em from 28px up. Leave body text at 0, and never space Arabic.
- Headings use a line height of 1.1 to 1.25.
- Keep paragraphs to about 65 characters per line.
- No single word alone on the last line: `text-wrap: balance` on headings, `text-wrap: pretty` on paragraphs.
- Fonts used side by side must look the same size. Compare the height of their small letters, and adjust Arabic against Latin by eye.
- Numbers that change or line up in a column use `font-variant-numeric: tabular-nums`.

Layout
- Center by eye, not only by math: move a play triangle slightly toward its point, and give the icon side of a button about 2px less padding than the text side.
- Touch targets are at least 44px, even when the visible shape is smaller.
- Reserve space for images, errors and loading content, so nothing jumps.
- Bars fixed to a screen edge add `env(safe-area-inset-*)` to their padding.
- Write new colors in OKLCH. Colors that should carry equal weight share the same lightness.

Behavior
- A control looks like what it does: buttons look pressable, fields look fillable, plain text does not look like either.
- More than about 10 options, such as cities, get a searchable list instead of a plain dropdown.
- Small reversible actions show their result at once and undo it with a message if saving fails. Never do this for payments or placing an order.
- Menus, dialogs and tooltips grow from the control that opened them and close back into it.
- When a picture or card opens its own page, it travels there instead of vanishing and reappearing. Use View Transitions.
- Items arriving together start 40ms apart, for the first five only.

## Fitting it into a project

- Keep the project's colors, fonts and radii. The reference page's look is only a neutral stage; take its motion.
- Map the values onto the project's existing motion tokens. Do not add a second set beside them.
- Prefer CSS. In React, drive states with a class or data attribute and call the helpers from an effect or event handler. Add a motion library only for a drag or shared-element change that CSS cannot do, and ask first.
- The digits need `dir="ltr"` inside right-to-left pages. Mirror sideways arrows and the directions of Learn more.
- Arabic letters join, so never split Arabic text into letters. Dissolve and reveal it word by word, with no letter spacing.
- With reduced motion, keep the fades and remove the movement.
- Every hover effect needs a tap and a keyboard equivalent.

## Before finishing

Look at the change in the browser at 390px and at desktop width, and trigger each new animation twice in a row quickly. Say what was not checked.
