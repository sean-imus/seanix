**NEVER change this file without explicit user confirmation or instruction to do so.**

Layout and module conventions are in README.md.

## Rules

1. Run `nix fmt`, deadnix and statix before committing
2. Commit messages follow conventional commits

## Guidelines

Use judgment; if breaking one makes more sense, do it and say why.

- Keep modules as self-contained as reasonably possible
- If a tool isn't installed, use `nix run nixpkgs#<tool>` or `nix shell nixpkgs#<tool>`
  instead of working around it

## Context

Notes about this system that were true when written. If what you see disagrees,
trust what you see and point it out.

- Hibernation has no resume offset configured on purpose: systemd writes it to an
  EFI variable when hibernating. Only revisit this if hibernation actually breaks.
