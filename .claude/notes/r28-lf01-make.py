import sys, importlib.util, pathlib, re
R = pathlib.Path("/home/dia/repos/fedokawaii"); sys.dont_write_bytecode = True
sys.path.insert(0, str(R / "lib"))
spec = importlib.util.spec_from_file_location("bt", R / "tools/build-themes.py"); bt = importlib.util.module_from_spec(spec); spec.loader.exec_module(bt)
import lessons, lessonpage
le = lessons.parse((R / "docs/lessons/wip/rust-ownership.md").read_text(), "rust-ownership")
base = bt.lesson_css()
F = "file:///home/dia/.cache/r28-fonts/"; G = "file:///home/dia/.cache/r27-fonts/"
def face(fam, url, w="400", st="normal"):
    return f'@font-face{{font-family:"{fam}";src:url("{url}");font-weight:{w};font-style:{st}}}'
OPT = {
 0: "",
 # 1 mincho: an old master's book. Shippori Mincho reads, B1 ExtraBold heads (ink pooled in the corners), Sumi Term code, Sumi UI pixel keycaps
 1: face("LF Mincho", F+"shipporimincho/ShipporiMincho-Regular.ttf") + face("LF Mincho", F+"shipporimincho/ShipporiMincho-SemiBold.ttf", "600")
    + face("LF MinchoB1", F+"shipporiminchob1/ShipporiMinchoB1-ExtraBold.ttf", "800")
    + 'html{font-family:"LF Mincho"} h1{font-family:"LF MinchoB1";font-weight:800;font-size:32px;line-height:40px}'
      ' h2{font-family:"LF MinchoB1";font-weight:800;color:var(--strong);letter-spacing:.08em}'
      ' .part{font-family:"Sumi UI"} kbd{font:16px/14px "Sumi UI"}',
 # 2 literata: a modern book serif with optical sizes; Zen Kaku Gothic New bold heads; JetBrains Mono code and keycaps
 2: face("LF Literata", F+"literata/Literata.ttf", "200 900") + face("LF Literata", F+"literata/Literata-Italic.ttf", "200 900", "italic")
    + face("LF Zen", F+"zenkakugothicnew/ZenKakuGothicNew-Bold.ttf", "700")
    + face("LF JB", G+"jetbrainsmono-2.304/x/fonts/ttf/JetBrainsMono-Regular.ttf")
    + 'html{font-family:"LF Literata";font-optical-sizing:auto} h1,h2,.part{font-family:"LF Zen";font-weight:700}'
      ' h2{color:var(--strong);text-transform:uppercase;letter-spacing:.12em;font-size:14px}'
      ' code,pre,.lang,svg text[class],.count{font-family:"LF JB"} code,.code pre{font-size:15px}'
      ' kbd{font:13px/14px "LF JB"}',
 # 3 hyperlegible + pixel heads: Atkinson Hyperlegible Next reads, DotGothic16 pixel heads (the desktop's own world), Iosevka Term code, Sumi UI keycaps
 3: face("LF AHN", F+"atkinsonhyperlegiblenext/AHN.ttf", "200 800") + face("LF Dot", G+"dotgothic16/DotGothic16-Regular.ttf")
    + face("LF Ios", G+"iosevka-term-34.9.1/x/IosevkaTerm-Regular.ttf")
    + 'html{font-family:"LF AHN"} strong,dt,.level b{font-weight:700}'
      ' h1{font-family:"LF Dot";font-weight:400;font-size:32px;line-height:40px} h2,.part{font-family:"LF Dot";font-size:16px}'
      ' h2{color:var(--strong)} code,pre,.lang,svg text[class],.count{font-family:"LF Ios"} code,.code pre{font-size:17px}'
      ' kbd{font:16px/14px "Sumi UI"}',
}
out = pathlib.Path("/dev/shm/r28/lf01")
for n, extra in OPT.items():
    for mood in ("dark", "light"):
        css = base.replace("@media (prefers-color-scheme: dark)", "@media all" if mood == "dark" else "@media not all") + extra
        (out / f"LF-{n}-{mood}.html").write_text(lessonpage.render(le, css))
print("ok")
