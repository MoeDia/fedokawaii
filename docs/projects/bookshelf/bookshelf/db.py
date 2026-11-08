"""Every SQL statement of the app. Values always go in as parameters, never into the text."""
import psycopg

SELECT = """
SELECT b.id, b.title, a.name, b.pages, coalesce(max(r.page), 0)
FROM shelf.books b
JOIN shelf.authors a ON a.id = b.author_id
LEFT JOIN shelf.reads r ON r.book_id = b.id
"""
GROUP = " GROUP BY b.id, b.title, a.name, b.pages "


def like(text: str) -> str:
    """Text to match literally inside ILIKE: % and _ lose their meaning."""
    escaped = text.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_")
    return f"%{escaped}%"


def books(conn, q: str = ""):
    """(id, title, author, pages, page) for every book whose title or author holds q."""
    where = "WHERE b.title ILIKE %(q)s OR a.name ILIKE %(q)s" if q else ""
    return conn.execute(SELECT + where + GROUP + "ORDER BY b.title, b.id", {"q": like(q)}).fetchall()


def book(conn, book_id: int):
    return conn.execute(SELECT + "WHERE b.id = %s" + GROUP, (book_id,)).fetchone()


def add_book(conn, title: str, author: str, pages: int) -> int:
    with conn.transaction():
        author_id = conn.execute(
            "INSERT INTO shelf.authors (name) VALUES (%s) "
            "ON CONFLICT (name) DO UPDATE SET name = excluded.name RETURNING id",
            (author,),
        ).fetchone()[0]
        return conn.execute(
            "INSERT INTO shelf.books (title, author_id, pages) VALUES (%s, %s, %s) RETURNING id",
            (title, author_id, pages),
        ).fetchone()[0]


def read_to(conn, book_id: int, page: int) -> bool:
    """Save today's page. False when the book does not exist or the page is past its end."""
    row = conn.execute("SELECT pages FROM shelf.books WHERE id = %s", (book_id,)).fetchone()
    if row is None or not 1 <= page <= row[0]:
        return False
    conn.execute(
        "INSERT INTO shelf.reads (book_id, page) VALUES (%s, %s) "
        "ON CONFLICT (book_id, day) DO UPDATE SET page = excluded.page",
        (book_id, page),
    )
    return True
