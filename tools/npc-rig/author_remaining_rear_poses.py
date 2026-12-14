"""Author rear-facing upper bodies and heels for Direktur, Kinasih, Danu, and Cempaka
on the exact 96x128 resident rig grid from assets/source-2d/village-expansion-v1/cutouts/residents.png.
"""

from pathlib import Path
from PIL import Image, ImageDraw
import json


ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "assets/source-2d/village-expansion-v1/cutouts/residents.png"
RIGS_JSON = ROOT / "client-godot/resources/art/resident-rigs-v1/rigs.json"
OUT_DIR = ROOT / "client-godot/resources/art/resident-rigs-v1"
INK = (42, 25, 27, 255)


def make_rear_foot(
    width: int,
    height: int,
    sole_x: float,
    loafer: bool = False,
) -> Image.Image:
    """Draw a rear heel or sandal matching rigs.json foot bounds and sole anchor."""
    foot = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    draw = ImageDraw.Draw(foot)
    sx = int(round(sole_x))
    sx = max(4, min(width - 5, sx))
    left = max(0, sx - 5)
    right = min(width - 1, sx + 5)
    if loafer:
        dark = (46, 31, 25, 255)
        mid = (84, 55, 42, 255)
        hi = (118, 79, 59, 255)
        draw.polygon(
            [
                (sx - 4, 0), (sx + 4, 0),
                (right, max(2, height - 3)), (right, height - 2),
                (sx + 4, height - 1), (sx - 4, height - 1),
                (left, height - 2), (left, max(2, height - 3)),
            ],
            fill=INK,
        )
        draw.rectangle((sx - 3, 1, sx + 3, max(2, height - 3)), fill=mid)
        draw.line([(sx - 2, 1), (sx + 2, 1)], fill=hi, width=1)
        draw.rectangle((sx - 4, max(2, height - 3), sx + 4, height - 2), fill=dark)
    else:
        leather_dark = (68, 46, 47, 255)
        leather = (115, 50, 33, 255)
        leather_light = (151, 84, 56, 255)
        skin_shadow = (159, 96, 62, 255)
        skin = (234, 152, 100, 255)
        draw.polygon(
            [
                (sx - 3, 0), (sx + 2, 0), (sx + 4, 3),
                (right, height - 2), (sx + 4, height - 1),
                (sx - 5, height - 1), (left, height - 2), (sx - 4, 3),
            ],
            fill=INK,
        )
        draw.polygon(
            [(sx - 3, 1), (sx + 2, 1), (sx + 3, 2), (sx + 3, height - 3), (sx - 3, height - 3)],
            fill=skin_shadow,
        )
        draw.line([(sx - 2, 1), (sx + 1, 1)], fill=skin, width=1)
        draw.rectangle((sx - 4, 2, sx + 4, 3), fill=leather_dark)
        draw.rectangle((sx - 4, max(3, height - 3), sx + 4, height - 2), fill=leather)
        draw.line([(sx - 3, max(2, height - 3)), (sx + 3, max(2, height - 3))], fill=leather_light, width=1)
        draw.line([(sx - 4, height - 1), (sx + 3, height - 1)], fill=INK, width=1)
    return foot


def mask_upper(img: Image.Image, head_bounds: list[int], torso_bounds: list[int]) -> Image.Image:
    """Keep only opaque pixels inside head/torso source bounds so limbs stay independent."""
    hx0, hy0, hx1, hy1 = head_bounds
    tx0, ty0, tx1, ty1 = torso_bounds
    out = Image.new("RGBA", img.size, (0, 0, 0, 0))
    px = img.load()
    opx = out.load()
    for y in range(img.height):
        for x in range(img.width):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            in_head = hx0 <= x < hx1 and hy0 <= y < hy1
            in_torso = tx0 <= x < tx1 and ty0 <= y < ty1
            if in_head or in_torso:
                opx[x, y] = (r, g, b, a)
    return out


def build_direktur(cell: Image.Image, parts: dict) -> tuple[Image.Image, Image.Image, Image.Image]:
    pose = Image.new("RGBA", cell.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(pose)
    hair_dark = (62, 43, 38, 255)
    hair_mid = (96, 67, 56, 255)
    hair_grey = (134, 114, 104, 255)
    skin_shadow = (165, 107, 74, 255)
    shirt_dark = (158, 145, 121, 255)
    shirt_mid = (205, 192, 165, 255)
    shirt_hi = (231, 220, 195, 255)
    belt_dark = (52, 36, 29, 255)
    belt_mid = (94, 65, 48, 255)
    trousers_dark = (55, 39, 34, 255)
    trousers_mid = (79, 57, 48, 255)

    # Rear neatly combed grey-brown hair & collar/nape
    draw.polygon([(35, 15), (40, 10), (48, 10), (53, 14), (54, 22), (52, 30), (47, 34), (39, 34), (35, 27)], fill=INK)
    draw.polygon([(36, 16), (41, 12), (47, 12), (51, 15), (52, 22), (50, 29), (46, 32), (40, 32), (37, 26)], fill=hair_dark)
    draw.polygon([(38, 15), (42, 13), (47, 13), (49, 16), (50, 22), (47, 27), (41, 27), (38, 22)], fill=hair_mid)
    for y in (16, 20, 24):
        draw.line([(39, y), (48, y + 1)], fill=hair_grey, width=1)
    draw.rectangle((41, 32, 48, 36), fill=skin_shadow)

    # Contoured rear safari field shirt with back yoke, center box pleat & belt
    draw.polygon([(33, 36), (56, 36), (61, 45), (59, 66), (57, 77), (33, 77), (31, 65), (30, 46)], fill=INK)
    draw.polygon([(34, 37), (55, 37), (59, 45), (57, 64), (33, 64), (32, 46)], fill=shirt_mid)
    draw.polygon([(36, 38), (53, 38), (55, 45), (34, 45)], fill=shirt_hi)
    draw.line([(34, 46), (57, 46)], fill=shirt_dark, width=1)
    draw.line([(45, 46), (45, 63)], fill=shirt_dark, width=2)
    draw.line([(47, 47), (47, 62)], fill=shirt_hi, width=1)
    draw.rectangle((33, 62, 57, 65), fill=belt_dark)
    draw.line([(34, 63), (56, 63)], fill=belt_mid, width=1)
    draw.polygon([(33, 66), (57, 66), (56, 76), (34, 76)], fill=trousers_dark)
    draw.rectangle((35, 67, 55, 74), fill=trousers_mid)
    draw.line([(45, 67), (45, 75)], fill=INK, width=1)

    upper = mask_upper(pose, parts["head"]["sourceBounds"], parts["torso"]["sourceBounds"])
    fl = make_rear_foot(13, 9, 7, loafer=True)
    fr = make_rear_foot(21, 9, 15, loafer=True)
    return upper, fl, fr


def build_kinasih(cell: Image.Image, parts: dict) -> tuple[Image.Image, Image.Image, Image.Image]:
    pose = Image.new("RGBA", cell.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(pose)
    hair_ink = (42, 25, 27, 255)
    hair_dark = (58, 37, 36, 255)
    hair_mid = (84, 56, 51, 255)
    hair_hi = (109, 76, 66, 255)
    tunic_dark = (72, 82, 48, 255)
    tunic_mid = (126, 138, 84, 255)
    tunic_hi = (165, 174, 114, 255)
    sash_dark = (94, 63, 43, 255)
    sash_mid = (146, 102, 69, 255)
    skirt_dark = (68, 56, 48, 255)
    skirt_mid = (104, 88, 74, 255)
    skirt_hi = (149, 129, 106, 255)

    # Full wavy dark back hair draping softly over olive shoulders
    draw.polygon([(35, 15), (43, 10), (52, 11), (59, 18), (61, 35), (56, 50), (47, 53), (37, 50), (33, 34)], fill=hair_ink)
    draw.polygon([(37, 16), (44, 12), (51, 13), (57, 19), (58, 35), (54, 48), (46, 50), (38, 47), (35, 34)], fill=hair_dark)
    draw.polygon([(39, 17), (45, 14), (52, 17), (55, 28), (52, 42), (45, 44), (39, 38)], fill=hair_mid)
    for y in (20, 28, 36):
        draw.line([(40, y), (52, y + 2)], fill=hair_hi, width=1)

    # Contoured olive tunic + sash + flared batik skirt
    draw.polygon([(34, 48), (58, 48), (63, 72), (61, 82), (33, 82), (32, 71)], fill=INK)
    draw.polygon([(35, 50), (57, 50), (61, 71), (59, 80), (34, 80), (33, 70)], fill=tunic_mid)
    draw.polygon([(38, 51), (54, 51), (56, 73), (37, 73)], fill=tunic_hi)
    draw.line([(47, 51), (47, 78)], fill=tunic_dark, width=1)
    draw.rectangle((33, 74, 60, 77), fill=sash_dark)
    draw.line([(35, 75), (59, 75)], fill=sash_mid, width=1)
    draw.polygon([(33, 78), (60, 78), (62, 103), (32, 103)], fill=INK)
    draw.polygon([(34, 79), (59, 79), (60, 101), (34, 101)], fill=skirt_mid)
    for px in range(37, 58, 6):
        draw.line([(px, 83), (px + 2, 86)], fill=skirt_hi, width=1)
        draw.line([(px + 1, 92), (px + 3, 95)], fill=skirt_dark, width=1)
    draw.line([(34, 99), (60, 99)], fill=skirt_dark, width=2)

    upper = mask_upper(pose, parts["head"]["sourceBounds"], parts["torso"]["sourceBounds"])
    fl = make_rear_foot(18, 8, 7, loafer=False)
    fr = make_rear_foot(18, 8, 12, loafer=False)
    return upper, fl, fr


def build_danu(cell: Image.Image, parts: dict) -> tuple[Image.Image, Image.Image, Image.Image]:
    pose = Image.new("RGBA", cell.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(pose)
    hat_dark = (118, 76, 44, 255)
    hat_mid = (182, 134, 83, 255)
    hat_hi = (218, 173, 118, 255)
    hair_dark = (52, 34, 33, 255)
    tunic_dark = (53, 80, 86, 255)
    tunic_mid = (79, 114, 118, 255)
    tunic_hi = (109, 146, 146, 255)
    strap_dark = (88, 60, 39, 255)
    strap_mid = (138, 99, 64, 255)

    # Full woven conical straw caping hat seen from rear + hair nape below brim
    draw.polygon([(46, 9), (66, 20), (67, 26), (54, 33), (37, 33), (26, 25), (29, 19)], fill=INK)
    draw.polygon([(46, 11), (63, 20), (64, 25), (53, 31), (38, 31), (28, 24), (31, 19)], fill=hat_mid)
    draw.polygon([(46, 12), (57, 20), (52, 26), (39, 26), (34, 19)], fill=hat_hi)
    for ring_y in (17, 22, 27):
        draw.arc((30, ring_y - 4, 62, ring_y + 4), 10, 170, fill=hat_dark, width=1)
    draw.polygon([(37, 32), (54, 32), (52, 39), (39, 39)], fill=INK)
    draw.rectangle((39, 33, 52, 38), fill=hair_dark)

    # Rear slate-teal hooded tunic + diagonal satchel strap
    draw.polygon([(33, 40), (59, 40), (61, 75), (59, 77), (34, 77), (32, 74)], fill=INK)
    draw.polygon([(34, 41), (58, 41), (59, 74), (34, 74)], fill=tunic_mid)
    draw.polygon([(37, 42), (55, 42), (56, 68), (37, 68)], fill=tunic_hi)
    draw.line([(37, 42), (56, 72)], fill=strap_dark, width=4)
    draw.line([(38, 42), (56, 70)], fill=strap_mid, width=2)
    draw.line([(35, 42), (57, 42)], fill=tunic_dark, width=2)
    draw.line([(34, 72), (59, 72)], fill=tunic_dark, width=2)

    upper = mask_upper(pose, parts["head"]["sourceBounds"], parts["torso"]["sourceBounds"])
    fl = make_rear_foot(12, 9, 6, loafer=False)
    fr = make_rear_foot(18, 8, 10, loafer=False)
    return upper, fl, fr


def build_cempaka(cell: Image.Image, parts: dict) -> tuple[Image.Image, Image.Image, Image.Image]:
    pose = Image.new("RGBA", cell.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(pose)
    hair_dark = (49, 31, 32, 255)
    hair_mid = (79, 51, 47, 255)
    band_dark = (141, 78, 49, 255)
    band_mid = (196, 120, 77, 255)
    shirt_mid = (219, 198, 166, 255)
    shirt_hi = (238, 222, 193, 255)
    apron_dark = (115, 73, 44, 255)
    apron_mid = (166, 109, 70, 255)
    apron_hi = (196, 139, 92, 255)

    # Rounded back hair under terracotta bandana + knot bow
    draw.polygon([(34, 14), (44, 10), (55, 12), (61, 20), (62, 34), (56, 42), (37, 42), (32, 32)], fill=INK)
    draw.polygon([(36, 15), (44, 12), (54, 14), (59, 20), (59, 33), (55, 40), (38, 40), (34, 31)], fill=hair_dark)
    draw.polygon([(38, 18), (45, 16), (53, 18), (55, 33), (39, 33)], fill=hair_mid)
    draw.polygon([(36, 16), (55, 16), (57, 21), (35, 21)], fill=band_dark)
    draw.line([(37, 18), (55, 18)], fill=band_mid, width=2)
    draw.rectangle((45, 19, 50, 24), fill=band_mid)

    # Cream tunic shirt + crossed brown apron straps & apron skirt
    draw.polygon([(33, 41), (60, 41), (63, 72), (64, 101), (32, 101), (32, 72)], fill=INK)
    draw.polygon([(34, 43), (59, 43), (61, 73), (33, 73)], fill=shirt_mid)
    draw.rectangle((37, 44, 56, 68), fill=shirt_hi)
    draw.line([(38, 43), (56, 68)], fill=apron_dark, width=4)
    draw.line([(56, 43), (38, 68)], fill=apron_dark, width=4)
    draw.line([(39, 43), (55, 67)], fill=apron_mid, width=2)
    draw.line([(55, 43), (39, 67)], fill=apron_mid, width=2)
    draw.polygon([(33, 70), (61, 70), (63, 99), (33, 99)], fill=apron_mid)
    draw.rectangle((37, 74, 58, 94), fill=apron_hi)
    draw.rectangle((34, 69, 60, 73), fill=apron_dark)
    draw.rectangle((44, 71, 51, 76), fill=apron_dark)
    draw.line([(34, 97), (61, 97)], fill=apron_dark, width=2)

    upper = mask_upper(pose, parts["head"]["sourceBounds"], parts["torso"]["sourceBounds"])
    fl = make_rear_foot(14, 8, 7, loafer=False)
    fr = make_rear_foot(22, 7, 15, loafer=False)
    return upper, fl, fr


def main() -> None:
    source = Image.open(SOURCE).convert("RGBA")
    rigs = json.loads(RIGS_JSON.read_text())
    specs = [
        ("npc_direktur_cakrawala", "direktur", build_direktur),
        ("npc_kid_kinasih", "kinasih", build_kinasih),
        ("npc_kid_danu", "danu", build_danu),
        ("npc_kid_cempaka", "cempaka", build_cempaka),
    ]
    for resident_id, stem, builder in specs:
        profile = rigs["people"][resident_id]
        cx, cy, cw, ch = profile["sourceCell"]
        cell = source.crop((cx, cy, cx + cw, cy + ch))
        upper, fl, fr = builder(cell, profile["parts"])
        upper.save(OUT_DIR / f"{stem}-rear-upper.png", optimize=False)
        fl.save(OUT_DIR / f"{stem}-rear-foot-left.png", optimize=False)
        fr.save(OUT_DIR / f"{stem}-rear-foot-right.png", optimize=False)
        print(f"authored {resident_id}: upper={upper.size} fl={fl.size} fr={fr.size}")


if __name__ == "__main__":
    main()
