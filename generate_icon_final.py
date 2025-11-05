#!/usr/bin/env python3
"""
Generate app icon matching the home screen design
Simple orange circle with running icon - matching Icons.directions_run
"""

from PIL import Image, ImageDraw

def create_adaptive_foreground():
    """Create foreground with orange runner icon"""
    size = 1024
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    center = size // 2
    orange = (252, 76, 2)  # #FC4C02

    # Draw the running figure icon (simplified directions_run style)
    scale = 1.6
    draw_simple_runner(draw, center, center, orange, scale)

    img.save('/media/shared/personalProjects/run_along/assets/icon_foreground.png', 'PNG')
    print("Foreground icon generated")

def create_full_icon():
    """Create full icon matching home screen: circle border with runner"""
    size = 1024
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    center = size // 2
    orange = (252, 76, 2)  # #FC4C02
    dark_bg = (13, 13, 13)  # #0D0D0D

    # Background - dark with slight orange tint
    bg_tint = (
        int(dark_bg[0] + (orange[0] - dark_bg[0]) * 0.1),
        int(dark_bg[1] + (orange[1] - dark_bg[1]) * 0.1),
        int(dark_bg[2] + (orange[2] - dark_bg[2]) * 0.1),
    )

    # Draw large circle background (with tint)
    circle_radius = 400
    draw.ellipse(
        [(center - circle_radius, center - circle_radius),
         (center + circle_radius, center + circle_radius)],
        fill=bg_tint
    )

    # Draw orange circle border (thick)
    border_width = 18
    draw.ellipse(
        [(center - circle_radius, center - circle_radius),
         (center + circle_radius, center + circle_radius)],
        outline=orange,
        width=border_width
    )

    # Draw the running figure in center
    scale = 1.3
    draw_simple_runner(draw, center, center, orange, scale)

    img.save('/media/shared/personalProjects/run_along/assets/icon.png', 'PNG')
    print("Full icon generated")

def draw_simple_runner(draw, x, y, color, scale=1.0):
    """
    Draw a simplified running person icon similar to Material's directions_run
    Clean, simple silhouette style
    """
    s = scale

    # Head (circle)
    head_radius = int(45 * s)
    draw.ellipse(
        [(x - head_radius, y - 160 * s),
         (x + head_radius, y - 70 * s)],
        fill=color
    )

    # Body/torso - leaning forward
    body_width = int(35 * s)
    draw.rounded_rectangle(
        [(x - body_width, y - 65 * s),
         (x + body_width, y + 50 * s)],
        radius=int(20 * s),
        fill=color
    )

    # Front leg - lifted and bent (mid-stride)
    # Upper leg
    draw.rounded_rectangle(
        [(x + 10 * s, y + 40 * s),
         (x + 45 * s, y + 120 * s)],
        radius=int(16 * s),
        fill=color
    )
    # Lower leg going forward
    draw.rounded_rectangle(
        [(x + 35 * s, y + 100 * s),
         (x + 80 * s, y + 180 * s)],
        radius=int(14 * s),
        fill=color
    )

    # Back leg - extended behind (pushing off)
    draw.rounded_rectangle(
        [(x - 45 * s, y + 35 * s),
         (x - 10 * s, y + 110 * s)],
        radius=int(16 * s),
        fill=color
    )
    draw.rounded_rectangle(
        [(x - 80 * s, y + 95 * s),
         (x - 45 * s, y + 145 * s)],
        radius=int(14 * s),
        fill=color
    )

    # Front arm - swinging forward
    draw.rounded_rectangle(
        [(x + 30 * s, y - 45 * s),
         (x + 65 * s, y + 15 * s)],
        radius=int(11 * s),
        fill=color
    )

    # Back arm - swinging backward
    draw.rounded_rectangle(
        [(x - 55 * s, y - 15 * s),
         (x - 20 * s, y + 35 * s)],
        radius=int(11 * s),
        fill=color
    )

if __name__ == '__main__':
    create_full_icon()
    create_adaptive_foreground()
    print("\nIcons generated matching home screen design!")
