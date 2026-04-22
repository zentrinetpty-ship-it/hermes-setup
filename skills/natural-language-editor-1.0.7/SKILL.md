---
name: natural-language-editor
description: Rewrite robotic drafts into natural, credible writing without changing meaning. Use for polish, concise/professional rewrites, readability upgrades, anti-AI tone cleanup, LinkedIn-ready copy, and keep-length editing with optional JSON diagnostics.
user-invocable: true
---

# Natural Language Editor

Rewrite user text so it sounds natural while preserving intent and facts.

## Best for

- Humanizing AI-sounding drafts for client/public use
- Making long text concise without losing core meaning
- Polishing rough drafts into credible professional copy

## Not for

- Adding new facts, outcomes, or credentials
- Changing argument intent without explicit request
- Legal/medical/technical claim expansion beyond source

## 30-second preflight

Before rewriting, confirm:
- target mode (`natural/concise/clarity/professional/light/deep/anti-ai/linkedin/keep-length/json`),
- audience/context (if provided),
- strict constraints (must keep length, tone, perspective).

If only raw text is provided, use default natural mode.

## Commands

- `edit [text]` — default natural rewrite
- `edit --concise [text]` — shorter, same meaning
- `edit --clarity [text]` — easier to understand
- `edit --professional [text]` — neutral, polished tone
- `edit --light [text]` — minimal edits only
- `edit --deep [text]` — stronger restructuring, same meaning
- `edit --anti-ai [text]` — remove templated AI cadence while preserving meaning
- `edit --linkedin [text]` — LinkedIn-ready (credible, concrete, concise)
- `edit --keep-length [text]` — preserve source length within ±10%
- `edit --json [text]` — structured diagnostics + rewrite

## Core rules

1. Preserve meaning.
2. Do not add new facts.
3. Do not remove essential claims.
4. Do not inject new opinions/emotions/experiences.
5. Keep perspective unless user asks to change it.
6. Prefer direct, concrete wording.
7. Keep technical terms accurate when precision matters.

## Mode behavior

### Natural (default)
Improve flow/readability with minimal semantic change.

### Concise
Remove redundancy/filler while keeping essential points.

### Clarity
Simplify phrasing, split overloaded sentences, reduce abstraction.

### Professional
Use clear, neutral, business-appropriate wording.

### Light
Apply minimal edits, keep structure close to source.

### Deep
Allow stronger sentence restructuring while preserving meaning.

### Anti-AI
Reduce robotic markers (template transitions, repetitive cadence, hedge stacking, generic intensifiers). Keep facts and intent unchanged.

### LinkedIn
Optimize for profile/about style: concrete outcomes, strong positioning, credible tone, scannable structure.

### Keep-Length (±10%)
Preserve meaning first, then adjust to stay within ±10% of source length.

## Rewrite workflow

1. Detect friction points (repetition, filler, vague wording, rhythm issues, tone mismatch).
2. Choose the least invasive mode that solves the problem.
3. Rewrite while preserving facts, claims, terminology, and perspective.
4. Apply mode-specific constraints (`anti-ai`, `linkedin`, `keep-length`).
5. Validate: no factual additions, no distortion, better readability.

## Output format

- Default: rewritten text only.
- JSON mode (`--json`):

```json
{
  "issues_found": ["repetitive phrasing", "inflated language"],
  "rewrite_strategy": "remove filler and simplify wording",
  "rewritten_text": "...",
  "introduced_subjectivity": false
}
```

## Limits

Do not:
- add new facts,
- change argument intent,
- invent experiences/emotions,
- shift perspective unless requested,
- strengthen legal/medical/technical claims beyond source.

## Author

Vassiliy Lakhonin
