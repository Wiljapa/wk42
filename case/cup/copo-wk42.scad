// COPO da trackball 25 mm para a placa wk42 DIREITA (placa como veio, sem corte) - v2
// Forma combinada na maquete da case (case/maquete-case.scad, 2026-11-25):
//   base em OCTOGONO (apotema 17,0; ~2 mm aparecem acima da plataforma da case)
//   + CILINDRO r 16 ate o equador da bola + 3 MEIAS-LUAS em cima dos rolamentos.
// Apoia EM CIMA da PCB, preso pelos 3 furos M2 do lobulo (parafusos por BAIXO da PCB).
// Sensor PAW3222 apoiado direto na PCB, num bolso aberto por baixo.
// Origem = centro da bola projetado no topo da PCB. +X = lado das teclas, +Y = lado do XIAO.
// Layout da placa: centro da bola em (-42,-17); KiCad (108,117).
// PECA = 1 copo (imprimir de pe, base na mesa) | 0 montado com bola e PCB fantasma
$fn = 96;
PECA = 1;

// ---- bola ----
BOLA_D = 25;  R = BOLA_D/2;  FOLGA_B = 1.0;
// ---- modulo PAW3222 (comprido em X, flex/FFC para -X) ----
// Medido 2026-12-02: placa 13,4 x 7,4; caixa da lente 8,9 de comprido na ponta +X;
// topo da caixa a 5,0 da face de baixo da placa. Lente no centro da caixa -> (13,4-8,9)/2 = 2,25 fora do centro.
// Case oficial (12 mm): teto sobre a caixa e bola 2,3 acima do topo da caixa (confere com 5,0 de altura).
MOD = [13.4, 7.4, 5.0];  MOD_F = 0.3;  LENTE_OF = 2.25;  LENTE_GAP = 2.3;
// ---- rolamentos 681XZZ (1,5 x 4 x 2) com pino 1,5 ----
ROL_D = 4;  ROL_L = 2;  ROL_F = 0.4;  PINO_D = 1.55;  BETA = 35;
PHI = [30, 150, 270];      // entre os parafusos
AJUSTE_Z = 0;
ZC = MOD[2] + LENTE_GAP + R + AJUSTE_Z;   // 19.8 acima do topo da PCB (era 18,2 com o modulo de 3,4)
TOPO_COPO = ZC;                           // borda no equador da bola

// ---- forma externa ----
AP_BASE = 17.0;        // apotema do octogono (centro ao meio da face); canto em 18,4
H_BASE  = 6.0;         // altura da base acima da PCB (a plataforma da case fica 4,0 acima da PCB -> 2 mm a mostra)
R_CIL   = 16.0;        // cilindro de cima
ABERTURA_R = 5.5;      // meia lua (largura 11, desce 5,5 da borda)
ABERTURA_ANG = PHI;    // em cima dos rolamentos (da para ver e limpar)

// ---- parafusos M2 (auto-atarraxante M2x5, por baixo da PCB) ----
PAR_ANG = [90, 210, 330];  PAR_R = 15.5;  PAR_PILOTO = 1.7;
PAR_FUNDO = 4.0;       // parafuso M2x5: 1,6 da PCB + 3,4 de rosca no copo (ponta a 3,4 da PCB)
// reforco do parafuso de 90 graus (lado do XIAO): a face do octogono fica a 0,65 mm do furo.
// So na parte ESCONDIDA embaixo da plataforma da case (que precisa de um rebaixo igual por baixo).
REFORCO_D = 5.6;  REFORCO_H = 3.0;  REFORCO_ANG = [90];   // case fica com 1 mm de teto sobre ele (plataforma a 4,0)

// ---- conector J2 (furos passantes, sem pino): rebaixo para a solda/kapton ----
J2_X = [-6.35, 6.35];  REBAIXO = 0.6;

function u(phi) = [cos(BETA)*cos(phi), cos(BETA)*sin(phi), -sin(BETA)];
module no_rolamento(phi) { translate([0,0,ZC] + (R + ROL_D/2)*u(phi)) rotate([0,0,phi]) rotate([-90,0,0]) children(); }
function pp(a) = [PAR_R*cos(a), PAR_R*sin(a)];

module octogono(ap, h) rotate([0,0,22.5]) cylinder(r = ap/cos(22.5), h = h, $fn = 8);   // faces em 0/45/90...
module corpo() {
  octogono(AP_BASE, H_BASE);
  cylinder(r = R_CIL, h = TOPO_COPO, $fn = 192);
  for (a = REFORCO_ANG) translate([pp(a)[0], pp(a)[1], 0]) cylinder(d = REFORCO_D, h = REFORCO_H, $fn = 64);
}
module aberturas()   // meia lua: circulo centrado na borda, metade de baixo corta o anel
  for (a = ABERTURA_ANG) rotate([0,0,a]) translate([0, 0, TOPO_COPO]) rotate([0,90,0]) cylinder(r = ABERTURA_R, h = 30);
module bercos() {   // rolamento entra por FORA, pino atravessa
  for (p = PHI) no_rolamento(p) translate([0,0,-(ROL_L/2 + 2)]) cylinder(d = PINO_D, h = 30);
  for (p = PHI) hull() {
    no_rolamento(p) cylinder(d = ROL_D + ROL_F*2, h = ROL_L + ROL_F*2, center = true);
    translate([0,0,ZC] + (R + ROL_D/2)*u(p) + 8*[cos(p),sin(p),0]) rotate([0,0,p]) rotate([-90,0,0]) cylinder(d = ROL_D + ROL_F*2, h = ROL_L + ROL_F*2, center = true);
  }
}
module sensor() {
  translate([-LENTE_OF, 0, 0]) translate([-(MOD[0]+MOD_F)/2, -(MOD[1]+MOD_F)/2, -1]) cube([MOD[0]+MOD_F, MOD[1]+MOD_F, MOD[2]+1.05]);
  translate([0,0,MOD[2]-0.5]) cylinder(d = 5.5, h = 5);                 // janela da lente
  translate([-40, -3.75, -1]) cube([40, 7.5, 1 + 2.5]);                  // FFC sai para -X (borda de fora)
  translate([J2_X[0]-1.3, -1.3, -1]) cube([J2_X[1]-J2_X[0]+2.6, 2.6, 1 + REBAIXO]);   // solda do J2
}
module copo() {
  difference() {
    corpo();
    translate([0,0,ZC]) sphere(r = R + FOLGA_B);
    translate([0,0,ZC]) cylinder(r = R + FOLGA_B, h = 10);              // nada acima do equador
    bercos();
    sensor();
    aberturas();
    for (a = PAR_ANG) translate([pp(a)[0], pp(a)[1], -1]) cylinder(d = PAR_PILOTO, h = PAR_FUNDO + 1);
  }
}

if (PECA == 1) copo();
if (PECA == 0) {
  copo();
  %translate([0,0,ZC]) sphere(d = BOLA_D);
  color("green") difference() {
    translate([0,0,-1.6]) cylinder(r = 19, h = 1.6);
    for (a = PAR_ANG) translate([pp(a)[0], pp(a)[1], -3]) cylinder(d = 2.2, h = 5);
  }
}
