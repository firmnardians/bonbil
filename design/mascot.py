import math, sys
# palette: light, main, dark, deep shadow, ink, cheek
PAL = dict(
 coral=("#FFC0A3","#FF8258","#F0582F","#B52C10","#3A130B","#FF4F4F"),
 mint =("#C4F7DF","#63DDAE","#27B98A","#0B7458","#06352B","#FF8FA0"),
 amber=("#FFEBA0","#FFC73A","#F79F0C","#B96200","#3D2200","#FF7A45"),
 pink =("#FFD0E4","#FF86B7","#EE4E8F","#A8155A","#3D0A24","#F0306E"),
 purple =("#DDD3FF","#A48BFF","#7857EE","#4322B0","#1B0D4A","#F05FB0"),
 blue =("#C2E4FF","#62B2FF","#2A83EC","#0A4AA6","#071F45","#F2719A"),
 red  =("#FFA8A0","#FA5A55","#DD2C38","#8E0D22","#380610","#B80F2C"),
)
FOLD=54
def shape(kind):
    pts=[]
    if kind == "round":
        n=8
        for i in range(720):
            t=math.radians(i/2); r=101+5*math.cos(n*t)
            pts.append((160+r*1.05*math.cos(t),158+r*.98*math.sin(t)))
    else:
        x0,x1,n=(66,254,3); amp=8; yb=244; yt=70
        bot=[(x0+(x1-x0)*i/160, yb+amp*math.cos(2*math.pi*n*i/160)) for i in range(161)]
        if kind=="folded":
            r=26
            pts+=[(x0+r-r*math.cos(math.radians(d)), yt+r-r*math.sin(math.radians(d))) for d in range(0,91,5)]
            pts+=[(x1-FOLD,yt),(x1,yt+FOLD)]
        else:
            pts+=[(x, yt-amp*math.cos(2*math.pi*n*i/160)) for i,(x,_) in enumerate(bot)]
        side=[yt+FOLD+(yb-yt-FOLD)*i/30 for i in range(31)]
        pts+=[(x1,y) for y in side]+bot[::-1]+[(x0,y) for y in side[::-1]]
        # bulge the sides slightly
        pts=[(160+(x-160)*(1+.055*math.sin(math.pi*min(1,max(0,(y-yt)/(yb-yt))))),y) for x,y in pts]
    return "M"+"L".join(f"{x:.1f} {y:.1f}" for x,y in pts)+"Z"
def fold(u,l,sh):
    # folded top right corner, so it clearly reads as paper
    d="M208 61Q206 108 214 114Q222 121 267 119Z"
    return f'<path d="{d}" fill="{sh}" opacity=".55" transform="translate(-5 9)" filter="url(#b6)"/><path d="{d}" fill="url(#f{u})" stroke="url(#f{u})" stroke-width="9" stroke-linejoin="round"/>'
def eye(x,y,rx,ry,ink,uid):
    return f'''<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="url(#eye{uid})"/>
<ellipse cx="{x}" cy="{y+ry*.52:.1f}" rx="{rx*.55:.1f}" ry="{ry*.28:.1f}" fill="#fff" opacity=".22" filter="url(#b2)"/>
<ellipse cx="{x-rx*.3:.1f}" cy="{y-ry*.38:.1f}" rx="{rx*.36:.1f}" ry="{ry*.32:.1f}" fill="#fff"/>
<circle cx="{x+rx*.36:.1f}" cy="{y+ry*.3:.1f}" r="{rx*.14:.1f}" fill="#fff" opacity=".85"/>'''
def face(m,ink,cheek,uid):
    s=lambda d,w=7:f'<path d="{d}" fill="none" stroke="{ink}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"/>'
    ck=lambda y,o=.55:"".join(f'<ellipse cx="{x}" cy="{y}" rx="19" ry="12" fill="{cheek}" opacity="{o}" filter="url(#b6)"/>' for x in (98,222))
    if m=="happy":
        return ck(184)+eye(124,152,15,19,ink,uid)+eye(196,152,15,19,ink,uid)+f'<path d="M142 174Q160 180 178 174Q177 198 160 198Q143 198 142 174Z" fill="{ink}" stroke="{ink}" stroke-width="5" stroke-linejoin="round"/><ellipse cx="160" cy="192" rx="9" ry="5.500" fill="#FF7C86"/>'
    if m=="blink":
        return ck(184)+s("M108 156q16 -15 32 0")+s("M180 156q16 -15 32 0")+f'<path d="M142 174Q160 180 178 174Q177 198 160 198Q143 198 142 174Z" fill="{ink}" stroke="{ink}" stroke-width="5" stroke-linejoin="round"/><ellipse cx="160" cy="192" rx="9" ry="5.500" fill="#FF7C86"/>'
    if m=="asleep":
        return ck(182)+s("M108 154q15 13 30 0")+s("M182 154q15 13 30 0")+s("M152 182q8 7 16 0",6)
    if m=="surprised":
        return ck(190)+s("M108 116q14 -10 28 -4",6)+s("M212 116q-14 -10 -28 -4",6)+eye(124,152,18,22,ink,uid)+eye(196,152,18,22,ink,uid)+f'<ellipse cx="160" cy="194" rx="9" ry="11" fill="{ink}"/><ellipse cx="160" cy="199" rx="5.500" ry="4" fill="#FF7C86"/>'
    if m=="grumpy":
        return ck(186,.6)+eye(126,158,14,16,ink,uid)+eye(194,158,14,16,ink,uid)+s("M104 128L138 141",8)+s("M216 128L182 141",8)+s("M146 196q14 -12 28 0",7)
_n=[0]
def mascot(kind,color,mood,x,y,w,ground=True):
    _n[0]+=1; u=_n[0]; l,c,d,sh,ink,ck=PAL[color]; p=shape(kind)
    g=f'<ellipse cx="160" cy="284" rx="84" ry="11" fill="{sh}" opacity=".32" filter="url(#b8)"/>' if ground else ""
    return f'''<svg x="{x}" y="{y}" width="{w}" height="{w}" viewBox="0 0 320 320" overflow="visible"><defs>
<radialGradient id="g{u}" gradientUnits="userSpaceOnUse" cx="122" cy="84" r="225"><stop offset="0" stop-color="{l}"/><stop offset=".42" stop-color="{c}"/><stop offset="1" stop-color="{d}"/></radialGradient>
<linearGradient id="f{u}" x1=".75" y1="0" x2=".15" y2="1"><stop offset="0" stop-color="{c}"/><stop offset="1" stop-color="#FFF1E8"/></linearGradient><radialGradient id="eye{u}" cx=".5" cy=".3" r=".8"><stop offset="0" stop-color="{ink}"/><stop offset=".6" stop-color="{ink}"/><stop offset="1" stop-color="{sh}"/></radialGradient>
<filter id="puff{u}" x="-20%" y="-20%" width="140%" height="140%" color-interpolation-filters="sRGB">
<feComponentTransfer in="SourceAlpha" result="inv"><feFuncA type="table" tableValues="1 0"/></feComponentTransfer>
<feGaussianBlur in="inv" stdDeviation="15" result="ib"/><feOffset in="ib" dx="-9" dy="-17" result="o1"/><feFlood flood-color="{sh}" flood-opacity=".72"/><feComposite in2="o1" operator="in"/><feComposite in2="SourceAlpha" operator="in" result="dark"/>
<feGaussianBlur in="inv" stdDeviation="8" result="ib2"/><feOffset in="ib2" dx="6" dy="9" result="o2"/><feFlood flood-color="#fff" flood-opacity=".75"/><feComposite in2="o2" operator="in"/><feComposite in2="SourceAlpha" operator="in" result="lite"/>
<feGaussianBlur in="inv" stdDeviation="3" result="ib3"/><feOffset in="ib3" dx="-1" dy="-4" result="o3"/><feFlood flood-color="{l}" flood-opacity=".65"/><feComposite in2="o3" operator="in"/><feComposite in2="SourceAlpha" operator="in" result="rim"/>
<feMerge><feMergeNode in="SourceGraphic"/><feMergeNode in="dark"/><feMergeNode in="lite"/><feMergeNode in="rim"/></feMerge></filter></defs>{g}
<g filter="url(#puff{u})"><path d="{p}" fill="url(#g{u})" stroke="url(#g{u})" stroke-width="26" stroke-linejoin="round"/></g>{fold(u,l,sh) if kind=="folded" else ""}
<ellipse cx="112" cy="82" rx="36" ry="13" fill="#fff" opacity=".6" transform="rotate(-16 112 82)" filter="url(#b6)"/>
<ellipse cx="98" cy="84" rx="13" ry="6" fill="#fff" opacity=".85" transform="rotate(-28 98 84)" filter="url(#b2)"/>
{face(mood,ink,ck,u)}</svg>'''
def icon(x,y,w,bg,inner):
    _n[0]+=1;u=_n[0]
    return f'''<svg x="{x}" y="{y}" width="{w}" height="{w}" viewBox="0 0 400 400" overflow="visible"><defs><linearGradient id="bg{u}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{bg[0]}"/><stop offset="1" stop-color="{bg[1]}"/></linearGradient></defs>
<rect x="20" y="30" width="360" height="360" rx="84" fill="#1b1030" opacity=".28" filter="url(#b8)"/><rect x="20" y="20" width="360" height="360" rx="84" fill="url(#bg{u})"/><rect x="21.500" y="21.500" width="357" height="357" rx="82" fill="none" stroke="#fff" stroke-opacity=".4" stroke-width="3"/>{inner}</svg>'''
DEFS='<defs>'+"".join(f'<filter id="b{n}" x="-100%" y="-100%" width="300%" height="300%"><feGaussianBlur stdDeviation="{n}"/></filter>' for n in (2,6,8))+'</defs>'
def page(w,h,body,bg="#F6F3EF"):
    return f'<!doctype html><meta charset=utf-8><style>*{{margin:0}}body{{background:{bg}}}text{{font:600 24px -apple-system;fill:#2b2430;text-anchor:middle}}.s{{font:400 19px -apple-system;fill:#77707c}}</style><svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}">{DEFS}{body}</svg>'
if __name__=="__main__":
    b=""
    for i,(k,c,t) in enumerate([("folded","coral","1. Folded receipt"),("torn","coral","2. Torn receipt"),("round","coral","3. Round cookie")]):
        cx=200+i*400
        b+=mascot(k,c,"happy",cx-165,20,330)+f'<text x="{cx}" y="378">{t}</text>'
        for j,(c2,m) in enumerate([("mint","asleep"),("amber","surprised"),("red","grumpy")]):
            b+=mascot(k,c2,m,cx-183+j*122,410,122)
        b+=icon(cx-80,560,160,("#FFF3DF","#FFD9B8"),mascot(k,c,"happy",22,14,356,True))
        b+=mascot(k,c,"happy",cx+100,650,32,False)
    open(sys.argv[1],"w").write(page(1200,760,b))
