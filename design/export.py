"""Menulis HTML untuk tiap aset. Pakai lewat export.sh."""
import sys, os
import mascot as m
out=sys.argv[1]
# Wajah senang (dan kedipnya) mengikuti warna pilihan pengguna; tiga lainnya punya warna tetap.
COLORS={"oranye":"coral","pink":"pink","ungu":"ungu","biru":"biru"}
MOODS=[("tidur","tidur","mint"),("kaget","kaget","amber"),("kesal","kesal","red")]
MOODS+=[(f"senang-{n}","senang",c) for n,c in COLORS.items()]

def mini_face(mood,ink,uid):
    # Wajah lebih besar dan tebal supaya terbaca di 22pt.
    s=lambda d,w=17:f'<path d="{d}" fill="none" stroke="{ink}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"/>'
    def e(x,y,r): return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{ink}"/><circle cx="{x-r*.3}" cy="{y-r*.35}" r="{r*.36}" fill="#fff"/>'
    return {"senang":e(112,142,23)+e(208,142,23)+s("M132 188q28 26 56 0"),
            "tidur":s("M88 142q23 20 46 0")+s("M186 142q23 20 46 0")+s("M144 192q16 12 32 0",15),
            "kaget":e(112,138,27)+e(208,138,27)+f'<ellipse cx="160" cy="200" rx="15" ry="18" fill="{ink}"/>',
            "kesal":s("M84 108L134 130")+s("M236 108L186 130")+e(114,156,19)+e(206,156,19)+s("M136 208q24 -20 48 0")}[mood]

def write(name,w,body): open(os.path.join(out,name+".html"),"w").write(m.page(w,w,body,"transparent"))

for name,mood,color in MOODS+[(f"kedip-{n}","kedip",c) for n,c in COLORS.items()]:
    write(f"mascot-{name}",320,m.mascot("dua",color,mood,0,0,320))
full=m.face
for name,mood,color in MOODS:
    m.face=lambda md,ink,ck,uid: mini_face(md,ink,uid)
    svg=m.mascot("dua",color,mood,0,0,352,False).replace('viewBox="0 0 320 320"','viewBox="38 36 244 244"')
    write(f"menubar-{name}",352,svg)

def icon(face,scale,offset):
    m.face=face
    inner=m.mascot("dua","coral","senang",(1024-scale)/2,(1024-scale)/2+offset,scale,face is full)
    return f'''<defs><linearGradient id="bg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFF6E6"/><stop offset="1" stop-color="#FFD3AE"/></linearGradient><filter id="ds" x="-20%" y="-20%" width="140%" height="140%"><feGaussianBlur stdDeviation="12"/></filter></defs>
<rect x="100" y="112" width="824" height="824" rx="185" fill="#2a1408" opacity=".3" filter="url(#ds)"/><rect x="100" y="100" width="824" height="824" rx="185" fill="url(#bg)"/><rect x="103" y="103" width="818" height="818" rx="182" fill="none" stroke="#fff" stroke-opacity=".55" stroke-width="6"/>{inner}'''
write("icon",1024,icon(full,800,0))
write("icon-small",1024,icon(lambda md,ink,ck,uid: mini_face(md,ink,uid),900,8))
