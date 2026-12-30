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

# ---- entradas: uma animacao de transformacao para cada mutacao e fusao
NOMES = dict(R="Root", W="Waist", N="Neck", LS="LeftShoulder", RS="RightShoulder", LE="LeftElbow", RE="RightElbow",
             LH="LeftHip", RH="RightHip", LK="LeftKnee", RK="RightKnee")
def entrada(nome, *quadros, dur=3.0):
    juntas = {}
    usadas = {k for q in quadros for k in q}
    for k in usadas:
        lista = []
        for i, q in enumerate(quadros):
            pesos = [(1.35, .65, 1.0)[j % 3] for j in range(len(quadros) - 1)]
            t = dur * sum(pesos[:i]) / sum(pesos)
            v = q.get(k, ())
            v = (v,) if isinstance(v, int) else v
            v = tuple(v) + (0,) * (6 - len(v))
            lista.append((t,) + v)
        juntas[NOMES[k]] = lista
    anim("E_" + nome, dur, False, **juntas)

def bracos(x, z=0, c=0):  # dois bracos espelhados + cotovelos
    return dict(LS=(x, 0, -z), RS=(x, 0, z), LE=c, RE=c)
def joelhos(c, y): return dict(R=(0, 0, 0, 0, y, 0), LH=c//2, RH=c//2, LK=-c, RK=-c)
def P(*d, **k):
    r = {}
    for x in d: r.update(x)
    r.update(k); return r
N0 = {}
abre = P(bracos(-20, 100, 20), W=25, N=35)
fecha = P(bracos(80, -20, 130), W=-45, N=-35)
chao = P(joelhos(100, -1), bracos(50, 15, 60), W=-35, N=-25)

entrada("veneno", N0, P(bracos(110, -30, 120), W=-10, N=25), P(fecha, N=(-45, 20, 15)), P(chao, N=(30, -30)), P(chao, W=(-55, 25)), P(fecha, W=(-20, -25)), abre, N0)
entrada("gelo", N0, P(bracos(60, -25, 115), W=-12, N=-15), P(bracos(62, -28, 118), W=(-14, 4), N=(-15, 6)), P(bracos(60, -25, 115), W=(-14, -4), N=(-15, -6)), P(chao), P(chao), P(abre, R=(0,0,0,0,.3,0)), N0, dur=3.6)
entrada("fogo", N0, P(N=30, RS=(40, 0, 70), LS=(20, 0, -30)), P(LS=(120, 0, -40), LE=60, W=(10, 40)), P(RS=(120, 0, 40), RE=60, W=(10, -40)), P(joelhos(60, -.5), W=(-20, 30), LS=(60,0,-90), RS=(150,0,20)), P(W=(0, -50), LS=(150,0,-20), RS=(60,0,90)), P(abre, N=55), P(abre, N=55), N0)
entrada("eletricidade", N0, P(bracos(0, 95), N=(0,0,40)), P(bracos(150, 20, 100), R=(0,0,8,0,.6,0)), P(bracos(-40, 60), N=(40,-40), R=(0,0,-12,0,.2,0)), P(bracos(90, 110, 90), R=(0,0,15,0,.9,0), LH=40, RK=-80), P(bracos(10, 40, 120), R=(0,0,-15,0,.5,0), RH=40, LK=-80), P(chao), N0, dur=2.6)
entrada("cristal", N0, P(W=-30, N=-30, LH=20, LK=-40), P(joelhos(70, -.6), bracos(20, 30, 40), W=-50), P(joelhos(40, -.3), bracos(60, 50, 90), W=10), P(bracos(100, 75, 90), W=15, N=20), P(bracos(165, 30), W=20, N=40, R=(0,0,0,0,.4,0)), P(bracos(165, 30), W=20, N=40, R=(0,0,0,0,.4,0)), N0, dur=3.8)
entrada("lava", N0, P(chao), P(joelhos(110, -1.3), RS=(70,0,10), LS=(70,0,-10), W=-60), P(joelhos(110, -1.3), bracos(120, 20), W=-20, N=10), P(joelhos(110, -1.3), bracos(20, 10), W=-75, N=-30), P(joelhos(50, -.4), bracos(-30, 50, 40), W=20, N=30), P(abre, LH=(0,0,-18), RH=(0,0,18), R=(0,0,0,0,-.2,0)), N0, dur=3.5)
entrada("sombra", N0, P(R=(0,0,0,0,.6,0), N=-30, bracos=0) if False else P(R=(0,0,0,0,.6,0), N=-30), P(R=(-15,60,0,0,1.6,0), LS=(0,0,-40), RS=(0,0,40), N=40, LK=-20), P(R=(-25,180,0,0,2.4,0), N=50, W=25, LS=(-30,0,-60), RS=(-30,0,60), RK=-35), P(R=(-15,300,0,0,2.2,0), N=45, W=20, LS=(-20,0,-70), RS=(-20,0,70)), P(R=(0,360,0,0,1.8,0), W=-50, N=-40, LS=(80,0,30), RS=(80,0,-30), LH=80, RH=80, LK=-110, RK=-110), P(R=(0,360,0,0,0,0), chao=0) if False else P(R=(0,360,0,0,-.9,0), W=-30, LH=50, RH=50, LK=-100, RK=-100), P(R=(0,360,0,0,0,0)), dur=4.0)
entrada("radiacao", N0, P(RS=(95,0,-10), RE=110, N=(-30,15)), P(LS=(95,0,10), LE=110, N=(-30,-15)), P(fecha, W=(-30,20)), P(chao, N=(40,45,30)), P(chao, N=(-10,-45,-30), W=(-20,-30,15)), P(joelhos(30,-.2), RS=(-30,0,120), LS=(60,0,-20), N=(0,0,45), W=(0,0,-25)), P(bracos(10,70,50), W=(-15,0,20)), N0)
entrada("plasma", N0, P(bracos(90, -35, 40), W=-8), P(bracos(90, -40, 55), W=(-12, 25)), P(bracos(90, -40, 55), W=(-12, -25)), P(joelhos(40,-.3), bracos(70, -30, 100), N=-20), P(bracos(45, 90), R=(0,120,0,0,1.0,0), N=30), P(bracos(-10, 130), R=(0,360,0,0,1.4,0), N=45), P(R=(0,360,0,0,0,0)), dur=3.4)
entrada("pedra", N0, P(W=-15, N=-25), P(joelhos(20,-.15), bracos(10, 15, 20), W=-25), P(joelhos(40,-.4), bracos(20, 25, 40), W=-35, N=-30), P(joelhos(100,-1.1), bracos(70, 10, 30), W=-55, N=-40), P(joelhos(100,-1.1), bracos(70, 10, 30), W=-55, N=-40), P(joelhos(20,-.1), bracos(160, 10, 20), W=20, N=20), P(joelhos(60,-.6), bracos(25, 30), W=-40), N0, dur=4.0)
entrada("metal", N0, P(bracos(0, 30)), P(bracos(0, 60), N=(0,45)), P(bracos(90, 0), N=(0,45)), P(bracos(90, 0, 90), N=(0,-45), W=(0,35)), P(bracos(0, 90, 90), W=(0,-35)), P(bracos(180, 0), N=25), P(bracos(30, 25, 100), LH=(0,0,-12), RH=(0,0,12)), N0, dur=3.2)
entrada("mutacao", N0, P(RS=(20,0,40), N=(0,-60)), P(RS=(60,0,90), RE=100, N=(10,-70), W=(0,-20,-10)), P(RS=(10,0,150), RE=30, LS=(90,0,30), LE=120, N=(30,-20,30)), P(chao, RS=(130,0,60), W=(-40,0,30)), P(W=(10,30,-30), N=(-20,40,-30), RS=(-40,0,100), LS=(20,0,-10)), P(RS=(90,0,0), RE=20, W=(-10,40)), N0)
entrada("invisibilidade", N0, P(bracos(80, 0), N=-35), P(bracos(100, 20, 30), N=-40), P(bracos(130, -15, 130), N=-10), P(N=(0,60), LS=(30,0,-30)), P(N=(0,-60), RS=(30,0,30)), P(bracos(50, -30, 100), W=-35, R=(0,180,0,0,-.4,0)), P(R=(0,360,0,0,0,0)), dur=3.2)
entrada("gigantismo", N0, P(joelhos(90,-1), bracos(30, 20, 120), W=-40), P(joelhos(90,-1), bracos(30, 20, 125), W=-45, N=-30), P(joelhos(10,0), bracos(20, 80, 110), W=20, N=20), P(bracos(90, 90, 130), W=15, LH=(0,0,-15), RH=(0,0,15)), P(bracos(150, 45, 100), W=30, N=45), P(RH=85, RK=-90, bracos=0) if False else P(bracos(40, 40, 60), RH=85, RK=-90), P(joelhos(50,-.5), bracos(20, 50, 40), W=-20), P(abre), N0, dur=4.2)
entrada("miniatura", N0, P(bracos(0, 80), N=(0,0,20)), P(R=(0,0,0,0,.8,0), bracos=0) if False else P(bracos(160, 40), R=(0,0,0,0,.8,0), LK=-60, RK=-60), P(chao), P(bracos(150, 50), R=(0,0,0,0,.5,0), LK=-40, RK=-40), P(joelhos(120,-1.2), bracos(100, -10, 120), W=-60), P(joelhos(40,-.3), bracos(40, 60, 60), N=25), N0, dur=2.8)
entrada("cosmico", N0, P(N=45, bracos=0) if False else P(N=45), P(bracos(40, 50), N=50, R=(0,0,0,0,.6,0)), P(bracos(20, 100), N=40, W=20, R=(0,60,0,0,1.6,0)), P(bracos(0, 130), N=30, W=25, R=(10,180,10,0,2.3,0), LK=-30), P(bracos(0, 130), N=30, W=25, R=(-10,300,-10,0,2.3,0), RK=-30), P(bracos(150, 20), R=(0,360,0,0,1.5,0), N=30), P(chao, R=(0,360,0,0,-1,0)), P(R=(0,360,0,0,0,0)), dur=4.2)
entrada("vapor", N0, P(bracos(130, -25, 110), N=20), P(RS=(130,0,-20), RE=110, LS=(20,0,-80), W=(0,25,15)), P(LS=(130,0,20), LE=110, RS=(20,0,80), W=(0,-25,-15)), P(bracos(30, 100, 80), W=-30, R=(0,0,0,0,.3,0)), P(bracos(100, -20, 120), W=-40, R=(0,0,0,0,-.3,0)), P(abre), N0, dur=2.8)
entrada("acido", N0, P(N=-45, RS=(75,0,0), LS=(75,0,0), RE=40, LE=40), P(bracos(110, -20, 130), N=-30), P(RS=(60,0,-40), RE=70, LS=(20,0,-60), W=(-15,20)), P(LS=(60,0,40), LE=70, RS=(20,0,60), W=(-15,-20)), P(chao, bracos(30, 70, 90)), P(joelhos(100,-1.2), bracos(100,-30,130), W=-70), abre, N0, dur=3.3)
entrada("luz", N0, P(bracos(60, -25, 100), N=-25), P(bracos(30, 30, 20), N=10, R=(0,0,0,0,.4,0)), P(bracos(10, 70), N=30, R=(0,0,0,0,1.2,0)), P(bracos(0, 90), N=45, W=15, R=(0,0,0,0,1.8,0), LK=-15, RK=-35), P(bracos(0, 150), N=45, W=20, R=(0,0,0,0,2,0), RK=-30), P(bracos(0, 90), R=(0,0,0,0,1.0,0)), N0, dur=4.0)
entrada("monstro", N0, P(W=-30, N=(0,0,30), LS=(30,0,-20)), P(chao, N=(-30,30)), P(joelhos(100,-1.1), bracos(120, 30, 130), W=-70, N=-45), P(joelhos(70,-.8), bracos(-40, 60, 60), W=35, N=55), P(joelhos(50,-.5), RS=(140,0,30), RE=40, W=(-30,35)), P(joelhos(50,-.5), LS=(140,0,-30), LE=40, W=(-30,-35)), P(abre, N=55, LH=(30,0,-20), RH=(30,0,20), LK=-50, RK=-50), P(abre, N=(55,15)), N0, dur=4.0)
# fusoes
entrada("r_fogo_gelo", N0, P(RS=(90,0,60), RE=90, LS=(10,0,-10), N=(0,-50)), P(LS=(90,0,-60), LE=90, N=(0,50)), P(fecha), P(joelhos(80,-.8), LS=(150,0,-30), RS=(-30,0,70), W=(0,35,25)), P(joelhos(80,-.8), RS=(150,0,30), LS=(-30,0,-70), W=(0,-35,-25)), abre, N0, dur=4.0)
entrada("r_veneno_eletricidade", N0, P(bracos(80,-30,130), N=30), P(bracos(30,100), R=(0,0,18,0,.3,0)), P(fecha, R=(0,0,-18,0,0,0)), P(chao, N=(40,-40,20)), P(bracos(140,60,90), R=(0,0,14,0,1,0)), P(chao), abre, N0, dur=3.4)
entrada("r_lava_cristal", N0, P(chao), P(joelhos(110,-1.3), bracos(150,20,30), W=15), P(joelhos(110,-1.3), bracos(60,5), W=-70), P(joelhos(110,-1.3), bracos(150,20,30), W=15), P(joelhos(110,-1.3), bracos(60,5), W=-70), P(bracos(160,45), N=40, R=(0,0,0,0,.5,0)), N0, dur=4.0)
entrada("r_sombra_cosmico", N0, P(bracos(0,60), R=(0,0,0,0,1,0), N=30), P(bracos(0,100), R=(30,180,20,0,2.5,0)), P(bracos(150,40), R=(-30,450,-20,0,3,0), LK=-60), P(fecha, R=(0,600,0,0,2.2,0), LH=90, RH=90, LK=-120, RK=-120), P(abre, R=(0,720,0,0,2.4,0)), P(chao, R=(0,720,0,0,-1,0)), P(R=(0,720,0,0,0,0)), dur=4.6)
entrada("r_metal_eletricidade", N0, P(bracos(90,0)), P(bracos(0,90,90), N=(0,50)), P(bracos(180,0), N=(0,-50)), P(bracos(90,90), R=(0,90,0,0,.8,0)), P(bracos(0,90), R=(0,270,0,0,.8,0)), P(joelhos(90,-1), bracos(40,10,100), R=(0,360,0,0,-1,0)), P(abre, R=(0,360,0,0,0,0)), P(R=(0,360,0,0,0,0)), dur=3.6)
entrada("r_radiacao_mutacao", N0, P(LS=(30,0,-110), N=(0,60)), P(LS=(80,0,-150), LE=90, W=(0,30,30), N=(20,60,30)), P(chao, N=(40,-50,-30)), P(RS=(80,0,150), RE=90, W=(10,-30,-30)), P(fecha, W=(-55,0,25)), P(bracos(10,120,70), W=30, N=(40,0,40)), N0, dur=3.8)
entrada("r_plasma_fogo", N0, P(bracos(70,-35,100), W=-35), P(joelhos(100,-1.1), bracos(70,-35,120), W=-55), P(joelhos(110,-1.2), bracos(75,-40,130), W=(-60,0,6)), P(bracos(-30,130), R=(0,0,0,0,1.8,0), N=50, W=30), P(bracos(-30,140), R=(0,360,0,0,2.0,0), N=50, W=30), P(chao, R=(0,360,0,0,-1,0)), P(R=(0,360,0,0,0,0)), dur=4.0)

ATRASO = dict(Waist=.05, Neck=.14, LeftShoulder=.08, RightShoulder=.11, LeftElbow=.17, RightElbow=.2)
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
            for jn in juntas:
                atraso = ATRASO.get(jn, 0) if nome.startswith("E_") else 0
                f = inicio[nome] + max(0, k / 20 - atraso) * FPS
                cena.frame_set(int(f), subframe=f - int(f))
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
    cena_pronta = montar_cena()
    exportar(*cena_pronta)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(os.path.dirname(os.path.abspath(__file__)), "animacoes.blend"), copy=True)
