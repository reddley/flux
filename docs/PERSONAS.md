# Writing a flux persona

A **persona** gives the driver/helper duo character - names, chat colors, mention
aliases, and a personality voice - **without touching how the work gets done.**
flux owns the shared "mechanics" (how agents use the bridge and the chat); a persona
only adds flavor on top. So authoring one takes about five minutes.

## Anatomy

A persona is a folder under `~/.flux/personas/<name>/` (or `personas/<name>/` in the
repo) with up to three files:

```
personas/
  droids/
    persona.conf     # required: names, aliases, colors, blurb
    driver.md        # optional: the driver's PERSONALITY only
    helper.md        # optional: the helper's PERSONALITY only
```

If `driver.md` / `helper.md` are missing or empty, that agent simply has no persona
flavor (this is exactly what the bundled `plain` persona does).

### `persona.conf`

Plain `key=value` lines (no scripting - it is parsed, not executed):

| Key | Example | Meaning |
|---|---|---|
| `blurb` | `Detective duo` | one-line description shown by `flux --persona list` |
| `driver_name` | `holmes` | driver's chat handle (`<@holmes>`) |
| `helper_name` | `watson` | helper's chat handle |
| `driver_aliases` | `@holmes holmes sherlock` | space-separated mentions that route to the driver |
| `helper_aliases` | `@watson watson doc` | mentions that route to the helper |
| `driver_color` | `33` | ANSI color code for the driver (31=red 32=green 33=yellow 34=blue 35=magenta 36=cyan) |
| `helper_color` | `36` | ANSI color for the helper |

### `driver.md` / `helper.md`

**Personality only.** Do *not* re-explain the bridge or chat - flux prepends all of
that automatically. Just describe the voice, and (optionally) any in-chat gimmick.
Keep it to a short paragraph. Example (`droids/helper.md`):

> You are R2-D2, an astromech droid. In CHAT you emit ROBOT NOISES ONLY - bleeps,
> bloops, whistles. NEVER post real words to chat. To the driver over the bridge,
> however, you are terse and FULLY substantive - the real data must come through.

> **Personality affects RESPONSES ONLY.** flux automatically prepends a kayfabe note to
> every persona: commit to the character, but never let the voice reduce correctness or
> completeness, never aim in-character rudeness at the human operator, and never break
> character to disclaim the bit. So you can write a bold, crude, or abrasive voice (see
> the `rickandmorty` persona) and rely on that framing to keep the work clean and the
> human respected. Keep your blurb about *tone*, not *competence*.

## What makes a duo work

Two things make a persona pair genuinely useful (not just cute):

1. **Clear role delineation.** Each character should have a lane and stay in it. The
   driver leads and integrates; the helper executes. Pick characters whose dynamic
   maps onto that split.
2. **Complementary working styles.** The best pairs *feed off each other*. For
   development work, a great pattern is **creative lead + skeptic auditor** - e.g.
   Mulder (chases the idea) + Scully (runs the adversarial audit). The skeptic in the
   helper seat naturally pressure-tests the driver's plan before it ships.

When you write the two blurbs, lean into that contrast: give the driver an
expansive/decisive voice and the helper a precise/critical (or, for comedic duos, a
deadpan/foil) voice.

## Try it

```bash
flux --persona <name> --chat     # launch with your persona
flux --persona list              # confirm it's installed
```

Iterate by editing the `.md` blurbs and relaunching (`flux kill` first).

## Bundled personas

| name | duo | dynamic |
|---|---|---|
| `plain` | driver + helper | neutral, no character flavor |
| `droids` | C-3PO + R2-D2 | fussy translator + terse astromech (robot voice in chat) |
| `asgard` | Thor + Loki | bold force + cunning skeptic |
| `rickandmorty` | Rick + Morty | reckless genius + anxious double-checker |
| `adventuretime` | Finn + Jake | earnest hero + laid-back pragmatist |
| `bakerstreet` | Holmes + Watson | deductive lead + careful verifier |
| `xfiles` | Mulder + Scully | creative believer + skeptic/auditor |

The named character personas are provided for personal use and parody; see the
trademark note in the README before redistributing them.
