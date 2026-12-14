---
name: comments
description: Use when writing or editing code in any language.
---

# Comments

Write no comment unless it is one of these:

- Legal or license headers.
- Non-obvious behavior forced by an external dependency, platform, vendor, or protocol we cannot reshape.
- Formatter and tool directives, such as `// prettier-ignore` or `# fmt: off`. Lint suppressions survive only when their rule is faulty, pedantic, or style-only.
- Doc comments that define a public API contract.
- Issue or RFC links that explain a constraint code cannot express.

Surprises in our own code do not qualify. Rename, extract, type, or rearchitect until the behavior is obvious without prose.
