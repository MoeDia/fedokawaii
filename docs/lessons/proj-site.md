---
id: proj-site
title: The site project and its licence
part: 2
minutes: 25
needs: [proj-bookshelf]
standard: 2
software: python 3.15
---
## remember
```quiz
q: Which three questions does a README answer, in order?
a: what is this, how do I run it, how do I know it works
```

## example
The start of a licence file, and its three first lines read back:

```bash
printf 'MIT License\n\nCopyright (c) 2026 Dia\n\nPermission is hereby granted, free of charge\n' > LICENSE
head -n 3 LICENSE
grep -c 'free of charge' LICENSE
```
```output
MIT License

Copyright (c) 2026 Dia
1
```

## idea
A licence is a file that says what others may do with your work. Without one, the law says: nothing.

```term copyright
the law that gives a work to its maker; nobody else may copy or change it without leave
```

You have copyright the moment you write a thing. You ask nobody and pay nothing.

```term licence
a file that says what others may do with a work, and on what terms
```

The file is named `LICENSE`, spelled the American way, so people and programs find it. Which text goes in? Never write your own: use a known one, whole.

```term MIT
the MIT License: anyone may use, change, share and sell the work, if its notice stays in each copy
```

The MIT text has three parts. The first gives leave. The second sets one condition: the copyright line and the leave stay in every copy. The third promises nothing: if the work breaks, the maker is not to blame.

The year and the name on the copyright line are yours to fill in. Every other word stays as it is.

## exercise
Warm-up: Predict first. A stranger finds a page of yours with no licence. May they put it on their own site? Press [[Super+Return]]: a terminal opens. Type mkdir -p ~/dojo/projects/site and press [[Enter]], then cd ~/dojo/projects/site and [[Enter]]. Type git init -b main and press [[Enter]], then the two git config lines of day 129.

Real: The test first. Write test_site.py with nvim:

```python
page = open("index.html").read()

assert "<title>" in page
print("ok")
```

Add it and commit it as "add tests". Type `cp ~/dojo/site/index.html .` and press [[Enter]]: the page you made on day 93. Type python3 test_site.py and press [[Enter]]: ok. Add index.html and commit it as "add code". Write a README.md as on day 130. Run is python3 -m http.server 8000, Tests is python3 test_site.py. Commit it as "add README".

Now the licence. Type `cp /usr/local/lib/fedokawaii/docs/projects/site/LICENSE .` and press [[Enter]]. Type `nvim LICENSE` and press [[Enter]]. Read all of it. Find the three parts. Make the copyright line say Copyright (c) 2026 and your own name, save and quit. Add it and commit it as "add licence".

Stretch: Explain it back. Type nvim ~/notes/explain-proj-site.md and press [[Enter]], then i. In your own words: what may a stranger do with your site now, what must they keep, and what did you not promise? Save, then read the second hint.

```hint
Look for the sentences that start with Permission, The above copyright notice, and THE SOFTWARE IS PROVIDED.
```
```hint
The warm-up: no; with no licence the law says nothing is allowed. If the test says No such file, you are not in ~/dojo/projects/site.

Your words should say: copyright is yours from the start; with no licence nobody may copy or change the work; MIT lets anyone use, change, share and sell it; the copyright line and the leave stay in every copy; you promise nothing about how it works.
```

## check
```check
run: cd site && git log --reverse --format=%s | grep -x -e 'add tests' -e 'add code' -e 'add README' -e 'add licence' && python3 test_site.py && head -n 1 LICENSE && grep -c '^Copyright (c) 2026 .' LICENSE && grep -c 'WITHOUT WARRANTY OF ANY KIND' LICENSE
in: projects
expect: add tests
expect: add code
expect: add README
expect: add licence
expect: ok
expect: MIT License
expect: 1
expect: 1
```

## answer
Four commits; the licence is the MIT text, whole, with one line filled in.

```do
mkdir -p site
git -C site init -q -b main
git -C site config user.name "Dia"
git -C site config user.email "dia@example.org"
```
```file site/test_site.py
page = open("index.html").read()

assert "<title>" in page
print("ok")
```
```do
git -C site add test_site.py
git -C site commit -q -m "add tests"
cp ../site/index.html site/
git -C site add index.html
git -C site commit -q -m "add code"
```
```file site/README.md
# site

My own page: what I read and what I make.

## Run

    python3 -m http.server 8000

## Tests

    python3 test_site.py
```
```do
git -C site add README.md
git -C site commit -q -m "add README"
```
```file site/LICENSE
MIT License

Copyright (c) 2026 Mohamed Eldoush

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
```do
git -C site add LICENSE
git -C site commit -q -m "add licence"
```

## behind
Nothing runs a licence: it is read by people, and by programs that look for a file of that name. GitHub names the licence beside the project. Fedora does the same for every program on your PC: each package says its licence, and its text lies under /usr/share/licenses.

```picture
<svg viewBox="0 0 440 116" role="img" aria-label="the MIT License in three parts: the leave to use, change and share; the notice that stays; no promise">
<g data-step="1"><rect class="line" x="8" y="8" width="130" height="28" rx="2"/><text class="ink" x="73" y="27" text-anchor="middle">1 the leave</text><text class="ink" x="154" y="27">use, change, share and sell</text></g>
<g data-step="2"><rect class="line" x="8" y="44" width="130" height="28" rx="2"/><text class="ink" x="73" y="63" text-anchor="middle">2 the terms</text><text class="ink" x="154" y="63">the notice stays in each copy</text></g>
<g data-step="3"><rect class="line" x="8" y="80" width="130" height="28" rx="2"/><text class="ink" x="73" y="99" text-anchor="middle">3 the end</text><text class="ink" x="154" y="99">no promise that it works</text></g>
</svg>
```

Peek at the licences of four programs you use every day. Two of them name MIT, beside others.

```peek
rpm -q --qf '%{NAME}: %{LICENSE}\n' bash jq neovim python3
```

## mistakes
- No licence, because the project is small: then nobody may copy even one line of it.
- A licence of your own words: no one knows what it allows, so no one dares to use the work.
- Somebody else's picture or font in your project: your licence covers your own work only.

## quiz
```quiz
q: What does the law allow others to do with work that has no licence?
a: nothing
q: What is the licence file called?
a: LICENSE
q: Which licence lets anyone use, change, share and sell the work if its notice stays?
a: MIT
```

## next
Next: the habit tracker and its .gitignore.

## checked
- Open Source Initiative, The MIT License, 2026-11: https://opensource.org/license/mit
- GitHub Docs (licensing a repository), 2026-11: https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/licensing-a-repository
- The Python Standard Library (http.server), 3.15: https://docs.python.org/3.15/library/http.server.html
- Fedora Packaging Guidelines (license text, /usr/share/licenses), 2026-11: https://docs.fedoraproject.org/en-US/packaging-guidelines/LicensingGuidelines/
- Git manual (git commit), 2.56: https://git-scm.com/docs/git-commit
