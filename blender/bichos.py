# Rato, tartaruga e arsenal. Run Script (precisa de mutacoes.py e lab_kit.py). Gera exportados/BichoKit.fbx,
# scr/client e scr/LabServer usam as medidas e animacoes geradas. Coordenadas do Roblox: -z = frente.
import bpy, os, math
AQUI = os.path.dirname(os.path.abspath(__file__))
m = {"__name__": "m", "__file__": os.path.join(AQUI, "mutacoes.py")}
exec(compile(open(m["__file__"], encoding="utf-8").read(), m["__file__"], "exec"), m)
PECAS, tubo, bola, ponta, arco, kit = (m[k] for k in ("PECAS", "tubo", "bola", "ponta", "arco", "kit"))
PECAS.clear()
def peca(bicho, junta, tom):
    m["atual"] = bicho
    return junta, str(tom)
def T(j, pts, r, n=10): tubo(j[0], j[1], pts, r, n)
def B(j, c, r): bola(j[0], j[1], c, r)

# esqueleto: junta = (pai, posicao relativa ao pai)
ESQ = {"Rato": {"Corpo": (None, (0, .9, 0)), "Cabeca": ("Corpo", (0, .15, -1)), "Cauda1": ("Corpo", (0, -.1, 1.1)),
        "Cauda2": ("Cauda1", (0, 0, .9)), "PataA": ("Corpo", (-.55, -.35, -.6)), "PataB": ("Corpo", (.55, -.35, -.6)),
        "PataC": ("Corpo", (-.6, -.35, .6)), "PataD": ("Corpo", (.6, -.35, .6))},
    "Tartaruga": {"Corpo": (None, (0, 1.5, 0)), "Cabeca": ("Corpo", (0, .1, -2)), "PataA": ("Corpo", (-1.6, -.4, -1.3)),
        "PataB": ("Corpo", (1.6, -.4, -1.3)), "PataC": ("Corpo", (-1.6, -.4, 1.3)), "PataD": ("Corpo", (1.6, -.4, 1.3))}}
# rato (tons: 1 pelo, 2 rosa, 3 preto)
j = peca("Rato", "Corpo", 1); T(j, [(0,0,-1),(0,.1,-.4),(0,.15,.4),(0,0,1),(0,-.1,1.25)], [.45,.7,.82,.6,.12], 16)
j = peca("Rato", "Cabeca", 1); T(j, [(0,0,.1),(0,.05,-.35),(0,-.05,-.8),(0,-.15,-1.15)], [.48,.5,.26,.08], 14)
j = peca("Rato", "Cabeca", 2); B(j, (0,-.15,-1.18), .1)
for x in (-.38, .38):
    T(j, [(x,.42,-.1),(x*1.25,.7,-.12),(x*1.3,.92,-.12)], [.12,.34,.08], 12)
    for k in (-1, 0, 1): T(peca("Rato", "Cabeca", 2), [(x*.3,-.15,-1.05),(x*2,-.15+k*.14,-1.0)], [.012,.008], 4)
for x in (-.27, .27): B(peca("Rato", "Cabeca", 3), (x,.14,-.68), .1)
T(peca("Rato", "Cauda1", 2), [(0,0,0),(.08,-.1,.45),(0,-.2,.95)], [.14,.11,.09], 8)
T(peca("Rato", "Cauda2", 2), [(0,-.2,0),(-.12,-.3,.6),(.1,-.3,1.2)], [.09,.06,.01], 8)
for n in "ABCD":
    T(peca("Rato", "Pata"+n, 1), [(0,.1,0),(0,-.3,-.05)], [.2,.13])
    j = peca("Rato", "Pata"+n, 2)
    for k in (-1, 0, 1): T(j, [(0,-.35,-.05),(k*.14,-.5,-.36)], [.07,.025], 6)
# tartaruga (tons: 1 pele, 2 casco, 3 borda/olhos)
j = peca("Tartaruga", "Corpo", 2); T(j, [(0,y,0) for y in (-.1,.4,.9,1.35,1.6)], [2.1,2.0,1.65,1.0,.15], 20)
for i in range(6):
    a = i*math.pi/3; B(j, (1.15*math.cos(a), 1.05, 1.15*math.sin(a)), .55)
B(j, (0, 1.4, 0), .62)
j = peca("Tartaruga", "Corpo", 3); arco(j[0], j[1], (0,-.05,0), 2.1, .2, n=28)
j = peca("Tartaruga", "Corpo", 1); T(j, [(0,-.55,0),(0,-.1,0)], [1.6,1.9], 18); T(j, [(0,-.2,1.9),(0,-.35,2.7)], [.28,.02])
T(peca("Tartaruga", "Cabeca", 1), [(0,-.1,.5),(0,.2,-.4),(0,.55,-.95),(0,.55,-1.55),(0,.45,-1.85)], [.45,.4,.7,.5,.15], 16)
for x in (-.4, .4):
    B(peca("Tartaruga", "Cabeca", 3), (x,.85,-1.45), .2)
j = peca("Tartaruga", "Cabeca", 2); T(j, [(-.35,.3,-1.78),(0,.22,-1.9),(.35,.3,-1.78)], [.04,.04,.04], 5)
for n in "ABCD":
    T(peca("Tartaruga", "Pata"+n, 1), [(0,.1,0),(0,-.6,-.05),(0,-1.0,-.1)], [.45,.4,.55], 12)
    j = peca("Tartaruga", "Pata"+n, 3)
    for k in (-1, 0, 1): ponta(j[0], j[1], (k*.25,-.95,-.55), (0,-.1,-1), .22, .09)
# arsenal (cada item e uma junta propria)
m["atual"] = "Arsenal"
for x in (-4, 4): tubo("Rack", "1", [(x,0,0),(x,6,0)], [.2,.2], 8)
for y in (1.4, 3.8, 6): tubo("Rack", "1", [(-4,y,0),(4,y,0)], [.14,.14], 8)
for y in (1.5, 3.9): tubo("Rack", "2", [(-3.8,y,.35),(3.8,y,.35)], [.07,.07], 6)
tubo("Spray", "1", [(0,-.8,0),(0,.55,0),(0,.75,0)], [.45,.45,.2], 16); tubo("Spray", "3", [(0,.75,0),(0,1.05,0)], [.16,.16], 8)
tubo("Spray", "3", [(0,1.0,0),(0,1.0,.4)], [.07,.05], 6); arco("Spray", "2", (0,0,0), .47, .09, n=20)
tubo("Estilingue", "1", [(0,-.9,0),(0,0,0)], [.18,.2], 10)
for s in (-1, 1):
    tubo("Estilingue", "1", [(0,0,0),(s*.5,.4,0),(s*.62,1.05,0)], [.2,.16,.12], 8)
    tubo("Estilingue", "3", [(s*.62,1.0,0),(0,.55,.6)], [.045,.045], 5)

# animacoes: quadros (tempo, {junta: (rx, ry, rz, px, py, pz)})
def patas(t, amp, sobe):
    s = math.sin(t*math.tau)
    return {n: (amp*s*f, 0, 0, 0, max(0, s*f)*sobe, 0) for n, f in (("PataA",1),("PataB",-1),("PataC",-1),("PataD",1))}
def ciclo(dur, fn): return dur, [(dur*i/8, fn(i/8)) for i in range(9)]
def seq(*q): return q[-1][0], list(q)
S = lambda t: math.sin(t*math.tau)
ANIM = {"Rato": {
    "andar": ciclo(.45, lambda t: dict(patas(t, 40, .2), Corpo=(S(t*2)*3,0,0,0,abs(S(t))*.1,0), Cabeca=(-S(t*2)*5,0,0), Cauda1=(0,S(t)*22,0), Cauda2=(0,S(t-.2)*32,0))),
    "farejar": seq((0,{}), (.4,{"Corpo":(48,0,0,0,.35,0),"PataA":(45,0,0),"PataB":(45,0,0),"PataC":(-45,0,0),"PataD":(-45,0,0),"Cabeca":(-25,0,0)}),
        (.8,{"Corpo":(52,0,0,0,.4,0),"Cabeca":(-10,35,0),"PataA":(70,0,0),"PataB":(30,0,0),"PataC":(-50,0,0),"PataD":(-50,0,0)}),
        (1.4,{"Corpo":(50,0,0,0,.4,0),"Cabeca":(-20,-35,0),"PataA":(30,0,0),"PataB":(70,0,0),"PataC":(-50,0,0),"PataD":(-50,0,0),"Cauda1":(0,30,0)}), (2,{})),
    "cocar": ciclo(1.2, lambda t: {"Corpo":(0,0,S(t)*4+8), "Cabeca":(0,-20,18+S(t*4)*5), "PataD":(60+S(t*6)*30,0,35,0,.3,0), "Cauda1":(0,S(t)*30,0)})},
  "Tartaruga": {
    "andar": ciclo(1.6, lambda t: dict(patas(t, 24, .25), Corpo=(0,0,S(t)*3,0,abs(S(t))*.08,0), Cabeca=(S(t*2)*5,S(t)*7,0))),
    "esconder": seq((0,{}), (.25,{"Cabeca":(-8,0,0,0,0,-.4)}), (.7,{"Cabeca":(0,0,0,0,-.1,1.6),"Corpo":(0,0,0,0,-.7,0),"PataA":(0,0,-65,.4,.4,0),"PataB":(0,0,65,-.4,.4,0),"PataC":(0,0,-65,.4,.4,0),"PataD":(0,0,65,-.4,.4,0)}),
        (2.4,{"Cabeca":(0,0,0,0,-.1,1.6),"Corpo":(0,0,0,0,-.7,0),"PataA":(0,0,-65,.4,.4,0),"PataB":(0,0,65,-.4,.4,0),"PataC":(0,0,-65,.4,.4,0),"PataD":(0,0,65,-.4,.4,0)}),
        (3.0,{"Cabeca":(0,28,0,0,0,.6),"Corpo":(0,0,0,0,-.2,0)}), (3.6,{"Cabeca":(0,-28,0)}), (4,{})),
    "levantar": seq((0,{}), (1,{"Corpo":(58,0,0,0,1.1,.5),"PataC":(-58,0,0),"PataD":(-58,0,0),"PataA":(30,0,0),"PataB":(30,0,0),"Cabeca":(-45,0,0)}),
        (1.6,{"Corpo":(58,0,8,0,1.2,.5),"PataC":(-58,0,0),"PataD":(-58,0,0),"PataA":(100,0,0),"PataB":(20,0,0),"Cabeca":(-45,25,0)}),
        (2.2,{"Corpo":(58,0,-8,0,1.2,.5),"PataC":(-58,0,0),"PataD":(-58,0,0),"PataA":(20,0,0),"PataB":(100,0,0),"Cabeca":(-45,-25,0)}), (3.2,{}))}}

def num(v): return ",".join("%.2f" % x for x in v)
def amostrar(bicho, nome, dur, quadros):
    """cria os keyframes em empties e le de volta a interpolacao do Blender"""
    objs = {}
    for jn in ESQ[bicho]:
        e = bpy.data.objects.new(f"{bicho}_{nome}_{jn}", None); bpy.context.scene.collection.objects.link(e); objs[jn] = e
        for t, pose in quadros:
            v = tuple(pose.get(jn, ())); v += (0,)*(6-len(v))
            e.rotation_euler = [math.radians(a) for a in v[:3]]; e.location = v[3:]
            e.keyframe_insert("rotation_euler", frame=1+round(t*30)); e.keyframe_insert("location", frame=1+round(t*30))
    saida = {jn: [] for jn in ESQ[bicho]}
    for k in range(int(round(dur*20))+1):
        f = 1 + k*1.5; bpy.context.scene.frame_set(int(f), subframe=f % 1)
        for jn, e in objs.items():
            saida[jn].append("{" + num([math.degrees(a) for a in e.rotation_euler] + list(e.location)) + "}")
    return saida

def gerar():
    med = ["-- gerado por blender/bichos.py", "local V = Vector3.new", "return {", "\tpecas = {"]
    for n, (s, c) in kit["medidas"]().items():
        med.append('\t\t["%s"] = { V(%s), V(%s) },' % (n, num(s), num(c)))
    med += ["\t},", "\tesqueleto = {"]
    for b, js in ESQ.items():
        med.append("\t\t%s = { %s }," % (b, ", ".join('{ "%s", "%s", V(%s) }' % (n, p or "", num(o)) for n, (p, o) in js.items())))
    med += ["\t},", "\tanim = {"]
    for b, lista in ANIM.items():
        med.append("\t\t%s = {" % b)
        for n, (dur, q) in lista.items():
            d = amostrar(b, n, dur, q)
            med.append("\t\t\t%s = { dur = %.2f, juntas = { %s } }," % (n, dur, ", ".join("%s = {%s}" % (k, ",".join(v)) for k, v in d.items())))
        med.append("\t\t},")
    with open(os.path.join(os.path.dirname(AQUI), "scr", "LabServer", "BichoDados.luau"), "w") as arq:
        arq.write("\n".join(med + ["\t},", "}", ""]))

if __name__ == "__main__":
    bpy.ops.object.select_all(action="SELECT"); bpy.ops.object.delete()
    gerar()
    kit["montar"]("BichoKit.fbx")
