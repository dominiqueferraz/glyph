# Project instructions

- Respond in English unless the user asks for another language. Use English for documentation, source text, and default player-facing text.

## Gameplay and interface

- Every attached object must show a physical connection to its actual support in every form, including experiments and previews. Trace each connection through intact faces to a structural wall or the room boundary. Show a visible fixing at the joint, remove it on release, and leave loose objects free. Draw fixed rock as a continuous etched cave surface extending into the frame, without individual block faces. Keep loose granite distinct. Ice bonds directly to rock. Show that contact through the fitted frozen edge without hardware. Check supports and heat exposure in the starting state and during play. A hidden grid boundary alone does not explain a suspended wall. Give rock banks visible footings or show how the structure carries their weight. Reject unsupported overhangs and unintended direct lava contact with ice or water.
- Do not use middle dots in app text, including accessibility labels.
- For every feature, add only the bare minimum of player-facing text needed to use it unless the user explicitly requests more. Keep tutorial text out of star goals and results.
- Teach interactions through the game itself. Use visual cues for gestures, give immediate feedback, and keep labels and instructions brief. Give interactive elements accessible names.
- Get the user's approval before adding a new gameplay mechanic.
- Whenever a rule changes or is clarified, update all affected documentation, in-game help, and tutorials in the same change. Verify examples, room diagrams, solution routes, and star requirements against the simulation.
- Keep shared rules and controls consistent wherever they appear. When a shared mechanic changes, play through the affected levels and adjust their balance where needed.

## Development and verification

- Use `bin/flutter` for Flutter commands. Run `bin/flutter analyze` and `bin/test` after app changes. Follow the project README for platform builds and archiving.
- Verify native build, input, and layout changes on each affected platform.

## Local storage

- Use `bin/storage apk` for local ARM64 debug APKs. Keep cross-architecture checks and releases on their normal build commands.
- Share a pool of test simulators and emulators across games. Leave the user's playtest device free. Reuse the same compatible test device across runs, preferring one already booted and idle. Boot an existing one in the background before creating another. Create one only if none is suitable. Avoid simultaneous tests on one device. Shut down only devices you started and only when idle. Preserve saved games.
- For each completed app feature or visible fix, include one clear, legible screenshot from the running app inline in the final response. Show the change in use. Keep the image accessible after worktree cleanup. Use the writable output directory provided for the task when available.
- Leave bulk capture flags off. Only save additional visualisations when explicitly requested or strictly necessary. Report tooling-only changes in text. Preserve existing linked files and regression baselines.
- If a file is essential for a check, run the check in disposable scratch with `bin/storage capture -- COMMAND`. Clean up device-side copies as well. Do not persist intermediate frames, videos, HTML reports, galleries, contact sheets or ZIP files unless they are required deliverables. Reference shared artwork once instead of embedding it in every page.
- Keep original art, recovery files, signed archives, symbols and build history safe outside disposable directories. Use existing writable locations for routine checks. Skip optional cleanup if it would need extra access. Preview caches with `bin/storage clean` before retiring a checkout. Run `bin/storage clean --apply` only on an idle checkout after inspecting the candidates. Check ignored and untracked files before removing a worktree. Never clear a whole build tree or shared cache indiscriminately.

## Git

- Use a separate Git worktree and a dedicated `codex/*` branch for each independent task. Continue follow-up work in that task’s worktree. Only share a checkout or reuse another task’s branch with explicit user authorization.
- Get explicit authorization for working on `main`, promoting to `main`, pushing, and opening a pull request as separate actions.
- After every successful promotion, verify that `main` contains the branch tip and preserve any uncommitted work. Remove the feature worktree, then delete its local branch.
- Preserve unrelated work. When asked to commit, stage only the intended files and group related source, tests, and documentation in one commit per cohesive change.
- Keep the commit subject and each body line within 80 characters. When the reason for the change needs explanation, add a blank line and a body of up to three sentences. Check the exact message before committing and omit attribution trailers.
