"""Assembles the README images from the output of SnapshotTests/readme. Run through screenshots.sh."""
import base64, sys
src, out = sys.argv[1:3]
FONT = "font-family:-apple-system,'SF Pro Rounded',sans-serif"

def img(name, width, style=""):
    data = base64.b64encode(open(f"{src}/readme-{name}.png", "rb").read()).decode()
    return f'<img src="data:image/png;base64,{data}" style="width:{width}px;display:block;{style}">'

def window(name, width):
    dots = "".join(f'<i style="position:absolute;top:{14*width/860}px;left:{(14+i*20)*width/860}px;width:{12*width/860}px;'
                   f'height:{12*width/860}px;border-radius:50%;background:{c}"></i>' for i, c in enumerate(["#ff5f57", "#febc2e", "#28c840"]))
    return (f'<div style="position:relative;width:{width}px;border-radius:14px;overflow:hidden;'
            f'box-shadow:0 0 0 .5px rgba(0,0,0,.25),0 18px 40px rgba(60,20,10,.28)">{img(name, width)}{dots}</div>')

def page(name, body):
    open(f"{out}/{name}.html", "w").write(
        f'<!doctype html><meta charset="utf-8"><body style="margin:0;overflow:hidden;{FONT}">{body}')

def at(x, y, body): return f'<div style="position:absolute;left:{x}px;top:{y}px">{body}</div>'

arrow = '<div style="position:absolute;left:206px;top:-8px;width:18px;height:18px;transform:rotate(45deg);background:#fdeae6;border-radius:3px"></div>'
panel = (f'<div style="position:relative;filter:drop-shadow(0 16px 30px rgba(60,20,10,.32))">{arrow}'
         f'<div style="position:relative;border-radius:16px;overflow:hidden">{img("panel", 360)}</div></div>')
backdrop = '<div style="position:absolute;left:0;top:0;width:1200px;height:760px;background:linear-gradient(135deg,#ffd9a8,#ff9f7d 55%,#f47f9b)"></div>'
bar = ('<div style="position:absolute;left:0;top:0;width:1200px;height:32px;background:rgba(255,255,255,.55)"></div>'
       + at(963, 5, img("menubar", 103))
       + at(1080, 8, '<span style="font-size:13px;font-weight:500;white-space:nowrap;color:#2a1510">Tue 29 Dec&ensp;09:41</span>'))
page("hero", backdrop + bar + at(48, 84, window("home", 800)) + at(790, 46, panel))
for name in ["subscriptions", "month", "spending", "settings"]:
    page(name, at(40, 24, window(name, 860)))
page("calendar", at(40, 24, f'<div style="border-radius:14px;overflow:hidden;box-shadow:0 0 0 .5px rgba(0,0,0,.25),0 18px 40px rgba(60,20,10,.28)">{img("form", 430)}</div>'))
page("download", '<div style="margin:4px;width:252px;height:56px;border-radius:28px;background:linear-gradient(#ff7a52,#e8532b);color:#fff;'
     'display:flex;align-items:center;justify-content:center;gap:10px;font-size:19px;font-weight:700">'
     '<svg width="18" height="20" viewBox="0 0 18 20" fill="none" stroke="#fff" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round">'
     '<path d="M9 2v10M4.5 8 9 12.5 13.5 8M2 17.5h14"/></svg>Download for Mac</div>')
