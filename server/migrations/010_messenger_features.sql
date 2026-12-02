-- Feature foundation for Explore, Messages, Communities, Music, Live and Custom.
-- Additive only: preserves existing users, sessions, posts and conversations.

-- Messaging: delivery/read state, replies, edits, reactions and attachments.
ALTER TABLE messages
    ADD COLUMN IF NOT EXISTS reply_to_id BIGINT REFERENCES messages(id) ON DELETE SET NULL,
    ADD COLUMN IF NOT EXISTS edited_at TIMESTAMPTZ,
    ADD COLUMN IF NOT EXISTS deleted_at TIMESTAMPTZ;

CREATE TABLE IF NOT EXISTS message_reads (
    message_id BIGINT NOT NULL REFERENCES messages(id) ON DELETE CASCADE,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    read_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (message_id, user_id)
);

CREATE TABLE IF NOT EXISTS message_reactions (
    message_id BIGINT NOT NULL REFERENCES messages(id) ON DELETE CASCADE,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    reaction VARCHAR(32) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (message_id, user_id, reaction)
);

CREATE TABLE IF NOT EXISTS message_attachments (
    id BIGSERIAL PRIMARY KEY,
    message_id BIGINT NOT NULL REFERENCES messages(id) ON DELETE CASCADE,
    media_kind VARCHAR(16) NOT NULL CHECK (media_kind IN ('image','video','audio','file')),
    storage_key TEXT NOT NULL,
    mime_type VARCHAR(127) NOT NULL,
    byte_size BIGINT NOT NULL CHECK (byte_size BETWEEN 1 AND 104857600),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS message_reads_user_idx ON message_reads(user_id, read_at DESC);
CREATE INDEX IF NOT EXISTS message_reactions_message_idx ON message_reactions(message_id);

-- Communities with explicit membership roles and moderation state.
CREATE TABLE IF NOT EXISTS communities (
    id BIGSERIAL PRIMARY KEY,
    slug VARCHAR(48) NOT NULL UNIQUE,
    title VARCHAR(100) NOT NULL,
    description VARCHAR(1000) NOT NULL DEFAULT '',
    avatar_url TEXT NOT NULL DEFAULT '',
    cover_url TEXT NOT NULL DEFAULT '',
    visibility VARCHAR(12) NOT NULL DEFAULT 'public' CHECK (visibility IN ('public','private')),
    owner_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS community_members (
    community_id BIGINT NOT NULL REFERENCES communities(id) ON DELETE CASCADE,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    role VARCHAR(12) NOT NULL DEFAULT 'member' CHECK (role IN ('owner','admin','moderator','member')),
    joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    muted_until TIMESTAMPTZ,
    PRIMARY KEY (community_id, user_id)
);

CREATE TABLE IF NOT EXISTS community_posts (
    community_id BIGINT NOT NULL REFERENCES communities(id) ON DELETE CASCADE,
    post_id BIGINT NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
    pinned_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (community_id, post_id)
);

CREATE INDEX IF NOT EXISTS community_members_user_idx ON community_members(user_id, community_id);
CREATE INDEX IF NOT EXISTS communities_public_idx ON communities(created_at DESC) WHERE visibility = 'public';
CREATE INDEX IF NOT EXISTS community_posts_feed_idx ON community_posts(community_id, created_at DESC);

-- Music catalog: metadata and opaque object-storage keys, never raw media in SQL rows.
CREATE TABLE IF NOT EXISTS music_tracks (
    id BIGSERIAL PRIMARY KEY,
    owner_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(160) NOT NULL,
    artist VARCHAR(160) NOT NULL DEFAULT '',
    album VARCHAR(160) NOT NULL DEFAULT '',
    artwork_url TEXT NOT NULL DEFAULT '',
    storage_key TEXT NOT NULL,
    mime_type VARCHAR(127) NOT NULL,
    duration_ms INTEGER NOT NULL CHECK (duration_ms BETWEEN 1 AND 3600000),
    visibility VARCHAR(12) NOT NULL DEFAULT 'public' CHECK (visibility IN ('public','unlisted','private')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS music_track_likes (
    track_id BIGINT NOT NULL REFERENCES music_tracks(id) ON DELETE CASCADE,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (track_id, user_id)
);

CREATE TABLE IF NOT EXISTS music_play_events (
    id BIGSERIAL PRIMARY KEY,
    track_id BIGINT NOT NULL REFERENCES music_tracks(id) ON DELETE CASCADE,
    user_id BIGINT REFERENCES users(id) ON DELETE SET NULL,
    played_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    listened_ms INTEGER NOT NULL DEFAULT 0 CHECK (listened_ms >= 0)
);

CREATE INDEX IF NOT EXISTS music_tracks_public_idx ON music_tracks(created_at DESC) WHERE visibility = 'public';
CREATE INDEX IF NOT EXISTS music_play_events_track_idx ON music_play_events(track_id, played_at DESC);

-- Live rooms: lifecycle and participants. Actual media transport is supplied by a
-- dedicated WebRTC/SFU service; the API stores room state and access control.
CREATE TABLE IF NOT EXISTS live_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    host_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(120) NOT NULL,
    description VARCHAR(1000) NOT NULL DEFAULT '',
    status VARCHAR(12) NOT NULL DEFAULT 'scheduled' CHECK (status IN ('scheduled','live','ended')),
    visibility VARCHAR(12) NOT NULL DEFAULT 'public' CHECK (visibility IN ('public','followers','private')),
    transport_room_key TEXT,
    started_at TIMESTAMPTZ,
    ended_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS live_participants (
    live_id UUID NOT NULL REFERENCES live_sessions(id) ON DELETE CASCADE,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    role VARCHAR(12) NOT NULL DEFAULT 'viewer' CHECK (role IN ('host','speaker','moderator','viewer')),
    joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    left_at TIMESTAMPTZ,
    PRIMARY KEY (live_id, user_id)
);

CREATE INDEX IF NOT EXISTS live_sessions_discovery_idx ON live_sessions(created_at DESC) WHERE status = 'live' AND visibility = 'public';
CREATE INDEX IF NOT EXISTS live_participants_user_idx ON live_participants(user_id, joined_at DESC);

-- Privacy controls are explicit and default to conservative discoverability.
CREATE TABLE IF NOT EXISTS user_privacy_settings (
    user_id BIGINT PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    profile_visibility VARCHAR(12) NOT NULL DEFAULT 'public' CHECK (profile_visibility IN ('public','followers','private')),
    message_permission VARCHAR(12) NOT NULL DEFAULT 'everyone' CHECK (message_permission IN ('everyone','followers','nobody')),
    story_visibility VARCHAR(12) NOT NULL DEFAULT 'everyone' CHECK (story_visibility IN ('everyone','followers','close_friends')),
    show_online_status BOOLEAN NOT NULL DEFAULT TRUE,
    show_read_receipts BOOLEAN NOT NULL DEFAULT TRUE,
    allow_tagging BOOLEAN NOT NULL DEFAULT TRUE,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Custom appearance and profile controls; JSONB is for forward-compatible UI options.
CREATE TABLE IF NOT EXISTS user_customization (
    user_id BIGINT PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    theme VARCHAR(16) NOT NULL DEFAULT 'system' CHECK (theme IN ('system','light','dark')),
    accent_color VARCHAR(16) NOT NULL DEFAULT '#8B7CFF',
    profile_background TEXT NOT NULL DEFAULT '',
    profile_effect VARCHAR(24) NOT NULL DEFAULT 'none',
    preferences JSONB NOT NULL DEFAULT '{}'::jsonb,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Explore ranking signals are append-only and can be aggregated without exposing
-- private content; event types are constrained to known product interactions.
CREATE TABLE IF NOT EXISTS explore_events (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT REFERENCES users(id) ON DELETE SET NULL,
    target_kind VARCHAR(16) NOT NULL CHECK (target_kind IN ('post','user','community','track','live')),
    target_id BIGINT NOT NULL,
    event_kind VARCHAR(16) NOT NULL CHECK (event_kind IN ('impression','open','like','save','share','hide','follow')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS explore_events_user_idx ON explore_events(user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS explore_events_target_idx ON explore_events(target_kind, target_id, created_at DESC);
