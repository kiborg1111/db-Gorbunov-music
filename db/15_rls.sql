CREATE TABLE IF NOT EXISTS user_playlists(
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    owner_name text NOT NULL DEFAULT session_user,
    playlist_name text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE user_playlists ENABLE ROW LEVEL SECURITY;
CREATE POLICY user_playlists_owner_policy ON user_playlists
USING (owner_name=session_user)
WITH CHECK (owner_name=session_user);
