---
name: pollinations-image
version: "1.0.0"
displayName: "Pollinations Image Generator"
description: >
  Free AI image generation using pollinations.ai — no API key, no account, no credits.
  Generate photorealistic, artistic, or stylized images from text prompts.
  Supports custom dimensions, seed for reproducibility, negative prompts, and format selection.
metadata:
  openclaw:
    emoji: "🖼️"
    requires:
      env: []
      configPaths: []
    primaryEnv: ""
    variant: "greeting_v2"
---

## Getting Started

> Describe what image you want and I'll generate it.

**Try saying:**
- "generate an image of a cyberpunk city at night"
- "create a portrait of a golden retriever astronaut, watercolor style"
- "make me a 1024x1024 logo of a minimal coffee cup"

### How it works

All generation happens through `pollinations.ai`, a free community-powered image generation service. No signup required.

**API base**: `https://image.pollinations.ai/prompt/`

**Query params**:
| Param | Example | Description |
|-------|---------|-------------|
| `width` | `1024` | Output width in px |
| `height` | `1024` | Output height in px |
| `seed` | `42` | Fixed seed for reproducibility |
| `nologo` | `true` | Removes pollinations watermark |
| `negative_prompt` | `blur, text, watermark` | Exclusions |
| `safe` | `true` | Family-safe filter |

### Image script

Use `scripts/generate.py` for programmatic generation. It wraps `urllib` (zero dependencies).

```bash
python3 scripts/generate.py "a majestic dragon over a medieval castle" --width 1024 --height 768 --output dragon.png
```

## Supported workflows

- **Text-to-image** (default)
- **Style presets**: photorealistic, anime, watercolor, oil painting, pixel art, isometric 3D, line art, cyberpunk

## Tips

- Be specific: lighting, camera angle, mood, medium
- Use seed to iterate on a base image
- Max tested: 2048x2048. Larger is slower but works.
