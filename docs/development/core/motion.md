# Motion (`core/motion`)

## Reduced motion
- `MotionPreference` ("Animaciones" setting: all or reduced) is persisted in `shared_preferences`;
  default all when nothing is stored or there is no storage.
- `MotionScope` is placed by the app above the navigator from the setting; the system "remove
  animations" flag reduces motion too. Every widget here reads `MotionScope.reducedOf(context)` and
  jumps to its end state when reduced.

## One-shot animations
- `OneShotMotion` is the base of animations that play once per event (hit, heal, smite, rest): they
  play each time `trigger` changes to a new non-null value, or once on mount with `playOnMount`.
  Disabled or reduced they jump to the end state, which for every one-shot is "nothing drawn".
  `onCompleted` fires in the next frame after each play.
- `trigger` can be any value that changes (counter, timestamp, event id).
- Shake and heal tint a child; flash and glitter are radial bursts; the wax seal cracks in two halves
  along a zigzag, then draws nothing (the space is kept).
- Rest: `CampfireBurst` (short rest) and `MoonPass` (long rest, a darkened night) are drawn over the
  child and never take touches. `showRestCelebration` mounts them over the whole screen and removes
  the layer when done (at once when reduced).
- Glitter flakes travel inside the ellipse inscribed in the box, kept clear of the edges by the
  largest glint so none is cut in half when the burst is clipped.

## Continuous animations
- `FlameBorder` ignites from the bottom up the sides, then keeps an ember shimmer; it also re-syncs
  when reduced motion is toggled. Already burning when first shown: no ignition, only embers. The
  core of the flame is a paler version of the same hue so the fire follows the palette.
- `Vignette` fades in and out, or at once when reduced. `Pulse` beats while active (live connection).

## Level up
- `LevelUpCelebration` is full screen: rising runes (fixed seed, few straight strokes), the level
  number with a bounce, a dismiss button. Its title defaults to the catalog text.

## Page transitions
- Fade plus a small rise (`pageTransitionOffset`), the same for go_router pages and for every
  `MaterialPageRoute` through the theme's `pageTransitionsTheme`.
