# UNIO Privacy — mandatory security requirements

Status: specification, not implemented. Current Firebase alpha stores plaintext messages. Do not use for confidential communication. Privacy is a release gate before inviting external users.

## Threat model
Assume an attacker obtains relay databases, backups, logs, cloud credentials or administrative access. Message content, attachments, card fields and responses must remain unreadable. Endpoint compromise, malicious recipients, screenshots, traffic analysis and malicious client updates are residual risks; no absolute anonymity or secrecy guarantee.

## Requirements
- Mandatory E2EE for all conversations, no plaintext fallback or server-held decryption keys. Use reviewed implementations of authenticated key agreement (evaluate PQXDH), Double Ratchet for direct messages and MLS RFC 9420 for groups. Evaluate post-quantum ratcheting as implementations mature; no custom crypto.
- Device-generated keys; native protected storage, browser-specific threat assessment. Authenticate contact keys via QR/safety numbers; warn and require verification for unexpected key changes. Evaluate key transparency and multi-device authorization. Forward secrecy and post-compromise recovery are protocol goals, not guarantees under ongoing endpoint compromise.
- Encrypt text, translations, structured card payloads, reactions, attachment keys and content before upload. Authenticated envelopes, replay protection, unique nonces as required by chosen protocol. Relay stores ciphertext only.
- Translation on device by default; no cloud plaintext translation in private mode. Static card localization remains local. No plaintext push notifications, analytics, crash reports, logs or search indexes on servers.
- Encrypted local storage and optional E2EE backups with user-held recovery secret; no server reset that silently restores private keys. Explain loss of access if recovery material is lost.
- Minimize metadata: opaque routing IDs, short retention, no address-book upload by default, no content telemetry. Evaluate sealed-sender style envelopes and padding; IP, timing and delivery routing may remain observable. Document exactly what is retained.
- Signed native releases, dependency review, reproducible builds where feasible. Web origin can deliver modified JavaScript; PWA is not equivalent to a verified native client against compromised hosting.
- User-controlled blocking and reporting; reporting shares only explicitly selected content with consent. No universal decryption or administrative backdoor.

## Release gates
Inspect database export, backups, logs, notification payloads and network captures for plaintext. Test key substitution, replay, tampering, device addition/revocation, recovery, offline delivery, and cross-device interoperability. Independent security review before public security claims. Migrate or purge legacy plaintext with explicit user notice; historical copies cannot be guaranteed erased.

References: https://signal.org/docs/ ; https://www.rfc-editor.org/rfc/rfc9420.html .
