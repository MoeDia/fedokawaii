-- The shelf: three tables in their own schema. Running this file again starts from nothing.
DROP SCHEMA IF EXISTS shelf CASCADE;
CREATE SCHEMA shelf;

CREATE TABLE shelf.authors (
  id   int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name text NOT NULL UNIQUE
);

CREATE TABLE shelf.books (
  id        int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  title     text NOT NULL,
  author_id int NOT NULL REFERENCES shelf.authors (id),
  pages     int NOT NULL CHECK (pages > 0),
  UNIQUE (title, author_id)
);
CREATE INDEX books_author_idx ON shelf.books (author_id);

-- One row per book per day: the page you reached.
CREATE TABLE shelf.reads (
  book_id int  NOT NULL REFERENCES shelf.books (id) ON DELETE CASCADE,
  day     date NOT NULL DEFAULT current_date,
  page    int  NOT NULL CHECK (page > 0),
  PRIMARY KEY (book_id, day)
);
