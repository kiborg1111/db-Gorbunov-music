CREATE TYPE listening_source AS ENUM ('web', 'mobile', 'desktop');

CREATE TABLE artists (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name text NOT NULL UNIQUE,
    country text NOT NULL,
    founded_year integer CHECK (founded_year BETWEEN 1900 AND 2100)
);

CREATE TABLE albums (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    artist_id integer NOT NULL REFERENCES artists(id) ON DELETE CASCADE,
    title text NOT NULL,
    release_date date NOT NULL CHECK (release_date <= CURRENT_DATE),
    genre text NOT NULL,
    UNIQUE (artist_id, title)
);

CREATE TABLE tracks (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    album_id integer NOT NULL REFERENCES albums(id) ON DELETE CASCADE,
    title text NOT NULL,
    duration_sec integer NOT NULL CHECK (duration_sec BETWEEN 1 AND 3600),
    track_number integer NOT NULL CHECK (track_number > 0),
    UNIQUE (album_id, track_number)
);

CREATE TABLE playlists (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name text NOT NULL UNIQUE,
    description text,
    max_tracks integer NOT NULL DEFAULT 50 CHECK (max_tracks BETWEEN 1 AND 500),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE playlist_tracks (
    playlist_id integer NOT NULL REFERENCES playlists(id) ON DELETE CASCADE,
    track_id integer NOT NULL REFERENCES tracks(id) ON DELETE RESTRICT,
    position integer NOT NULL CHECK (position > 0),
    added_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (playlist_id, track_id),
    UNIQUE (playlist_id, position)
);

CREATE TABLE listenings (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    track_id integer NOT NULL REFERENCES tracks(id) ON DELETE RESTRICT,
    listened_at timestamptz NOT NULL DEFAULT now(),
    duration_listened_sec integer NOT NULL CHECK (duration_listened_sec > 0),
    source listening_source NOT NULL DEFAULT 'web'
);
