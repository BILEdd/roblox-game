# Kit do laboratorio. No Blender: Scripting > Open > este arquivo > Run Script.
# Gera todas as pecas e exporta blender/exportados/LabKit.fbx
# Medidas em studs. X = frente da peca, Y = largura, Z = altura.
import math, os

PECAS = {}  # nome -> (vertices, faces)

def caixa(nome, cx, cy, cz, dx, dy, dz, chanfro=0.08):
    """caixa com as quinas verticais e horizontais chanfradas (casco convexo)"""
    v, f = PECAS.setdefault(nome, ([], []))
    c = min(chanfro, dx / 3, dy / 3, dz / 3)
    hx, hy, hz, n = dx / 2, dy / 2, dz / 2, len(v)
    for sx in (-1, 1):
        for sy in (-1, 1):
            for sz in (-1, 1):
                v.append((cx + sx * hx, cy + sy * (hy - c), cz + sz * (hz - c)))
                v.append((cx + sx * (hx - c), cy + sy * hy, cz + sz * (hz - c)))
                v.append((cx + sx * (hx - c), cy + sy * (hy - c), cz + sz * hz))
    f.append(("casco", n, len(v)))

def cilindro(nome, cx, cy, cz, raio, altura, eixo="z", lados=20):
    v, f = PECAS.setdefault(nome, ([], []))
    n = len(v)
    for lado in (-0.5, 0.5):
        for i in range(lados):
            a = 2 * math.pi * i / lados
            u, w, h = raio * math.cos(a), raio * math.sin(a), lado * altura
            p = {"z": (u, w, h), "y": (u, h, w), "x": (h, u, w)}[eixo]
            v.append((cx + p[0], cy + p[1], cz + p[2]))
    f.append(("casco", n, len(v)))

# PAREDE modular 0.8 x 6 x 14
caixa("Parede_Base", 0, 0, 0, 0.4, 6, 14)
for z, h in ((-5.2, 3.2), (-0.4, 5.6), (4.8, 4.0)):
    caixa("Parede_Placa", 0.3, 0, z, 0.2, 5.3, h, 0.1)
    for y in (-2.3, 2.3):
        for dz in (-h / 2 + 0.3, h / 2 - 0.3):
            cilindro("Parede_Metal", 0.43, y, z + dz, 0.09, 0.08, "x", 8)
for y in (-2.85, 2.85):
    caixa("Parede_Metal", 0.35, y, 0, 0.3, 0.3, 14)
for k in range(6):
    caixa("Parede_Metal", 0.45, 0, -5.9 + k * 0.28, 0.1, 2.6, 0.12, 0.03)
caixa("Parede_Luz", 0.42, 0, 2.6, 0.08, 4.6, 0.14, 0.02)

# PORTA 0.6 x 5 x 10 (uma peca so, para deslizar inteira)
caixa("Porta_Folha", 0, 0, 0, 0.36, 5, 10)
for s in (-1, 1):
    for z in (-3.4, 3.4):
        caixa("Porta_Folha", s * 0.22, 0, z, 0.16, 4.2, 2.4, 0.07)
    caixa("Porta_Folha", s * 0.22, 0, 0, 0.16, 4.6, 0.5, 0.07)
    for y in (-2.3, 2.3):
        caixa("Porta_Folha", s * 0.24, y, 0, 0.12, 0.25, 9.6, 0.04)

# CONSOLE 3.2 x 12 x 4
caixa("Console_Base", -0.3, 0, -1.7, 2.2, 11.4, 0.6, 0.15)
caixa("Console_Base", -0.6, 0, -0.3, 1.4, 11, 2.6, 0.25)
for y in (-5.8, -1.9, 1.9, 5.8):
    caixa("Console_Metal", 0, y, -0.2, 2.6, 0.4, 3.2, 0.15)
caixa("Console_Metal", 0.2, 0, 1.3, 2.8, 12, 0.4, 0.15)
for k in range(-4, 5):
    caixa("Console_Metal", 0.15, k * 0.35, -0.3, 0.12, 0.16, 1.4, 0.03)
for y in (-3.8, 0, 3.8):
    caixa("Console_Base", -0.8, y, 2.0, 0.3, 3, 1.4, 0.1)
    caixa("Console_Luz", -0.63, y, 2.0, 0.06, 2.6, 1.05, 0.02)

# CAPSULA: base e tampa
for nome, z, inv in (("CapsulaBase", 0, 1), ("CapsulaTampa", 0, -1)):
    cilindro(nome + "_Metal", 0, 0, z - inv * 0.6, 3.0, 0.8)
    cilindro(nome + "_Metal", 0, 0, z + inv * 0.15, 2.6, 0.7)
    cilindro(nome + "_Metal", 0, 0, z + inv * 0.75, 2.35, 0.5)
    for i in range(8):
        a = i * math.pi / 4
        caixa(nome + "_Metal", 2.7 * math.cos(a), 2.7 * math.sin(a), z, 0.5, 0.5, 1.6, 0.12)
    cilindro(nome + "_Luz", 0, 0, z + inv * 0.52, 2.65, 0.12)

# LUMINARIA de teto 3 x 8 x 0.6
for x in (-1.3, 1.3):
    caixa("Lampada_Metal", x, 0, 0, 0.4, 8, 0.6, 0.15)
for y in (-3.8, 0, 3.8):
    caixa("Lampada_Metal", 0, y, 0, 3, 0.4, 0.5, 0.1)
caixa("Lampada_Luz", 0, 0, 0.1, 2.3, 7.4, 0.15, 0.04)

# TUBULACAO 1.6 x 12 x 1.6
for x, r in ((-0.45, 0.35), (0.45, 0.22)):
    cilindro("Cano_Metal", x, 0, 0, r, 12, "y", 12)
    for y in (-4, 0, 4):
        cilindro("Cano_Metal", x, y, 0, r + 0.12, 0.35, "y", 12)

def medidas():
    """tamanho e centro de cada peca, ja nos eixos do Roblox (x, z, -y)"""
    saida = {}
    for nome, (v, _) in PECAS.items():
        r = [(x, z, -y) for x, y, z in v]
        mn = [min(p[i] for p in r) for i in range(3)]
        mx = [max(p[i] for p in r) for i in range(3)]
        saida[nome] = ([mx[i] - mn[i] for i in range(3)], [(mx[i] + mn[i]) / 2 for i in range(3)])
    return saida

def montar(arquivo="LabKit.fbx"):
    import bpy, bmesh
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    for nome, (verts, blocos) in PECAS.items():
        bm = bmesh.new()
        for _, a, b in blocos:
            novos = [bm.verts.new(p) for p in verts[a:b]]
            r = bmesh.ops.convex_hull(bm, input=novos)
            soltos = [g for g in r["geom_interior"] if isinstance(g, bmesh.types.BMVert) and g.is_valid]
            bmesh.ops.delete(bm, geom=soltos, context="VERTS")
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        malha = bpy.data.meshes.new(nome)
        bm.to_mesh(malha)
        bm.free()
        obj = bpy.data.objects.new(nome, malha)
        bpy.context.collection.objects.link(obj)
    bpy.ops.object.select_all(action="SELECT")
    pasta = os.path.join(os.path.dirname(os.path.abspath(__file__)), "exportados")
    os.makedirs(pasta, exist_ok=True)
    destino = os.path.join(pasta, arquivo)
    bpy.ops.export_scene.fbx(filepath=destino, use_selection=True, object_types={"MESH"},
                             axis_forward="-Z", axis_up="Y", bake_space_transform=True)
    print("Exportado:", destino)

if __name__ == "__main__":
    montar()
