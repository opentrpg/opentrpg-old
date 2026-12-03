# Requirements (core/requirements)

Requirements, trigger and uses of an element shown in a card (phase 38, ADR 0010). The contract
belongs to the core: every game system evaluates its own rules on the server and the app only shows
the result, so another system can use the same widgets without changes.

- `RequirementState`: `met` and `unmet` were evaluated by the server; `judged` is narrative (the DM
  or table decides); `unknown` means no data or no network and is never shown as unmet. Any other
  wire value is `unknown`.
- `Requirement` (`RequirementDto`): short label, state, `reason` (what the character has, only kept
  when unmet) and `source`.
- `ElementUses` (`ElementUsesDto`): current, max with breakdown and the system id of the recharge;
  null when the raw value is not an object.
- `requirementsFromJson` is empty when the field is absent (older servers) or not a list.
  `triggerFromJson` returns the trigger as one line. `isAvailableNow`: no requirement is unmet
  (judged and unknown do not block).
