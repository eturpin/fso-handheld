# Upstream issues found while porting

Notes on problems found in FSO while porting (written as drafts for upstream issues; none have been filed). "Evidence" lists what was measured; all of it on a Mali-G31 (Allwinner H700), OpenGL ES 3.2.

## 1. GL ES renderer needs 6 render targets (patches 0003-0007)
See `design-limited-draw-buffers.md`. Mali-G31 has `GL_MAX_DRAW_BUFFERS = 4`; shaders with `location = 4/5` outputs fail to
compile and the scene framebuffer needs six attachments. The series adds `CAPABILITY_GBUFFER`, gates deferred lighting
on it, only declares the G-buffer outputs that a shader variant writes, and does not create the G-buffer attachments or
compile the G-buffer shaders where they cannot be used.

## 2. Small 2D draws serialize the CPU and GPU on Mali (patch 0008)
`gr_add_to_immediate_buffer()` writes every draw's vertices into one shared buffer with `glBufferSubData`. Mali's driver
waits for earlier draws of the frame before accepting each write.
Evidence: wall-clock sampling of the main thread put 56% of its time in `osup_sync_object_wait` (libmali); the callers
(stack scan) were `gr_add_to_immediate_buffer` in 84% of those samples. Tutorial mission: 14 FPS -> ~40 FPS with the fix
alone. Probably affects other tile-based GPUs to some degree.

## 3. Bloom cost on tile-based GPUs (patches 0009-0011)
* The bloom passes ran even with intensity 0 (Vulkan returns early).
* The blur is two iterations of an 11-tap Gaussian, vertical and horizontal, per mip level; equivalent to one iteration with
  the 21-tap kernel, and pairs of taps can share a bilinear fetch (11 fetches per pass instead of 22 for two passes).
* The bloom textures use `LINEAR_MIPMAP_LINEAR` but only whole levels are sampled; `LINEAR_MIPMAP_NEAREST` is identical and
  halves the filtering cost where trilinear costs twice as much.
Evidence (default clocks, tutorial mission, bloom on): 28 FPS -> 44-49 FPS from the mip filter alone.
Tried and not kept: packed R11G11B10F bloom textures (no gain), progressive downsample/upsample bloom (4 FPS, different
shape), fusing the composite into tone mapping (no gain), summing the levels at half resolution (no gain).

## 4. NanoVG strokes use three draws and four state changes each (patch 0012)
A HUD has ~90 strokes per frame, i.e. ~280 `glStencilOpSeparate`, ~200 draws, ~90 `glColorMask`... per frame. On drivers with
expensive GL calls this is a large share of the CPU frame time. `-simple_strokes` draws a stroke with one draw. The main
thread was at 90-100% of a core before the series; with 0008 and 0012 the tutorial holds 59-60 FPS.

## 5. Default View Up/Rear/Left/Right on a hat are rotated
`iHAT_UP/RIGHT/DOWN/LEFT` (io/joy.h) are `HatPosition + JOY_NUM_BUTTONS` using the enum order up, right, down, left, but
`hatBtnToEnum()` (io/joy-sdl.cpp) and the hat label tables (Back, Forward, Left, Right) decode offsets 0..3 as down, up,
left, right. Observed: D-pad up -> View Right, right -> View Left, down -> View Up, left -> View Rear. The port works
around it in its mod table; a fix has to decide which order is canonical because saved presets store these numbers.

## 6. Cutscene audio fails with FFmpeg 7
`cutscene/ffmpeg/AudioDecoder.cpp` sets `in_channel_layout` / `out_channel_layout` with `av_opt_set_int`, options removed
in FFmpeg 7 ("FFMPEG: Error while converting audio!", no sound). Needs the `AVChannelLayout` API.

## 7. Pilot files are not written atomically
A power loss during a save left `<pilot>.json` and `<pilot>.FreeSpace2.csg` at 0 bytes, and the pilot was then useless.
Writing to a temporary file and renaming it would avoid that.

## 8. A joystick has to be picked by hand
FSO ignores every joystick until one is chosen in the F3 options. On a handheld, where the gamepad is the only input, that
is a first-run trap; the port seeds the choice itself using `-joy_info`. Possibly worth selecting automatically when exactly
one joystick is present and nothing is configured.

## 9. SDL3: Mali fbdev video driver (patches/sdl3)
Not an FSO issue: a new driver for SDL3 for the ARM libmali "fbdev" userspace driver (plain /dev/fb0, EGL surfaces from
`struct fbdev_window`), modelled on the Vivante driver, including a software mouse cursor.
