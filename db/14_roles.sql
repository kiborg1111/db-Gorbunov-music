\getenv reader_password APP_READER_PASSWORD
\getenv writer_password APP_WRITER_PASSWORD

DO $$ BEGIN
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname='app_reader') THEN
        CREATE ROLE app_reader LOGIN; 
    END IF;
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname='app_writer') THEN
        CREATE ROLE app_writer LOGIN IN ROLE app_reader;
    END IF;
END $$;
ALTER ROLE app_reader PASSWORD :'reader_password';
ALTER ROLE app_writer PASSWORD :'writer_password';

GRANT USAGE ON SCHEMA public TO app_reader,app_writer;
GRANT SELECT ON v_track_catalog,v_playlist_contents TO app_reader;
REVOKE ALL ON artists,albums,tracks,playlists,playlist_tracks,listenings FROM app_reader;
GRANT SELECT ON v_track_catalog,v_playlist_contents TO app_writer;
GRANT EXECUTE ON FUNCTION add_track_to_playlist(integer,integer,integer) TO app_writer;
REVOKE INSERT,UPDATE,DELETE ON artists,albums,tracks,playlists,playlist_tracks,listenings FROM app_writer;
