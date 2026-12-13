// Dongle pequeno wk42 - CABECA (tela 1,14") - v1 2026-12-12
// Cunha com o mesmo contorno da base. Tela DEITADA, montada de cabeca para baixo
// (pinos em L para baixo, cortados ~2,5; firmware gira a imagem 180 graus).
// A placa entra POR BAIXO deslizando em trilhos ate o teto; a PLACA DE BAIXO (tampa)
// fecha com 4 TRAVAS de encaixe (clicam em rebaixos das paredes laterais) e empurra a placa da tela para cima. Fios saem pelo furo central.
// Coordenadas: origem = centro do contorno, z = 0 na face de baixo da cabeca.
// Tela vista DE FRENTE = olhando para +y.
//
// part = "casco" | "tampa" | "montagem" | "corte"
part = "montagem";
$fn = 64;

// ---------- medidas da tela (medidas do usuario 12-12) ----------
PCB_W = 31.2;  PCB_H = 28.1;  PCB_E = 1.6;
VIDRO_W = 28.1;  VIDRO_H = 17.5;
VIDRO_E = 1.6;          // espessura do vidro: placa+vidro medido 3,2 (12-12) - placa 1,6
FAIXA_FLAT = PCB_W - VIDRO_W;   // 3,1: faixa sem vidro (fica a ESQUERDA com os pinos para baixo)
PINO = 2.5;             // pinos cortados: quanto passam da borda da placa
HEADER_W = 20.5;        // largura da barra de 8 pinos (centrada na placa)
FURO_D = 2.3;           // furos de canto da placa (nao usados para fixar)

// ---------- forma ----------
W = 36.6;  D = 28;  R = 2.5;     // contorno (igual a base)
INCL = 15;                       // tela inclinada para tras
FRENTE = 1.2;                    // parede da frente (na frente do vidro)
LADO = 1.3;                      // paredes laterais
FUNDO = 1.4;                     // parede de tras / teto
FOLGA = 0.25;
FLAT_FOLGA = 0.7;                // espaco para a dobra do flat na borda esquerda
PT = 2.0;                        // espessura da tampa de baixo
// altura da borda de baixo da placa (no eixo inclinado): pontas dos pinos >= PT + 2 (solda + fio)
PINO_Y = FRENTE + VIDRO_E + PCB_E + 1.2;   // linha dos pinos (profundidade local)
ZB = ((PT + 2.0) + sin(INCL) * PINO_Y) / cos(INCL) + PINO;
H = ZB + PCB_H + 0.3 + FUNDO;    // altura (no eixo inclinado) da moldura
FRD = FRENTE + VIDRO_E + PCB_E + 1.4 + FUNDO;   // profundidade da moldura

// posicao da placa (x local, 0 = borda esquerda da moldura)
BL = LADO + FLAT_FOLGA;                  // borda esquerda da placa
GL = BL + FAIXA_FLAT;                    // borda esquerda do vidro
GC = GL + VIDRO_W / 2;                   // centro do vidro
JAN = [VIDRO_W - 2.0, VIDRO_H - 2.0];    // janela (ajustar depois de ligar a tela)
JAN_CHANF = 0.8;

// ---------- travas da tampa ----------
TRAVA_Y = [-0.5, 7.5];     // posicoes (y) das travas, nos dois lados
TRAVA = [5, 1.2, 3.6]; // largura (y), espessura (x), altura acima da tampa
DENTE = 0.5;           // quanto o dente sai para fora
TUBO_FURO = 14.4;      // furo para o tubo do pivo da base
REB_D = 19.4;  REB_Z = 0.8;    // rebaixo em cima do furo: a ARRUELA C fica dentro (nao passa do topo da tampa)
COVA_R = 11;  COVA_D = 1.8;    // covas do clique (0 e 180 graus) na face de baixo
XI = W/2 - LADO;       // face interna das paredes laterais

// transforma coordenadas locais da moldura (x 0..W, y 0..FRD, z ao longo da tela) para globais
module F() translate([0, -D/2 + 0.3, 0]) rotate([-INCL, 0, 0]) translate([-W/2, 0, 0]) children();

module rr(w, d, r) { r2 = max(min(r, w/2 - 0.01, d/2 - 0.01), 0.1);
  translate([r2, r2]) offset(r = r2) square([w - 2*r2, d - 2*r2]); }
module contorno(h, i = 0) translate([-W/2 + i, -D/2 + i, 0]) linear_extrude(h) rr(W - 2*i, D - 2*i, R - i);

module externo() intersection() {
  hull() { contorno(0.5); F() linear_extrude(H) rr(W, FRD, R); }
  translate([-50, -50, 0]) cube([100, 100, 100]);   // nada abaixo de z = 0
}
module interno(e = 0) hull() {   // e > 0 encolhe (para a tampa)
  translate([0, 0, -1]) contorno(1.5, LADO + e);
  F() translate([LADO + e, FRENTE + e, -6]) linear_extrude(H - FUNDO + 6 - e) rr(W - 2*LADO - 2*e, FRD - FRENTE - FUNDO - 2*e, 0.8);
}

// ---------- casco ----------
module janela() F() {
  hull() {
    translate([GC - JAN[0]/2, FRENTE + 0.01, ZB + (PCB_H - JAN[1]) / 2]) cube([JAN[0], 0.01, JAN[1]]);
    translate([GC - JAN[0]/2 - JAN_CHANF, -0.01, ZB + (PCB_H - JAN[1]) / 2 - JAN_CHANF])
      cube([JAN[0] + 2*JAN_CHANF, 0.01, JAN[1] + 2*JAN_CHANF]);
  }
  translate([GC - JAN[0]/2, -1, ZB + (PCB_H - JAN[1]) / 2]) cube([JAN[0], FRENTE + 1.1, JAN[1]]);
}
YT = FRENTE + VIDRO_E + PCB_E + FOLGA;   // frente dos trilhos de tras
module trilhos() F() {
  // guia da direita (enche o vao entre a placa e a parede)
  translate([BL + PCB_W + FOLGA, FRENTE - 0.01, ZB - 3]) cube([W - LADO - (BL + PCB_W + FOLGA) + 0.3, YT - FRENTE + 1.2, PCB_H + 3.3 + 0.5]);
  // trilho de tras, direita (borda inteira)
  translate([BL + PCB_W - 1.5, YT, ZB + 1]) cube([W - LADO - (BL + PCB_W - 1.5) + 0.3, 1.2, PCB_H - 1 + 0.5]);
  // trilhos de tras, esquerda (so em cima e embaixo: no meio passa o flat)
  for (z = [[ZB + 1, 5], [ZB + PCB_H - 6, 6.5]])
    translate([LADO - 0.3, YT, z[0]]) cube([BL + 1.5 - LADO + 0.3, 1.2, z[1]]);
}
module rebaixos() for (sx = [-1, 1], y = TRAVA_Y)   // onde os dentes das travas clicam
  translate([sx * (XI + 0.3) - 0.5, y - TRAVA[0]/2 - 0.3, PT + TRAVA[2] - 1.6]) cube([1, TRAVA[0] + 0.6, 1.9]);
module casco() {
  difference() {
    externo();
    interno();
    janela();
    rebaixos();
  }
  intersection() { trilhos(); externo(); }
}

// ---------- tampa de baixo ----------
module travas() for (sx = [-1, 1], y = TRAVA_Y) mirror([sx < 0 ? 1 : 0, 0, 0])
  translate([XI - 0.15 - TRAVA[1], y - TRAVA[0]/2, PT - 0.01]) {
    cube([TRAVA[1], TRAVA[0], TRAVA[2]]);
    // dente com rampa de entrada (fica 1,2 abaixo do topo da trava)
    translate([TRAVA[1], 0, TRAVA[2] - 1.5]) rotate([90, 0, 0]) translate([0, 0, -TRAVA[0]])
      linear_extrude(TRAVA[0]) polygon([[0, 0], [DENTE, 0.2], [DENTE, 0.9], [0, 1.5]]);
  }
module pes() intersection() {   // empurram a borda de baixo da placa (fora da barra de pinos)
  F() for (x = [BL + 0.8, BL + PCB_W - 0.8 - 3.2])
    translate([x, FRENTE + VIDRO_E + 0.1, -10]) cube([3.2, PCB_E - 0.2, ZB + 10 - 0.1]);
  translate([-50, -50, PT - 0.01]) cube([100, 100, 20]);
}
module tampa() difference() {
  union() {
    intersection() { interno(0.2); translate([-50, -50, 0]) cube([100, 100, PT]); }
    pes();
    travas();
  }
  translate([0, 0, -1]) cylinder(d = TUBO_FURO, h = PT + 2);
  translate([0, 0, REB_Z]) cylinder(d = REB_D, h = PT);
  for (a = [0, 180]) rotate([0, 0, a]) translate([COVA_R, 0, -0.01]) sphere(d = COVA_D, $fn = 24);
}

// =================== BASE (v1 2026-12-12, medidas do adaptador e botao ESTIMADAS) ===================
// Bandeja (Pro Micro deitado, adaptador USB sai pela direita, botao de reset na esquerda)
// + placa de cima com o TUBO do pivo (encaixa por pressao: borda inferior passa por baixo de 2 frisos)
// + ARRUELA C que trava o tubo por cima da tampa da cabeca (fica no rebaixo).
FOLGA_PIVO = 0.4;               // vao entre base e cabeca
HB = 10;                        // altura da base
FB = 1.2;                       // piso
LB = 1.3;  LBE = 1.0;           // paredes (LBE = parede da esquerda, mais fina p/ caber o Pro Micro)
PB = 2.0;                       // espessura da placa de cima
ZT = -FOLGA_PIVO;  Z0 = ZT - HB;  ZF = Z0 + FB;   // topo, fundo, cima do piso
// Pro Micro nRF52840 - v2 (teste 1: placa 33, dentro impresso 34,1, dente batia no C3)
PM = [33, 18, 1.5];         // comprimento TOTAL (com o conector), largura, espessura da placa (medida 1,5)
PM_USB_TOPO = 3.2;          // topo do conector USB-C medido do fundo (usuario)
USB_W = 8.94;               // largura do conector USB-C (padrao)
PLUGUE = [8.25, 2.4];       // plugue USB-C (padrao) -> furo na parede
IX0 = -W/2 + LBE;  IX1 = W/2 - LB;  IY = D/2 - LB;   // face interna das paredes
// engates na PONTA DO FUNDO (lado sem USB), no vao entre o pino do canto (2,4 da borda) e o C3 (vao 1,5)
ENG_Y0 = 2.5;  ENG_L = 1.3;     // comeca 2,5 da borda comprida, largura 1,3 (sobra 0,1 de cada lado)
DEDO_E = 0.8;  DEDO_FOLGA = 0.15;  DENTE_PM = 0.5;  ENTALHE = 0.5;   // entalhe na parede atras do dedo (espaco para dobrar)
PMX1 = IX1 - 0.1;  PMX0 = PMX1 - PM[0];                      // conector encosta na parede da direita
PMY1 = IY - 0.2;  PMY0 = PMY1 - PM[1];  PMYC = (PMY0 + PMY1) / 2;
USB_ZC = ZF + PM_USB_TOPO - 3.2 / 2;
// BOTAO 3x6x3 EM PE no canto esquerdo da frente: 6 na vertical, pino aponta para fora (-x)
BT = [3.0, 3.0, 6.0];        // profundidade total com o pino (x) x largura (y) x altura (z)
BT_PINO = [1.0, 1.6, 3.2];   // pino de apertar (ESTIMADO) - fica na janela da parede
BTY = -IY + 0.3 + BT[1] / 2;  BTZ = ZF + 0.4 + BT[2] / 2;
// tubo do pivo e arruela C
TUBO_D = 14;  TUBO_FURO_FIO = 9.2;
CANAL_D = 11.6;  ARR_E = 1.6;  ARR_JOGO = 0.15;   // v2: canal mais fundo (1,2) e anel mais grosso
CANAL_Z0 = REB_Z - 0.2;  CANAL_Z1 = REB_Z + ARR_E + ARR_JOGO;  TUBO_TOPO = CANAL_Z1 + 0.8;
CALO_H = 0.8;  // calos do clique (entram nas covas da tampa)

module interno_base(i = 0, h = 1) translate([0, 0, 0]) linear_extrude(h)
  translate([IX0 + i, -IY + i]) rr(IX1 - IX0 - 2*i, 2*IY - 2*i, 0.4);
module friso(sy) translate([-7, sy * (IY + 0.05), ZT - 0.95]) rotate([0, 90, 0])
  linear_extrude(14) polygon([[0, 0], [-0.85, 0], [0, -sy * 0.6]]);   // rampa por cima, chato por baixo
function eng_y(sy) = sy > 0 ? PMY1 - ENG_Y0 - ENG_L : PMY0 + ENG_Y0;
module engate(sy) {   // dedo que sai do fundo na ponta da placa, dente por cima da borda
  x1 = PMX0 - DEDO_FOLGA;
  translate([0, eng_y(sy), 0]) {
    translate([x1 - DEDO_E, 0, Z0 + 0.6 - 0.01]) cube([DEDO_E, ENG_L, ZF + PM[2] + 1.1 - Z0 - 0.6]);
    // dente: chato por baixo (segura), rampa por cima (placa entra apertando)
    translate([x1, 0, ZF + PM[2] + 0.05]) rotate([90, 0, 0]) translate([0, 0, -ENG_L]) linear_extrude(ENG_L)
      polygon([[0, 0], [DENTE_PM + DEDO_FOLGA, 0], [0, 1.0]]);
  }
}
module bolso_engate(sy) {   // espaco em volta do dedo para ele dobrar (fundo fica com 0,6; entalhe 0,5 na parede)
  translate([IX0 - ENTALHE, eng_y(sy) - 0.4, Z0 + 0.6])
    cube([PMX0 - IX0 + ENTALHE, ENG_L + 0.8, ZF + PM[2] + 1.4 - Z0 - 0.6]);
}
module bandeja() difference() {
  union() {
    difference() {
      translate([0, 0, Z0]) contorno(HB);
      translate([0, 0, ZF]) interno_base(0, HB);
      for (sy = [-1, 1]) bolso_engate(sy);
    }
    for (sy = [-1, 1]) { friso(sy); engate(sy); }
    // apoios da placa de cima (rampa 45 graus, imprime sem suporte)
    for (a = [[-12, 1], [12, 1], [-12, -1], [12, -1]])
      translate([a[0] - 3, a[1] * (IY + 0.05), ZT - PB - 0.8]) rotate([0, 90, 0]) linear_extrude(6)
        polygon([[0, 0], [-0.8, 0], [-0.8, -a[1] * 0.85]]);
    for (y = [2, 8]) translate([IX0 - 0.05, y - 3, ZT - PB - 0.8]) rotate([90, 0, 0]) translate([0, 0, -6])
      linear_extrude(6) polygon([[0, 0], [0.85, 0.8], [0, 0.8]]);
    for (y = [-10]) translate([IX1 + 0.05, y, ZT - PB - 0.8]) rotate([90, 0, 0]) translate([0, 0, -6])
      linear_extrude(6) polygon([[0, 0], [-0.85, 0.8], [0, 0.8]]);
    // batente na ponta esquerda, entre os engates (so na altura da placa: encosta na borda, nao no C3)
    translate([IX0 - 0.05, PMY0 + ENG_Y0 + ENG_L + 0.8, ZF - 0.01]) cube([PMX0 - 0.15 - IX0 + 0.05, PM[1] - 2 * (ENG_Y0 + ENG_L + 0.8), PM[2]]);
    // aba que segura o conector USB por cima
    translate([IX1 - 2.2, PMYC - (USB_W + 1.5) / 2, ZF + PM_USB_TOPO + 0.1]) cube([2.2 + 0.05, USB_W + 1.5, 1.0]);
    // encosto atras do botao (preso na parede da frente, longe dos terminais)
    translate([IX0 + BT[0] - BT_PINO[0] + 0.1, -IY - 0.05, ZF - 0.01]) cube([1, 1.15, BT[2] + 0.4]);
  }
  // furo do plugue USB-C (so o plugue passa; o conector fica dentro)
  translate([IX1 - 0.5, PMYC, USB_ZC]) rotate([0, 90, 0]) linear_extrude(LB + 1)
    offset(r = 0.2) square([PLUGUE[1], PLUGUE[0] - PLUGUE[1]], center = true);
  translate([IX1 - 0.5, PMYC, USB_ZC]) for (dy = [-1, 1]) translate([0, dy * (PLUGUE[0] - PLUGUE[1]) / 2, 0])
    rotate([0, 90, 0]) cylinder(d = PLUGUE[1] + 0.4, h = LB + 1, $fn = 24);
  // ventilacao: rasgos no fundo embaixo do Pro Micro
  for (x = [-10.5 : 3.5 : 10.5]) translate([x - 0.7, PMYC - 6, Z0 - 1]) cube([1.4, 12, FB + 2]);
  // janela do pino do botao
  translate([-W/2 - 1, BTY - (BT_PINO[1] + 0.4) / 2, BTZ - (BT_PINO[2] + 0.4) / 2]) cube([LBE + 1.2, BT_PINO[1] + 0.4, BT_PINO[2] + 0.4]);
}
module placa_base() difference() {
  union() {
    // metade de baixo larga (passa por baixo dos frisos), metade de cima recuada
    translate([0, 0, ZT - PB]) interno_base(0.15, PB / 2);
    translate([0, 0, ZT - PB / 2 - 0.01]) intersection() {
      interno_base(0.15, PB / 2 + 0.01);
      translate([-50, -IY + 0.75, 0]) cube([100, 2*IY - 1.5, 5]);
    }
    // tubo
    translate([0, 0, ZT - 0.01]) difference() {
      union() {
        cylinder(d = TUBO_D, h = TUBO_TOPO - ZT - 0.6);
        translate([0, 0, TUBO_TOPO - ZT - 0.61]) cylinder(d1 = TUBO_D, d2 = TUBO_D - 1.2, h = 0.61);
      }
      translate([0, 0, CANAL_Z0 - ZT]) difference() {
        cylinder(d = TUBO_D + 1, h = CANAL_Z1 - CANAL_Z0);
        translate([0, 0, -1]) cylinder(d = CANAL_D, h = 5);
      }
    }
    // calos do clique
    for (a = [0, 180]) rotate([0, 0, a]) translate([COVA_R, 0, ZT - 0.2]) sphere(d = 2.0, $fn = 24);
  }
  translate([0, 0, ZT - PB - 1]) cylinder(d = TUBO_FURO_FIO, h = 20);
  translate([0, 0, ZT - PB - 5]) cube([100, 100, 10], center = true);   // corta o que passou por baixo
}
module arruela() difference() {   // arruela C (imprime deitada)
  cylinder(d = 17.4, h = ARR_E);
  translate([0, 0, -1]) cylinder(d = CANAL_D + 0.3, h = 3);
  translate([0, -7 / 2, -1]) cube([20, 7, 3]);   // abertura (bem menor que o canal: trava firme)
}
module pro_micro() {
  color([0.1, 0.1, 0.12]) translate([PMX0, PMY0, ZF + 0.02]) cube([PM[0] - 0.8, PM[1], PM[2]]);
  color("silver") translate([PMX1 - 7.3, PMYC - USB_W / 2, ZF + PM_USB_TOPO - 3.2]) cube([7.3, USB_W, 3.18]);
  color([0.9, 0.9, 0.9]) translate([IX0 + 0.05, BTY - BT[1] / 2, BTZ - BT[2] / 2]) cube([BT[0] - BT_PINO[0], BT[1], BT[2]]);
  color("red") translate([IX0 + 0.05 - BT_PINO[0], BTY - BT_PINO[1] / 2, BTZ - BT_PINO[2] / 2]) cube(BT_PINO);
}
// ---------- tela (so para ver) ----------
module tela() F() {
  color([0.1, 0.35, 0.6]) translate([BL, FRENTE + VIDRO_E, ZB]) cube([PCB_W, PCB_E, PCB_H]);
  color([0.05, 0.05, 0.07]) translate([GL, FRENTE, ZB + (PCB_H - VIDRO_H) / 2]) cube([VIDRO_W, VIDRO_E, VIDRO_H]);
  color([0.25, 0.85, 0.65]) translate([GL + 1.6, FRENTE - 0.02, ZB + (PCB_H - VIDRO_H) / 2 + 1.3]) cube([VIDRO_W - 3.2, 0.02, VIDRO_H - 2.6]);
  color("black") translate([BL + (PCB_W - HEADER_W) / 2, FRENTE + VIDRO_E + PCB_E, ZB - 0.2]) cube([HEADER_W, 2.5, 2.6]);
  color("gold") for (i = [0:7]) translate([BL + PCB_W / 2 - 3.5 * 2.54 + i * 2.54 - 0.3, PINO_Y - 0.3, ZB - PINO]) cube([0.6, 0.6, PINO + 0.5]);
}

if (part == "tela") tela();
if (part == "casco") casco();
if (part == "tampa") tampa();
if (part == "montagem") { color([0.2, 0.45, 0.85]) casco(); color([0.95, 0.6, 0.1]) tampa(); tela(); }
if (part == "base") bandeja();
if (part == "placa_base") placa_base();
if (part == "arruela") translate([0, 0, REB_Z]) arruela();
if (part == "pro_micro") pro_micro();
if (part == "tudo") { color([0.2, 0.45, 0.85]) casco(); color([0.95, 0.6, 0.1]) tampa(); tela();
  color([0.2, 0.45, 0.85]) bandeja(); color([0.95, 0.6, 0.1]) placa_base(); color("red") translate([0, 0, REB_Z]) arruela(); pro_micro(); }
if (part == "corte_tudo") difference() {
  union() { color([0.2, 0.45, 0.85]) casco(); color([0.95, 0.6, 0.1]) tampa(); tela();
    color([0.2, 0.45, 0.85]) bandeja(); color([0.95, 0.6, 0.1]) placa_base(); color("red") translate([0, 0, REB_Z]) arruela(); pro_micro(); }
  translate([0, -50, -50]) cube([100, 100, 100]);   // corta x > 0 (ver de +x)
}
if (part == "corte") difference() {
  union() { color([0.2, 0.45, 0.85]) casco(); color([0.95, 0.6, 0.1]) tampa(); tela(); }
  translate([-W/2 + 6, -50, -1]) cube([100, 100, 100]);
}
echo(ZB = ZB, H = H, FRD = FRD, BL = BL, GC_vs_centro = GC - W/2);
