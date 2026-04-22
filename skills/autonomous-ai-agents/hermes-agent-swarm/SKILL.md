---
name: hermes-agent-swarm
title: "Hermes Agent Swarm"
description: "Multi-agent coordination framework for Hermes. Spawns specialized AI sub-agents (researcher, coder, designer, video, voice) that collaborate on complex tasks with automatic task decomposition, parallel execution, and result aggregation."
version: "1.0.0"
author: "Hermes"
requires: ["delegate_task", "terminal"]
---

# Hermes Agent Swarm

A multi-agent coordination system where Hermes acts as the **Orchestrator**, dynamically spawning specialized sub-agents to work in parallel on complex multi-domain tasks. This is especially powerful for video generation workflows where research, scripting, visual design, and audio all need to happen in coordination.

## Architecture

```
User Request
     |
     v
+-------------+
|    YOU      |  <-- Hermes (Orchestrator)
|  (Router)   |
+------+------+
       |
   +---+---+---+
   |   |   |   |
   v   v   v   v
Research Script  Video   Audio
Agent   Agent    Agent  Agent
   |     |       |      |
   +-----+-------+------+
             |
             v
     +-----------------+
     |   Aggregator    |  <-- Hermes combines
     |  (Synthesizer)  |
     +-----------------+
```

Agent swarm uses the `delegate_task` tool (Hermes's built-in capability) to spawn isolated sub-agents that run in parallel with their own terminal, file, and web access.

## Pre-Defined Agent Types

| Agent | Role | Triggers | Recommended Toolsets |
|-------|------|----------|----------------------|
| `researcher` | Web research, fact-checking, data gathering | "research" "find" "look up" | search, browser, file |
| `coder` | Code generation, debugging, architecture | "code" "build" "implement" | terminal, file, patch |
| `designer` | UI/UX, CSS, Tailwind, visual design | "design" "UI" "frontend" | dynamic-ui, file, frontend-design |
| `scripter` | Script writing, storyboard, narrative | "script" "story" "write" | file, human-writing |
| `video` | Video editing, FFmpeg, motion graphics | "video" "edit" "render" | terminal, file |
| `voice` | TTS, audio processing, narration | "voice" "narrate" "audio" | terminal, file |
| `analyst` | Data analysis, spreadsheets, charts | "analyze" "chart" "excel" | terminal, file, dynamic-ui |
| `security` | Security audit, code review | "security" "audit" "vulnerability" | security-auditor |

## Usage

### 1. Single-Agent Dispatch

Use `delegate_task` to spawn one specialist with a clear, self-contained goal:

```
delegate_task(
    goal="Research the history of AI video generation from 2014 to 2025. Compile 10 key milestones with dates, companies, and URLs. Return as markdown.",
    toolsets=["search", "browser", "file"]
)
```

### 2. Multi-Agent Parallel (Max 3)

Spawn up to 3 agents simultaneously using the `tasks` array. All run in parallel with isolated contexts:

```
delegate_task(
    tasks=[
        {
            "goal": "Research topic: 'History of electric vehicles'. Find 5 key milestones, founders, companies. Return structured markdown.",
            "toolsets": ["search", "browser"]
        },
        {
            "goal": "Design a landing page for an EV documentary video app using React + Tailwind. Return component files.",
            "toolsets": ["frontend-design", "file"]
        },
        {
            "goal": "Write a 2-minute narration script about the evolution of EVs. Return scene breakdown.",
            "toolsets": ["file"]
        }
    ]
)
```

### 3. Swarm Pipeline (Sequential + Parallel)

For complex workflows like VideoForge, chain delegation rounds:

```
# Stage 1: Research
research_result = delegate_task(
    goal="Research quantum computing for a general audience. Find 5 analogies and 6 key concepts. Return JSON.",
    toolsets=["search", "browser", "file"]
)[0]

# Stage 2: Script (depends on research)
script_result = delegate_task(
    goal="Write a 5-minute YouTube script using the provided research. Include scenes, narration, visual descriptions.",
    context=research_result,
    toolsets=["file"]
)[0]

# Stage 3: Visual + Voice prompts (parallel)
results = delegate_task(
    tasks=[
        {
            "goal": "Convert script scenes into DALL-E/Midjourney image prompts. Separate character/background.",
            "context": script_result,
            "toolsets": ["file"]
        },
        {
            "goal": "Write voice-over narration with timing markers for each scene.",
            "context": script_result,
            "toolsets": ["file"]
        }
    ]
)
storyboard = results[0]
voice_timings = results[1]
```

## Specialization Prompts

When delegating, include a strong system-prompt-like role in the goal:

### Research Agent Prompt Template

```
You are a Research Analyst specializing in technology and science communication.
Your task: Research [TOPIC] for a general audience.

INSTRUCTIONS:
1. Use web search and browse authoritative sources (Wikipedia, arXiv, reputable blogs)
2. Focus on: dates, key figures, surprising facts, analogies
3. Rate each fact with a confidence score (0.0-1.0)
4. Return structured markdown with:
   - summary (3 bullet points)
   - key_points[] (important findings)
   - facts[] (with confidence scores)
   - sources[] (URLs)
   - outline (suggested video structure)
```

### Scriptwriter Agent Prompt Template

```
You are an Emmy-nominated documentary scriptwriter specializing in explainer videos.
Your task: Write a [DURATION]-minute narration script about [TOPIC].

INSTRUCTIONS:
1. Target: [DURATION] minutes at ~140 words per minute (~[X] words total)
2. Structure: Hook (5s) → Context (15s) → Problem (30s) → Solution (60s) → Impact (30s) → CTA (20s)
3. Tone: [TONE]
4. Each scene must include:
   - scene_number (int)
   - title (str)
   - narration (str, the spoken text)
   - visual_description (str, what viewer sees)
   - duration (float, seconds)
   - shot_type (wide/close-up/etc.)
5. Return as JSON array of scenes
```

### Prompt Engineer Agent Template

```
You are a Senior Prompt Engineer for Stable Diffusion, Flux, and DALL-E.
Your task: Convert storyboard descriptions into production-ready image prompts.

INSTRUCTIONS:
1. Generate TWO prompts per scene:
   a) character_prompt: describing people/characters
   b) background_prompt: describing environment/setting
2. Character prompts must include consistency anchors:
   "A young woman with olive skin, curly brown hair, wearing a teal blazer -- always use these exact descriptors"
3. Add style keywords: [STYLE - realistic, anime, 3D, etc.]
4. Include camera framing: wide shot, close-up, drone, etc.
5. Return JSON with scenes[] containing character_prompt, background_prompt, full_prompt
```

## Configuration for VideoForge

### Recommended Swarm Pattern for VideoForge

```
PATTERN: Research → Script → Storyboard → Visuals → Voice → Render

STAGES:
  Stage 1 (parallel):
    - researcher: "Deep-dive research on {topic}"
    - analyst: "Identify target audience and keywords for {topic}"

  Stage 2 (sequential, depends on Stage 1):
    - scripter: "Write script using research: {research_result}"

  Stage 3 (parallel, depends on Stage 2):
    - prompt_engineer: "Generate image prompts from script: {script}"
    - character_artist: "Create consistent main character prompts"
    - voice_designer: "Create narration with timestamps"

  Stage 4 (sequential, depends on Stage 3):
    - video_editor: "Build timeline from all assets"

  Stage 5 (final):
    - Hermes (you): Aggregate all outputs into VideoForge JSON format
```

### Keyword-Based Auto-Routing

| User says | Agent(s) Spawned |
|-----------|------------------|
| "research topic X" | researcher |
| "write a script" | scripter (with researcher if no context) |
| "design the UI" | designer |
| "generate images" | prompt_engineer + image_generator |
| "add voice" | voice |
| "render the video" | video_editor |
| "create a full video" | Full swarm pipeline |

## Best Practices

1. **Goals must be self-contained** — Sub-agents have ZERO access to your chat history. Pass everything they need.

2. **Use `context`** for dependencies — If script depends on research, pass research text in `context`.

3. **Prefer parallel over serial** — Use `tasks: [...]` when jobs are independent (up to 3 at once).

4. **Ask for structured output** — Request JSON/markdown so results are machine-parseable by aggregators.

5. **Set `toolsets` generously** — Better to over-provision than have an agent stuck without tools.

6. **Never nest delegation** — Sub-agents cannot call `delegate_task`. Prevent infinite recursion.

7. **Name your output files** — If agents write to disk, use consistent paths so you can find results.

## Example: VideoForge Auto-Coordinator

Here is how you can use this in a single prompt:

```
User: "Create a 3-minute video about black holes for YouTube"

Hermes: "I'll use the Agent Swarm to coordinate this!"

ROUND 1 (2 parallel agents):
delegate_task(tasks=[
    {
        "goal": "Research black holes for a general audience. Find 5 analogies, 8 key facts, recent discoveries (2020-2025).", 
        "toolsets": ["search", "browser", "file"]
    },
    {
        "goal": "Write a 3-minute (~420 words) narration script about black holes. Tone: awe-inspiring. Return JSON scenes.",
        "toolsets": ["file"]
    }
])
# Hermes receives both results

ROUND 2 (3 parallel agents):
delegate_task(tasks=[
    {
        "goal": "Convert script scenes into Midjourney/DALL-E prompts. Separate character and background. Style: cinematic realistic."
    },
    {
        "goal": "Create consistent narrator character prompt for all scenes. Descriptive, reusable anchors."
    },
    {
        "goal": "Write voice narration transcript with timestamps for each scene. Duration 3 minutes total."
    }
])

ROUND 3 (Hermes aggregates):
Hermes: Combines all outputs into VideoForge project JSON and saves to database.
```

## Troubleshooting

| Problem | Cause | Fix |
|---------|-------|-----|
| Agent returns wrong format | Goal unclear | Add "Return as JSON with fields..." |
| Agent runs out of turns | Task too complex | Split into 2 smaller goals |
| Agent fails silently | No tool access | Add `toolsets` parameter |
| Results are inconsistent | No shared context | Pass previous results in `context` |
| Too slow (serial) | Not parallelizing | Group independent tasks in `tasks[]` |

## Related Skills

- `autonomous-ai-agents` — Agent spawning guide
- `vps-deploy` — Deploying multi-service systems
- `creative` — Visual design agents

## Changelog

**v1.0.0** — Initial release. Based on Hermes `delegate_task` with batch mode. Supports up to 3 parallel agents.
