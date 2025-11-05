#!/usr/bin/env python3
"""
Generate app icon for Run Along app v3
Using the app's actual theme: black and orange (#FC4C02)
"""

from PIL import Image, ImageDraw

def create_adaptive_foreground():
    """Create foreground image for adaptive icons with orange runner"""
    size = 1024
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    center = size // 2

    # Draw running figure in bright orange
    orange = (252, 76, 2)  # #FC4C02
    draw_centered_running_figure(draw, center, center, orange, 1.4)

    img.save('/media/shared/personalProjects/run_along/assets/icon_foreground.png', 'PNG')
    print("Foreground icon generated at assets/icon_foreground.png")

def create_full_icon():
    """Create a full square icon with black background and orange runners"""
    size = 1024
    img = Image.new('RGB', (size, size))
    draw = ImageDraw.Draw(img)

    # Black background
    black_bg = (13, 13, 13)  # #0D0D0D from app theme
    draw.rectangle([(0, 0), (size, size)], fill=black_bg)

    # Draw subtle dark gray rounded rectangle for depth
    dark_gray = (26, 26, 26)  # #1A1A1A from app theme
    margin = 80
    corner_radius = 120
    draw.rounded_rectangle(
        [(margin, margin), (size - margin, size - margin)],
        radius=corner_radius,
        fill=dark_gray
    )

    center = size // 2
    orange = (252, 76, 2)  # #FC4C02

    # Draw main running figure in orange
    draw_centered_running_figure(draw, center - 100, center + 30, orange, 1.3)

    # Add a second figure with slight transparency to show "running together"
    overlay = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    overlay_draw = ImageDraw.Draw(overlay)
    # Second figure slightly transparent and smaller
    orange_transparent = (252, 76, 2, 180)
    draw_centered_running_figure(overlay_draw, center + 140, center - 20, orange_transparent, 1.0)

    img = img.convert('RGBA')
    img = Image.alpha_composite(img, overlay)

    # Add subtle orange glow/motion lines
    glow_overlay = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    glow_draw = ImageDraw.Draw(glow_overlay)

    # Motion lines in orange with transparency
    for i in range(3):
        y_pos = center - 150 + i * 70
        line_start = 180
        line_end = 350
        thickness = 10 - i * 2
        orange_glow = (252, 76, 2, 100 - i * 20)
        glow_draw.rounded_rectangle(
            [(line_start, y_pos), (line_end, y_pos + thickness)],
            radius=thickness // 2,
            fill=orange_glow
        )

    img = Image.alpha_composite(img, glow_overlay)
    img = img.convert('RGB')

    img.save('/media/shared/personalProjects/run_along/assets/icon.png', 'PNG')
    print("Full icon generated at assets/icon.png")

def draw_centered_running_figure(draw, x, y, color, scale=1.0):
    """Draw a bold, simplified running figure"""
    s = scale

    # Head
    head_radius = int(50 * s)
    draw.ellipse(
        [(x - head_radius, y - 180 * s),
         (x + head_radius, y - 80 * s)],
        fill=color
    )

    # Body - single rounded shape
    body_left = x - 40 * s
    body_right = x + 40 * s
    body_top = y - 75 * s
    body_bottom = y + 60 * s
    draw.rounded_rectangle(
        [(body_left, body_top), (body_right, body_bottom)],
        radius=int(25 * s),
        fill=color
    )

    # Front leg - bent forward
    # Thigh
    draw.rounded_rectangle(
        [(x + 15 * s, y + 50 * s),
         (x + 50 * s, y + 130 * s)],
        radius=int(18 * s),
        fill=color
    )
    # Calf extending forward
    draw.rounded_rectangle(
        [(x + 45 * s, y + 110 * s),
         (x + 85 * s, y + 200 * s)],
        radius=int(15 * s),
        fill=color
    )

    # Back leg - extended behind
    draw.rounded_rectangle(
        [(x - 50 * s, y + 40 * s),
         (x - 15 * s, y + 120 * s)],
        radius=int(18 * s),
        fill=color
    )
    draw.rounded_rectangle(
        [(x - 90 * s, y + 100 * s),
         (x - 50 * s, y + 150 * s)],
        radius=int(15 * s),
        fill=color
    )

    # Front arm - pumping forward
    draw.rounded_rectangle(
        [(x + 35 * s, y - 50 * s),
         (x + 70 * s, y + 20 * s)],
        radius=int(12 * s),
        fill=color
    )

    # Back arm - pumping backward
    draw.rounded_rectangle(
        [(x - 60 * s, y - 20 * s),
         (x - 25 * s, y + 40 * s)],
        radius=int(12 * s),
        fill=color
    )

if __name__ == '__main__':
    create_full_icon()
    create_adaptive_foreground()
    print("\nBoth icons generated with black and orange theme!")
