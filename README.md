# MITRA — BEYOND REALITY

Milestone 0.17: save and load your journey locally, including your current dimension and position.

## Current prototype
- Procedurally generated terrain chunks around the player; nearby chunks stream in as the player explores.
- Third-person player controller with keyboard movement and jump.
- On-screen touch D-pad and jump button for Android touchscreens.
- Animated glowing dimensional gate landmark, cinematic sky and lighting.
- Press E / ENTER near the gate to travel to a newly seeded dimension.
- Story intro and mission briefing appear when a new game starts.
- Story transmissions react to beacon recovery and travel into a new dimension.
- Floating islands drift gently above the terrain in every dimension.
- Luminous sky anchors rotate as distant landmarks.
- Three ancient discovery sites appear in every dimension; approach them to recover clues and reveal story fragments.
- Discovery progress is tracked during the current dimension session.
- A looping day/night cycle shifts the sky, sunlight direction, colour and ambient brightness.
- Periodic rain uses lightweight GPU particles and follows the player during exploration.
- Six glowing alien creatures roam or hover around each dimension; they gently react when the player approaches.
- A lightweight bioluminescent flora patch adds softly swaying alien plants, luminous petals and subtle pulsing glow lights to every dimension.
- Crystal-tree groves add luminous prism crowns and softly swaying branches.
- Three floating nature islands per dimension carry glowing crystals and alien vegetation; islands gently drift and rotate.
- Ancient civilization sites appear in each dimension: a First Archive, a Lost Temple and a sealed underground vault hatch.
- Approaching each ancient site reveals its story signal and brightens its central energy core.
- Press E / ENTER near the sealed vault to enter a separate underground chamber with crystal formations, a central energy heart and an exit ring; press E / ENTER near the ring to return to the surface.
- Save and load controls store the current dimension and player position in the device's local Godot user data folder.
- Approach an undiscovered creature and press E / ENTER to establish a friendly lifeform link; each creature can be linked once per dimension.
- First mission objective: locate and collect the glowing green signal beacon.
- Godot 4 Compatibility renderer for an Android + desktop starting point.

## Controls
- Desktop: W/A/S/D or arrow keys to move; Space to jump.
- Touchscreen: responsive on-screen directional buttons, JUMP and ENTER near the gate; drag on the right side of the screen to orbit the camera.
- Desktop: hold the right mouse button and move the mouse to orbit the camera.
- Save / load: use the on-screen SAVE and LOAD buttons, or press F5 to save and F9 to load on desktop.

## Run
1. Install Godot 4.3 or newer.
2. Open `project.godot` in Godot.
3. Press F6/F5 to run the prototype.

## Next milestones
1. Persist discovery progress and expand the underground civilization.
2. Add terrain LOD and performance profiling.
3. Configure Android APK and desktop exports after testing on target devices.

This is an early prototype, not a finished game. The world is streamed in finite chunks around the player; it is not literally infinite yet. Android and PC exports still need to be configured and tested.
