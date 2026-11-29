---
name: Crystal Audio Workspace
colors:
  surface: '#f9f9ff'
  surface-dim: '#d1daf1'
  surface-bright: '#f9f9ff'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f1f3ff'
  surface-container: '#e8eeff'
  surface-container-high: '#dfe8ff'
  surface-container-highest: '#dae2fa'
  on-surface: '#121c2c'
  on-surface-variant: '#474553'
  inverse-surface: '#283042'
  inverse-on-surface: '#ecf0ff'
  outline: '#787584'
  outline-variant: '#c9c4d5'
  surface-tint: '#5b4dbe'
  primary: '#594abb'
  on-primary: '#ffffff'
  primary-container: '#7264d6'
  on-primary-container: '#fffbff'
  inverse-primary: '#c7bfff'
  secondary: '#405f8c'
  on-secondary: '#ffffff'
  secondary-container: '#accbfe'
  on-secondary-container: '#365581'
  tertiary: '#006671'
  on-tertiary: '#ffffff'
  tertiary-container: '#00818f'
  on-tertiary-container: '#f7feff'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#e4dfff'
  primary-fixed-dim: '#c7bfff'
  on-primary-fixed: '#170065'
  on-primary-fixed-variant: '#4333a5'
  secondary-fixed: '#d5e3ff'
  secondary-fixed-dim: '#a9c8fb'
  on-secondary-fixed: '#001c3b'
  on-secondary-fixed-variant: '#274773'
  tertiary-fixed: '#97f0ff'
  tertiary-fixed-dim: '#6ed5e5'
  on-tertiary-fixed: '#001f24'
  on-tertiary-fixed-variant: '#004f58'
  background: '#f9f9ff'
  on-background: '#121c2c'
  surface-variant: '#dae2fa'
typography:
  display-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 40px
    letterSpacing: -0.02em
  display-lg-mobile:
    fontFamily: Plus Jakarta Sans
    fontSize: 26px
    fontWeight: '700'
    lineHeight: 34px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 22px
    fontWeight: '600'
    lineHeight: 28px
    letterSpacing: -0.01em
  headline-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
    letterSpacing: -0.005em
  headline-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 15px
    fontWeight: '600'
    lineHeight: 20px
  body-lg:
    fontFamily: Inter
    fontSize: 15px
    fontWeight: '400'
    lineHeight: 22px
  body-md:
    fontFamily: Inter
    fontSize: 13px
    fontWeight: '400'
    lineHeight: 18px
  body-sm:
    fontFamily: Inter
    fontSize: 11px
    fontWeight: '400'
    lineHeight: 16px
  label-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 13px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.01em
  label-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 11px
    fontWeight: '600'
    lineHeight: 14px
    letterSpacing: 0.02em
  label-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 9px
    fontWeight: '700'
    lineHeight: 12px
    letterSpacing: 0.04em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 1rem
  gutter-compact: 0.5rem
  margin: 1.25rem
  margin-mobile: 1rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2.25rem
---

## Brand & Style

This design system establishes an airy, ethereal, and hyper-focused mobile studio environment tailored specifically for audio engineers, sound designers, and Roblox developers. The aesthetic moves away from the aggressive, skeumorphic dials and dense, heavy-contrast dark interfaces typical of legacy Digital Audio Workstations (DAWs). Instead, it embraces high-fidelity crystal glassmorphism—conveying clarity, spatial dimension, and surgical acoustic precision through light-refracting surfaces and ethereal ambient illumination.

The interface prioritizes reduced visual fatigue during long sound-mixing and asset-management sessions. By utilizing translucent layers, soft atmospheric backdrops, and delicate luminescent borders, the workspace feels tactile yet weightless. Soundwaves, peak meters, and bus routing panels float effortlessly above soft lavender and periwinkle energy fields, giving creators the sensation of curating sound within an acoustic cleanroom.

## Colors

The palette is engineered around translucent refraction over light, luminous backdrops. 

- **Background Canvas:** Set to `#F4F7FC`, activated with fixed spatial gradients radiating `#8275E8` (lavender) and `#A8C7FA` (ice blue) at 12–18% opacity with high-radius blur (80px–120px) to simulate ambient bounce lighting.
- **Glass Surfaces:** Base interactive cards and panels use `rgba(255, 255, 255, 0.55)` over background blurs (16px to 24px). Elevated modals, tooltips, and floating audio inspectors shift to `rgba(255, 255, 255, 0.72)`.
- **Crystal Borders:** Consistent hairline edges use `rgba(255, 255, 255, 0.75)` with inner inset highlights (`inset 0 1px 1px rgba(255, 255, 255, 0.9)`), mimicking beveled crystal glass.
- **Brand Accents:**
  - Primary (`#8275E8`): Core actions, primary audio bus indicators, transport controls.
  - Secondary (`#A8C7FA`): Secondary waveforms, auxiliary sends, active selection states.
  - Tertiary / Accent (`#71D8E8`): High-precision indicators, playheads, transient markers, frequency peaks.
- **Typography & Structural Contrast:**
  - Primary Text: `#20243A` for absolute legibility across frosted panels.
  - Secondary Text: `#8790A5` for metadata, sample rates, timestamps, and inactive parameters.
- **Functional Semantics:**
  - Success (`#55C99A`): Headroom clear, upload validated, synced to Roblox Cloud.
  - Error (`#F07886`): Peak clipping, failed validation, asset moderation rejection.

## Typography

The type system pairs **Plus Jakarta Sans** for headlines and interactive structural markers with **Inter** for dense audio readouts, body copy, and metadata displays.

- **Plus Jakarta Sans** introduces sculpted, geometric curves that seamlessly blend into the rounded glass shell of the UI. It anchors track titles, project headers, mixer channel labels, and high-level studio controls.
- **Inter** ensures crystal-clear rendering of dense information, such as decibel metering scales (-inf to +6dB), sample rates (44.1kHz / 48kHz), millisecond timeline markers, and Roblox asset IDs.
- For purely technical numeric values (RMS readouts, timecode clocks, automation envelopes), use tabular numbers (`font-variant-numeric: tabular-nums`) to prevent optical jitter during dynamic sound playback.

## Layout & Spacing

The layout is built specifically for Android mobile touch targets while supporting collapsible side panels for horizontal timeline editing.

- **Grid Architecture:** 
  - Standard view relies on a single-column stacked hierarchy on portrait viewports, governed by `margin-mobile` (1rem / 16px) and an internal vertical grid spaced by `space-md` (1rem / 16px).
  - Audio channel strip racks and rack-mounted effect modules adhere to a fluid 4-column sub-grid separated by `gutter-compact` (0.5rem / 8px) to optimize screen real estate while retaining finger-friendly tap targets.
- **Safe Areas & System Chrome:** Accommodate Android gesture bars and camera cutouts with dynamic bottom padding of `space-xl` (2.25rem) to ensure floating audio transport bars remain entirely above navigation gestures.
- **Reflow Logic:** In landscape orientation (common for multi-track editing), the view locks to a 12-column fluid grid: columns 1–3 host the master track bus and inspector card; columns 4–12 contain the horizontal scrubbing timeline and waveform visualizer.

## Elevation & Depth

Visual hierarchy does not rely on opaque pitch-black drop shadows. Depth is achieved via **multi-layer light refraction, backdrop filtering, and soft lavender-tinted ambient glows**.

1. **Base Layer (Level 0 - Ground):** The underlying `#F4F7FC` canvas populated with soft, static radial gradients of `#8275E8` and `#A8C7FA`.
2. **Channel Strips & Track Cards (Level 1 - Frosted Substrate):**
   - Background: `rgba(255, 255, 255, 0.55)`
   - Backdrop Filter: `blur(20px) saturate(160%)`
   - Border: 1px solid `rgba(255, 255, 255, 0.75)`
   - Shadow: `0 8px 32px -4px rgba(130, 117, 232, 0.08), 0 2px 8px -2px rgba(32, 36, 58, 0.04)`
   - Inner Inset: `inset 0 1px 0 rgba(255, 255, 255, 0.9)`
3. **Active Controls & Audio Transport Bar (Level 2 - Floating Crystal):**
   - Background: `rgba(255, 255, 255, 0.78)`
   - Backdrop Filter: `blur(28px) saturate(180%)`
   - Border: 1.5px solid `rgba(255, 255, 255, 0.95)`
   - Shadow: `0 16px 40px -6px rgba(130, 117, 232, 0.16), 0 4px 12px -2px rgba(113, 216, 232, 0.12)`
4. **Modal Overlays & Parametric EQ Sheets (Level 3 - Pure Prism):**
   - Background: `rgba(255, 255, 255, 0.88)`
   - Backdrop Filter: `blur(32px) saturate(200%)`
   - Border: 1.5px solid `#FFFFFF`
   - Shadow: `0 24px 64px -8px rgba(32, 36, 58, 0.12), 0 0 24px 0 rgba(130, 117, 232, 0.2)`

## Shapes

The design system incorporates organic, fluid, rounded geometry to mirror the continuous nature of analog sound waves and ensure tactile comfort on mobile touchscreens.

- **Surface Standard:** Base cards, mixer panels, and containers utilize `rounded-2xl` (1rem / 16px).
- **Floating Containers:** High-impact floating sheets, master output docks, and modal bottoms adopt `rounded-3xl` (1.5rem / 24px).
- **Interactive Controls:** Knobs, play/pause buttons, transport triggers, and status pill badges utilize full concentric radiuses (`rounded-full` / 9999px) to establish clear interactive affordance versus static layout containers.

## Components

### Buttons
- **Primary Transport / Action (Record, Play, Export):** Cylindrical or pill-shaped (`rounded-full`). Solid primary `#8275E8` gradient transitioning to `#71D8E8` at a 135° angle, capped with high-contrast `#FFFFFF` typography or icons. Subtle glow shadow: `0 8px 20px rgba(130, 117, 232, 0.35)`.
- **Secondary Glass Buttons (Mute, Solo, Loop):** `rgba(255, 255, 255, 0.65)` background with 1px border `rgba(255, 255, 255, 0.8)`. Active state illuminates with secondary blue `#A8C7FA` fill and `#20243A` text.
- **Ghost Utility Buttons:** Icon-only transparent backgrounds with `#8790A5` fill, expanding to `rgba(255, 255, 255, 0.4)` on tap.

### Waveform Cards & Containers
- Cards feature `rounded-2xl` geometry, `rgba(255, 255, 255, 0.55)` glass fill, and the signature white translucent stroke (`rgba(255, 255, 255, 0.75)`).
- The waveform visualizer sits atop an ultra-soft `#F4F7FC` inset well (`inset 0 2px 4px rgba(32, 36, 58, 0.03)`). Unplayed waveforms render in `#A8C7FA` with 60% opacity; completed audio renders in solid `#8275E8`. The scrubber playhead is a 2px `#71D8E8` vertical bar with a floating circular glow pin.

### Audio Faders & Sliders
- **Track:** Horizontal or vertical rounded track filled with `rgba(135, 144, 165, 0.2)` with 4px thickness.
- **Progress Track:** Solid fill in primary `#8275E8`.
- **Thumb:** 28px circular touch target composed of `#FFFFFF` with a central ring in `#8275E8`, cast with dual shadow: `0 4px 10px rgba(32, 36, 58, 0.12)`.

### Chips & Badges
- Used for Roblox audio attributes (e.g., `Loopable`, `Spatial 3D`, `SFX`, `BGM`, `120 BPM`).
- Structure: `rounded-full`, height 24px, padding `0 10px`. Background `rgba(255, 255, 255, 0.6)`, border `1px solid rgba(255, 255, 255, 0.7)`. Typography: `label-sm` in `#20243A`.

### Input Fields & Search
- Rounded capsule fields (`rounded-xl` / 12px) constructed from `rgba(255, 255, 255, 0.7)`.
- Inset shadow: `inset 0 1px 2px rgba(32, 36, 58, 0.04)`. Border shifts from `rgba(255, 255, 255, 0.8)` to solid `#8275E8` on focus, emitting a 4px soft outer aura in `rgba(130, 117, 232, 0.15)`. Placeholder text set in `#8790A5`.

### Peak & Decibel VU Meters
- Segmented bar meters embedded inside channel strips. Inactive tick marks use `rgba(135, 144, 165, 0.25)`.
- Active headroom dynamically illuminates in `#55C99A` (nominal), transitioning to `#71D8E8` (optimal), and `#F07886` when approaching or exceeding 0dB (clipping).

### Roblox Upload & Sync Drawer
- Pull-up glass bottom sheet (`rounded-3xl` top corners) housing audio asset metadata forms, copyright compliance checklist, and asset ID generation with instantaneous preview functionality.