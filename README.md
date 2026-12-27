# CRICKET 26 MOBILE

An original Android-first 3D cricket game built with Godot 4. Not affiliated with any existing cricket game, league, team, or player.

## Target
- Android first; performance profile aimed at OnePlus Nord 5.
- Godot 4, GDScript, scalable 3D rendering.
- Original fictional players, teams, kits, stadiums, audio, and branding.
- Touch-first batting, bowling, running, and fielding.

## Status
Playable practice foundation: procedural batter/bowler and seven fielders, a lightweight generated stadium, physics-based wicket pieces and ball, selectable directional batting profiles (front-foot drive, back-foot cut, defensive block, lofted hit), bat-segment contact checking with perfect/good/rushed timing grades, power feedback, directional placement-zone feedback, and mass-scaled ball impulse with sidespin, physical stump/bail contact detection that records bowled dismissals, two camera views, innings-state logic, a timed running-between-wickets prototype, and headless CI checks for match logic, shot timing/placement, bowling variations, and wicket impacts. This remains an early prototype, not a complete or device-verified game.

## Roadmap
1. Match rules, innings, overs, wickets, scoring.
2. Improve player anatomy/rig and animation quality; refine bat-ball contact and wicket outcomes.
3. Functional fielding AI, catches, ground fielding, running between wickets, and bowling variations.
4. Player customization, fictional teams, tournaments, career.
5. Stadiums, crowds, audio, replay, UI.
6. Android profiling, device QA, release packaging.

## Open in Godot
Import this folder as a Godot 4 project and run `project.godot`.

## Automated checks
GitHub Actions validates the project and runs headless match-logic tests. Android export will be added after export templates and signing configuration are prepared.

Only original or properly licensed assets may be added. Do not add protected player likenesses, team/league logos, broadcast material, or commercial game assets without permission.


## Latest fielding work
Fielder movement now predicts a short lead from ball velocity, slows near the pickup point, stays inside fielding bounds, and supports a configurable pickup radius. This is still prototype AI; catches, throws, and boundary-stop logic remain future work.


## Fielding, catches, and boundary outcomes
Fielders distinguish a reachable airborne catch from a low ground pickup, using configurable catch height and reach thresholds. A successful catch stops the ball and records a caught dismissal. Boundary classification now tracks whether the ball bounced before crossing: an airborne first crossing is six, while a ball that has bounced is four even if it rises again. Ball motion is stopped after boundary scoring. These checks are covered by headless test cases; full fielding animations, rope-contact precision, and edge-case cricket laws remain in development.


## Direct-hit fielding prototype
After collecting the ball during an active run, the selected fielder now attempts a direct throw toward the striker's wicket. The ball uses physics to travel toward the stumps; a wicket impact during the live run records a run-out. The fielder has a dedicated throwing pose. The existing timed runner and dive remain simplified, and throw accuracy, relay throws, keeper involvement, and full crease adjudication still need refinement.
