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
