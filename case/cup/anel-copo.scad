// Anel que segura a bola de 25 mm no copo do wk42 (12-08).
// Encaixa por fora no cilindro do copo (luva com 3 nervuras de aperto) e apoia na borda do copo (equador da bola).
// Por dentro segue a esfera com folga ANEL_C; no topo a abertura fica menor que a bola -> ela nao sai.
// Para tirar a bola: puxar o anel para cima.
// Imprimir DE CABECA PARA BAIXO (topo plano na mesa), sem suporte.
include <copo-wk42.scad>
PECA = 99;   // nao desenhar o copo

ANEL_C    = 0.4;    // folga radial entre a bola e o anel (12-08: 0,6 -> 0,4 para o anel poder ser mais baixo)
ANEL_H    = 4.5;    // altura do anel acima do equador (12-08: 5,5 -> 4,5, mostra mais a bola)
LUVA_H    = 4.0;    // quanto a luva desce por fora do cilindro do copo
LUVA_F    = 0.15;   // folga radial da luva no cilindro (R_CIL = 16)
LUVA_PAR  = 1.6;    // parede da luva
NERV_A    = 0.25;   // altura das nervuras de aperto (comem a folga + 0,1)
CHANF     = 0.8;    // chanfro da borda de fora de cima
CHANF_IN  = 0.4;    // chanfro da borda de dentro (pequeno para nao abrir a trava)

R_FURO = R_CIL + LUVA_F;
R_EXT  = R_FURO + LUVA_PAR;
R_TOPO = sqrt(pow(R + ANEL_C, 2) - pow(ANEL_H, 2));   // raio da abertura de cima
echo(ABERTURA_TOPO_D = 2 * R_TOPO, BOLA_D = BOLA_D, ANEL_EXT_D = 2 * R_EXT);

module anel() difference() {
  union() {
    // corpo com chanfro na borda de fora de cima
    translate([0, 0, -LUVA_H]) cylinder(r = R_EXT, h = LUVA_H + ANEL_H - CHANF + 0.05, $fn = 192);
    translate([0, 0, ANEL_H - CHANF]) cylinder(r1 = R_EXT, r2 = R_EXT - CHANF, h = CHANF, $fn = 192);
  }
  // luva (encaixa no cilindro do copo), menos 3 nervuras de aperto
  difference() {
    translate([0, 0, -LUVA_H - 1]) cylinder(r = R_FURO, h = LUVA_H + 1, $fn = 192);
    for (a = [0, 120, 240]) rotate([0, 0, a + 60]) translate([R_FURO - NERV_A, -0.75, -LUVA_H - 1.5]) cube([1, 1.5, LUVA_H + 1.3]);
  }
  // por dentro: esfera da bola + folga
  sphere(r = R + ANEL_C, $fn = 160);
  // chanfro na borda de dentro de cima (conforto no polegar)
  translate([0, 0, ANEL_H - CHANF_IN]) cylinder(r1 = R_TOPO, r2 = R_TOPO + CHANF_IN + 0.01, h = CHANF_IN + 0.01, $fn = 160);
  translate([0, 0, ANEL_H - 0.01]) cylinder(r = R_TOPO + CHANF_IN, h = 1, $fn = 160);
}

// PECA_ANEL = 1: para imprimir (de cabeca para baixo, z 0 na mesa) | 0: montado no copo com a bola
PECA_ANEL = 1;
if (PECA_ANEL == 1) translate([0, 0, ANEL_H]) rotate([180, 0, 0]) anel();
if (PECA_ANEL == 0) {
  copo();
  color("orange") translate([0, 0, ZC]) anel();
  %translate([0, 0, ZC]) sphere(d = BOLA_D);
}
