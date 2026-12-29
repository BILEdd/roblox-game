# Modelos das mutacoes e fusoes. Run Script no Blender (lab_kit.py na mesma pasta).
# Exporta exportados/MutKit.fbx. Coordenadas como no Roblox: x direita, y cima, -z frente.
import os, math, random
kit = {"__name__": "kit", "__file__": os.path.join(os.path.dirname(os.path.abspath(__file__)), "lab_kit.py")}
exec(compile(open(kit["__file__"], encoding="utf-8").read(), kit["__file__"], "exec"), kit)
PECAS = kit["PECAS"]
PECAS.clear()
rnd = random.Random(7)

def add(a, b): return tuple(x + y for x, y in zip(a, b))
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def mul(a, k): return tuple(x * k for x in a)
def norm(a):
    n = math.sqrt(sum(x * x for x in a)) or 1
    return mul(a, 1 / n)
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])

atual = ""
def tubo(slot, tom, pontos, raios, lados=6):
    v, f = PECAS.setdefault(f"{atual}-{slot}-{tom}", ([], []))
    aneis = []
    for i, p in enumerate(pontos):
        d = norm(sub(pontos[min(i + 1, len(pontos) - 1)], pontos[max(i - 1, 0)]))
        u = norm(cross(d, (0, 0, 1) if abs(d[2]) < 0.9 else (1, 0, 0)))
        w = cross(d, u)
        r = max(raios[i], 0.015)
        aneis.append([add(p, add(mul(u, r*math.cos(2*math.pi*k/lados)), mul(w, r*math.sin(2*math.pi*k/lados)))) for k in range(lados)])
    for a, b in zip(aneis, aneis[1:]):
        n = len(v)
        v.extend((x, -z, y) for x, y, z in a + b)
        f.append(("casco", n, len(v)))

def ponta(s, t, base, direcao, comp, raio, lados=5):
    d = norm(direcao)
    tubo(s, t, [base, add(base, mul(d, comp))], [raio, 0], lados)
def cristal(s, t, base, direcao, comp, raio):
    d = norm(direcao)
    tubo(s, t, [base, add(base, mul(d, comp*0.7)), add(base, mul(d, comp))], [raio*0.7, raio, 0])
def bola(s, t, c, r):
    tubo(s, t, [add(c, (0, r*k, 0)) for k in (-1, -0.6, 0, 0.6, 1)], [0, r*0.8, r, r*0.8, 0], 8)
def arco(s, t, c, R, r, eixo="y", ini=0, fim=360, n=14):
    pts = []
    for i in range(n + 1):
        a = math.radians(ini + (fim - ini) * i / n)
        u, w = R*math.cos(a), R*math.sin(a)
        pts.append(add(c, {"y": (u, 0, w), "z": (u, w, 0), "x": (0, u, w)}[eixo]))
    tubo(s, t, pts, [r]*len(pts), 5)
def lados(): return (("bE", -1), ("bD", 1))
def maos(): return (("mE", -1), ("mD", 1))

def veneno():
    for i in range(9):
        bola("tro", 1 + i % 2, (rnd.uniform(-.8, .8), rnd.uniform(-.5, .9), .55), rnd.uniform(.16, .4))
    for x in (-.5, .5):
        tubo("cab", 3, [(x*.3, -.3, -.62), (x, -.55, -.8), (x*1.3, -.95, -.7)], [.09, .07, .02])
    for s, l in lados():
        for k in range(3): bola(s, 2, (l*.5, .3-k*.35, rnd.uniform(-.2, .2)), .2)
def gelo():
    for s, l in lados():
        for k in range(5): cristal(s, 1, (l*.2, .45, -.3+k*.15), (l*(.3+k*.15), 1, k*.2-.4), 1.1-k*.1, .17)
    for k in range(7): cristal("cab", 2, (-.5+k*.17, .55, .1), ((k-3)*.25, 1, .2), .5+.3*(k % 2), .09)
    for x in (-.3, 0, .3): ponta("cab", 1, (x, -.5, -.55), (0, -1, -.1), .5, .08)
def fogo():
    for k in range(9):
        a = k*math.pi/4.5
        x, z = .45*math.cos(a), .45*math.sin(a)
        tubo("cab", 1 + k % 2, [(x, .5, z), (x*1.25, 1.0, z+.1), (x*.6, 1.35+.3*(k % 3), z+.35)], [.2, .13, 0])
    for s, l in lados():
        for k in range(4): tubo(s, 1 + k % 2, [(l*.35, .4, -.3+k*.2), (l*.75, .85, -.2+k*.2), (l*.6, 1.4, k*.2)], [.2, .1, 0])
    bola("tro", 2, (0, .1, -.55), .28)
def eletricidade():
    for x, l in ((-.6, -1), (.6, 1)):
        tubo("tro", 3, [(x, .2, .55), (x, 1.9, .9)], [.13, .09])
        for k in range(4): arco("tro", 1, (x, .7+k*.3, .55+(.5+k*.3)*.2), .24, .05)
        bola("tro", 2, (x, 2.05, .92), .22)
    tubo("tro", 2, [(-.6, 2.05, .92), (-.2, 2.35, .9), (.1, 1.85, .9), (.6, 2.05, .92)], [.05]*4)
    for s, l in maos(): arco(s, 2, (0, 0, 0), .62, .06)
def cristal_m():
    for k in range(14):
        cristal("tro", 1 + (k % 3 == 0), (rnd.uniform(-.7, .7), rnd.uniform(-.4, .8), .4), (rnd.uniform(-.8, .8), rnd.uniform(-.1, 1), 1), rnd.uniform(.6, 1.5), rnd.uniform(.1, .24))
    for s, l in maos():
        for k in range(3): cristal(s, 1, (l*.3, -.2, -.2+k*.2), (l*.7, -.6+k*.3, -.3), .8, .14)
    cristal("cab", 2, (0, .5, -.2), (0, 1, -.4), 1.0, .2)
def lava():
    for s, l in lados():
        bola(s, 3, (l*.25, .45, 0), .62)
        for k in range(3): ponta(s, 1, (l*.45, .75, -.3+k*.3), (l*.5, 1, 0), .45, .22)
        tubo(s, 2, [(l*.55, .7, -.5), (l*.85, .45, -.15), (l*.6, .25, -.45)], [.06]*3)
    for x in (-.55, .55):
        tubo("tro", 3, [(x, .2, .5), (x*1.3, 1.3, .85)], [.38, .22], 7)
        bola("tro", 2, (x*1.3, 1.33, .86), .19)
def sombra():
    for k in range(7):
        x = -.75+k*.25
        tubo("tro", 1, [(x, .5, .5), (x*1.6, .9-.2*(k % 2), 1.3), (x*2.2, .1*(k % 3), 1.8), (x*2.0, -.8, 2.0)], [.17, .13, .08, 0])
    arco("cab", 3, (0, .15, .1), .78, .17, "z", -30, 210)
    for x in (-.25, .25): bola("cab", 2, (x, .1, -.66), .11)
def radiacao():
    arco("tro", 3, (0, 0, .75), .75, .14, "z")
    for a in (90, 210, 330):
        c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
        tubo("tro", 2, [(c*.15, s*.15, .8), (c*.62, s*.62, .8)], [.06, .27], 4)
    bola("tro", 2, (0, 0, .82), .17)
    for x in (-.5, .5):
        tubo("tro", 1, [(x, -.2, .55), (x, 1.5, .8)], [.22, .22], 9)
        bola("tro", 2, (x, 1.55, .81), .2)
def plasma():
    for k, e in enumerate("xyz"): arco("tro", 1 + k % 2, (0, 0, 0), 1.55+k*.12, .06, e, n=20)
    for s, l in maos():
        bola(s, 2, (0, -.75, 0), .36)
        arco(s, 1, (0, -.75, 0), .55, .045, "x")
    arco("cab", 2, (0, .95, 0), .4, .08)
def pedra():
    for s, l in lados(): bola(s, 1, (l*.3, .45, 0), .65)
    for s, l in maos():
        for k in range(5): bola(s, 1 + 2*(k % 2), (rnd.uniform(-.25, .25), -.55+rnd.uniform(-.2, .2), rnd.uniform(-.25, .25)), rnd.uniform(.3, .5))
    for k in range(9): bola("tro", 1 + 2*(k % 2), (-.65+.65*(k % 3), -.45+.55*(k//3), .6), .38)
    tubo("cab", 3, [(-.6, .35, -.55), (0, .45, -.68), (.6, .35, -.55)], [.15, .2, .15])
def metal():
    for s, l in lados():
        for k in range(3): arco(s, 1 + 2*(k % 2), (l*.1, .55-k*.2, 0), .65-k*.06, .1, "y", n=10)
    for k in range(4): tubo("tro", 1, [(-.85+k*.04, .55-k*.35, -.6), (.85-k*.04, .55-k*.35, -.6)], [.13, .13], 4)
    bola("cab", 1, (0, .35, 0), .68)
    tubo("cab", 2, [(-.45, .1, -.66), (.45, .1, -.66)], [.09, .09], 4)
    ponta("cab", 3, (0, .9, 0), (0, 1, .3), .7, .12)
def mutacao():
    tubo("bD", 1, [(.4, 0, 0), (1.3, .5, -.2), (1.7, -.2, -.6), (1.6, -1.1, -.9)], [.42, .3, .22, .08], 8)
    for k in range(3): ponta("bD", 3, (1.6, -1.1, -.9), (-.3+k*.3, -1, -.3), .5, .08)
    bola("cab", 1, (-.55, .4, 0), .45)
    bola("cab", 2, (-.7, .5, -.38), .16)
    for k in range(6): bola("tro", 1, (rnd.uniform(-.9, -.1), rnd.uniform(0, .9), .4), rnd.uniform(.2, .45))
def invisibilidade():
    for k in range(3): arco("cab", 2 if k == 1 else 1, (0, .9+k*.28, 0), .75-k*.18, .025)
    for k in range(10):
        a = k*.63
        cristal("tro", 1, (1.4*math.cos(a), rnd.uniform(-.8, 1.1), 1.4*math.sin(a)), (0, 1, 0), .35, .07)
def gigantismo():
    for s, l in lados(): bola(s, 1, (l*.35, .25, 0), .8)
    for s, l in maos():
        bola(s, 1, (0, -.7, 0), .72)
        for k in range(4): bola(s, 3, (-.4+k*.27, -.8, -.62), .18)
    for x in (-.45, .45): bola("tro", 1, (x, .25, -.35), .55)
def miniatura():
    bola("cab", 1, (0, .65, 0), .85)
    for x, l in ((-.3, -1), (.3, 1)):
        tubo("cab", 3, [(x, 1.3, 0), (x+l*.35, 2.0, 0)], [.05, .04])
        bola("cab", 2, (x+l*.37, 2.07, 0), .17)
        bola("cab", 2, (x*1.1, .25, -.72), .24)
def cosmico():
    arco("tro", 1, (0, .1, 0), 1.9, .1, "y", n=22)
    for k in range(6):
        a = k*math.pi/3
        bola("tro", 2 if k % 2 else 3, (1.9*math.cos(a), .1, 1.9*math.sin(a)), .2+.05*(k % 3))
    for k in range(7):
        a = math.radians(20+k*23)
        cristal("cab", 2, (1.0*math.cos(a), .2+1.0*math.sin(a), .35), (math.cos(a), math.sin(a), 0), .45, .11)
def vapor():
    for k, x in enumerate((-.75, -.25, .25, .75)):
        h = 1.1+.35*(k % 2)
        tubo("tro", 3, [(x, -.3, .55), (x, .3, .95), (x, h, .95)], [.15]*3, 8)
        arco("tro", 1, (x, h, .95), .19, .07, n=8)
    arco("tro", 1, (0, 0, .62), .5, .09, "z")
    bola("tro", 2, (0, 0, .66), .22)
    tubo("cab", 3, [(0, -.25, -.6), (0, -.3, -1.0)], [.3, .22], 8)
def acido():
    for x in (-.45, .45):
        tubo("tro", 3, [(x, -.55, .75), (x, .75, .75)], [.34, .34], 10)
        bola("tro", 2, (x, .8, .75), .28)
        tubo("tro", 1, [(x, .85, .75), (x*1.4, 1.3, .2), (x*1.9, .65, -.1)], [.09]*3)
    for s, l in maos():
        tubo(s, 3, [(0, -.3, -.2), (0, -.45, -1.0)], [.3, .2], 8)
        ponta(s, 2, (0, -.45, -1.0), (0, -.1, -1), .4, .12)
def luz():
    arco("cab", 2, (0, 1.15, 0), .65, .09, n=20)
    for s, l in lados():
        for k in range(6):
            tubo("tro", 1 + (k % 2), [(l*.3, .5-k*.08, .55), (l*(1.3+k*.2), 1.5-k*.35, .9), (l*(2.0+k*.15), 1.6-k*.55, 1.0)], [.1, .15, 0])
def monstro():
    for x, l in ((-.45, -1), (.45, 1)):
        tubo("cab", 3, [(x, .45, 0), (x+l*.55, .85, .1), (x+l*.65, 1.45, -.15), (x+l*.4, 1.75, -.45)], [.24, .18, .1, 0], 7)
    for k in range(5): ponta("cab", 2, (-.36+k*.18, -.32, -.64), (0, -1 if k % 2 else 1, -.15), .22, .07)
    for k in range(5): ponta("tro", 3, (0, .75-k*.35, .5), (0, .4, 1), .9-k*.1, .22)
    tubo("tro", 1, [(0, -.8, .5), (0, -1.5, 1.5), (0, -1.6, 2.6), (0, -1.0, 3.2)], [.4, .28, .16, 0], 8)
    for s, l in maos():
        for k in range(3): ponta(s, 3, (-.25+k*.25, -.6, -.25), (0, -1, -.7), .8, .12)

# ---- fusoes
def r_fogo_gelo():
    for k in range(6):
        cristal("bE", 1, (-.25, .4, -.35+k*.14), (-.4-k*.12, 1, -.2), 1.4-k*.12, .2)
        tubo("bD", 2, [(.3, .4, -.35+k*.14), (.8+k*.08, 1.0, 0), (.6+k*.1, 1.8-k*.1, .2)], [.2, .1, 0])
    cristal("cab", 1, (-.35, .5, 0), (-.5, 1, 0), 1.1, .18)
    tubo("cab", 2, [(.35, .5, 0), (.8, 1.0, 0), (.5, 1.6, .2)], [.22, .12, 0])
    for k in range(5): bola("tro", 1 + k % 2, ((-1)**k*.3, .7-k*.3, -.56), .16)
def r_veneno_eletricidade():
    for x, l in ((-.7, -1), (.7, 1)):
        tubo("tro", 3, [(x*.5, -.3, .5), (x*1.6, .8, 1.2), (x*1.8, 1.9, .6), (x, 2.2, -.5)], [.26, .2, .14, .09], 8)
        ponta("tro", 2, (x, 2.2, -.5), (-l*.3, -.5, -1), .65, .13)
        for k in range(3): arco("tro", 2, (x*(1.1+k*.25), .35+k*.55, .9), .3, .04, "x", n=8)
        bola("cab", 2, (x*.55, .3, -.55), .2)
    for k in range(7): bola("tro", 1, (rnd.uniform(-.7, .7), rnd.uniform(-.5, .8), .6), .24)
def r_lava_cristal():
    for k in range(9):
        a = math.radians(-10+k*25)
        base = (1.0*math.cos(a), .2+1.0*math.sin(a), .65)
        cristal("tro", 2, base, (math.cos(a), math.sin(a), .5), 1.5-.4*(k % 2), .24)
        bola("tro", 3, base, .3)
    for s, l in maos():
        bola(s, 3, (0, -.55, 0), .55)
        for k in range(4): cristal(s, 2, (-.3+k*.2, -.75, -.3), (0, -.4, -1), .65, .13)
    for k in range(5): cristal("cab", 1, (-.4+k*.2, .55, 0), ((k-2)*.3, 1, .1), .6+.4*(k == 2), .12)
def r_sombra_cosmico():
    arco("tro", 1, (0, .5, 1.1), 1.8, .2, "z", n=24)
    arco("tro", 2, (0, .5, 1.05), 1.45, .07, "z", n=24)
    bola("tro", 3, (0, .5, 1.3), .9)
    for k in range(8):
        a = k*math.pi/4
        tubo("tro", 3, [(1.8*math.cos(a), .5+1.8*math.sin(a), 1.1), (2.9*math.cos(a+.3), .5+2.9*math.sin(a+.3), 1.3)], [.15, 0])
    bola("cab", 3, (0, 1.35, 0), .35)
    arco("cab", 2, (0, 1.35, 0), .65, .06, "z")
    bola("cab", 2, (0, .1, -.66), .2)
def r_metal_eletricidade():
    for x, l in ((-1.0, -1), (1.0, 1)):
        for h in (.1, 1.1):
            tubo("tro", 3, [(x*.5, h*.5, .6), (x*1.7, .6+h, 1.1), (x*2.0, .1+h, -.3)], [.14, .11, .08], 6)
            bola("tro", 1, (x*1.7, .6+h, 1.1), .2)
            ponta("tro", 2, (x*2.0, .1+h, -.3), (-l*.3, -.3, -1), .55, .11)
    bola("cab", 1, (0, .3, 0), .72)
    arco("cab", 2, (0, .15, 0), .75, .08, "y", 180, 360)
    arco("tro", 1, (0, .05, -.6), .4, .11, "z")
    bola("tro", 2, (0, .05, -.62), .26)
def r_radiacao_mutacao():
    for k in range(3):
        c = ((-.7, .7, 0)[k], (1.1, .9, 1.6)[k], .5)
        tubo("tro", 1, [(c[0]*.3, .3, .4), c], [.25, .18], 8)
        bola("tro", 1, c, .5-k*.05)
        for j in range(3): bola("tro", 2, add(c, ((j-1)*.22, .1*j, -.42)), .11)
    tubo("bE", 1, [(-.4, 0, 0), (-1.2, -.3, -.2), (-1.5, -1.4, -.5)], [.45, .55, .38], 8)
    for k in range(5): bola("bE", 2, (-1.4+rnd.uniform(-.4, .4), -.9+rnd.uniform(-.6, .6), -.6), .18)
    bola("cab", 2, (.35, .2, -.62), .27)
def r_plasma_fogo():
    bola("tro", 2, (0, .1, -.7), .48)
    for k in range(10):
        a = k*math.pi/5
        ponta("tro", 1, (.55*math.cos(a), .1+.55*math.sin(a), -.65), (math.cos(a), math.sin(a), -.15), .7+.35*(k % 2), .15)
    arco("tro", 1, (0, .1, 0), 1.7, .07, "y", n=22)
    for k in range(12):
        a = k*math.pi/6
        cristal("cab", 1 + k % 2, (.7*math.cos(a), .9, .7*math.sin(a)), (math.cos(a), .9, math.sin(a)), .8, .12)
    for s, l in maos(): bola(s, 2, (0, -.8, 0), .42)

MODELOS = {"veneno": veneno, "gelo": gelo, "fogo": fogo, "eletricidade": eletricidade, "cristal": cristal_m,
    "lava": lava, "sombra": sombra, "radiacao": radiacao, "plasma": plasma, "pedra": pedra, "metal": metal,
    "mutacao": mutacao, "invisibilidade": invisibilidade, "gigantismo": gigantismo, "miniatura": miniatura,
    "cosmico": cosmico, "vapor": vapor, "acido": acido, "luz": luz, "monstro": monstro}
for f in (r_fogo_gelo, r_veneno_eletricidade, r_lava_cristal, r_sombra_cosmico, r_metal_eletricidade, r_radiacao_mutacao, r_plasma_fogo):
    MODELOS[f.__name__] = f
for nome, f in MODELOS.items():
    atual = nome
    f()

if __name__ == "__main__":
    kit["montar"]("MutKit.fbx")
