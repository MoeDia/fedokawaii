from datetime import date, timedelta

from textual.app import App, ComposeResult
from textual.binding import Binding
from textual.widgets import DataTable, Footer, Header, Input

from .store import Store, default_path

DAYS = 14


class HabitApp(App):
    TITLE = "habits"
    CSS = "Input { dock: bottom; display: none; } Input.on { display: block; }"
    BINDINGS = [
        Binding("space", "toggle", "check today"),
        Binding("a", "add", "add"),
        Binding("d", "delete", "delete"),
        Binding("q", "quit", "quit"),
    ]

    def __init__(self, store: Store | None = None, today: date | None = None):
        super().__init__()
        self.store = store or Store(default_path())
        self.today = today or date.today()

    def compose(self) -> ComposeResult:
        yield Header()
        yield DataTable(cursor_type="row")
        yield Input(placeholder="new habit, Enter to keep, Esc to cancel")
        yield Footer()

    def on_mount(self) -> None:
        self.refill()

    def refill(self) -> None:
        table = self.query_one(DataTable)
        row = table.cursor_row
        table.clear(columns=True)
        table.add_column("habit")
        table.add_column("streak")
        for i in range(DAYS - 1, -1, -1):
            table.add_column((self.today - timedelta(days=i)).strftime("%d"))
        for name in self.store.names():
            cells = [
                "x" if self.store.done(name, self.today - timedelta(days=i)) else "."
                for i in range(DAYS - 1, -1, -1)
            ]
            table.add_row(name, str(self.store.streak(name, self.today)), *cells, key=name)
        if self.store.names():
            table.move_cursor(row=min(row, len(self.store.names()) - 1))

    def current(self) -> str | None:
        table = self.query_one(DataTable)
        if not self.store.names():
            return None
        return table.coordinate_to_cell_key(table.cursor_coordinate).row_key.value

    def action_toggle(self) -> None:
        name = self.current()
        if name:
            self.store.toggle(name, self.today)
            self.refill()

    def action_delete(self) -> None:
        name = self.current()
        if name:
            self.store.remove(name)
            self.refill()

    def action_add(self) -> None:
        box = self.query_one(Input)
        box.add_class("on")
        box.focus()

    def on_input_submitted(self, event: Input.Submitted) -> None:
        self.store.add(event.value)
        self.close_input()
        self.refill()

    def on_key(self, event) -> None:
        if event.key == "escape" and self.query_one(Input).has_class("on"):
            self.close_input()

    def close_input(self) -> None:
        box = self.query_one(Input)
        box.value = ""
        box.remove_class("on")
        self.query_one(DataTable).focus()
