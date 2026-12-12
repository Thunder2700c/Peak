# PEAK v2 — Urban visual direction

## Target
An original, mobile-conscious urban action/survival city that combines the broad visual appeal of:
- **NTE / Neverness to Everness:** contemporary city streets, neon-lit night districts, customizable performance cars, and a city that feels like somewhere to explore.
- **ANANTA:** lively business streets, alleyways, large modern buildings, and a bright anime-inspired urban atmosphere.

These are high-level art references only. PEAK uses its own geometry, materials, signage, vehicle design and world layout. No commercial character models, logos, maps, branded vehicles or copied game assets are included.

## Visual pillars
1. **Anime-inspired cinematic lighting:** bright but controlled daylight, cool atmospheric shadows, warm sunlit highlights and expressive sky colour.
2. **Layered atmosphere:** soft cloud forms, horizon haze, depth fog, bloom around emissive sources and a clear sense of distance.
3. **Scalable rendering:** quality presets with conservative mobile defaults, readable gameplay and no reliance on expensive effects for basic visibility.

## Rendering and shader milestone
- Custom sky shader with a stylized blue-to-warm horizon gradient, a soft sun halo and procedural cloud shapes rendered in a half-resolution sky pass.
- AgX tone mapping, restrained bloom, depth fog with aerial perspective, and subtle saturation/contrast tuning.
- A lightweight full-screen grade adds gentle vignette, fine grain and very subtle chromatic separation; it is drawn beneath the HUD.
- Balanced quality enables modest SSAO; High additionally enables half-resolution screen-space reflections. Performance disables both.
- PBR material wiring now consumes the existing AO/roughness/metallic maps as well as albedo and normal maps, rather than discarding the packed material channels.

## Current implementation
- Custom procedural sky shader with a soft horizon gradient, static cloud shapes and a sun halo.
- AgX tone mapping, controlled bloom, atmospheric depth fog and warm directional sunlight.
- Balanced Forward+ rendering enables subtle SSAO; High adds screen-space reflections.
- A lightweight screen-space grade adds subtle vignette, grain and restrained chromatic separation beneath the HUD.
- Existing repository PBR maps used for dry river pebble ground, sparse grass planters, reinforced concrete buildings and metal accents.
- MultiMesh window arrays on all four building faces, façade trim, sign backplates, emissive accents and distant skyline silhouettes.
- Road edge lines, dashed centre markings, crosswalks, sidewalk joints, street lamps and six tree planters.
- An original teal sport hatchback with a third-person camera, arcade driving, steering, throttle, reverse/braking, speed display and wheel spin.

## Mobile budget
The project currently selects Forward+ for the mobile renderer override so SSAO and SSR can be used; Godot documents that these screen-space effects are not available in its Mobile renderer, while glow, fog, adjustments and full-screen quad shaders are. This is a deliberate visual-quality/performance trade-off, not a guarantee of stable FPS on every phone. The Android default is Balanced (SSAO on, SSR off); High enables SSR and may be too costly for longer sessions on the S23 FE. Performance disables both. Change the `visual_quality` export on the World node in the Inspector to select a preset. Keep the world geometry modular and static, keep window arrays in MultiMesh, keep distant towers low-detail, and profile GPU frame time, texture memory and thermal behavior on device before raising quality.

## Verification
Run `godot --headless --path . --script res://game/tests/compile_shaders.gd` after importing the project. The current editing environment has no Godot executable, so the shaders and visual scene have not been compiled or viewed in-engine yet.

## Next art milestones
- Storefront variety and readable original signage.
- A few distinct traffic vehicles and lightweight traffic behavior.
- Optional rain / wet-road weather mode and a day-night cycle.
- LODs and chunk streaming before expanding city bounds.
- Better pedestrian and enemy character assets, with animation and collision tested independently.
