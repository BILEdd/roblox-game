# Animacao do verme. Run Script e aperte ESPACO. Edite CLIPS e rode de novo.
# Gera scr/client/VermeClips.luau e blender/verme_anim.blend
import bpy, os, math
from mathutils import Vector
FPS, N, PASSO, RECUO = 30, 22, 0.75, 2.9
# quadro: (tempo, P1, P2, P3) em (frente, altura, lado). P3 = cabeca.
P0 = (0, -2, 0)
# quanto o corpo inteiro ainda esta enterrado durante a subida
SUBIDA = [(0, -20), (.55, -3), (.9, 1.2), (1.3, -.4), (1.9, 0)]
def subida(t):
    for (a, x), (b, y) in zip(SUBIDA, SUBIDA[1:]):
        if t <= b:
            k = (t - a) / (b - a); return x + (y - x) * k * k * (3 - 2 * k)
    return 0
def q(t, a, b, c): return (t, a, b, c)
CLIPS = {
 "emergir": [q(0, (-.3,3,0), (0,9,0), (.3,13,0)), q(.55, (-.5,3,0), (0,10,0), (.3,14,0)), q(.9, (-2,6,0), (-1,13,0), (3,11,0)), q(1.3, (-3,5,0), (-1,10,0), (3,7.5,0)), q(1.9, (-3,5.5,0), (0,11,0), (4,9,0))],
 "vivo": [q(0, (-3,5.5,0), (0,11,0), (4,9,0)), q(1.1, (-3,5.5,1.5), (-.5,11.5,1), (3.5,9.8,-1.8)), q(2.2, (-3.2,5.8,0), (0,11,0), (4.3,8.6,0)), q(3.3, (-3,5.5,-1.5), (-.5,11.5,-1), (3.5,9.8,1.8)), q(4.4, (-3,5.5,0), (0,11,0), (4,9,0))],
 "bote": [q(0, (-3,5.5,0), (0,11,0), (4,9,0)), q(.6, (-4.5,6,0), (-4,12,0), (-.5,11,0)), q(.85, (-1,6,0), (3,10,0), (8,5,0)), q(1.15, (-1.2,6,0), (3,10,0), (7.6,5.4,0)), q(2.2, (-3,5.5,0), (0,11,0), (4,9,0))],
 "rugido": [q(0, (-3,5.5,0), (0,11,0), (4,9,0)), q(.6, (-3,4,0), (-1,8,0), (3,6,0)), q(1.1, (-2.5,6,0), (-1,12.5,0), (2,12,0)), q(1.4, (-2.5,6,.4), (-1,12.5,.4), (2,12,.8)), q(1.6, (-2.5,6,-.4), (-1,12.5,-.4), (2,12,-.8)), q(1.8, (-2.5,6,.3), (-1,12.5,.3), (2,12,.6)), q(2.6, (-3,5.5,0), (0,11,0), (4,9,0))],
}
def V3(p): return Vector((p[2], p[0], p[1]))  # Blender: y = frente, z = cima
def bez(p, u):
    a, b, c, d = p; v = 1 - u
    return a*v**3 + b*3*v*v*u + c*3*v*u*u + d*u**3

def coluna(pts):
    """cabeca + aneis igualmente espacados, andando para tras a partir da boca"""
    am = [bez(pts, i / 80) for i in range(81)][::-1]
    am += [am[-1] + Vector((0, 0, -k)) for k in range(1, 40)]
    def em(dist):
        for a, b in zip(am, am[1:]):
            l = (b - a).length
            if dist <= l: return a.lerp(b, dist / l if l else 0)
            dist -= l
        return am[-1]
    frente = (bez(pts, 1) - bez(pts, .96)).normalized()
    saida = [(am[0], frente)]
    for i in range(N):  # do anel junto a boca ate a base
        d = RECUO + i * PASSO
        saida.append((em(d), (em(d - .3) - em(d + .3)).normalized()))
    return saida

def montar():
    bpy.ops.object.select_all(action="SELECT"); bpy.ops.object.delete()
    cena = bpy.context.scene; cena.render.fps = FPS; cena.timeline_markers.clear()
    ctrl = []
    for n in ("P1", "P2", "P3"):
        e = bpy.data.objects.new(n, None); cena.collection.objects.link(e); ctrl.append(e)
    pecas = []
    for i in range(N + 1):
        if i == 0: bpy.ops.mesh.primitive_cone_add(vertices=24, radius1=2.0, radius2=3.0, depth=3, end_fill_type="NOTHING")
        else: bpy.ops.mesh.primitive_cylinder_add(vertices=20, radius=2.0 - i * .022, depth=.9)
        o = bpy.context.object; o.name = "Cabeca" if i == 0 else "Anel%d" % i
        o.rotation_mode = "QUATERNION"; pecas.append(o)
    inicio, f = {}, 1
    for nome, chaves in CLIPS.items():
        inicio[nome] = f; cena.timeline_markers.new(nome, frame=f)
        for t, *p in chaves:
            for e, ponto in zip(ctrl, p):
                e.location = V3(ponto); e.keyframe_insert("location", frame=f + round(t * FPS))
        f += round(chaves[-1][0] * FPS) + 1
    cena.frame_start, cena.frame_end = 1, f - 1
    linhas = ["-- gerado por blender/verme_anim.py (20 qps): cabeca e aneis {x,y,z,dx,dy,dz}", "return {"]
    poses = []
    for nome, chaves in CLIPS.items():
        dur = chaves[-1][0]
        linhas.append("\t%s = { dur = %.2f, quadros = {" % (nome, dur))
        for k in range(int(round(dur * 20)) + 1):
            fr = inicio[nome] + k * 1.5
            cena.frame_set(int(fr), subframe=fr % 1)
            col = coluna([V3(P0)] + [e.location.copy() for e in ctrl])
            if nome == "emergir":
                col = [(p + Vector((0, 0, subida(k / 20))), d) for p, d in col]
            linhas.append("\t\t{" + ",".join("{%.2f,%.2f,%.2f,%.3f,%.3f,%.3f}" % (p.x, p.z, -p.y, d.x, d.z, -d.y) for p, d in col) + "},")
            poses.append((int(fr), col))
        linhas.append("\t} },")
    for fr, col in poses:  # pre-visualizacao no Blender
        for o, (p, d) in zip(pecas, col):
            o.location = p - d * 1.5 if o.name == "Cabeca" else p
            o.rotation_quaternion = d.to_track_quat("Z", "Y")
            o.keyframe_insert("location", frame=fr); o.keyframe_insert("rotation_quaternion", frame=fr)
    pasta = os.path.dirname(os.path.abspath(__file__))
    with open(os.path.join(os.path.dirname(pasta), "scr", "client", "VermeClips.luau"), "w") as arq:
        arq.write("\n".join(linhas + ["}", ""]))
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(pasta, "verme_anim.blend"), copy=True)
    # verificacao: menor angulo entre aneis vizinhos (1 = reto)
    print("dobra maxima:", round(max(math.degrees(a[1].angle(b[1])) for _, c in poses for a, b in zip(c[1:], c[2:]) if a[0].z > 0 and b[0].z > 0), 1), "graus")

if __name__ == "__main__":
    montar()
