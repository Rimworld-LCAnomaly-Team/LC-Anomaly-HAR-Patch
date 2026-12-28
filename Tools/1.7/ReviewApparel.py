"""Generate aligned body outlines for the manual checks in ApparelArtReview.md."""
import argparse
import csv
import hashlib
from pathlib import Path
import xml.etree.ElementTree as ET

import numpy as np
from PIL import Image, ImageDraw


ROOT = Path(__file__).resolve().parents[2]
TEXTURES = ROOT / "ArtSource/Cont/Textures"
DIRECTIONS = ("south", "east", "north")
# Workshop path, body types, first and last covered row (inclusive).
RACES = {
    "Miho": ("2816826107/Cont/Textures/Miho/Body", ("Female", "Thin"), 215, 336),
    "Monolyn": ("3742031864/Common/Textures/Things/Races/Monolyn/Bodies", ("Thin",), 205, 445),
    "Kiiro": ("2988200143/Textures/Kiiro/Body", ("Female",), 218, 462),
    "Milira": ("3256974620/Content/Textures/Milira/Pawn/Body", ("Female",), 192, 449),
}


def suits(race):
    xml = ROOT / f"HAR/1.7/{race}/Defs/RaceApparelGraphics_{race}.xml"
    result = {}
    for entry in ET.parse(xml).findall(".//entries/li"):
        name = entry.findtext("apparelDefName", "").strip()
        if not name.endswith("Suit"):
            continue
        if name in result:
            raise ValueError(f"Duplicate {name} in {xml}")
        prefix = entry.findtext("wornGraphicPath", "").strip()
        if not prefix or prefix in result.values() or not (TEXTURES / prefix).resolve().is_relative_to(TEXTURES.resolve()):
            raise ValueError(f"Invalid or duplicate wornGraphicPath for {name} in {xml}")
        result[name] = prefix
    if not result:
        raise ValueError(f"No suit definitions in {xml}")
    return result


def read(path):
    with Image.open(path) as image:
        if image.format != "PNG" or image.size != (512, 512):
            raise ValueError("expected a 512 x 512 PNG")
        rgba = image.convert("RGBA")
    mask = np.asarray(rgba.getchannel("A")) >= 128
    if not mask.any() or mask.all():
        raise ValueError("missing silhouette or transparency")
    return rgba, mask, hashlib.sha256(path.read_bytes()).hexdigest()


def overlay(art, body, uncovered, direction):
    # All coordinates remain in the original texture space until after compositing.
    base = Image.new("RGBA", art.size, "#526574")
    base.alpha_composite(art)
    draw = ImageDraw.Draw(base)
    for y in np.flatnonzero(body.any(axis=1)):
        row = np.flatnonzero(body[y])
        for x in (row[0], row[-1]):
            draw.point((int(x), int(y)), fill="#86fff2")
    if direction != "east":
        for y in range(0, 512, 9):
            draw.line((255, y, 255, y + 4), fill="#ff7669")
    base.paste("#ff1744", mask=Image.fromarray(uncovered))
    return base.crop((96, 128, 416, 512))


def thin_detail(sheet, row, col, art, traced):
    """Keep a fixed scale and origin for each facing, with a clean view of the shading."""
    # The outline preview is already cropped at (96, 128).
    plain = Image.new("RGBA", art.size, "#526574")
    plain.alpha_composite(art)
    left = 176 if col == 0 else 194
    for offset, (image, x, y) in enumerate(((plain, left, 192), (traced, left - 96, 64))):
        detail = image.crop((x, y, x + 160, y + 128))
        tile = detail.resize((320, 256), Image.Resampling.LANCZOS)
        sheet.paste(tile, ((col * 2 + offset) * 320, row * 282 + 26))


def review(out, workshop, writer, race, body_type, entries):
    folder, _, first, last = RACES[race]
    references = {}
    for direction in DIRECTIONS:
        path = workshop / folder / f"Naked_{body_type}_{direction}.png"
        _, mask, digest = read(path)
        if not mask[first:last + 1].any():
            raise ValueError(f"Body outside coverage range: {path}")
        references[direction] = mask, digest

    failures = 0
    thin = race == "Miho" and body_type == "Thin"
    for i, (name, prefix) in enumerate(entries.items()):
        row = i % 6
        if row == 0:
            sheet = Image.new("RGB", (960, min(6, len(entries) - i) * 410), "#253341")
            labels = ImageDraw.Draw(sheet)
            if thin:
                details = Image.new("RGB", (1280, min(6, len(entries) - i) * 282), "#253341")
                captions = ImageDraw.Draw(details)
        if thin:
            for column, label in enumerate(("Front", "Front + body", "Side", "Side + body")):
                captions.text((320 * column + 5, row * 282 + 5),
                              f"{name.removeprefix('Apparel_')} / {label}")
        for col, direction in enumerate(DIRECTIONS):
            path = TEXTURES / f"{prefix}_{body_type}_{direction}.png"
            body, body_hash = references[direction]
            x, y = col * 320, row * 410
            labels.text((x + 5, y + 5), f"{name.removeprefix('Apparel_')} / {direction}")
            record = [race, body_type, name, direction, path.relative_to(ROOT).as_posix(), body_hash]
            try:
                art, mask, digest = read(path)
            except (ValueError, OSError) as error:
                print(path, error)
                writer.writerow(record + ["", "", "", "", "", str(error)])
                failures += 1
                continue
            exposed = body & ~mask
            exposed[:first] = False
            exposed[last + 1:] = False
            count = int(exposed.sum())
            failures += int(count > 0)
            # Includes accessories. These samples are for visual triage only.
            samples = ["", "", ""]
            if race == "Miho" and direction == "east":
                samples = [int(np.flatnonzero(mask[r])[-1]) if mask[r].any() else ""
                           for r in (240, 260, 270)]
            writer.writerow(record + [digest, count, *samples, "coverage" if count else ""])
            traced = overlay(art, body, exposed, direction)
            sheet.paste(traced, (x, y + 26))
            if thin and direction in ("south", "east"):
                thin_detail(details, row, col, art, traced)
        if row == 5 or i == len(entries) - 1:
            sheet.save(out / f"{race}-{body_type}-{i // 6 + 1}.png")
            if thin:
                details.save(out / f"Miho-Thin-front-side-{i // 6 + 1}.png")
    return failures


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--workshop", type=Path, default=ROOT.parents[3] / "workshop/content/294100")
    parser.add_argument("--out", type=Path, required=True, help="New directory outside the mod")
    args = parser.parse_args()
    out = args.out.resolve()
    if out.is_relative_to(ROOT) or out.exists():
        parser.error("Choose a new output directory outside the mod")
    catalogs = {race: suits(race) for race in RACES}
    expected = {f"{prefix}_{body}_{direction}.png"
                for race, entries in catalogs.items() for prefix in entries.values()
                for body in RACES[race][1] for direction in DIRECTIONS}
    # Also catch removed XML entries that would silently omit a whole suit.
    actual = {p.relative_to(TEXTURES).as_posix() for p in TEXTURES.rglob("*Suit_*_*.png")}
    unlisted = actual - expected
    for name in sorted(unlisted):
        print(f"No matching mapping or body type: {name}")
    out.mkdir(parents=True)
    total = failures = 0
    with (out / "review.csv").open("w", encoding="utf-8-sig", newline="") as stream:
        writer = csv.writer(stream)
        writer.writerow(["race", "body", "def", "direction", "path", "body_sha256",
                         "image_sha256", "exposed_px", "east_x240", "east_x260", "east_x270", "error"])
        for race, (_, types, _, _) in RACES.items():
            entries = catalogs[race]
            for body_type in types:
                total += len(entries) * len(DIRECTIONS)
                failures += review(out, args.workshop, writer, race, body_type, entries)
    print(f"{total} mapped textures, {failures} static failures, {len(unlisted)} unlisted. Inspect {out}")
    return int(bool(failures or unlisted))


if __name__ == "__main__":
    raise SystemExit(main())
