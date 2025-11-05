#!/usr/bin/env python3
"""
Generate app icon for Run Along app
A simple but professional icon featuring running figures
"""

from PIL import Image, ImageDraw
import math

def create_app_icon():
    # Create a 1024x1024 image with a gradient background
    size = 1024
    img = Image.new('RGB', (size, size))
    draw = ImageDraw.Draw(img)

    # Create a gradient background (blue to teal)
    for y in range(size):
        # Gradient from blue (#2196F3) to teal (#00BCD4)
        ratio = y / size
        r = int(33 + (0 - 33) * ratio)
        g = int(150 + (188 - 150) * ratio)
        b = int(243 + (212 - 243) * ratio)
        draw.rectangle([(0, y), (size, y + 1)], fill=(r, g, b))

    # Draw rounded rectangle background for better contrast
    margin = 80
    corner_radius = 120
    draw.rounded_rectangle(
        [(margin, margin), (size - margin, size - margin)],
        radius=corner_radius,
        fill=(255, 255, 255, 30)
    )

    # Draw running figure (simplified human figure in motion)
    center_x = size // 2
    center_y = size // 2

    # Figure 1 (front runner) - white
    fig1_x = center_x - 100
    fig1_y = center_y + 50
    draw_running_figure(draw, fig1_x, fig1_y, (255, 255, 255), 1.2)

    # Figure 2 (behind) - slightly transparent white
    fig2_x = center_x + 120
    fig2_y = center_y + 30
    draw_running_figure(draw, fig2_x, fig2_y, (255, 255, 255), 1.0, alpha=200)

    # Add motion lines for speed effect
    for i in range(3):
        y_pos = center_y - 150 + i * 60
        line_start = 200
        line_end = 400
        thickness = 12 - i * 2
        draw.rounded_rectangle(
            [(line_start, y_pos), (line_end, y_pos + thickness)],
            radius=thickness // 2,
            fill=(255, 255, 255, 150)
        )

    # Save the icon
    img.save('/media/shared/personalProjects/run_along/assets/icon.png', 'PNG')
    print("Icon generated successfully at assets/icon.png")

def draw_running_figure(draw, x, y, color, scale=1.0, alpha=255):
    """Draw a simplified running figure"""
    s = scale

    # Create overlay for alpha transparency
    if alpha < 255:
        color = (*color[:3], alpha)

    # Head (circle)
    head_radius = int(40 * s)
    draw.ellipse(
        [(x - head_radius, y - 160 * s),
         (x + head_radius, y - 80 * s)],
        fill=color
    )

    # Body (rounded rectangle, leaning forward)
    body_width = int(35 * s)
    body_height = int(120 * s)
    body_points = [
        (x - body_width, y - 70 * s),
        (x + body_width + 20 * s, y + body_height - 70 * s)
    ]
    draw.rounded_rectangle(body_points, radius=int(20 * s), fill=color)

    # Front leg (forward, bent)
    leg_width = int(28 * s)
    # Thigh
    draw.rounded_rectangle(
        [(x + 10 * s, y + 40 * s),
         (x + 40 * s, y + 110 * s)],
        radius=int(15 * s),
        fill=color
    )
    # Calf
    draw.rounded_rectangle(
        [(x + 50 * s, y + 90 * s),
         (x + 75 * s, y + 170 * s)],
        radius=int(12 * s),
        fill=color
    )

    # Back leg (extended behind)
    draw.rounded_rectangle(
        [(x - 50 * s, y + 30 * s),
         (x - 20 * s, y + 100 * s)],
        radius=int(15 * s),
        fill=color
    )
    draw.rounded_rectangle(
        [(x - 80 * s, y + 90 * s),
         (x - 50 * s, y + 130 * s)],
        radius=int(12 * s),
        fill=color
    )

    # Front arm (forward)
    draw.rounded_rectangle(
        [(x + 30 * s, y - 40 * s),
         (x + 60 * s, y + 10 * s)],
        radius=int(10 * s),
        fill=color
    )

    # Back arm (backward)
    draw.rounded_rectangle(
        [(x - 40 * s, y - 10 * s),
         (x - 10 * s, y + 30 * s)],
        radius=int(10 * s),
        fill=color
    )

if __name__ == '__main__':
    create_app_icon()
