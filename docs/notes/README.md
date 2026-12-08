# docs/notes — why the hard parts work the way they do

The design notes behind the parts of fedokawaii that need more than a comment. Each one is cited by the code it
explains; read the note before changing that code.

| note | what it explains | cited by |
|---|---|---|
| `update-design.md` | the update: snapshot first, the update proven in a copy, rollback, holding back one package, undo, the next Fedora | `lib/update/`, `configs/setup/kawa-snap`, `setup.sh` s_layout |
| `f45-facts.md` | every Fedora 45 fact the update relies on, each with its man page, unit or source and the date it was read | `lib/update/`, `update-design.md` |
| `fixer-bench.md` | the local AI fixer: the model and the runtime chosen by measurement, the bench and its results | `configs/setup/kawa-fixer` |
| `iso-design.md` | the installer ISO: Fedora's signed boot chain kept, what is replayed, how it stays byte-identical | `tools/build-iso.sh`, `iso/inputs.sh` |
| `design-research.md` | the sources behind `docs/design-system.md` (contrast, type, pixel art) | `docs/design-system.md` |
| `chess-research.md`, `typing-research.md` | the evidence behind the chess and typing courses | `docs/learn/` |
| `bug-knowledge.md` | the kinds of fault the code passes looked for | `docs/research/ai-failure-modes.md` |

A path under `.claude/` in a note names a record of the rounds that built fedokawaii; those records are not part of
the release.
