# ADR-001: Store parcels in Hive as JSON maps, with a sync queue

Status: Accepted

## Context
SwiftBox riders often work without network. The app must save every parcel
and delivery attempt on the device first, and send it to the server later.

## Decision
- Use Hive boxes that store plain JSON maps (`toJson` / `fromJson`), not generated type adapters.
- Version the box names (`parcels_v1`, `riders_v1`, `attempts_v1`, `sync_queue_v1`) and keep a `schemaVersion` in a `meta` box.
- Every change that must reach the server is also written to a `sync_queue_v1` box with status and retry count.

## Trade-off
- Gain: no build_runner step, the data is easy to read and debug, and the same JSON can be sent to the server.
- Gain: a new box version (`_v2`) lets us migrate without breaking old data.
- Cost: no compile-time type checking of stored fields, so a typo in a key shows up at runtime.
- Cost: converting to and from JSON on every read and write is a little slower than binary adapters.
- Cost: Hive has no joins, so linking parcels to riders and attempts is done in code by id.

## Consequences
Later tasks must read and write through the models and `StorageService`, never raw maps.