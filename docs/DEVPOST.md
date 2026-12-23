# Devpost submission draft: fourwd

A draft to paste into Devpost and edit. Lines in *[brackets]* need filling in or checking before
you submit (links, things not yet verified on a phone).

---

## Project name

fourwd: Daily Circuit

## Elevator pitch (one line)

A top-down racer where you steer the front and rear wheels separately: pivot through hairpins,
crab sideways past walls, and chase today's fastest time on Reddit.

## Category

Game of the Day. Also entering **Best Ported Daily Game**: this is a port of my earlier
browser game.

## About the project

Paste **`docs/DEVPOST-story.md`** into this box as it is: Markdown with LaTeX (`$$ ... $$` blocks).
It covers the Inspiration (the forklift), What it does, How I built it, the Challenges and What
I learned.

### What's next (optional; add it to the end of the story)

*[your words; ideas: a ghost car of your best lap (or of today's leader) to race against,
community-made circuits]*

## What changed since 11 Nov 2026 (the project existed before the hackathon)

Before the hackathon this was a desktop Godot game ported from my browser prototype, with
levels, medals, an Appwrite leaderboard and a hidden multiplayer mode. New for the hackathon:

- **Reddit integration (Devvit Web):** the post splash, the CSP-safe engine loader, the game ↔
  server bridge, the daily post scheduler and menu action, and the server's boards and streaks.
- **A new circuit a day:** a track generator (`tools/daily_tracks.gd`) that made two years of
  daily circuits in seven difficulty tiers, each checked by the track tests and lapped by a bot;
  Today's Circuit screen with a map of the track; TODAY and WEEK boards; and the results card
  with place, streak and countdown.
- **Phones:** portrait layouts for every screen and the twin thumb-pad controls.
- **Tracks:** a new track builder (smooth edges that cannot fold), seven circuits (five
  redesigned and grown by half, two new) with rising difficulty and hairpins, one per weekday,
  and the obstacle levels removed.
- **Rules:** ranked races are one lap and five wall hits end them; casual races are three laps
  with no limit.
- **Look and feel:** a saturated "Cobalt & Sun" look (striped cobalt, cream cards with ink
  outlines and hard shadows, red-and-white kerbs), a mini map, a radial speedometer, key-cap control hints,
  step-through How to Play cards, a mute button on every screen, shaded menus, and more grip so the
  car stops drifting into walls.

## Built with

One tag each (21 of the 25 allowed):

Godot, GDScript, Devvit, Reddit, Reddit API, TypeScript, JavaScript, HTML5, CSS3, Node.js,
Hono, Redis, esbuild, WebAssembly, Emscripten, WebGL, Web Audio API, Vibration API, SVG,
Python, Matplotlib

Left out on purpose: Appwrite (its IDs are blank, so it is not running) and ENet (the hidden
multiplayer).

## Links

- App: https://developers.reddit.com/apps/fourwd
- Demo post: *[link to the post in your public test subreddit]*
- Code: https://github.com/sainishant-b/fourwd
- Video: *[YouTube link, under 1 minute]*

## Before submitting, check

- *[Played on a phone in the Reddit app: the engine loads and the pads work.]*
- *[Logged-out play works.]*
- *[The subreddit is public with fewer than 200 members, or devvit-dev-bot is installed.]*
- *[Not published with `devvit publish`.]*
