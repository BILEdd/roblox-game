# Verme das Areias. Run Script (precisa de mutacoes.py e lab_kit.py na mesma pasta). Exporta VermeKit.fbx
import os, math, random
m = {"__name__": "m", "__file__": os.path.join(os.path.dirname(os.path.abspath(__file__)), "mutacoes.py")}
exec(compile(open(m["__file__"], encoding="utf-8").read(), m["__file__"], "exec"), m)
PECAS, tubo, kit = m["PECAS"], m["tubo"], m["kit"]
PECAS.clear(); m["atual"] = "Verme"
rnd = random.Random(3)
TAU = math.tau

# anel do corpo: eixo X, diametro ~1, comprimento ~0.3 (o jogo estica)
tubo("Anel", "1", [(x, 0, 0) for x in (-.17, -.1, 0, .1, .17)], [.42, .48, .5, .47, .40], 24)
for i in range(14):  # placas sobrepostas e rugas
    a = i / 14 * TAU + rnd.uniform(-.1, .1)
    y, z = math.cos(a), math.sin(a)
    tubo("Placa", "1", [(-.14, y*.47, z*.47), (.02, y*.53, z*.53), (.2, y*.49, z*.49)], [.05, .085, .012], 6)
# boca: centro na origem, abertura virada para -Z
def circ(r, a, z): return (r*math.cos(a), r*math.sin(a), z)
for i in range(32):
    a, b = i / 32 * TAU, (i + 1.15) / 32 * TAU
    tubo("Labio", "1", [circ(2.75, a, -.2), circ(2.95, (a+b)/2, -.75), circ(2.7, b, -.3)], [.42, .55, .4], 8)
    tubo("Labio", "1", [circ(2.75, a, -.2), circ(2.6, a, .9)], [.45, .6], 7)
for n, r, z, comp, g in ((28, 2.55, -.9, 1.6, .2), (22, 2.0, -.55, 1.25, .15), (16, 1.4, -.2, .9, .11), (10, .85, .1, .6, .08)):
    for i in range(n):
        a = (i + rnd.random() * .4) / n * TAU
        c = comp * rnd.uniform(.75, 1.2)
        tubo("Dentes", "1", [circ(r, a, z), circ(r*.83, a, z - c*.55), circ(r*.55, a, z - c*.6)], [g, g*.6, 0], 6)
for k in range(5):  # goela: tunel que se fecha
    r, z = 2.6 - k*.45, -.2 + k*.55
    for i in range(20):
        a, b = i / 20 * TAU, (i + 1) / 20 * TAU
        tubo("Goela", str(k % 2 + 1), [circ(r, a, z), circ(r, b, z)], [.36, .36], 5)
tubo("Goela", "1", [(0, 0, 2.3), (0, 0, 2.6)], [.75, .75], 12)

for i in range(28):
    a = i / 28 * TAU
    tubo("Capuz", "1", [circ(2.85, a, -.1), circ(2.75, a, 1.2), circ(2.05, a, 3.3)], [.34, .42, .3], 7)

if __name__ == "__main__":
    kit["montar"]("VermeKit.fbx")
