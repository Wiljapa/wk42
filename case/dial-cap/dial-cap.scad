// Capa (rodinha) do dial sekigon hires-dial, para imprimir em PETG Matte Red (12-08).
// Medidas da capa branca original (usuario): diametro 16,3, altura 5,2, furo 13,1 x 4,1 de fundo,
// com 2 "chanfros" (faces retas) dentro do furo que prendem o anel externo do rolamento.
// Distancia entre as faces retas estimada pela foto (PICA0011): ~11,8 (rolamento provavel 6x12x4 -> 12,0).
// O original fica frouxo (o criador sugere fita) -> teste com 3 apertos.
// Imprimir com o TOPO na mesa (furo para cima), sem suporte.

CAPA_D   = 16.3;
CAPA_H   = 5.2;
FURO_D   = 13.1;
FURO_P   = 4.1;     // profundidade do furo
FACE_L   = 5.5;     // comprimento de cada face reta (corda) - so referencia
DEGRAU_D = 14.4;    // degrau raso na boca do furo (aro fino visto na foto)
DEGRAU_P = 0.5;
ARRED    = 0.6;     // chanfro da borda de cima (fica na mesa)
LINHA    = [0.8, 4.5, 0.4];   // risco indicador no topo: largura, comprimento a partir da borda, profundidade

// v2 12-08: a original cai facil -> em vez das 2 faces retas, 6 NERVURAS de aperto (esmagam no anel do rolamento)
ROL_D = 12.0;                          // diametro de fora do rolamento (CONFIRMAR com paquimetro)
APERTO = [0.05, 0.10, 0.15];           // v5 12-12 (bico 0.4): teste-5 (folga 0,3/0,15/zero) TODAS folgadas -> agora aperto 0,05 / 0,10 / 0,15
NERV_N = 6;  NERV_L = 1.2;             // numero e largura das nervuras

module capa(faces, marcas) difference() {
  // corpo com chanfro na borda do topo (topo em z 0, na mesa)
  union() {
    cylinder(d1 = CAPA_D - 2*ARRED, d2 = CAPA_D, h = ARRED, $fn = 128);
    translate([0, 0, ARRED]) cylinder(d = CAPA_D, h = CAPA_H - ARRED, $fn = 128);
  }
  // furo do rolamento (abre para cima) menos as nervuras de aperto
  translate([0, 0, CAPA_H - FURO_P]) difference() {
    cylinder(d = FURO_D, h = FURO_P + 1, $fn = 128);
    for (a = [0 : 360 / NERV_N : 359]) rotate([0, 0, a + 30])
      translate([(ROL_D - faces) / 2, -NERV_L / 2, 0]) cube([FURO_D, NERV_L, FURO_P - 0.6]);   // ponta da nervura no diametro ROL_D - aperto
    // entrada chanfrada das nervuras (0,6 de cima sem nervura -> rolamento centraliza antes de apertar)
  }
  // degrau raso na boca
  translate([0, 0, CAPA_H - DEGRAU_P]) cylinder(d = DEGRAU_D, h = 1, $fn = 128);
  // risco indicador no topo (z 0)
  translate([CAPA_D/2 - LINHA[1], -LINHA[0]/2, -0.01]) cube([LINHA[1] + 1, LINHA[0], LINHA[2] + 0.01]);
  // marcas da versao: 1, 2 ou 3 entalhes na borda de baixo (lado oposto ao risco)
  for (i = [0 : marcas - 1]) rotate([0, 0, 180 + (i - (marcas - 1)/2) * 12])
    translate([CAPA_D/2 - 0.4, -0.35, CAPA_H - 0.8]) cube([1, 0.7, 1]);
}

for (i = [0 : 2]) translate([i * 20, 0, 0]) capa(APERTO[i], i + 1);
