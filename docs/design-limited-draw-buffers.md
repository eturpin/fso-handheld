# Design: running the OpenGL ES renderer on GPUs with only 4 render targets

Status: **implemented as patches/series/0003-0007 and verified on a Mali-G31 (4 draw buffers): startup, menus, briefing, tech room and the tutorial mission render and play at 60 FPS (with the other patches of the series). Visual details such as distortion and soft particles have not been reviewed closely.**
Target audience: FSO renderer maintainers (candidate GitHub issue text).

## Problem

`FSO_BUILD_WITH_OPENGL_ES` builds currently assume at least 6 simultaneous color attachments
(`GL_MAX_DRAW_BUFFERS >= 6`, `GL_MAX_COLOR_ATTACHMENTS >= 6`). `gropengl.cpp` already knows this and only emits a
`Warning` ("...does not support the minimum of 6 draw buffers. This will result in rendering errors.").

Real GPUs fall below this. Example found on hardware: Mali-G31 (Allwinner H700, vendor `libmali` r20p0) reports
OpenGL ES 3.2 / GLSL ES 3.20 but `GL_MAX_DRAW_BUFFERS = 4`, `GL_MAX_COLOR_ATTACHMENTS = 4`. FSO aborts at startup with

    Fragment shader failed to compile!
    S0059: Invalid layout qualifier ('location = 5', maximum allowed value is 3) for variable 'fragOut0'

(first for "Deferred Lighting", then "Decal rendering", then "Model Rendering": each declares outputs at locations 4+).
Skipping deferred lighting via `-no_deferred` does not help, because the shaders are compiled unconditionally and
the scene framebuffer is always created with six attachments.

## Observations (verified in source)

1. `light_deferred_enabled()` (user option / cmdline) is queried directly in ~12 places in the GL backend, so the
   *option* can say "on" while the *hardware* cannot do it. `gr_capability::CAPABILITY_DEFERRED_LIGHTING` mixes the two
   (`!Cmdline_no_fbo && light_deferred_enabled()` in `gr_opengl_is_capable`).
2. `opengl_setup_scene_textures()` creates attachments 0..5 unconditionally: color, position, normal, specular,
   emissive, composite.
3. The attachment numbers are **not only used by deferred lighting**. Effects that run without it also use them:
   * `gr_opengl_copy_effect_texture()` blits into `GL_COLOR_ATTACHMENT5` (composite) — used by soft particles / distortion.
   * the distortion pass sets draw buffers `{ATTACHMENT0, ATTACHMENT1}`.
   * `gr_opengl_start/stop_decal_pass()` and the G-buffer clear use 1..5.
4. `main-f.sdr` declares `fragOut0..fragOut4` unconditionally and, for non-deferred variants, writes zeros to 1..4
   (a Vulkan requirement: undefined values for unwritten outputs). Under GL the extra declarations are unused.
5. Deferred-only shaders (`deferred`, `deferred-clear`, `decal`, plus MSAA resolve) are compiled in `opengl_shader_init()` /
   `decal_draw_list::globalInit()` regardless of whether deferred lighting can ever run.

## Proposed design

Keep the *capability* (hardware) and the *option* (user preference) separate, and make everything else derive from them.

1. **New capability** `gr_capability::CAPABILITY_GBUFFER` — "the renderer can bind a full G-buffer".
   * OpenGL: `!USE_OPENGL_ES || (GL_MAX_DRAW_BUFFERS >= 6 && GL_MAX_COLOR_ATTACHMENTS >= 6)`, computed once in init
     (this replaces the current Warning).
   * Vulkan: `true` (or its own device-limit check).
2. `light_deferred_enabled()` becomes `option && gr_is_capable(CAPABILITY_GBUFFER)`. This single change makes every
   existing call site correct, and also lets the in-game option be shown as unavailable on such GPUs.
   *Open question:* whether to evaluate the capability inside the existing cached `static` or per call (cost vs. init order).
3. **Scene framebuffer layout is data, not literals.** Introduce a small struct (e.g. `SceneAttachments`) computed once in
   `opengl_setup_scene_textures()`: `color`, `composite`, and `position/normal/specular/emissive` (present only with the
   G-buffer). With a G-buffer the layout is exactly today's (0..4 + composite at 5), so desktop behaviour is unchanged.
   Without it: `color = 0`, `composite = 1`, no G-buffer textures allocated (which also saves their memory and bandwidth).
   Replace the hard-coded `GL_COLOR_ATTACHMENT5` / `1..4` at the sites listed in (3) with the struct's values.
4. **Shaders:** declare `fragOut1..4` only for deferred variants (and under `VULKAN`, preserving today's behaviour), so
   non-deferred GL variants never reference locations >= 1.
5. **Don't compile what can't run:** guard the deferred / decal / MSAA-resolve shader creation with the capability.

Each step is independently reviewable, in this order: (4) shader declarations, (1)+(2), (5), then (3) (the largest, and
the only one touching framebuffer layout).

## What is not known yet

* **Visual correctness of the 4-target path is unconfirmed.** Shader declaration output was verified by running the shader
  preprocessor + C preprocessor over `main-f.sdr` (see patch 0003); the capability/layout change was regression-tested on
  Mesa llvmpipe (8 targets: startup, shader compile, reaching pilot select unchanged). Nothing has been run on a real
  GPU with 4 draw buffers since the refactor, and in-mission rendering has never been seen there.
* Distortion: with a G-buffer the pass restores draw buffers `{0, 1}` (unchanged). Without one, attachment 1 *is* the
  composite target, so the pass restores `{0}`. This follows the reading of the code but needs a visual check of
  distortion/soft-particle effects.
* Performance: an RGBA16F scene color target plus a full-resolution composite copy may itself be too heavy for
  tile-based mobile GPUs; `-no_fbo` (existing) remains the fallback.
* Resolved while implementing: MSAA needs no special handling, `opengl_setup_scene_textures()` already forces it off under
  OpenGL ES.

## Test plan

* Desktop GL / Vulkan: no behaviour change (layout identical; add a unit-level assert on the layout struct).
* GLES with `GL_MAX_DRAW_BUFFERS >= 6` (e.g. Mesa llvmpipe, Android): identical to today.
* GLES with 4 buffers (Mali-G31 hardware available): startup, main hall, briefing/tech room models, in-mission.
