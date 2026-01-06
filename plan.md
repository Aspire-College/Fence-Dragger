Plan : Create a Game loading screen scene and the corresponding GDScript.

**Scene Structure:**

1. The root node should be a full-screen `Control` node (perhaps a `ColorRect` for a solid background color).
2. Use a `VBoxContainer` centered in the middle of the screen to organize the layout vertically.
3. **Top Element (Facts):** Inside the VBoxContainer, add a `PanelContainer` containing a `RichTextLabel`. This label will display random fantasy facts.
4. **Middle Element (Image):** Below the fact panel, add a `TextureRect`. Assign the image `image_0.png` to its texture. Ensure it's set to stretch while keeping its aspect ratio centered.
5. **Bottom Element (Loader):** Directly below the image, add a `ProgressBar` to indicate loading progress.

**GDScript Functionality:**

1. In the `_ready()` function of the root node, define an array containing at least these 5 fantasy bull facts:
* "Spectral bulls guard ancient mazes, their horns made of solidified moonlight."
* "The thunder-hoof Taurus breed can shatter castle walls with a single stampede."
* "Minotaur elders often serve as keepers of forbidden libraries in deep underground cities."
* "Crystalline-hided bulls of the shattered plains reflect magical spells back at casters."
* "The breath of an ancient Ignis Bull is not fire, but pure molten gold."


2. Randomly select one fact from this array and set the text of the `RichTextLabel` to display it.
3. Create a simulated loading process (e.g., using a timer or tween) that gradually fills the `ProgressBar` from 0% to 100% over a few seconds before transitioning to a placeholder "main menu" scene.