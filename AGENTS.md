# PixelLab

- Read the PixelLab API key from `PIXELLAB_API_KEY` in the project `.env`. Never print or disclose its value.
- After each PixelLab generation or edit, report the generations charged and the remaining balance. Check the actual charge and balance when available; never reveal the key value.
- For buildings and other world sprites, include the project's existing camera perspective explicitly in PixelLab prompts: straight-on, front-facing 2D game view, horizontal front facade, with the roof visible from slightly above; no isometric, diagonal, or three-quarter side view. Use a suitable in-game image as a composition or style reference when possible, and inspect the output before integrating it. Prompting alone does not guarantee the correct perspective.
