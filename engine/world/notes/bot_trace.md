# bot_trace

The player bot's trace: what it decided and why, as JSON lines, for
reading a run back.

- Events: a level begun, a plan made (from where, holding what, and why),
  a step failed, no plan left, a death, a level finished.
- A black box: the last ten seconds at ten samples a second (where it was,
  how fast it went, its health, the step under way), written out when a
  step fails.

QP_AUTOPLAY_TRACE names the file; without it nothing is written.

## trace_text

A string as a JSON string.

## trace_number

A number as JSON, rounded to `places`.

## trace_point

A point as a JSON list of whole units.

## BotTrace.event

Write one event: `kind` at `clock`, with `fields` already as JSON
values (trace_text, trace_number or a JSON list).

## BotTrace.sample

Keep one sample of the black box (a JSON object), the last hundred.

## BotTrace.dump

Write the black box out, saying why.
