-- Create a normal login role and test RLS (owner/superuser bypasses RLS).
CREATE ROLE playlist_user LOGIN PASSWORD 'replace_this_password';
GRANT USAGE ON SCHEMA public TO playlist_user;
GRANT SELECT,INSERT ON user_playlists TO playlist_user;
GRANT USAGE,SELECT ON SEQUENCE user_playlists_id_seq TO playlist_user;
SET ROLE playlist_user;
INSERT INTO user_playlists(playlist_name) VALUES('My private playlist');
SELECT * FROM user_playlists;
RESET ROLE;
