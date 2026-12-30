# PHANTOM WORLD — ULTIMATE EDITION

**Tagline:** ENTER THE UNKNOWN. RULE THE GAME.

A static, GitHub Pages-ready arcade website using the existing PHANTOM WORLD codebase.

## Included

- `index.html` — complete website structure and four game entry points
- `style.css` — responsive black/gold visual system with purple-ready accents and intro animation
- `script.js` — guest profile, local progress, XP/levels, coins, streak, daily mission, achievements, procedural background music, sound effects and game logic
- Four playable games: Tic Tac Toe (2-player and Easy/Medium/Hard/Phantom computer), Phantom Snake, Memory Vault and Reaction Rush
- `supabase/schema.sql` — optional starter database schema for profiles, match history, friendships, multiplayer invites and a leaderboard view
- Instagram footer link to `@xabhi.xvn`
- `.nojekyll` — GitHub Pages helper

## Run locally

Open `index.html` in a modern browser, or use a local static server. No build step is required.

Guest progress is stored in the browser's `localStorage`. It stays on that browser/device and is not a cloud account.

## Publish on GitHub Pages

1. Create a new GitHub repository, for example `phantom-world`.
2. Extract this ZIP.
3. Upload **the contents** of this folder to the repository root (not the containing folder itself).
4. Commit with: `Launch PHANTOM WORLD Ultimate Edition`
5. In **Settings → Pages**, select **Deploy from a branch**, choose `main` and `/ (root)`, then Save.
6. Wait for GitHub Pages to publish, then open the URL shown in Settings → Pages.

## Optional Supabase backend setup

The SQL file is a database foundation only. The current static frontend does not yet call Supabase, so online accounts, cross-device guest sync, real global leaderboard, friends and multiplayer are **not live merely by uploading this ZIP**.

To prepare the backend:

1. Create a Supabase project.
2. In Supabase **SQL Editor**, run `supabase/schema.sql`.
3. If you want guest identity across devices, enable Supabase Anonymous Sign-Ins in Authentication settings.
4. Before connecting a frontend, implement Supabase client authentication and server-side validation (Edge Functions or secure RPC) for match results/rewards. Never put a `service_role` key in website files. Only a publishable/anon key may be used in a browser, with RLS enabled.
5. Do not treat browser-submitted XP, coins or match results as trusted competitive data; players can modify client-side JavaScript.

The current ZIP is playable as a local guest arcade. Online services require this additional backend integration and testing.

## Audio note

Background music and effects are generated with the browser Web Audio API. Browsers require a user gesture before audio can start. Use the Sound button to enable audio. Music pauses while the tab is hidden.

## Testing performed

- JavaScript syntax check with Node.js
- ZIP integrity check
- HTML structure checked for expected page/game elements

A full interactive test in every browser/device has not been performed. Please test the published site on mobile and desktop before announcing it as production-ready.


## Multi-page navigation and Ludo update
- The navigation now has separate page routes: `?page=home`, `?page=games`, `?page=profile`, `?page=leaderboard`, `?page=friends`, `?page=store`, and `?page=settings`.
- Added Phantom Ludo as a fifth playable game. It supports 2–4 local pass-and-play players, dice rolls, six-to-enter, captures, safe squares, extra turns on six, and a finish condition.
- The home soundtrack is an original generated synth melody with a longer melodic phrase, soft chord layers, and a steadier pulse. It is not a commercial song or copied track.
- Browsers may block audible autoplay until the first tap/click. The sound button remains available in the top navigation.
- Leaderboard, friends, and store pages are UI foundations; global rankings, online friends/multiplayer, and purchases are not live without backend services.
