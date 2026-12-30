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
ESQ = {"Rato": {"Corpo": (None, (0, 2.3, 0)), "Cabeca": ("Corpo", (0, 1.45, -.15)), "Cauda1": ("Corpo", (0, -.45, .65)),
        "Cauda2": ("Cauda1", (0, -.7, 1.1)), "BracoE": ("Corpo", (-.72, .85, -.05)), "BracoD": ("Corpo", (.72, .85, -.05)),
        "PernaE": ("Corpo", (-.55, -.55, 0)), "PernaD": ("Corpo", (.55, -.55, 0))},
    "Tartaruga": {"Corpo": (None, (0, 1.5, 0)), "Cabeca": ("Corpo", (0, .1, -2)), "PataA": ("Corpo", (-1.6, -.4, -1.3)),
        "PataB": ("Corpo", (1.6, -.4, -1.3)), "PataC": ("Corpo", (-1.6, -.4, 1.3)), "PataD": ("Corpo", (1.6, -.4, 1.3))}}
# rato em pe (tons: 1 pelo, 2 pele rosa, 3 escuro, 4 barriga, 5 olho amarelo, 6 dentes/bigodes)
def R(junta, tom): return peca("Rato", junta, tom)
j = R("Corpo", 1); T(j, [(0,-.95,.1),(0,-.55,.08),(0,.1,0),(0,.75,.02),(0,1.15,-.02),(0,1.55,-.12)], [.45,.82,.72,.7,.46,.36], 20)
for x in (-.5, .5): B(j, (x,.85,0), .34); B(j, (x*.9,-.6,.08), .42)
T(R("Corpo", 4), [(0,-.8,-.28),(0,-.35,-.36),(0,.3,-.33),(0,.85,-.3),(0,1.3,-.22)], [.28,.52,.47,.45,.24], 20)
j = R("Cabeca", 1); B(j, (0,.45,0), .68); T(j, [(0,0,0),(0,.35,0)], [.36,.5], 14)
T(j, [(0,.4,-.25),(0,.24,-.72),(0,.2,-.98)], [.52,.34,.2], 18)
for x in (-.3, .3): B(j, (x,.14,-.78), .37)
for x, s in ((-.55,-1),(.55,1)):
    T(R("Cabeca", 1), [(x*.85,.9,.08),(x*1.25,1.22,.1)], [.24,.16], 10)
    T(R("Cabeca", 1), [(x*1.45,1.45,.14),(x*1.45,1.45,.2)], [.52,.5], 24)
    T(R("Cabeca", 2), [(x*1.45,1.45,.06),(x*1.45,1.45,.12)], [.38,.4], 24)
    B(R("Cabeca", 5), (s*.3,.66,-.56), .21)
    B(R("Cabeca", 3), (s*.32,.66,-.745), .085)
    T(R("Cabeca", 1), [(s*.08,.82,-.66),(s*.32,.9,-.66),(s*.55,.78,-.48)], [.06,.085,.05], 8)
    for k in (-1,0,1):
        T(R("Cabeca", 6), [(s*.22,.2+k*.06,-.98),(s*.75,.22+k*.17,-1.02),(s*1.25,.14+k*.28,-.82)], [.014,.012,.006], 4)
    T(R("Cabeca", 6), [(s*.07,.0,-.94),(s*.07,-.22,-.96)], [.075,.055], 4)
B(R("Cabeca", 2), (0,.36,-1.15), .17)
T(R("Cabeca", 3), [(-.22,.02,-.82),(0,-.01,-.92),(.22,.02,-.82)], [.03,.045,.03], 6)
for n, s in (("BracoE",-1),("BracoD",1)):
    T(R(n, 1), [(0,0,0),(s*.38,-.55,.08),(s*.42,-.75,.05),(s*.32,-1.25,-.35),(s*.27,-1.45,-.48)], [.3,.19,.18,.14,.11], 12)
    B(R(n, 2), (s*.26,-1.57,-.55), .18)
    for k in (-1.5,-.5,.5,1.5):
        a = (s*.26+k*.12,-1.62,-.6); b = (s*.26+k*.24,-1.9,-.72); c = (s*.26+k*.28,-2.08,-.73)
        T(R(n, 2), [a,b], [.07,.05], 8); T(R(n, 3), [b,c], [.055,.006], 6)
for n, s in (("PernaE",-1),("PernaD",1)):
    T(R(n, 1), [(0,0,0),(s*.2,-.4,-.15),(s*.16,-.8,-.35),(s*.02,-1.15,.05),(0,-1.45,.18),(0,-1.68,0)], [.42,.33,.22,.16,.13,.12], 14)
    T(R(n, 2), [(0,-1.66,.05),(0,-1.73,-.25),(0,-1.75,-.45)], [.13,.19,.2], 12)
    for k in (-1.5,-.5,.5,1.5):
        a = (k*.1,-1.75,-.45); b = (k*.25,-1.77,-.82); c = (k*.29,-1.8,-1.02)
        T(R(n, 2), [a,b], [.085,.065], 8); T(R(n, 3), [b,c], [.062,.006], 6)
T(R("Cauda1", 2), [(0,0,0),(0,-.4,.6),(0,-.7,1.1)], [.19,.15,.12], 12)
T(R("Cauda2", 2), [(0,0,0),(.15,-.45,.6),(.55,-.62,1.15),(1.1,-.55,1.3)], [.12,.09,.06,.015], 10)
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
def passo(t):
    s = S(t)
    return {"PernaE":(32*s,0,0,0,max(0,s)*.25,0), "PernaD":(-32*s,0,0,0,max(0,-s)*.25,0), "BracoE":(-28*s,0,-6), "BracoD":(28*s,0,6),
            "Corpo":(-10,S(t)*8,S(t)*4,0,abs(S(t))*.12,0), "Cabeca":(8,-S(t)*7,0), "Cauda1":(0,s*22,0), "Cauda2":(0,S(t-.2)*30,0)}
juntas_farejar = {"Corpo":(-28,0,0,0,-.25,0), "PernaE":(30,0,-6), "PernaD":(-5,0,6), "BracoE":(70,0,20), "BracoD":(70,0,-20)}
def com(**k): return dict(juntas_farejar, **k)
ANIM = {"Rato": {
    "andar": ciclo(.8, passo),
    "farejar": seq((0,{}), (.45,com(Cabeca=(25,0,0))), (.75,com(Cabeca=(38,32,8))), (1.05,com(Cabeca=(22,32,8))),
        (1.5,com(Cabeca=(38,-34,-8), Cauda1=(0,30,0))), (1.8,com(Cabeca=(22,-34,-8))), (2.4,{})),
    "cocar": ciclo(1.4, lambda t: {"BracoD":(48+S(t*4)*9,0,-48), "BracoE":(15,0,-28), "Cabeca":(-6,-14,14+S(t)*5),
        "Corpo":(4,0,S(t)*4), "Cauda1":(0,S(t)*28,0), "Cauda2":(0,S(t-.25)*38,0)})},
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

def alisar():
    """funde as formas de cada peca numa superficie continua e lisa"""
    for o in list(bpy.context.scene.collection.all_objects) + list(bpy.context.collection.objects):
        if o.type != "MESH" or o.get("liso"): continue
        o["liso"] = True
        bicho, _, tom = o.name.split("-")
        fino = (bicho == "Rato" and tom in ("3", "6")) or bicho == "Arsenal"
        bpy.context.view_layer.objects.active = o
        if not fino:
            r = o.modifiers.new("r", "REMESH"); r.mode, r.voxel_size = "VOXEL", .035
            bpy.ops.object.modifier_apply(modifier=r.name)
            s = o.modifiers.new("s", "SMOOTH"); s.iterations, s.factor = (1, .4) if (bicho == "Rato" and tom == "2") else (6, .6)
            bpy.ops.object.modifier_apply(modifier=s.name)
            tris = sum(len(p.vertices) - 2 for p in o.data.polygons)
            if tris > 4000:
                d = o.modifiers.new("d", "DECIMATE"); d.ratio = 4000 / tris
                bpy.ops.object.modifier_apply(modifier=d.name)
            for p in o.data.polygons: p.use_smooth = True

def medidas_finais():
    saida = {}
    for o in bpy.context.scene.collection.all_objects:
        if o.type != "MESH": continue
        r = [(v.co.x, v.co.z, -v.co.y) for v in o.data.vertices]
        mn = [min(p[i] for p in r) for i in range(3)]; mx = [max(p[i] for p in r) for i in range(3)]
        saida[o.name] = ([mx[i]-mn[i] for i in range(3)], [(mx[i]+mn[i])/2 for i in range(3)])
    return saida

def gerar():
    med = ["-- gerado por blender/bichos.py", "local V = Vector3.new", "return {", "\tpecas = {"]
    for n, (s, c) in medidas_finais().items():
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
    kit["montar"]("BichoKit.fbx")   # cria os objetos
    alisar()
    bpy.ops.object.select_all(action="DESELECT")
    for o in bpy.context.scene.collection.all_objects: o.select_set(o.type == "MESH")
    bpy.ops.export_scene.fbx(filepath=os.path.join(AQUI, "exportados", "BichoKit.fbx"), use_selection=True,
        object_types={"MESH"}, axis_forward="-Z", axis_up="Y", bake_space_transform=True, mesh_smooth_type="FACE")
    gerar()
