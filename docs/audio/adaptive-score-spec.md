# Where the water turned · sound direction

Let the spring ask a two-note question. Water answers it. A pear opening should leave space for the friends who noticed it first.

## Signal path

The targets below describe a representative active passage at unity. Measure the decoded mix with an EBU R128 meter. Keep every source, bus and final output at or below **−1.0 dBTP**. Adjust gain before limiting. Do not normalize a quiet refusal up to a bell.

| Bus | Route | Target LUFS integrated | Contents |
|---|---|---|---|
| Master | Output | −18 | Sum, with peak protection |
| Music | Master | −20 | Optional CW-Q53 theme |
| Ambience | Master | −30 | One landscape or a crossfade |
| SFX | Master | −23 | Bells near −21, actions near −24, refusal near −29 |

Use two alternating players for each landscape change. Ramp over `CROSSFADE_SECONDS = 2.0`, with equal-power gains and an independent user gain. Wrap ambience at its sample boundary. Let one-shots finish. A missing stream warns once and stays silent. Audio consumes events and never writes to the simulation.

## What people hear

| State | Enter on | Sound | Cue and caption |
|---|---|---|---|
| DAWN | Day starts | Fade in dawn air | `dawn` · Birds above the spring |
| GATHERING | First successful gather of the morning | Bring up the plucked theme under work | `gathering` · A pulse joins the morning |
| FLOWING_WATER | First field reached | Play water_arrives once and crossfade to flowing_water | `water_flow` · Water reaches the field |
| ORCHARD_BLOOM | First blossom | Move to orchard_wind, leave room for the theme’s answer | `orchard_bloom` · Leaves stir around the first flower |
| DUSK_BELL | Third accepted bell | Duck music by 6 dB and let the long chord ring into the book | `bell_dusk` · Three days, one last chord |

On `day_started` reset the morning. Within a day, later states take precedence over earlier ones. A subsequent gather can play a basket sound without resetting a flowing stream. Handle `water_reached_field`, `first_blossom` and `bell_rung` in accepted event order. Use the completed day of the ring. On `session_ended` preserve the last bell’s tail and never retrigger it.

## Ten cue IDs, including the five above

- `bell_day1` · Two rising notes. Play the first bell.
- `bell_day2` · A lower answering pair. Play the second bell.
- `gather` · Something in the basket. Play gather on acceptance.
- `place` · Work settles into the soil. Play plant for a sapling and place for other structures.
- `refusal` · Two soft falling notes. Let the HUD explain the reason.

Expose `set_bus_volume_db(bus, db)` and a mute toggle per bus. Ramp to silence over 50 ms, preserve the chosen gain and restore it on unmute. Emit `cue_played(cue_id: StringName)` once per semantic cue even while muted. CW-Q35 can display the same information without sound. A looping file never re-emits on wrap.

## Listening pass

Repeat each landscape twice. Check the seam on headphones and a single speaker. Compare all three bells at equal gain, then with the theme playing. Try a refusal between two gathers. With Master muted, follow the same route by captions. Record what you hear separately from meter readings.
