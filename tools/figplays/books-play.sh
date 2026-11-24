mkdir -p ~/books ~/downloads ~/.local/share/zathura
B=/dev/shm/a-fig/bk4; mkdir -p $B; python3 /home/dia/dojo/fedokawaii/tools/figplays/make-books.py $B
cp $B/Pragmatic-Programmer.pdf ~/books/"Pragmatic Programmer.pdf"; cp $B/Hagakure.pdf ~/books/; cp $B/Haskell-Book.pdf ~/books/"Learn Haskell.pdf"
cp $B/Hokusai-Prints.pdf ~/downloads/; cp $B/Hagakure.pdf ~/downloads/"The Linux Command Line.pdf"
python3 - <<'P'
import sqlite3,os,time
h=os.path.expanduser('~'); c=sqlite3.connect(h+'/.local/share/zathura/bookmarks.sqlite')
c.execute('create table if not exists fileinfo (file TEXT PRIMARY KEY, page INTEGER, offset INTEGER, zoom REAL, rotation INTEGER, pages_per_row INTEGER, first_page_column INTEGER, position_x REAL, position_y REAL, time TIMESTAMP)')
now=time.time()
for n,p,ago in (("Pragmatic Programmer",6,3600*5),("Hagakure",11,86400*3),("Learn Haskell",2,86400*9)):
    c.execute('insert or replace into fileinfo(file,page,time) values(?,?,?)',(f"{h}/books/{n}.pdf",p,time.strftime('%Y-%m-%d %H:%M:%S',time.gmtime(now-ago))))
c.commit()
P
panel; ready; warm; nap 1
shot base
chord logo r; nap 4; shot books; chord ctrl a; nap 2; key Down; nap 0.3; shot books-add; key Escape; key Escape; nap 1
