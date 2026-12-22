# Games

For games and the tools built alongside them. Applies when the project's platforms include `game`. List it alongside the platform the game runs on, such as `frontend`, `mac` or `iOS`.

## Art style

- Every 3D game strictly follows [Realistic 3D](#realistic-3d), whether it aims for photorealism or a stylized look. No 3D game is low poly.
- 2D games skip the Realistic 3D section.
- Every part of the game holds to one consistent look: models, textures, lighting, UI, effects, animation and sound all belong to the same world.

## Play and feel

Applies to every game.

- Input feels immediate. The game responds to an input on the next frame it can, and input-to-screen latency stays under 100ms. Never drop or queue inputs so the player acts late.
- Every action gives feedback the player can see or hear: a hit, a pickup, damage, a blocked move, a failed action.
- Controls can be remapped, and the game supports keyboard and mouse, game controllers and touch where its platforms have them. On-screen prompts match the device the player is using.
- The frame rate stays steady at the target (at least 60 fps on the target hardware, or 30 fps for a deliberately cinematic game) with no stutters during play. Loading, streaming and shader compilation happen out of the player's way.
- Simulation runs on a fixed timestep, so speed, physics and difficulty don't change with frame rate.
- Progress is never lost: the game saves automatically at sensible points, saves are written so a crash or power loss mid-save can't corrupt them, and quitting keeps the player's place.
- Pausing stops everything that can hurt the player. Settings for graphics, audio, controls, subtitles and accessibility are reachable from the pause menu.
- Accessibility: subtitles with speaker names, adjustable text size, colorblind-safe cues (never color alone), options to reduce camera shake, flashing and motion blur, and difficulty or assist options where the game has challenge.
- The player always knows what to do next and why they failed. Teach mechanics by play rather than walls of text.

## Safe spawning

Applies to every game, 2D or 3D.

- When the player spawns, respawns, loads a save or arrives through a teleport or level transition, no enemy or hazard that can hurt them is within range: not within its attack, weapon or detection range, and not able to reach them before they can see it and react.
- That covers ranged attackers with a line of sight, enemies that can close the gap in a few seconds, and environmental hazards such as fire, falls, traps and damaging terrain.
- Pick or move the spawn point so it is safe. If no safe spot exists, hold enemies back, keep them unaware, or give the player a short period of protection that is shown clearly and ends once they act.
- Enemies never spawn within range of the player either, and never in plain view.
- Tests check spawn and respawn points against enemy and hazard ranges, including after enemies have moved during play.

## 3D collision

Applies to every 3D game, realistic or not.

### No clipping

- Characters, objects and the camera never pass partly into walls, floors, ceilings, terrain or each other.
- Collision shapes match the visible geometry closely enough that nothing visibly sinks in or floats above a surface. Feet rest on the ground, held items stay in hands, and objects resting on a table sit on its top.
- Animations, equipment and clothing don't poke through a character's own body or through what it touches. Long items (weapons, capes, hair) collide with or are shaped to avoid the body and nearby walls.
- The camera never shows the inside of a wall or a character. It pulls in, slides along the obstacle or fades what's in the way instead.
- Fast-moving objects use continuous collision detection so they can't tunnel through thin walls between frames.

### No invisible barriers

- Anything that blocks movement looks like it would: a wall, fence, cliff, railing, deep water, dense foliage or a closed door.
- A region the player can see but can't enter is bounded by something visible and believable, not an invisible wall in open space.
- Collision covers what's visible and nothing more. A small rock, a low step or a gap that looks passable is passable; a doorway that looks open is open.
- Level edges are hidden by the world itself (terrain, buildings, water), never by an unexplained stop.

### No traveling through objects

- Characters, projectiles, vehicles and physics objects never pass through solid objects, including thin ones such as doors, fences and floors.
- Passing through is allowed only when the design intends it, such as a ghost, a portal or a scripted transition, and then it is shown clearly as intended.
- Spawning, teleporting and respawning never place anything inside another object. If a spot is blocked, move to the nearest clear spot.
- Physics objects that end up overlapping are pushed apart smoothly, never launched or left stuck.
- Tests cover collision at the edges where it usually fails: corners, slopes, stairs, moving platforms, high speeds and low frame rates.

## Realistic 3D

Applies to every 3D game. Only 2D games skip this section.

The goal is to turn a visibly computer-generated 3D environment into a photorealistic, physically believable representation of reality.

The [Party Assets realistic 3D guide](https://partyassets.dancepartygames.com/guides/realistic-3d) is required reading and required practice for every 3D game. It spells this section out as checks: textures on nearly every surface, what each material must show, real-world sizes, real lighting and shadows, and the scene audit and screenshot review to pass before shipping. Read it before any visual work, from the site or through the Party Assets MCP connector (the resource of the same URI), and follow it alongside the rules below.

### Lighting and illumination

- Replace flat, evenly distributed illumination with physically accurate, environment-driven lighting. Most of the illumination comes from actual, physically plausible light sources, such as windows, lamps, ceiling fixtures or sunlight.
- Use motivated lighting with realistic direction, intensity, color temperature, diffusion and falloff.
- Simulate global illumination, indirect light bouncing, ambient occlusion and contact shadows. Let naturally unlit areas stay darker.
- Avoid arbitrary light sources and excessive ambient illumination.

### Geometry and shapes

- Eliminate visibly polygonal, blocky, overly square or geometrically simplistic forms. Increase geometric resolution where necessary and add smooth curvature, refined silhouettes, rounded transitions and subtle edge beveling.
- Avoid perfectly sharp 90-degree edges unless physically appropriate. Add realistic edge radii, minor geometric irregularities, organic asymmetry and subtle surface deformation.
- Even manufactured objects show realistic construction details, seams, joints and material thickness.
- Humans are anatomically correct and proportionate.
- Preserve the intended proportions and structural integrity of objects while eliminating the artificial look of primitive 3D geometry.

### Textures and materials

- Replace flat colors and uniform materials with detailed, physically based textures, with nuanced variation in color, roughness, reflectivity and surface depth.
- Use high-resolution, multiscale textures with fine grain, microgeometry, normal mapping and displacement mapping where appropriate. Materials respond differently to light according to their physical properties.
- Add material-specific characteristics such as wood grain, fabric fibers, skin pores, paint irregularities, metal imperfections and subtle surface abrasions.
- Avoid visibly repetitive texture patterns, stretched textures and unnaturally smooth surfaces.

### Texture scale, repetition and surface variation

- Textured surfaces never show easily recognizable repeating patterns, visible texture tiling, identical markings or predictable procedural noise.
- Keep texture scale physically accurate relative to each object's dimensions. Wood grain, stone formations, fabric fibers, concrete pores and other material characteristics appear at their natural real-world size. Avoid oversized, undersized, stretched or disproportionately scaled textures.
- Add surface variation across multiple spatial scales:
  - Macro-scale: broad, subtle variations in coloration, weathering and material composition.
  - Medium-scale: irregular grain, markings, imperfections and surface characteristics.
  - Micro-scale: fine pores, fibers, scratches and microscopic roughness.
- Use stochastic texture sampling, randomized UV offsets, texture blending and non-repeating material variations to eliminate recognizable patterns and visible texture boundaries.
- Large, flat surfaces never look visually uniform or artificially featureless. Add subtle variations in roughness, reflectivity, coloration and surface normals without compromising their intended material characteristics.
- Natural lighting, indirect illumination, shadow gradients, reflections and environmental occlusion further break up visual uniformity. Lighting interacts with the texture rather than simply lighting it evenly.
- Don't bake artificial shadows or highlights into base-color textures. Surface shading responds dynamically to actual environmental light sources.
- The viewer should perceive a continuous, naturally varied physical material rather than a repeating image applied to a geometric surface. All variations stay subtle, physically plausible and free of obvious procedural patterns.

### Nuance and imperfections

- Add subtle, naturally occurring imperfections throughout the scene where they fit the context: minor discoloration, unevenness, creases, wrinkles, scratches, edge wear, fingerprints, dust and other signs of physical existence.
- Avoid excessive symmetry, perfectly aligned objects, identical repeated elements, uniform surface finishes and mathematically perfect shapes. Add small, believable variations in position, orientation, scale and material appearance.
- Keep imperfections subtle and contextually appropriate rather than making everything look dirty, damaged or aged.

### Environment and spatial depth

- Eliminate any visible empty space, exposed 3D viewport, artificial void or unfinished background geometry. The environment extends naturally beyond the camera's field of view, with no visible scene boundaries.
- Create a continuous, spatially believable environment with realistic perspective, depth, occlusion and atmospheric separation.
- All objects share consistent environmental lighting, reflections and shadows.

### Final visual quality

- Avoid the look of a video game, low poly model, architectural mockup, plastic figurine or artificially rendered scene.
- Prioritize subtlety, physical accuracy, organic variation, material richness and photographic realism. Every surface and object has the visual complexity and nuanced imperfections found in the physical world.
- The final result should be visually indistinguishable from a photograph captured in a real, physically existing environment.

## Realistic behavior

Applies to every 3D game and to 2D games that aim for a realistic look, alongside the visual rules above. Realistic visuals with floaty physics, robotic movement or flat sound still look fake, so how things move, sound and behave must match how they look.

### Physics

- Objects have plausible mass, weight and inertia. Heavy things are slow to start and stop; light things are easily moved and settle quickly.
- Gravity, friction, bounce and drag match the material: wood thuds, metal rings and rebounds, cloth folds and drapes, liquids splash and pool.
- Momentum carries through: vehicles skid, lean and roll with weight transfer; characters can't stop or turn instantly at speed.
- Objects come to rest naturally. No jittering, endless sliding, sinking or objects balanced in impossible positions.
- Destruction and deformation follow the material: glass shatters, wood splinters, metal dents and bends, fabric tears.
- Cloth, hair, foliage and water react to movement, wind and contact.

### Animation and movement

- Characters move with real weight: anticipation before an action, follow-through after it, and natural acceleration and deceleration.
- Feet plant on the ground without sliding, and adapt to slopes, stairs and uneven terrain. Hands reach and grip what they hold.
- Transitions between animations blend smoothly, never snapping from one pose to another.
- Movement speed matches the animation: stride length and footfalls line up with ground speed.
- Avoid perfectly repeated cycles. Idle motion includes breathing, weight shifts and small variations, and repeated actions vary slightly each time.
- Faces show emotion with believable eye movement, blinking and lip sync matched to speech.
- Turning, starting and stopping follow the body's limits rather than rotating on the spot.

### Camera

- The camera behaves like a real camera or a real person's view: plausible lens focal length, depth of field, exposure that adapts to bright and dark areas, and motion blur at natural shutter speeds.
- Camera movement has weight and smoothing. It never snaps, jitters or clips into geometry.
- Lens effects (flare, chromatic aberration, grain, vignetting) stay subtle and physically motivated, and can be turned down in settings.

### Audio

- Every visible event that would make a sound makes one: footsteps on each surface type, impacts by material, cloth movement, and machinery.
- Sound is positioned in 3D space, falls off with distance, and is muffled or reflected by walls, rooms and obstacles. Indoor spaces have reverb that fits their size and materials.
- Ambient sound fills the world: wind, distant traffic, birds, room tone. Silence is used only on purpose.
- Repeated sounds use several variations with slight pitch and volume changes so they never sound identical.
- Sound and picture stay in sync.

### Characters and behavior

- Characters act with believable motivation: they react to what they see and hear, remember recent events and pursue goals instead of standing in place.
- They navigate naturally: avoid each other and obstacles, take sensible paths, open doors, and never walk into walls or get stuck.
- Crowds vary in appearance, clothing, height, build, speed and behavior. No identical twins standing side by side.
- Characters react to the player and the world: they look toward sounds, flinch at danger, shelter from rain and respond to changes in lighting or weather.
- Enemies and opponents make human-like mistakes and use cover, flanking and retreat rather than perfect aim or charging blindly.

### World

- Time of day and weather, where the game has them, change lighting, shadows, surfaces (wet, snowy, dusty), sound and character behavior together.
- The world shows that people live in it: wear on frequently used paths, objects placed by use rather than in neat rows, and signs of recent activity.
- Scale is real-world accurate: doorways, stairs, furniture, vehicles and people share consistent proportions.
- Physical changes persist: broken objects stay broken, footprints and tire tracks fade gradually, and moved objects stay where they were left, within the game's performance budget.
