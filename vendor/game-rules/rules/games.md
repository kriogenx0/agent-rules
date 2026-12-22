# Games

Rules for AI coding agents (and people) building games and the tools made alongside them. Read this file first: it says which of the other game rules apply.

## Which rules apply

| Rule | 2D game | 2D game with a realistic look | 3D game |
|---|---|---|---|
| [Play and feel](game-play.md): input, feedback, frame rate, saves, pause menu, accessibility | Yes | Yes | Yes |
| [Screen and touch](game-screen.md): full screen, safe areas, controls that don't overlap, no browser gestures | Yes | Yes | Yes |
| [Safe spawning](game-spawning.md): nothing can hurt the player where they spawn | Yes | Yes | Yes |
| [3D collision](game-collision.md): no clipping, invisible barriers or passing through objects | No | No | Yes |
| [Realistic 3D](game-realistic-3d.md): lighting, geometry, materials, textures, environment | No | No | Yes |
| [Realistic behavior](game-realistic-behavior.md): physics, animation, camera, audio, characters, world | No | Yes | Yes |

The game's own docs say whether it is 2D or 3D and, for a 2D game, whether it aims for a realistic look. If they don't say, ask before visual work.

## Art style

- Every 3D game strictly follows [Realistic 3D](game-realistic-3d.md), whether it aims for photorealism or a stylized look. No 3D game is low poly.
- Every part of the game holds to one consistent look: models, textures, lighting, UI, effects, animation and sound all belong to the same world.
