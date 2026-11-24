---
id: git-remote
title: Sharing a repository, with a key
part: 2
minutes: 15
needs: [git-branches]
standard: 2
software: git 2.56
---
## remember
```quiz
q: Which word does git print when a merge only moves the branch forward?
a: Fast-forward
```

## example
A second copy of the repository, in a folder next to it. After the push, main follows origin/main, the remote's main, which holds the same commit.

```bash
git init -q -b main proj
cd proj
git config user.name "Dia"
git config user.email "dia@example.org"
echo 'print("HELLO")' > hello.py
git add hello.py
git commit -q -m "shout"
cd ..
git init -q --bare -b main remote.git
cd proj
git remote add origin ../remote.git
git push -q -u origin main
git rev-parse --abbrev-ref main@{upstream}
git -C ../remote.git log --format=%s
```
```output
origin/main
shout
```

## idea
A remote is a second copy of your repository, somewhere else: on a server, or on another disk. If your disk dies, the history lives on.

```term remote
another copy of a repository that yours sends commits to and fetches them from; usually on a server
```

git remote add origin ../remote.git gives the copy a short name. origin is the usual first name. git remote -v lists the names and where each points.

```term push
sending your new commits to a remote, so its branch has them too
```

git push -u origin main sends main's commits to origin. -u also remembers the pair: after it, a plain git push or git pull knows where to go. git status then says Your branch is up to date with 'origin/main'. git pull is the other way: it fetches new commits from the remote and merges them into your branch.

A remote made with git init --bare holds only the history, no files to edit.

A server, GitHub for one, needs to know it is you. Over ssh it asks for no account password: it checks a key pair. A passphrase, if you set one, guards the key itself.

```term private key
the half of a key pair that stays on your machine and proves you are you; never shared, with anyone
```

```term public key
the half of a key pair you hand out, in the file ending .pub; it can check a proof, never make one
```

The public key goes to the server once. Then each push, ssh proves you hold the private key, without sending it. Anyone with your private key is you: it never goes in a repository, a chat or a note.

## exercise
Warm-up: Predict first. You commit twice and never push. Your disk dies. How many of those commits does the remote have? Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/git/proj and press [[Enter]]. Type git remote -v and press [[Enter]]: nothing yet, proj has no remote.

Real: Type cd ~/dojo/git and press [[Enter]]. Type git init --bare -b main remote.git and press [[Enter]]: git says where it made the empty repository. Type cd proj and press [[Enter]]. Type git remote add origin ../remote.git and press [[Enter]]; git says nothing. Type git remote -v and press [[Enter]]: origin twice, for fetch and for push. Type git push -u origin main and press [[Enter]]: * [new branch] main -> main, then a line that main now tracks origin/main. Type git status and press [[Enter]]: Your branch is up to date with 'origin/main'. Nothing you typed was a password.

Stretch: Choose and say why. A website asks you to paste a key, and you have two files: id_ed25519 and id_ed25519.pub. Which one goes in? Then find the gap: a friend keeps the other file in their project's repository, "so it is backed up". What can anyone who clones that repository do?

```hint
In the warm-up, ask what push does, and whether it ran. In the stretch, read the two key boxes again: which half is for handing out?
```
```hint
The warm-up: none; only pushed commits are on the remote. The stretch: id_ed25519.pub. Anyone with the repository holds the private key, so the servers take them for your friend: they can push, delete, read whatever the key opens. The key must be replaced at once.
```

## check
```check
run: git -C remote.git log --format=%s main | sed -n 1p
in: git
expect: shout
```

## answer
The newest commit now exists in the remote too.

```do
git init -q --bare -b main remote.git
git -C proj remote add origin ../remote.git
git -C proj push -q -u origin main
```

## behind
A push sends only what the remote lacks: git asks which commits it has, then packs the missing ones. A remote's address can be a folder, an ssh address like git@github.com:you/proj.git, or https. Git works the same over each.

```picture
<svg viewBox="0 0 400 104" role="img" aria-label="the public key goes to the server once; at each push the private key proves it is you and never leaves your machine">
<g data-step="1"><rect class="line" x="8" y="24" width="128" height="56" rx="2"/><text class="ink" x="72" y="48" text-anchor="middle">your machine</text><text class="mark" x="72" y="68" text-anchor="middle">private key</text></g>
<g data-step="2"><rect class="line" x="264" y="24" width="128" height="56" rx="2"/><text class="ink" x="328" y="48" text-anchor="middle">server</text><text class="soft" x="328" y="68" text-anchor="middle">public key</text></g>
<g data-step="3"><path class="mark" d="M136 52 H264"/><text class="soft" x="200" y="44" text-anchor="middle">a proof</text><text class="soft" x="200" y="100" text-anchor="middle">the key itself never travels</text></g>
</svg>
```

Peek: a throw-away key pair, made in a fresh folder: two files, and the one line of the public key.

```peek
cd "$(mktemp -d)" && ssh-keygen -q -t ed25519 -N "" -C peek -f key && ls && cat key.pub
```

## mistakes
- Thinking a commit is safe on the server before git push: it is only on your disk.
- Pasting the file without .pub into a website: that is the private key; make a new pair.
- Typing your account password for a push over ssh: the key pair is the proof.

## quiz
```quiz
q: Which command sends main's commits to origin and remembers the pair?
a: git push -u origin main
q: Which file of a key pair goes to the server, by its ending?
a: .pub
q: Which command lists a repository's remotes and where each points?
a: git remote -v
```

## next
Next: the whole system once more, from the top.

## checked
- Git manual (git remote), 2.56: https://git-scm.com/docs/git-remote
- Git manual (git push, -u), 2.56: https://git-scm.com/docs/git-push
- Git manual (git init, --bare), 2.56: https://git-scm.com/docs/git-init
- ssh-keygen(1), OpenSSH-10.5p1: https://man.openbsd.org/ssh-keygen
- GitHub Docs (connecting with SSH), 2026-11: https://docs.github.com/en/authentication/connecting-to-github-with-ssh
