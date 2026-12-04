# Games

For games and the tools built alongside them. Applies when the project's platforms include `game`. List it alongside the platform the game runs on, such as `frontend`, `mac` or `iOS`.

## Art style

- Games that don't aim for a realistic look can be low poly.
- 3D games that aim for a realistic look follow [Realistic 3D](#realistic-3d).

## Realistic 3D

Applies only when the game is 3D and aims for a realistic look. Low poly, stylized and 2D games skip this section.

- Humans are anatomically correct and proportionate.
- Replace flat, evenly distributed illumination with physically accurate, environment-driven lighting.
- Most of the illumination comes from actual, physically plausible light sources within the environment, such as windows, lamps, ceiling fixtures or sunlight.
  - Use motivated lighting: the direction, intensity, color temperature and softness of the light match its source.
  - Avoid arbitrary studio lighting, excessive ambient illumination, or invisible light sources with no environmental justification.
- Simulate realistic light falloff, indirect bounced lighting, global illumination, ambient occlusion and contact shadows. Let areas that receive less light stay naturally darker rather than artificially lighting every surface.
- Emphasize three-dimensional form through gradual tonal transitions, natural shadow gradients, physically based material shading, variable surface roughness, realistic specular highlights, subtle microtexture, and subsurface scattering where appropriate.
- Eliminate any visible empty space, exposed 3D viewport or artificial void in the background.
  - The environment extends beyond the camera's field of view, with no visible scene boundaries, unfinished geometry or exposed world background.
  - Create a continuous, spatially believable environment with natural depth, perspective and atmospheric separation.
- The subject and its surroundings share consistent lighting, reflections, shadows and color temperature.
- Avoid uniform brightness, excessive smoothing, artificial glossiness, and unnaturally perfect surfaces.
- Preserve the original geometry, proportions, colors and anatomical characteristics.
- The final result should resemble a photograph captured within a real, physically existing environment rather than a computer-generated model placed inside a virtual scene.
