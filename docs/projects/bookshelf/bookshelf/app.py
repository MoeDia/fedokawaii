"""The web app: uvicorn bookshelf.app:app. The database comes from the usual PG* variables
(or DATABASE_URL, a libpq connection string)."""
import os
from pathlib import Path
from urllib.parse import parse_qs

import psycopg
from fastapi import FastAPI, HTTPException, Request
from fastapi.responses import HTMLResponse
from fastapi.staticfiles import StaticFiles

from . import db, views

app = FastAPI(docs_url=None, redoc_url=None)


@app.exception_handler(HTTPException)
def failed(request: Request, exc: HTTPException):
    return HTMLResponse(views.message(str(exc.detail)), exc.status_code)


app.mount("/static", StaticFiles(directory=Path(__file__).parent / "static"), name="static")


def connect():
    return psycopg.connect(os.environ.get("DATABASE_URL", ""))


async def form(request: Request) -> dict[str, str]:
    """The fields of an htmx form post (urlencoded), stripped."""
    body = parse_qs((await request.body()).decode(), keep_blank_values=True)
    return {k: v[0].strip() for k, v in body.items()}


def whole(text: str, low: int = 1) -> int:
    if not text.isdecimal() or int(text) < low or int(text) > 100_000:
        raise HTTPException(422, "pages must be a whole number above 0")
    return int(text)


@app.get("/", response_class=HTMLResponse)
def index():
    with connect() as conn:
        return views.PAGE.format(books=views.listing(db.books(conn)))


@app.get("/books", response_class=HTMLResponse)
def books(q: str = ""):
    with connect() as conn:
        return views.listing(db.books(conn, q.strip()))


@app.post("/books", response_class=HTMLResponse)
async def add(request: Request):
    f = await form(request)
    title, author = f.get("title", ""), f.get("author", "")
    if not title or not author:
        raise HTTPException(422, "a book needs a title and an author")
    pages = whole(f.get("pages", ""))
    with connect() as conn:
        try:
            db.add_book(conn, title, author, pages)
        except psycopg.errors.UniqueViolation:
            raise HTTPException(409, "that book is on the shelf already") from None
        return views.listing(db.books(conn))


@app.post("/books/{book_id}/read", response_class=HTMLResponse)
async def read(book_id: int, request: Request):
    page = whole((await form(request)).get("page", ""))
    with connect() as conn:
        if not db.read_to(conn, book_id, page):
            raise HTTPException(422, "no such book, or that page is past its end")
        return views.item(db.book(conn, book_id))
