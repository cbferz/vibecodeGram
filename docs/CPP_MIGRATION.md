# vibecodeGram C/C++ migration plan

## Target

- C17: small portable validation and low-level shared routines.
- C++20: backend domain logic, HTTP/realtime services, media orchestration, and Android native application logic.
- PostgreSQL remains the relational database; SQL migrations remain SQL.
- Android platform packaging files (Manifest, Gradle, resources) remain platform configuration. The target is to remove Kotlin/Java business logic and move application behavior to native C++ rather than pretending Android's build metadata is C++.

## Migration rules

1. Preserve the existing Go API and Kotlin/Compose app while the replacements are incomplete.
2. Build the C++ backend as a separate, opt-in Docker target.
3. Keep the existing public API contract stable; add contract tests before replacing handlers.
4. Implement authentication/session revocation and authorization before feature endpoints.
5. Apply additive, versioned SQL migrations; never reset production data as part of a code migration.
6. Move Android feature logic to native C++ behind a narrow JNI boundary, then replace the Kotlin UI shell only after the native UI route is proven on supported devices.
7. Do not remove legacy modules until parity tests pass and a rollback build is available.

## Backend sequence

- Foundation: CMake, C++20, Boost.Beast HTTP transport, libpq health probe, C17 validation library, container image, CI.
- Identity: password hashing, access/refresh sessions, device management, rate limiting, audit events.
- Social graph: profiles, follows, blocks, posts, comments, reactions, stories, media metadata.
- Messenger: conversations, membership/roles, messages, receipts, reactions, attachments, idempotency, WebSocket event delivery.
- Communities: community membership, roles, channels, moderation.
- Explore: cursor-based feeds, ranking inputs, safety filters, recommendation explanations.
- Music: licensed catalog metadata, playlists, playback authorization.
- Live: signaling, WebRTC session lifecycle, moderation, recording consent.
- Privacy: visibility policies, data export/deletion workflows, session/device controls.
- Operations: observability, load tests, backups, restore drills, staged rollout.

## Android sequence

- Add native C++ domain core and unit tests.
- Move API client, models, validation, caching, and session state into C++.
- Establish JNI interfaces for Android system capabilities (notifications, secure storage, permissions, media pickers).
- Prototype a fully native C++ UI shell and Liquid Glass component system on the target Android devices.
- Migrate each screen and interaction; keep platform glue minimal and documented.
- Remove Kotlin business/UI modules only after native feature parity and device acceptance tests.

## Definition of done

A feature is complete only when its database migration, C++ domain service, API contract, authorization tests, Android UI flow, offline/error behavior, and CI checks are implemented. A scaffold or placeholder endpoint is not feature completion.
