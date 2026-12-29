# Animacoes da cobaia. No Blender: Run Script e aperte ESPACO para assistir (marcadores = nomes).
# Edite os keyframes e rode exportar() para atualizar scr/client/Clips.luau
import bpy, os, math
FPS = 30
# junta: (pai, posicao no Roblox x,y,z, caixa: centro, tamanho)
RIG = {"Root": (None, (0,0,0), (0,0,0), (2,.4,1)), "Waist": ("Root", (0,.2,0), (0,.8,0), (2,1.6,1)),
 "Neck": ("Waist", (0,1.6,0), (0,.6,0), (1.2,1.2,1.2)),
 "LeftShoulder": ("Waist", (-1.5,1.3,0), (0,-.45,0), (.9,1.2,.9)), "LeftElbow": ("LeftShoulder", (0,-1,0), (0,-.6,0), (.85,1.2,.85)),
 "RightShoulder": ("Waist", (1.5,1.3,0), (0,-.45,0), (.9,1.2,.9)), "RightElbow": ("RightShoulder", (0,-1,0), (0,-.6,0), (.85,1.2,.85)),
 "LeftHip": ("Root", (-.5,-.2,0), (0,-.6,0), (.9,1.2,.9)), "LeftKnee": ("LeftHip", (0,-1.2,0), (0,-.6,0), (.85,1.2,.85)),
 "RightHip": ("Root", (.5,-.2,0), (0,-.6,0), (.9,1.2,.9)), "RightKnee": ("RightHip", (0,-1.2,0), (0,-.6,0), (.85,1.2,.85))}
ANIM = {}
def anim(nome, dur, loop, **juntas):
    ANIM[nome] = (dur, loop, juntas)
# cada quadro: (tempo, rx, ry, rz) em graus; Root aceita (tempo, rx, ry, rz, px, py, pz)
def par(chaves, esp=True):  # espelha para o outro lado
    return [(t, x, -y, -z) for t, x, y, z in chaves]

br = [(0,0,0,-4),(1.5,3,0,-7),(3,0,0,-4)]
anim("Respirando", 3, True, Waist=[(0,0,0,0),(1.5,4,0,0),(3,0,0,0)], Neck=[(0,0,0,0),(1.5,-3,6,0),(3,0,0,0)],
     LeftShoulder=br, RightShoulder=par(br))
anim("Olhando", 5, True, Neck=[(0,0,0,0),(.7,0,65,0),(1.6,0,65,0),(2.2,8,-70,0),(3.3,8,-70,0),(3.8,25,0,0),(5,0,0,0)],
     Waist=[(0,0,0,0),(.9,0,20,0),(2.5,0,-25,0),(5,0,0,0)])
anim("Cocar", 3, True, RightShoulder=[(0,0,0,4),(.5,140,0,-20),(2.5,140,0,-20),(3,0,0,4)],
     RightElbow=[(0,0,0,0),(.5,105,0,0),(.7,130,0,0),(.9,100,0,0),(1.1,130,0,0),(1.3,100,0,0),(1.5,130,0,0),(1.7,100,0,0),(1.9,130,0,0),(2.5,105,0,0),(3,0,0,0)],
     Neck=[(0,0,0,0),(.6,-8,-12,-18),(2.5,-8,-12,-18),(3,0,0,0)])
anim("Balancar", 2, True, Root=[(0,0,0,0,0,-1.9,0),(2,0,0,0,0,-1.9,0)], Waist=[(0,-25,0,0),(1,8,0,0),(2,-25,0,0)],
     Neck=[(0,-25,0,0),(1,-10,8,0),(2,-25,0,0)], LeftHip=[(0,105,0,0),(2,105,0,0)], RightHip=[(0,105,0,0),(2,105,0,0)],
     LeftKnee=[(0,-135,0,0),(2,-135,0,0)], RightKnee=[(0,-135,0,0),(2,-135,0,0)],
     LeftShoulder=[(0,70,0,18),(1,55,0,18),(2,70,0,18)], RightShoulder=[(0,70,0,-18),(1,55,0,-18),(2,70,0,-18)],
     LeftElbow=[(0,50,0,0),(2,50,0,0)], RightElbow=[(0,50,0,0),(2,50,0,0)])
tq = [(k*.1, -18+(k%2)*9, 0, (k%3-1)*6) for k in range(20)] + [(2,-18,0,-6)]
anim("Tique", 2, True, Neck=[(0,0,0,0),(.2,0,20,35),(.3,0,0,0),(.9,0,0,0),(1,10,-30,-25),(1.15,0,0,0),(2,0,0,0)],
     RightShoulder=[(0,0,0,5),(.2,10,0,30),(.3,0,0,5),(1.4,0,0,5),(1.5,45,0,10),(1.65,0,0,5),(2,0,0,5)], Waist=[(0,-5,0,0),(1,-5,6,0),(2,-5,0,0)])
anim("Chorar", 1.6, True, Waist=[(0,-22,0,0),(.4,-30,0,0),(.8,-24,0,0),(1.2,-31,0,0),(1.6,-22,0,0)], Neck=[(0,-25,0,0),(.8,-32,7,0),(1.6,-25,0,0)],
     LeftShoulder=[(0,95,0,22),(1.6,95,0,22)], RightShoulder=[(0,95,0,-22),(1.6,95,0,-22)],
     LeftElbow=[(0,120,0,0),(.8,126,0,0),(1.6,120,0,0)], RightElbow=[(0,120,0,0),(.8,126,0,0),(1.6,120,0,0)])
anim("Rir", 1.2, True, Waist=[(0,6,0,0),(.15,-12,0,0),(.3,8,0,0),(.45,-12,0,0),(.6,14,0,0),(1.2,6,0,0)], Neck=[(0,15,0,0),(.3,30,12,8),(.9,22,-12,-8),(1.2,15,0,0)],
     LeftShoulder=[(0,30,0,-15),(1.2,30,0,-15)], LeftElbow=[(0,85,0,0),(.6,95,0,0),(1.2,85,0,0)])
bt = [(0,60,0,8),(.45,150,0,8),(.6,80,0,8),(1.2,70,0,8),(1.6,60,0,8)]
anim("BaterVidro", 1.6, True, RightShoulder=par(bt), LeftShoulder=[(0,70,0,-8),(.8,75,0,-8),(1.05,150,0,-8),(1.2,85,0,-8),(1.6,70,0,-8)],
     RightElbow=[(0,40,0,0),(.45,95,0,0),(.6,5,0,0),(1.6,40,0,0)], LeftElbow=[(0,40,0,0),(1.05,95,0,0),(1.2,5,0,0),(1.6,40,0,0)],
     Waist=[(0,-5,0,0),(.45,10,0,0),(.6,-22,0,0),(1.05,8,0,0),(1.2,-22,0,0),(1.6,-5,0,0)],
     Root=[(0,0,0,0,0,0,0),(.6,0,0,0,0,-.2,-.4),(1.6,0,0,0,0,0,0)])
anim("Dormir", 4, True, Root=[(0,-8,0,0,0,-1.9,0),(4,-8,0,0,0,-1.9,0)], Waist=[(0,-30,0,8),(2,-24,0,8),(4,-30,0,8)], Neck=[(0,-40,10,15),(2,-35,10,15),(4,-40,10,15)],
     LeftHip=[(0,92,0,-8),(4,92,0,-8)], RightHip=[(0,92,0,8),(4,92,0,8)], LeftKnee=[(0,-20,0,0),(4,-20,0,0)], RightKnee=[(0,-45,0,0),(4,-45,0,0)],
     LeftShoulder=[(0,15,0,-12),(4,15,0,-12)], RightShoulder=[(0,15,0,12),(4,15,0,12)])
anim("Cambalear", 1.6, True, Root=[(0,0,0,0,0,0,0),(.35,0,0,12,-.45,-.1,.1),(.8,0,0,-4,0,-.35,-.3),(1.2,0,0,-13,.45,-.1,.2),(1.6,0,0,0,0,0,0)],
     Waist=[(0,-10,0,0),(.4,-32,22,0),(1,8,-18,0),(1.6,-10,0,0)], Neck=[(0,-10,0,0),(.5,-35,-30,0),(1.1,22,28,12),(1.6,-10,0,0)],
     LeftShoulder=[(0,45,0,20),(.8,70,0,28),(1.6,45,0,20)], LeftElbow=[(0,110,0,0),(1.6,110,0,0)],
     RightShoulder=[(0,20,0,30),(.5,60,0,60),(1.1,10,0,20),(1.6,20,0,30)], LeftKnee=[(0,-10,0,0),(.8,-45,0,0),(1.6,-10,0,0)], RightKnee=[(0,-40,0,0),(.8,-8,0,0),(1.6,-40,0,0)])
anim("Ajoelhar", 1.4, False, Root=[(0,0,0,0,0,0,0),(.35,0,0,6,0,-.1,0),(.75,0,0,0,0,-1.25,0),(.95,0,0,0,0,-1.05,0),(1.4,0,0,0,0,-1.15,0)],
     Waist=[(0,0,0,0),(.4,14,0,0),(.8,-45,0,0),(1.4,-28,0,0)], Neck=[(0,0,0,0),(.4,28,0,0),(.9,-40,0,0),(1.4,-22,0,0)],
     LeftKnee=[(0,0,0,0),(.75,-105,0,0),(1.4,-100,0,0)], RightKnee=[(0,0,0,0),(.75,-105,0,0),(1.4,-100,0,0)], LeftHip=[(0,0,0,0),(1.4,8,0,0)], RightHip=[(0,0,0,0),(1.4,8,0,0)],
     LeftShoulder=[(0,0,0,-5),(.45,40,0,-45),(1.4,50,0,12)], RightShoulder=[(0,0,0,5),(.45,40,0,45),(1.4,50,0,-12)], LeftElbow=[(0,0,0,0),(1.4,90,0,0)], RightElbow=[(0,0,0,0),(1.4,90,0,0)])
def j(a, b, c): return [(k*.14, a[k%len(a)], b[k%len(b)], c[k%len(c)]) for k in range(14)] + [(1.96, a[0], b[0], c[0])]
anim("Convulsao", 1.96, True, Root=[(0,0,0,0,0,-1.15,0),(.3,8,0,10,.15,-1.05,0),(.7,-12,6,-9,-.1,-1.3,0),(1.1,14,-8,7,.1,-1.0,0),(1.5,-6,0,-12,-.15,-1.2,0),(1.96,0,0,0,0,-1.15,0)],
     Waist=j([30,-38,18,-45,38],[0,22,-18],[0,12,-14,6]), Neck=j([45,-30,38,-12],[35,-42,10],[20,-28,0]),
     LeftShoulder=j([20,90,-20,60],[0],[-95,-20,-120,-45]), RightShoulder=j([80,-10,50],[0],[30,110,55,95]),
     LeftElbow=j([30,110,60],[0],[0]), RightElbow=j([95,20,120,45],[0],[0]), LeftKnee=j([-100,-88,-112],[0],[0]), RightKnee=j([-110,-95,-90],[0],[0]), LeftHip=j([8,16,0],[0],[-8]), RightHip=j([8,0,18],[0],[8]))
anim("Surto", 2.4, True, Root=[(0,0,0,0,0,0,0),(.5,0,0,0,0,-.8,0),(1,0,0,0,0,.2,0),(1.8,0,0,0,0,0,0),(2.4,0,0,0,0,0,0)],
     Waist=[(0,0,0,0),(.5,-55,0,0),(1,28,0,0),(1.8,24,8,0),(2.4,0,0,0)], Neck=[(0,0,0,0),(.5,-35,0,0),(1,45,0,0),(1.3,40,18,0),(1.5,40,-18,0),(2.4,0,0,0)],
     LeftShoulder=[(0,0,0,-5),(.5,100,0,25),(1,-25,0,-105),(1.8,-15,0,-95),(2.4,0,0,-5)], RightShoulder=[(0,0,0,5),(.5,100,0,-25),(1,-25,0,105),(1.8,-15,0,95),(2.4,0,0,5)],
     LeftElbow=[(0,0,0,0),(.5,130,0,0),(1,55,0,0),(2.4,0,0,0)], RightElbow=[(0,0,0,0),(.5,130,0,0),(1,55,0,0),(2.4,0,0,0)],
     LeftKnee=[(0,0,0,0),(.5,-70,0,0),(1,-5,0,0),(2.4,0,0,0)], RightKnee=[(0,0,0,0),(.5,-70,0,0),(1,-5,0,0),(2.4,0,0,0)])
anim("Farejar", 3, True, Root=[(0,0,0,0,0,-.9,0),(3,0,0,0,0,-.9,0)], Waist=[(0,-50,0,0),(1.5,-55,28,0),(3,-50,0,0)],
     Neck=[(0,38,-30,0),(.3,30,-30,0),(.6,42,-30,0),(.9,30,-25,0),(1.6,40,35,0),(1.9,28,35,0),(2.2,42,30,0),(3,38,-30,0)],
     LeftHip=[(0,62,0,-14),(3,62,0,-14)], RightHip=[(0,45,0,14),(3,45,0,14)], LeftKnee=[(0,-85,0,0),(3,-85,0,0)], RightKnee=[(0,-70,0,0),(3,-70,0,0)],
     LeftShoulder=[(0,45,0,-12),(1.5,62,0,-12),(3,45,0,-12)], RightShoulder=[(0,62,0,12),(1.5,45,0,12),(3,62,0,12)])

def rbx(p): return (p[0], -p[2], p[1])
def montar_cena():
    bpy.ops.object.select_all(action="SELECT"); bpy.ops.object.delete()
    cena = bpy.context.scene
    cena.render.fps = FPS
    cena.timeline_markers.clear()
    objs = {}
    for nome, (pai, pos, centro, tam) in RIG.items():
        e = bpy.data.objects.new(nome, None); cena.collection.objects.link(e)
        e.location = rbx(pos); e.parent = objs.get(pai); objs[nome] = e
        bpy.ops.mesh.primitive_cube_add(size=1, location=rbx(centro))
        c = bpy.context.object; c.scale = (tam[0], tam[2], tam[1]); c.parent = e
    base = {n: tuple(o.location) for n, o in objs.items()}
    inicio = {}
    q = 1
    for nome, (dur, loop, juntas) in ANIM.items():
        inicio[nome] = q
        cena.timeline_markers.new(nome, frame=q)
        for jn, o in objs.items():
            chaves = juntas.get(jn) or [(0,0,0,0),(dur,0,0,0)]
            for c in chaves:
                t, rx, ry, rz = c[:4]
                p = c[4:] or (0, 0, 0)
                f = q + round(t * FPS)
                o.rotation_euler = (math.radians(rx), math.radians(-rz), math.radians(ry))
                o.location = tuple(a + b for a, b in zip(base[jn], rbx(p)))
                o.keyframe_insert("rotation_euler", frame=f)
                o.keyframe_insert("location", frame=f)
        q += round(dur * FPS) + 2
    cena.frame_start, cena.frame_end = 1, q
    return cena, objs, base, inicio

def exportar(cena, objs, base, inicio):
    linhas = ["-- gerado por blender/animacoes.py (20 quadros por segundo)", "return {"]
    for nome, (dur, loop, juntas) in ANIM.items():
        linhas.append('\t["%s"] = { dur = %.2f, loop = %s, juntas = {' % (nome, dur, "true" if loop else "false"))
        total = int(round(dur * 20))
        dados = {jn: [] for jn in juntas}
        for k in range(total + 1):
            f = inicio[nome] + k * FPS / 20
            cena.frame_set(int(f), subframe=f - int(f))
            for jn in juntas:
                o = objs[jn]
                e = [math.degrees(a) for a in o.rotation_euler]
                d = [a - b for a, b in zip(o.location, base[jn])]
                dados[jn].append("{%d,%d,%d,%.2f,%.2f,%.2f}" % (round(e[0]), round(e[2]), round(-e[1]), d[0], d[2], -d[1]))
        for jn, q in dados.items():
            linhas.append("\t\t%s = { %s }," % (jn, ",".join(q)))
        linhas.append("\t} },")
    raiz = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    with open(os.path.join(raiz, "scr", "client", "Clips.luau"), "w") as arq:
        arq.write("\n".join(linhas + ["}", ""]))

if __name__ == "__main__":
    exportar(*montar_cena())
