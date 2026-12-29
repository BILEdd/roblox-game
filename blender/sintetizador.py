# Sintetizador de ampolas. Run Script no Blender (precisa do lab_kit.py na mesma pasta).
# X = lado do jogador, Y = largura, Z = altura. Exporta exportados/SintKit.fbx
import os
kit = {"__name__": "kit", "__file__": os.path.join(os.path.dirname(os.path.abspath(__file__)), "lab_kit.py")}
exec(compile(open(kit["__file__"], encoding="utf-8").read(), kit["__file__"], "exec"), kit)
PECAS, caixa, cilindro = kit["PECAS"], kit["caixa"], kit["cilindro"]
PECAS.clear()

# mesa (origem no chao, centro do console); Y negativo aqui = Z positivo no Roblox
caixa("Sint_Base", -0.3, 0, 0.25, 2.2, 11.6, 0.5, 0.15)
for y in (-5, 0, 5):
    caixa("Sint_Base", -0.5, y, 1.4, 1.2, 1.2, 2.0, 0.3)
caixa("Sint_Metal", 0, 0, 2.6, 2.8, 12.4, 0.5, 0.18)          # tampo
caixa("Sint_Metal", -0.55, 1.33, 3.2, 1.0, 9.2, 0.7, 0.12)    # degrau de tras
for y in (-6.3, 6.3):
    caixa("Sint_Base", 0, y, 2.6, 3.0, 0.35, 1.0, 0.15)
caixa("Sint_Luz", 1.43, 0, 2.6, 0.06, 11.4, 0.1, 0.02)
caixa("Sint_Luz", -0.03, 1.33, 3.35, 0.06, 8.8, 0.08, 0.02)

# ampola (origem no fundo)
cilindro("Ampola_Metal", 0, 0, 0.08, 0.28, 0.16)
cilindro("Ampola_Metal", 0, 0, 0.99, 0.28, 0.18)
cilindro("Ampola_Metal", 0, 0, 1.17, 0.12, 0.18)
cilindro("Ampola_Vidro", 0, 0, 0.53, 0.25, 0.74)
cilindro("Ampola_Liquido", 0, 0, 0.45, 0.18, 0.58)

# reator onde a mistura aparece (origem no fundo)
cilindro("Reator_Metal", 0, 0, 0.15, 0.75, 0.3)
cilindro("Reator_Metal", 0, 0, 2.25, 0.75, 0.3)
for x, y in ((0.62, 0), (-0.62, 0), (0, 0.62), (0, -0.62)):
    cilindro("Reator_Metal", x, y, 1.2, 0.07, 2.1, "z", 8)
cilindro("Reator_Vidro", 0, 0, 1.2, 0.5, 1.8)

# botao fisico (origem na base)
cilindro("Botao_Metal", 0, 0, 0.09, 0.55, 0.18)
cilindro("Botao_Topo", 0, 0, 0.28, 0.4, 0.22)

if __name__ == "__main__":
    kit["montar"]("SintKit.fbx")
