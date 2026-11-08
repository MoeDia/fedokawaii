import uvicorn

uvicorn.run("bookshelf.app:app", host="0.0.0.0", port=8000, log_level="warning")
# (0.0.0.0 is inside the box; the box publishes it on the PC's 127.0.0.1 only)
