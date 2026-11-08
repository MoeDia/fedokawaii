"""The HTML the server sends. Everything that comes from the database goes through escape."""
from html import escape


def item(row) -> str:
    book_id, title, author, pages, page = row
    percent = page * 100 // pages
    state = "not started" if page == 0 else f"page {page} of {pages}"
    return (
        f'<li id="book-{book_id}">'
        f'<span class="title">{escape(title)}</span> <span class="author">{escape(author)}</span>'
        f'<progress max="{pages}" value="{page}" aria-label="{percent} %"></progress>'
        f'<span class="state">{state}</span>'
        f'<form hx-post="/books/{book_id}/read" hx-target="#book-{book_id}" hx-swap="outerHTML">'
        f'<input name="page" type="number" min="1" max="{pages}" required aria-label="page reached">'
        f"<button>save</button></form></li>"
    )


def listing(rows) -> str:
    return "\n".join(item(r) for r in rows) or '<li class="empty">no book matches</li>'


def message(text: str) -> str:
    return f'<p class="error" role="alert">{escape(text)}</p>'


PAGE = """<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>bookshelf</title>
<link rel="stylesheet" href="/static/style.css">
<script src="/static/htmx.min.js" defer></script>
<script src="/static/app.js" defer></script>
</head>
<body>
<h1>bookshelf</h1>
<input type="search" name="q" placeholder="title or author" aria-label="search"
  hx-get="/books" hx-trigger="input changed delay:200ms, search" hx-target="#books">
<div id="msg"></div>
<ul id="books">
{books}
</ul>
<form class="add" hx-post="/books" hx-target="#books" hx-on::after-request="if (event.detail.successful) this.reset()">
<input name="title" placeholder="title" required>
<input name="author" placeholder="author" required>
<input name="pages" type="number" min="1" placeholder="pages" required>
<button>add</button>
</form>
</body>
</html>
"""
