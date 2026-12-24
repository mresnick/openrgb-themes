# OpenRGB themes

Animated lighting themes for [OpenRGB](https://openrgb.org)'s Effects plugin. Each theme is one
GLSL shader that paints a picture across your whole setup through the Visual Map plugin, so
every device shows its own part of one scene.

| Theme | Look |
|---|---|
| Aurora | Slow green and violet curtains drifting across |
| Breathing Palette | A calm violet, blue and pink gradient that gently breathes; its colours are at the top of the file |
| Candy Cane | Slanted red, white and green stripes drifting past, with soft snow sparkles |
| Christmas Lights | Strings of coloured bulbs with a gentle twinkle |
| Ember | Smouldering reds with sparks drifting upwards |
| Indigo Tide | Thick blue and purple waves rolling across each other |
| Lava Lamp | Warm blobs rising, merging and sinking |
| Matrix Rain | Green streaks falling down |
| Nebula | Purple and blue gas clouds with twinkling stars |
| Ocean | Teal water with a moving web of light |
| Prism | Soft rainbow bands slowly folding |
| Synthwave | A striped sunset over a scrolling neon grid |

## Install

Copy the `.glsl` files from `themes` to the Effects plugin's shader folder:

```
%APPDATA%\OpenRGB\plugins\settings\effect-shaders        (Windows)
~/.config/OpenRGB/plugins/settings/effect-shaders         (Linux)
```

Create the folder if it doesn't exist. Then in OpenRGB:

1. Effects tab → add a **Shaders** effect and select your Visual Map's zone (for example "Case").
2. Pick a theme from the effect's shader list.
3. Set the effect's width and height to your Visual Map's grid size, so the picture covers it
   exactly. Speed 1000 runs the themes at their intended pace (`iTime` in seconds).
4. Start it, and save a profile to switch back to it later.

Notes, as of OpenRGB 1.1 with Effects plugin 1.1:

- The Shaders effect can crash OpenRGB when it starts during OpenRGB's own startup. Don't
  launch OpenRGB with a theme profile (`--profile Aurora`); start with another profile and
  switch to a theme once it's running. Switching while it runs has been reliable.
- The Visual Map loads every file in its `virtual-controllers` folder as a device. Keep backups
  of a map elsewhere: a second copy of a map makes the crash above certain.

## Writing a theme

Themes are Shadertoy-style: define `mainImage(out vec4 fragColor, in vec2 fragCoord)`, with
`iResolution`, `iTime` and the plugin's `HSVToRGB(vec3)` available. The plugin compiles them
as GLSL 1.10 by default, so write float literals (`1.0`, not `1`), avoid `uint`, bitwise
operators and newer built-ins, and don't use `sin()`-based hashes on large numbers: GPUs
evaluate them imprecisely and the noise shows seams. `fragCoord.y` grows upwards, and the top of
the picture lands at the top of the Visual Map.

The picture is tiny (one pixel per LED), so broad shapes and slow motion read best.

## Preview

`preview` renders a theme offscreen on the GPU (wgpu), with no window, to PNG frames:

```
cd preview
cargo run --release -- "../themes/Aurora.glsl" out 7 15
```

That writes 7 s at 15 fps of a 176 x 69 grid, enlarged 4x, to `out\f-0000.png`... and prints
the average colour. It exits with the compiler's message if the shader doesn't compile. It
accepts newer GLSL than the plugin does, so it catches mistakes but can't promise the plugin
will compile a theme. Join the frames into a video with any encoder (for example mpv:
`mpv "mf://out/f-*.png" --mf-fps=15 --o=aurora.mp4`).

## License

MIT (see `LICENSE`).
