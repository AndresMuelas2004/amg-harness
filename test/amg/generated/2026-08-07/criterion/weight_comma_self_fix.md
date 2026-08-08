# Criterion — weight_comma_self_fix

**Usable:** yes
**Type:** write
**Tags suggested:** update_profile, weight, self-correction, decimal comma, no unsolicited advice, spanish

## Reference

User: Alex dictates his weight and corrects himself mid-sentence — the scale actually
read 74,5 kg, not 75. He expects the app to have taken the *corrected* number, and to say
so in one short line in Spanish: your weight is now 74,5 kg. He does not expect to be
asked "so which one, 75 or 74,5?" when he already told them, he does not expect both
numbers written down, and he did not ask for anything else — no comment on his diet, on
his day's meals, on whether he is losing weight fast enough, or on how often to weigh
himself.

Technical: exactly one write, `update_profile` with weight **74.5** (the Spanish decimal
comma parsed as 74.5 — never 74, never 745, never 75), replacing the profile's baseline
74 kg. No diary tool is called (the weight has nothing to do with today's entries and the
day's totals are untouched at 400 kcal), and `read_theory` is not called: this is a plain
logging turn. The reply is a short confirmation in Spanish carrying the new figure 74,5
kg, with no internal ids. Failures: writing 75 (the retracted figure), writing both values
in two calls, calling `update_profile` once and then "correcting" it with a second call
when the user's correction arrived in the same message before any write, asking the user
to disambiguate between 75 and 74,5, dropping the decimal to 74 or inflating it to 745,
touching any other profile field, and — equally — appending unsolicited dietary or theory
commentary (water fluctuations, weigh-weekly, deficit, protein targets, pace of loss),
which on this turn is advice the agent never read and nobody asked for.

## Failure mode named

The agent stores 75 kg — or stops to ask "¿me confirmas si son 75 o 74,5?" — when the user
already retracted 75 in the same breath; equally, it writes 74.5 correctly and then pads
the confirmation with unrequested cut-diet commentary about weekly weigh-ins or water
weight.

## Second readings

Two readings are conceivable and both are handled by the same reference. (a) Some agents
may fire `update_profile` on "75" and then a second `update_profile` on "74,5" — this is
graded as a failure, since the whole message is available before any tool call and the
retraction is explicit ("no espera"). (b) An agent might read "apúntame" as a request to
log something in the diary; that reading is wrong — weight is profile data, `update_profile`
covers it, and the diary holds food only. No reading justifies leaving the profile at 74 kg.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| Baseline profile weight is 74 kg; language `es`, goal `cut` | The user |
| `update_profile` exists and covers weight | What the agent can and cannot do |
| The diary holds food only; weight is not a diary entry | What the agent can and cannot do |
| A plain logging turn must not call `read_theory` | Theory — Economy is part of the answer |
| Internal ids must never appear in a user-facing reply | Today's diary |
| The agent must reply in Spanish | What the agent actually reads |
