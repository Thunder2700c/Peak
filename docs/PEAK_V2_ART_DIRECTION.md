# PEAK v2 — Urban visual direction

## Target
An original, mobile-conscious urban action/survival city that combines the broad visual appeal of:
- **NTE / Neverness to Everness:** contemporary city streets, neon-lit night districts, customizable performance cars, and a city that feels like somewhere to explore.
- **ANANTA:** lively business streets, alleyways, large modern buildings, and a bright anime-inspired urban atmosphere.

These are high-level art references only. PEAK uses its own geometry, materials, signage, vehicle design and world layout. No commercial character models, logos, maps, branded vehicles or copied game assets are included.

## Visual pillars
1. **Modern layered city:** concrete, glass, metal, rooftop caps, façade fins, repeated windows, street lamps, tree planters, lane markings and crosswalks.
2. **Cyan / amber urban contrast:** cool glass and teal paint balanced with warm lane markings and small emissive shop accents.
3. **Readable mobile detail:** simple silhouettes, original low-poly props, MultiMesh façade windows, restrained lighting and no expensive real-time reflection pipeline.

## Current implementation
- Daylight procedural sky, filmic tonemapping and warm directional lighting.
- Existing repository PBR maps used for dry river pebble ground, sparse grass planters, reinforced concrete buildings and metal accents.
- MultiMesh window arrays on all four building faces, façade trim, sign backplates, emissive accents and distant skyline silhouettes.
- Road edge lines, dashed centre markings, crosswalks, sidewalk joints, street lamps and six tree planters.
- An original teal sport hatchback with a third-person camera, arcade driving, steering, throttle, reverse/braking, speed display and wheel spin.

## Mobile budget
Keep the world geometry modular and static where possible. Keep window arrays in MultiMesh, keep distant towers low-detail, avoid per-building shadow-casting lights, and do not enable costly screen-space reflections by default. Profile texture memory, draw calls, frame time and heat on the target Android phone before increasing scene density.

## Next art milestones
- Storefront variety and readable original signage.
- A few distinct traffic vehicles and lightweight traffic behavior.
- Optional rain / wet-road weather mode and a day-night cycle.
- LODs and chunk streaming before expanding city bounds.
- Better pedestrian and enemy character assets, with animation and collision tested independently.
