-- Run the following in two psql windows to demonstrate deadlock.
-- Window A:
BEGIN; UPDATE playlists SET description='A' WHERE id=1;
-- Window B:
BEGIN; UPDATE playlists SET description='B' WHERE id=2;
-- A next:
UPDATE playlists SET description='A' WHERE id=2;
-- B next:
UPDATE playlists SET description='B' WHERE id=1;
-- PostgreSQL detects deadlock and aborts one transaction. Then ROLLBACK in both windows.
