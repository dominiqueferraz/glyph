# Project instructions

- Respond in English unless the user asks for another language. Use English for documentation, source text, and default player-facing text.

## Gameplay and interface

- Use only the text needed to make a feature usable. Add extra explanations only when the user explicitly requests them.
- Teach interactions through the game itself. Use visual cues for gestures, give immediate feedback, and keep labels and instructions brief. Give interactive elements accessible names.
- Get the user's approval before adding a new gameplay mechanic. When a rule changes, update the affected design documentation, in-game help, and tutorials in the same change.
- Keep shared rules and controls consistent wherever they appear. When a shared mechanic changes, play through the affected levels and adjust their balance where needed.

## Development and verification

- Use `bin/flutter` for Flutter commands. Run `bin/flutter analyze` and `bin/test` after app changes. Follow the project README for platform builds and archiving.
- Verify native build, input, and layout changes on each affected platform.
- Prefer the same test simulator across runs and screenshots for each platform. Leave the user's playtest device available. If the previous simulator is unavailable or incompatible, reuse another compatible simulator. Boot it in the background if needed. Create one only when no suitable simulator exists.
- For every implementation, include at least one clear, legible screenshot from the running app in the final response. Show the new or changed feature in use and keep the screenshot accessible after worktree cleanup.

## Git

- Use a separate Git worktree and a dedicated `codex/*` branch for each independent task. Continue follow-up work in that task’s worktree. Only share a checkout or reuse another task’s branch with explicit user authorization.
- Get explicit authorization for working on `main`, promoting to `main`, pushing, and opening a pull request as separate actions.
- After every successful promotion, verify that `main` contains the branch tip and preserve any uncommitted work. Remove the feature worktree, then delete its local branch.
- Preserve unrelated work. When asked to commit, stage only the intended files and group related source, tests, and documentation in one commit per cohesive change.
- Keep the commit subject and each body line within 80 characters. When the reason for the change needs explanation, add a blank line and a body of up to three sentences. Check the exact message before committing and omit attribution trailers.
