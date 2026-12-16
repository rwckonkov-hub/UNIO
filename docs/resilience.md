# UNIO Continuity — proposed architecture

Goal: maintain communication during provider outages, network restrictions and intermittent connectivity. No claim of unblockability.

## Architecture
- Separate identity, message envelope, local storage, transport and UI. Firebase is an alpha adapter, not a permanent identity or delivery dependency.
- Versioned envelopes for text, cards and card responses; unique IDs, acknowledgements, deduplication, expiry and bounded retry. Durable local outbox and explicit pending/delivered states.
- Evaluate independent HTTPS relay deployments with authenticated discovery and signed configuration; no single mandatory hosting provider. Evaluate libp2p direct and circuit relay transports, QUIC with TCP/TLS fallback. Browser capabilities differ from native.
- Device-held identity keys, verified contact invitations, recovery and key rotation. Evaluate audited E2EE implementations (Double Ratchet for direct messages, MLS RFC 9420 for groups); no custom cryptography. Relays store ciphertext with bounded retention. Transport encryption alone is insufficient.
- Prefer on-device translation; cloud translation requires explicit informed consent because plaintext leaves the endpoint. Structured cards localize without cloud.
- Native nearby transport research: Apple Network framework, Android local Wi-Fi/Bluetooth; test interoperability and foreground/background restrictions. Opt-in bounded store-and-forward mesh, no forwarding by default. PWA cannot promise native mesh capabilities.
- Preserve user blocking, consent, abuse reporting, rate limits and relay resource controls. Do not equate resilience with immunity from moderation.
- Multiple distribution channels where platform rules permit; signed releases and verified updates.

## Milestones
1. Alpha: transport interface, envelope and outbox tests; Firebase adapter; no public security claims.
2. Private beta: independent relay failover, device identity and audited E2EE; outage and recovery tests before sensitive use.
3. Native beta: nearby delivery, cross-platform tests and optional mesh; evaluate battery, privacy and abuse.
4. Production: independent security review, operational monitoring and documented limitations.

Acceptance tests: primary relay unreachable; DNS failure; intermittent connection; duplicate and reordered messages; invalid signatures; replay; revoked keys; offline restart; two devices on local network without internet; platform background suspension. Never mark delivered without recipient acknowledgement. No guarantee under total network isolation, device seizure, OS restrictions or all reachable routes blocked.

References: https://www.rfc-editor.org/rfc/rfc9420.html ; https://www.rfc-editor.org/rfc/rfc9750.html ; https://libp2p.io/docs/circuit-relay/ ; https://libp2p.io/docs/quic/ .
Status: design only, not implemented or security audited.
