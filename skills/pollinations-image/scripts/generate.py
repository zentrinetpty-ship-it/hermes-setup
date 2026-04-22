#!/usr/bin/env python3
"""
Pollinations.ai free image generator — zero dependencies (urllib only).
Usage:
    python3 generate.py "a majestic dragon" --width 1024 --height 768 -o dragon.png
"""
import sys, os, argparse, urllib.request, urllib.parse, ssl

API_BASE = "https://image.pollinations.ai/prompt/"

def generate(prompt: str, width: int = 1024, height: int = 1024,
             seed: int = None, negative: str = None,
             nologo: bool = True, safe: bool = False,
             output: str = "output.png") -> str:
    """Fetch image from pollinations.ai and save to disk."""

    # URL-encode prompt
    encoded_prompt = urllib.parse.quote(prompt)
    url = f"{API_BASE}{encoded_prompt}"

    params = []
    if width:  params.append(f"width={width}")
    if height: params.append(f"height={height}")
    if seed is not None: params.append(f"seed={seed}")
    if negative: params.append(f"negative_prompt={urllib.parse.quote(negative)}")
    if nologo: params.append("nologo=true")
    if safe:   params.append("safe=true")

    if params:
        url += "?" + "&".join(params)

    print(f"[generate] {width}x{height} -> {output}")
    print(f"[prompt]  {prompt[:80]}{'...' if len(prompt)>80 else ''}")

    ctx = ssl.create_default_context()
    req = urllib.request.Request(url, headers={
        "User-Agent": "pollinations-image-generator/1.0 (Hermes)"
    })

    with urllib.request.urlopen(req, context=ctx, timeout=300) as resp:
        data = resp.read()

    out_path = os.path.abspath(output)
    with open(out_path, "wb") as f:
        f.write(data)

    size_kb = len(data) / 1024
    print(f"[saved]   {out_path} ({size_kb:.1f} KB)")
    return out_path


def main():
    parser = argparse.ArgumentParser(description="Free image generator via pollinations.ai")
    parser.add_argument("prompt", help="Image description")
    parser.add_argument("--width",  type=int, default=1024)
    parser.add_argument("--height", type=int, default=1024)
    parser.add_argument("--seed",   type=int, default=None)
    parser.add_argument("--negative", default=None, help="Negative prompt")
    parser.add_argument("--safe", action="store_true", help="Enable safety filter")
    parser.add_argument("-o", "--output", default="output.png")
    args = parser.parse_args()

    generate(
        prompt=args.prompt,
        width=args.width,
        height=args.height,
        seed=args.seed,
        negative=args.negative,
        safe=args.safe,
        output=args.output
    )


if __name__ == "__main__":
    main()
