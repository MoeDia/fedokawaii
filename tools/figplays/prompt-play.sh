panel; ready; nap 1
mkdir -p ~/repos/notes && cd ~/repos/notes && git init -q . 2>/dev/null; echo a >a.txt; git add a.txt; git -c user.name=x -c user.email=x@x commit -qm a; echo b >>a.txt; touch c.txt
footclient -D $HOME/repos/notes >/dev/null 2>&1 & nap 3
text "ls"; key Return; nap 1
text "false"; key Return; nap 1
text "git status -s"; key Return; nap 1.5
shot prompt 0,40 1000x300
