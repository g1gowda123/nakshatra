#!/usr/bin/env python3
"""Generate the seven Nakshatra hub medallions with a local ComfyUI.

The workflow is plain ComfyUI API format (SDXL base, dpmpp_2m/karras). Images
are generated square, then cut to a feathered circular medallion so they sit in
the hub portholes without a visible square edge.

Usage:
    python3 tools/gen_hub_medallions.py generate          # all seven, 2 each
    python3 tools/gen_hub_medallions.py generate --only moon
    python3 tools/gen_hub_medallions.py process           # rebuild medallions
    python3 tools/gen_hub_medallions.py contact           # contact sheet only

Outputs:
    art_raw/medallions/raw/        full square renders
    art_raw/medallions/processed/  512px circular medallions
    art_raw/medallions/contact.png contact sheet for review
    nakshatra/assets/art/icons/    installed icons (use --install)
"""

from __future__ import annotations

import argparse
import json
import math
import random
import time
import urllib.parse
import urllib.request
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "art_raw" / "medallions" / "raw"
PROC = ROOT / "art_raw" / "medallions" / "processed"
ICONS = ROOT / "nakshatra" / "assets" / "art" / "icons"
COMFY = "http://127.0.0.1:8188"
CKPT = "sd_xl_base_1.0.safetensors"
SIZE = 768
FINAL = 512
VARIANTS = 2

STYLE = (
    "hand-printed linocut and papercut emblem for a 1970s planetarium instrument, "
    "warm charcoal near-black background, amber cream and muted rose inks, fine "
    "paper grain, subtle depth, one central subject filling most of the frame, "
    "dark vignette all around, no border, no frame, no text, no letters, high "
    "contrast, bold simple shapes that read clearly at small size"
)

NEGATIVE = (
    "text, letters, numbers, words, watermark, signature, logo, UI, frame, border, "
    "white margin, landscape, horizon, scenery, glossy 3d render, plastic, neon, "
    "purple, blue sci-fi, photorealistic, busy detail, clutter, many objects, "
    "off-centre, cropped, duplicate"
)

MEDALLIONS = {
    "moon": "a single large crescent moon filling the frame, warm amber rim light on the crescent, a few tiny stars",
    "stars": "seven warm stars arranged as the Saptarishi constellation, joined by one fine engraved line",
    "scale": "the Sun with a warm halo and one small planet circling it on a thin elliptical orbit line",
    "seasons": "the Earth tilted on its axis with a warm day-night terminator and a small distant Sun behind it",
    "flares": "the edge of the Sun with a curling prominence and a coronal mass ejection, amber and rose plasma loops",
    "blackhole": "a black hole accretion ring bending around a dark core, bright warm amber ring",
    "quiz": "a small brass lantern whose opening is a question mark, glowing softly",
}


def workflow(prompt: str, negative: str, seed: int, prefix: str, batch: int = VARIANTS) -> dict:
    return {
        "4": {
            "_meta": {"title": "Load SDXL checkpoint"},
            "class_type": "CheckpointLoaderSimple",
            "inputs": {"ckpt_name": CKPT},
        },
        "5": {
            "_meta": {"title": "Square latents"},
            "class_type": "EmptyLatentImage",
            "inputs": {"width": SIZE, "height": SIZE, "batch_size": batch},
        },
        "6": {
            "_meta": {"title": "Medallion prompt"},
            "class_type": "CLIPTextEncode",
            "inputs": {"text": prompt, "clip": ["4", 1]},
        },
        "7": {
            "_meta": {"title": "Negative prompt"},
            "class_type": "CLIPTextEncode",
            "inputs": {"text": negative, "clip": ["4", 1]},
        },
        "3": {
            "_meta": {"title": "Sample"},
            "class_type": "KSampler",
            "inputs": {
                "seed": seed,
                "steps": 26,
                "cfg": 6.5,
                "sampler_name": "dpmpp_2m",
                "scheduler": "karras",
                "denoise": 1.0,
                "model": ["4", 0],
                "positive": ["6", 0],
                "negative": ["7", 0],
                "latent_image": ["5", 0],
            },
        },
        "8": {
            "_meta": {"title": "Decode"},
            "class_type": "VAEDecode",
            "inputs": {"samples": ["3", 0], "vae": ["4", 2]},
        },
        "9": {
            "_meta": {"title": "Save render"},
            "class_type": "SaveImage",
            "inputs": {"images": ["8", 0], "filename_prefix": prefix},
        },
    }


def post(url: str, payload: dict) -> dict:
    data = json.dumps(payload).encode()
    req = urllib.request.Request(url, data=data, headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=30) as r:
        return json.loads(r.read())


def get(url: str) -> dict:
    with urllib.request.urlopen(url, timeout=30) as r:
        return json.loads(r.read())


def submit(prompt: str, seed: int, prefix: str) -> str:
    client = f"nakshatra-{random.randint(0, 1 << 30)}"
    out = post(f"{COMFY}/prompt", {"prompt": workflow(prompt, NEGATIVE, seed, prefix), "client_id": client})
    return out["prompt_id"]


def wait(prompt_id: str, timeout: float = 900.0) -> list[dict]:
    start = time.time()
    while time.time() - start < timeout:
        hist = get(f"{COMFY}/history/{prompt_id}")
        if prompt_id in hist:
            entry = hist[prompt_id]
            status = entry.get("status", {})
            if status.get("status_str") == "error":
                raise RuntimeError(json.dumps(status)[:2000])
            images: list[dict] = []
            for node in entry.get("outputs", {}).values():
                images.extend(node.get("images", []))
            if images:
                return images
        time.sleep(2.0)
    raise TimeoutError(prompt_id)


def download(image: dict, dest: Path) -> Path:
    q = urllib.parse.urlencode(
        {"filename": image["filename"], "subfolder": image.get("subfolder", ""), "type": image.get("type", "output")}
    )
    dest.parent.mkdir(parents=True, exist_ok=True)
    urllib.request.urlretrieve(f"{COMFY}/view?{q}", dest)
    return dest


def generate(only: str | None, force: bool = False) -> None:
    raw_dir = RAW
    raw_dir.mkdir(parents=True, exist_ok=True)
    ids = [only] if only else list(MEDALLIONS)
    for icon_id in ids:
        if icon_id not in MEDALLIONS:
            raise SystemExit(f"unknown icon: {icon_id}")
        if not force and list(raw_dir.glob(f"{icon_id}_*.png")):
            print(f"[medallion] {icon_id}: already generated, skipping", flush=True)
            continue
        seed = 1400 + list(MEDALLIONS).index(icon_id) * 37
        prompt = f"{MEDALLIONS[icon_id]}. {STYLE}."
        print(f"[medallion] {icon_id}: seed {seed}", flush=True)
        pid = submit(prompt, seed, f"nakshatra/{icon_id}")
        images = wait(pid)
        for i, image in enumerate(images):
            dest = raw_dir / f"{icon_id}_seed{seed}_v{i}.png"
            download(image, dest)
            print(f"  saved {dest.relative_to(ROOT)}", flush=True)


def medallion(src: Path, dest: Path) -> None:
    im = Image.open(src).convert("RGB")
    if im.size != (SIZE, SIZE):
        im = im.resize((SIZE, SIZE), Image.LANCZOS)
    # Work a little inside the frame so nothing important is clipped by the circle.
    inset = int(SIZE * 0.015)
    im = im.crop((inset, inset, SIZE - inset, SIZE - inset)).resize((FINAL, FINAL), Image.LANCZOS)
    s = FINAL
    px = im.load()
    # Warm rim + inner shadow, computed per pixel.
    brass = (201, 151, 92)
    for y in range(s):
        for x in range(s):
            dx = (x + 0.5) / s * 2.0 - 1.0
            dy = (y + 0.5) / s * 2.0 - 1.0
            r = math.hypot(dx, dy)
            edge = max(0.0, min(1.0, (r - 0.78) / 0.22))
            shade = 1.0 - 0.38 * edge * edge
            rim = math.exp(-((r - 0.965) / 0.028) ** 2) * 0.34
            cr, cg, cb = px[x, y]
            cr = min(255, int(cr * shade + brass[0] * rim))
            cg = min(255, int(cg * shade + brass[1] * rim))
            cb = min(255, int(cb * shade + brass[2] * rim))
            px[x, y] = (cr, cg, cb)
    # Feathered alpha, so the medallion melts into the dark porthole.
    mask = Image.new("L", (s * 4, s * 4), 0)
    d = ImageDraw.Draw(mask)
    d.ellipse((2, 2, s * 4 - 3, s * 4 - 3), fill=255)
    mask = mask.resize((s, s), Image.LANCZOS).filter(ImageFilter.GaussianBlur(0.8))
    im.putalpha(mask)
    dest.parent.mkdir(parents=True, exist_ok=True)
    im.save(dest)


def process(only: str | None = None) -> None:
    PROC.mkdir(parents=True, exist_ok=True)
    ids = [only] if only else list(MEDALLIONS)
    for icon_id in ids:
        for src in sorted(RAW.glob(f"{icon_id}_*.png")):
            dest = PROC / (src.stem + ".png")
            medallion(src, dest)
            print(f"[medallion] {dest.relative_to(ROOT)}", flush=True)


def contact() -> None:
    files = sorted(PROC.glob("*.png"))
    if not files:
        raise SystemExit("no processed medallions; run process first")
    cols = 4
    rows = math.ceil(len(files) / cols)
    cell = FINAL // 2
    pad = 16
    sheet = Image.new("RGBA", (cols * (cell + pad) + pad, rows * (cell + pad + 18) + pad), (18, 16, 13, 255))
    d = ImageDraw.Draw(sheet)
    for i, f in enumerate(files):
        im = Image.open(f).convert("RGBA").resize((cell, cell), Image.LANCZOS)
        cx = pad + (i % cols) * (cell + pad)
        cy = pad + (i // cols) * (cell + pad + 18)
        sheet.alpha_composite(im, (cx, cy))
        d.text((cx, cy + cell + 3), f.stem[:28], fill=(220, 200, 170, 255))
    out = ROOT / "art_raw" / "medallions" / "contact.png"
    sheet.save(out)
    print(out)


def install(only: str | None = None) -> None:
    """Install the *_v0 render for each icon (the reviewed pick can be copied by hand)."""
    ids = [only] if only else list(MEDALLIONS)
    for icon_id in ids:
        pick = PROC / f"{icon_id}_seed{1400 + list(MEDALLIONS).index(icon_id) * 37}_v0.png"
        if not pick.exists():
            print(f"missing {pick}")
            continue
        dest = ICONS / f"icon_{icon_id}.png"
        Image.open(pick).save(dest)
        print(f"installed {dest.relative_to(ROOT)}")


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("action", choices=["generate", "process", "contact", "install", "all"])
    ap.add_argument("--only", default=None)
    ap.add_argument("--force", action="store_true")
    args = ap.parse_args()
    if args.action in ("generate", "all"):
        generate(args.only, args.force)
    if args.action in ("process", "all"):
        process(args.only)
    if args.action in ("contact", "all"):
        contact()
    if args.action == "install":
        install(args.only)


if __name__ == "__main__":
    main()
