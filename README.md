# CRICKET 26 MOBILE

An original Android-first 3D cricket game built with Godot 4. It is not affiliated with any existing cricket game, league, team, or player.

## Project target
- Android-first, touch-controlled 3D cricket.
- Godot 4.3 with the GL Compatibility renderer for mobile devices.
- Optimized procedural player and stadium assets, with original fictional identities.
- Detailed original cricket helmets with multi-bar face grills, kit seams, collar details, pad straps, shoe soles, jersey numbers, and team-color kits.
- A 640-person low-poly stadium crowd rendered through a single colorized MultiMesh batch to reduce draw-call overhead on mobile.
- Target device profile: OnePlus Nord 5; device performance still requires on-device verification.

## Implemented foundation
- 3D practice match scene with a procedural pitch, stadium, wickets, ball, batter, bowler, seven fielders, and a dedicated wicketkeeper.
- Batting profiles for front-foot drive, back-foot shot, defensive block, and lofted hit, with timing grades and directional placement.
- FAST, INSWING, OUTSWING, and SPIN bowling profiles with a bowler run-up and delivery animation.
- Physics-based ball movement, bat impulse, swing/spin, boundary classification, stump/bail impacts, bowled dismissals, catches, ground pickups, and fielder throws.
- Batter running between creases, dive attempts, fielder acceleration, ground-scoop animation, diving reach/landing, and a delayed throw release synchronized with the throwing pose.
- Two-innings match flow: first-innings total becomes the second-innings target; teams and kits swap for the chase; chase success, tied matches, and target-not-reached outcomes are reported.
- Batting and bowling scorecards track runs, balls faced, actual boundary hits (not running fours), dismissals, bowler figures, extras by type, dot balls, and completed-over summaries. Scorecard input rejects inconsistent extra/legality combinations. A match scorecard dialog preserves the first innings while the chase is played.
- Selectable 2, 5, 10, and 20-over formats.
- Selectable fictional national/franchise teams and persistent custom XI creation with 11 unique player names and kit colors.
- Four original fictional national/franchise teams with 11-player rosters, jersey numbers, and batting/bowling/fielding ratings.
- Team selection before the first delivery and a custom XI creator with 11 unique player names and selectable kit colors. Custom XIs are saved locally in the app's `user://custom_teams.cfg` file.
- Player batting and bowling ratings influence delivery speed and shot power; fielding ratings influence chase speed.
- Android-friendly match controls arranged in a compact grid.
- Two active batting models: striker and non-striker move together between creases, exchange striker roles after odd completed runs, and retain the correct pair across wickets and over changes.
- Match deliveries are recorded against the batter and bowler who took part, and the SCORECARD screen presents both innings with batting, bowling, extras, and dot-ball summaries.
- Striker-crease state is tracked separately from odd-run role changes; the end-of-over strike change is handled by the batting-pair controller.

## Important status
This is an evolving playable prototype, not yet a finished commercial-quality cricket game. The current match simulation still needs broader cricket-law coverage, full scorecards and innings presentation, batting order and bowling changes, richer fielding and run-out adjudication, additional player models/animations, audio, replay, tournaments, career progression, accessibility, and device optimization.

Godot runtime verification and on-device testing have not yet been completed for the latest changes. Do not treat the presence of a CI workflow as proof that the current build has passed.

## Open in Godot
Import this folder as a Godot 4.3 project and run `project.godot`.

## Automated checks
GitHub Actions imports the project, runs headless GDScript tests for match state, player/ball behavior, batting and bowling systems, fielding, wickets, running, stadium setup, and team rosters, then launches a short headless scene smoke test.

## Asset and identity policy
Only original or properly licensed assets may be added. Do not add protected player likenesses, team/league logos, broadcast material, or commercial game assets without permission.

## Repository
https://github.com/pateltrader2775-jpg/Cricket-26-Mobile