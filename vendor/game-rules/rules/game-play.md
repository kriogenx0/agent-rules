# Play and feel

Applies to every game.

- Input feels immediate. The game responds to an input on the next frame it can, and input-to-screen latency stays under 100ms. Never drop or queue inputs so the player acts late.
- Every action gives feedback the player can see or hear: a hit, a pickup, damage, a blocked move, a failed action.
- Controls can be remapped, and the game supports keyboard and mouse, game controllers and touch where its platforms have them. On-screen prompts match the device the player is using.
- The frame rate stays steady at the target (at least 60 fps on the target hardware, or 30 fps for a deliberately cinematic game) with no stutters during play. Loading, streaming and shader compilation happen out of the player's way.
- Simulation runs on a fixed timestep, so speed, physics and difficulty don't change with frame rate.
- Progress is never lost: the game saves automatically at sensible points, saves are written so a crash or power loss mid-save can't corrupt them, and quitting keeps the player's place.
- Every game has a pause menu, opened with Escape on a keyboard, the Start or Menu button on a controller, and an on-screen pause button on touch screens.
  - In a single-player game, pausing stops the game: everything that moves or can hurt the player stops until they resume.
  - In a multiplayer game, the pause menu opens but the game keeps running for everyone, including the player who opened it. Make that clear in the menu.
- Settings for graphics, audio, controls, subtitles and accessibility are reachable from the pause menu.
- Accessibility: subtitles with speaker names, adjustable text size, colorblind-safe cues (never color alone), options to reduce camera shake, flashing and motion blur, and difficulty or assist options where the game has challenge.
- The player always knows what to do next and why they failed. Teach mechanics by play rather than walls of text.
