# Betapulp — individual specification
- Bundle ID: com.pearcompass.orchardneedle; iPhone; iOS 18.0+; English.
- Offline cross-stitch atelier for crafters who need a small editable chart, correct stitch counts, and records of ongoing work. Create hoop → paint cells with thread colors → switch to Work → mark finished stitches → review rows and notes.
- Unique interaction: actual two-mode editable stitch grid; progress is derived from the same cells. No network, accounts, remote assets, exports or medical/financial services.
## Screen map
1. Studio: project counts, real completed stitches, sorted recent hoops, create, open project, Achievements/Settings links; empty state.
2. Project editor: modal, name 1–72 trimmed characters, 4–16 square chart size (default 8), cancel confirmation; rename preserves chart size/data.
3. Project detail: true progress, chart preview, chart/inventory/journal links, rename and confirmed deletion.
4. Chart editor: Design and Work modes; selectable thread/eraser; grid cells and row/column Stepper control for precise accessible action. Blank work cells ignored; same-color paint retains completion; repaint resets it; erasing removes it. No phantom work.
5. Thread palette: modal six named, colored and symbol-marked choices: berry ×, peach ○, leaf +, honey ◇, plum ■, sky △.
6. Thread & rows: each color actual done/total; every row actual done/total; finished row only when nonempty and all stitches finished.
7. Project Journal: create/edit/delete notes, dates; note editor modal, save/cancel validation.
8. Achievements: permanent badges with count progress derived from user actions.
9. Settings: thread symbols toggle, haptics toggle, local privacy summary.
Navigation: project-first NavigationStack; no tabs; details remain inside project route, modal forms with cancellation confirmation. On relaunch Studio opens with persisted data.
## Domain
LibraryState holds array of NeedleProject and permanent earned Badge set, JSON atomic in Application Support. Project contains UUID, name, square size, created/updated dates, size² optional Stitch cells, notes. Stitch has thread color and finished flag. WorkNote UUID/date/text up to 2000 trimmed characters. Duplicate names allowed (different UUIDs). File read corruption blocks writes; save failure preserves last saved state and surfaces error. Notes and cells deleted with explicit project confirmation; already earned badges stay. Settings/onboarding in UserDefaults, no data elsewhere.
Progress: e.g. 2 painted cells, one completed => 50%, 1 left; no painted cells => 0% and not complete. Count sums actual cells; integer rounding down. Repainting complete berry to plum -> plum unfinished; same berry no change. Design eraser removes cell. Work mode toggles existing only. No theoretical strand length claims. Row 1 count based on indices 0..<size.
Badges: First hoop >=1 project; First stitch >=1 completed; Ten stitches >=10 current completed; Sampler finished >=1 nonempty fully completed chart; Field notes >=1 note; unlock retained after deletion (checked on commit); progress capped and retained when earned. Haptics optional.
## Visual design
Handcrafted textile editorial with warm ivory #FFF5EB, white paper #FFFFFF, readable burnt orange #B74616, vivid tangerine #F36B24, graphite ink #28272A, muted warm gray #655B56 and stitched border #C9AA96 (grid #9B8270). Thread swatches retain their original colors. Serif large title, system body, monospace stitch glyphs. Studio is a project shelf rather than tabs, cotton dashed panels with miniature real chart. Detail uses thumbnail + progress, editor inline fields, chart hero horizontal grid & precision controls, palette swatches, inventory rows, journal fabric notes, badges small hoop seals, settings switches. Splash animated graphite embroidery mark with tangerine leaf ~650ms with reduced motion fallback. Onboarding sketch then stitch; debug sample option isolated at compilation.
Interaction: paint/toggle animates color or check unless Reduce Motion; work action optional pulse. Accessible names every cell, precise row/column stepper alternative, Dynamic Type semantic fonts, safe scroll, form navigation Save accessible during keyboard, no duplicate headers. Portrait phone.
Icon: see ICON_PROMPT.md, actual opaque 1024 px orange-and-ivory slab-serif monogram artwork.
## Acceptance
AC01 Empty Release onboarding ends in blank studio; no sample option. AC02 valid name & size create project; relaunch persists. AC03 blank/whitespace/oversize validation rejects; no saved project. AC04 rename persists and delete confirms with cascade. AC05 badges derived from data and survive deletion. AC06 paint/test counts, work mode ignores blank, repaint reset and erase, color palette and row counts. AC07 project chart and form use scroll on compact screens and Dynamic Type, accessible coordinate alternative. AC08 Release no demo strings. AC09 notes create/edit/delete/persist, invalid rejected. AC10 settings persist and affect symbol/haptic behavior. AC11 storage recoverable errors don't replace saved state. AC12 exact ID/min target/icon/privacy manifest, unsigned release build.
## Test reporting
See QA.md and evidence for actual configurations, tests, fixes and limitations.

