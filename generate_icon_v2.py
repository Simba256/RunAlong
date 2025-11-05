#!/usr/bin/env python3
"""
Generate app icon for Run Along app v2
Designed specifically for adaptive icons with proper safe zones
"""

from PIL import Image, ImageDraw
import math

def create_adaptive_foreground():
    """Create foreground image for adaptive icons"""
    # Adaptive icons need 108x108dp, with safe zone in center 72x72dp
    size = 1024
    safe_zone_ratio = 72/108  # Content should be in center ~66%

    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    center = size // 2
    safe_radius = int(size * safe_zone_ratio * 0.4)  # Keep content well within safe zone

    # Draw a running person icon in the center
    # Use a simple, bold design that works at small sizes

    # Running figure - simplified and centered
    draw_centered_running_figure(draw, center, center, (255, 255, 255), 1.4)

    img.save('/media/shared/personalProjects/run_along/assets/icon_foreground.png', 'PNG')
    print("Foreground icon generated at assets/icon_foreground.png")

def create_full_icon():
    """Create a full square icon for non-adaptive launchers"""
    size = 1024
    img = Image.new('RGB', (size, size))
    draw = ImageDraw.Draw(img)

    # Create a gradient background (blue to teal)
    for y in range(size):
        ratio = y / size
        r = int(33 + (0 - 33) * ratio)
        g = int(150 + (188 - 150) * ratio)
        b = int(243 + (212 - 243) * ratio)
        draw.rectangle([(0, y), (size, y + 1)], fill=(r, g, b))

    # Draw main running figure in white
    center = size // 2
    draw_centered_running_figure(draw, center, center, (255, 255, 255), 1.4)

    # Add a subtle second figure with lower opacity to show "running together"
    # Create a semi-transparent overlay
    overlay = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    overlay_draw = ImageDraw.Draw(overlay)
    draw_centered_running_figure(overlay_draw, center + 180, center - 50, (255, 255, 255, 150), 1.0)
    img = img.convert('RGBA')
    img = Image.alpha_composite(img, overlay)
    img = img.convert('RGB')

    img.save('/media/shared/personalProjects/run_along/assets/icon.png', 'PNG')
    print("Full icon generated at assets/icon.png")

def draw_centered_running_figure(draw, x, y, color, scale=1.0):
    """Draw a bold, simplified running figure optimized for small sizes"""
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
    print("\nBoth icons generated successfully!")
