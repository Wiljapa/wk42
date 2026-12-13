// CASE wk42 DIREITA - versao para imprimir (a partir da maquete aprovada em 2026-11-25)
// Duas pecas, divididas na altura do TOPO DA PCB (z 5):
//   PECA 1 = TOPO  : moldura das teclas, plataforma + rampa do track, bloco do XIAO/bateria.
//                    Imprimir com a face de baixo (plana, z 5) na mesa -> sem suporte.
//   PECA 2 = FUNDO : chao + paredes ate a PCB, torres dos parafusos, bolso da plaquinha do sensor.
//                    Imprimir com o chao na mesa.
//   PECA 0 = montado (com copo, bola, PCB e keycaps fantasmas) | 3 = explodido
// Fixacao: 2 parafusos M2x6 cabeca panela, POR BAIXO, nos furos H1/H2 da PCB:
//   fundo (rebaixo da cabeca) -> torre -> PCB -> rosca no TOPO (furo piloto 1,7).
//   O copo vai preso na PCB pelos 3 parafusos M2x5 dele (montar antes).
// Reforcos (2026-11-30): 21 pinos de apoio embaixo da PCB, labio do fundo encaixado num canal do topo,
//   8 clipes de pressao no labio longe dos parafusos (ponta do mindinho, bordas de cima/baixo, lado do XIAO).
//   Montar: PCB no fundo -> encaixar o topo por cima ate os clipes estalarem -> 2 parafusos por baixo.
// Coordenadas = layout da placa (x-150, 100-y do KiCad), z = altura da mesa.
use <cup/copo-wk42.scad>
include <tools/wk42_R_dados.scad>
include <tools/wk42_R_reforcos.scad>   // APOIOS e CLIPES (gerado por ferramentas/reforcos.py)
$fn = 64;
PECA = 0;

// ---- alturas (da mesa) ----
Z_FUNDO   = 1.2;     // espessura do chao
ELEVA = 1.6;         // 12-08: fundo 1,6 mais alto (PCB + plaquinha do sensor com fios soldados = 5,7 medido -> 4,1 abaixo da PCB; vao 3,8 + rebaixo 0,6 = 4,4)
Z_PCB_BOT = 3.4 + ELEVA;     // espaco embaixo da PCB = 2,2 (soquete hotswap 1,85)
Z_PCB_TOP = 5.0 + ELEVA;
Z_CASE    = 8.0 + ELEVA;     // topo da moldura das teclas
Z_SULCO   = 7.0 + ELEVA;     // degrau leve para baixo em volta do track
Z_PLAT    = 9.0 + ELEVA;     // plataforma do track (2 mm da base do copo a mostra)
Z_KEYCAP  = 13.0 + ELEVA;

// ---- trackball ----
BOLA = [-42, -17];
ZC   = Z_PCB_TOP + 19.8;   // sensor medido 5,0 de altura (12-02)

// ---- regiao do track ----
AP_COPO  = 17.0;                       // apotema da base do copo v2
R_COPO   = (AP_COPO + 0.3) / cos(22.5);  // furo do octogono (0,3 de folga)
R_PLAT   = 21.5;
SULCO_L  = 3.0;
RAMPA_L  = 7.0;
RAMPA_FIM = 1.5;
REFORCO = [0, 15.5];  REFORCO_D = 5.6;  REFORCO_H = 3.0;   // ressalto do parafuso de 90 graus do copo

// ---- case ----
FOLGA_PCB = 0.5;  PAREDE = 2.2;
KEYCAP = [17.5, 16.5];  FOLGA_KEYCAP = 0.75;
// a keycap apertada desce ate ~2 mm acima da PCB; abaixo disso so o corpo do switch (Choc 15 x 15)
SWITCH = 13.8;  FOLGA_SWITCH = 0.2;   // 12-06: recorte Choc 13,8 + 0,2 = 14,2 (teste impresso; era 15,0+0,3)
  Z_KEYCAP_APERTADA = Z_PCB_TOP + 1.8;

// ---- XIAO, USB, chave ----
XIAO_MIN = [U1[0], U1[1]];  XIAO_TAM = [17.8, 22.4];
XIAO_ALT  = 4.4;
TAMPA_FOLGA = 0.5;  TAMPA_PAREDE = 2.0;  TAMPA_TETO = 1.5;  TAMPA_R = 2.0;
Z_TAMPA   = Z_PCB_TOP + XIAO_ALT + 0.4 + TAMPA_TETO;   // ~11,3
USB_L = 9.5;  USB_H = 3.8;  USB_Z = Z_PCB_TOP + 1.2 + 3.2/2;
CHAVE = [SW1[0], SW1[1]];  CHAVE_L = 8;  CHAVE_H = 3.0;

// ---- bateria 801230 (8 x 12 x 30, 260 mAh) no rasgo da PCB ----
BAT = [12, 30, 8];
BAT_MAX = [-11.0, 23.5];
BAT_MIN = BAT_MAX - [BAT[0], BAT[1]];
BAT_FOLGA = 0.3;  BAT_R = 1.5;
RASGO_BAT_YMIN = min([for (p = RASGO_BAT) p[1]]);   // -9,0
Z_BAT_TOPO = Z_FUNDO + ELEVA + BAT[2];           // 9,2
BLOCO_DIR = -10.0;
BLOCO_ARCO = 21.0;

// ---- conector da bateria (JST ZH 1,5 encaixado, parte grossa 6 x 6 x 5) ----
// fica EM CIMA da PCB, ao lado da ponta de cima da bateria, entre a chave e o XIAO;
// o bolso se junta ao da bateria e ao do XIAO (os fios passam direto)
CON_X = [-30.0, BAT_MIN[0] - BAT_FOLGA];       // parede de fora fica com ~3,2 (borda da case -33,2)
CON_Y = [CHAVE[1] + CHAVE_L/2 + 1.0, XIAO_MIN[1] - TAMPA_FOLGA];   // 1 mm de parede para o canal da chave
CON_TETO = Z_PCB_TOP + 5.4;                    // 5,4 de altura livre -> teto da tampa ~0,9

// ---- parafusos da case (H1, H2 da PCB) ----
FUROS = [[H1[0], H1[1]], [H2[0], H2[1]]];
TORRE_D = 6.0;                     // torre no fundo, embaixo da PCB
PASSA_D = 2.3;                     // furo de passagem M2
CAB_D = 4.2;  CAB_H = 1.4;         // rebaixo da cabeca panela M2 (cabeca ~3,8 x 1,3)
PILOTO_D = 1.7;  PILOTO_H = 2.5;   // rosca no topo: M2x6 com cabeca a z 1,5 -> ponta a z 7,5

// ---- cabo FFC do sensor: sai do copo para -X, desce pela borda do lobulo ----
FFC_L = 7.0;                        // largura do canal (cabo 6P 0,5 mm ~ 4 mm)
FFC_FUNDO = 0.8;                    // canal na face de baixo do topo (sobre a PCB)
// plaquinha adaptadora do sensor (26 x 17,6 x 1,4, 2026-12-02) presa com kapton embaixo da PCB, sob o lobulo da bola,
// por cima dos furos do J2 (sem pino, fios soldados). Posicao/angulo achados por busca (folga ~2,5 de soquetes/parafusos/borda).
// Bolso de 0,6 no chao = folga para fios e solda (espaco total 2,8 sob a placa).
BOLSO_R = 17;   // 12-08: rebaixo redondo sob a bola
ADAPT = [27, 18.6];  ADAPT_C = [BOLA[0] + 1.5, BOLA[1] + 1.5];  ADAPT_ANG = 25;  ADAPT_FUNDO = 0.6;

// ---- reforcos (2026-11-30) ----
// A) APOIOS: pinos d 3 do chao ate embaixo da PCB, um por tecla, fora dos soquetes/diodos (reforcos.py)
APOIO_D = 3.0;  APOIO_FOLGA = 0.05;
COM_APOIOS = 0;   // 12-06: 0 = sem pinos (fundo forrado com espuma); 1 = pinos de apoio
// C) LABIO: faixa interna da parede do fundo sobe acima do topo da PCB e entra num canal do topo
//    (medidas "n" = distancia para fora da borda da PCB)
LABIO = [0.48, 1.4];  LABIO_H = 1.5;    // labio z 5 -> 6,5 (0,48: 0,02 para dentro da bandeja, evita face colada)
CANAL = [0.35, 1.55];  CANAL_H = 1.7;   // canal no topo (0,15 de folga de cada lado, 0,2 em cima)
// D) CLIPES: trechos do labio viram linguetas flexiveis com dente; o topo tem rebaixo com borda de trava
CLIPE_L = 8.0;  CLIPE_FENDA = 0.4;  CLIPE_VAO = 0.3;  CLIPE_RAIZ = Z_FUNDO + 0.2;
CLIPE_DENTE = [[LABIO[1] - 0.1, 0.42], [1.85, 0.8], [1.85, 0.9], [LABIO[1] - 0.1, 1.48]];   // perfil (n, altura acima de z 5)
CLIPE_TRAVA_H = 0.45;  CLIPE_REBAIXO = 1.95;   // borda de 0,45 no topo; rebaixo ate n 1,95 (parede fica 0,75)
// trechos sem labio: abertura do USB, rasgo da chave, entalhe do FFC
module sem_labio() {
  translate([-26, 43]) square([12.5, 10]);
  translate([-40, 9]) square([16, 10]);
  translate([-66, -21.5]) square([11, 9]);
}
module labio2d() difference() { contorno(LABIO[1]); contorno(LABIO[0]); sem_labio(); }
module canal2d() difference() { contorno(CANAL[1]); contorno(CANAL[0]); sem_labio(); }
module no_clipe(c) translate([c[0], c[1], Z_PCB_TOP]) rotate([0, 0, c[2]]) children();   // x = ao longo da borda, y = para fora
module dentes() for (c = CLIPES) no_clipe(c)
  rotate([90, 0, 90]) linear_extrude(CLIPE_L - 1.0, center = true) polygon(CLIPE_DENTE);
module fendas_clipes() for (c = CLIPES) no_clipe(c) {
  for (s = [-1, 1]) translate([s * (CLIPE_L/2 + CLIPE_FENDA/2) - CLIPE_FENDA/2, LABIO[0] - 0.01, CLIPE_RAIZ - Z_PCB_TOP])
    cube([CLIPE_FENDA, LABIO[1] - LABIO[0] + CLIPE_VAO + 0.02, LABIO_H + 0.1 - (CLIPE_RAIZ - Z_PCB_TOP)]);
  translate([-(CLIPE_L/2 + CLIPE_FENDA), LABIO[1], CLIPE_RAIZ - Z_PCB_TOP]) cube([CLIPE_L + 2*CLIPE_FENDA, CLIPE_VAO, Z_PCB_TOP - CLIPE_RAIZ + 0.01]);
}
module rebaixos_clipes() for (c = CLIPES) no_clipe(c)
  translate([-(CLIPE_L/2 + 0.2), CANAL[1] - 0.05, CLIPE_TRAVA_H]) cube([CLIPE_L + 0.4, CLIPE_REBAIXO - CANAL[1] + 0.05, CANAL_H - CLIPE_TRAVA_H]);

module contorno(o = 0) offset(r = o) polygon(CONTORNO);
module octo(r) rotate([0,0,22.5]) circle(r = r, $fn = 8);
module em_bola() translate([BOLA[0], BOLA[1], 0]) children();
module folga_teclas() for (t = TECLAS) translate([t[0], t[1], 0]) rotate([0,0,t[2]]) {
  translate([-(KEYCAP[0]/2 + FOLGA_KEYCAP), -(KEYCAP[1]/2 + FOLGA_KEYCAP), Z_KEYCAP_APERTADA])
    cube([KEYCAP[0] + 2*FOLGA_KEYCAP, KEYCAP[1] + 2*FOLGA_KEYCAP, 30]);
  translate([-(SWITCH/2 + FOLGA_SWITCH), -(SWITCH/2 + FOLGA_SWITCH), Z_PCB_TOP - 0.5])
    cube([SWITCH + 2*FOLGA_SWITCH, SWITCH + 2*FOLGA_SWITCH, 30]);
}

module rampa() em_bola()
  rotate_extrude($fn = 128) polygon([[0, 0], [R_PLAT + RAMPA_L, 0], [R_PLAT + RAMPA_L, Z_SULCO], [R_PLAT, Z_PLAT], [0, Z_PLAT]]);
module rebaixo_rampa() em_bola() translate([0,0,Z_SULCO]) cylinder(r = R_PLAT + RAMPA_L + RAMPA_FIM, h = 20, $fn = 128);

module xiao2d(o, fora = 10) translate(XIAO_MIN - [o + fora, o]) offset(r = min(o, TAMPA_R)) offset(delta = -min(o, TAMPA_R))
  square(XIAO_TAM + [2*o + fora, 2*o + fora]);
module bat2d(o) translate(BAT_MIN - [o, o]) offset(r = BAT_R) offset(delta = -BAT_R) square([BAT[0] + 2*o, BAT[1] + 2*o]);
module bloco2d() difference() {
  union() {
    xiao2d(TAMPA_FOLGA + TAMPA_PAREDE);
    translate([-60, min(BAT_MIN[1], RASGO_BAT_YMIN) - BAT_FOLGA - TAMPA_PAREDE]) square([BLOCO_DIR + 60, 60]);   // 12-06: cobre o rasgo inteiro da PCB
  }
  translate(BOLA) circle(r = BLOCO_ARCO, $fn = 160);
}

// ---------- forma externa inteira (sem os vazios) ----------
module externo() intersection() {
  union() {
    difference() {
      union() {
        linear_extrude(Z_CASE) contorno(FOLGA_PCB + PAREDE);
        em_bola() cylinder(r = R_PLAT, h = Z_PLAT, $fn = 128);
      }
      rebaixo_rampa();
    }
    rampa();
    linear_extrude(Z_TAMPA) bloco2d();     // depois do rebaixo: o bloco nao e cortado pela rampa
  }
  linear_extrude(40) contorno(FOLGA_PCB + PAREDE);
}

// ---------- vazios que passam pelo topo ----------
module vazios_topo() {
  folga_teclas();
  em_bola() translate([0, 0, Z_PCB_TOP - 0.1]) linear_extrude(30) octo(R_COPO);
  translate([0,0,Z_PCB_TOP - 0.01]) linear_extrude(Z_TAMPA - TAMPA_TETO - Z_PCB_TOP) intersection() { xiao2d(TAMPA_FOLGA, 0); contorno(FOLGA_PCB); };
  translate([0, 0, Z_FUNDO - 0.01]) linear_extrude(Z_BAT_TOPO + 0.4 - Z_FUNDO) union() {
    bat2d(BAT_FOLGA);
    offset(delta = BAT_FOLGA) polygon(RASGO_BAT);   // 12-06: bolso casa com o rasgo da PCB (igual a esquerda)
  }
  translate([BOLA[0] + REFORCO[0], BOLA[1] + REFORCO[1], Z_PCB_TOP - 0.1]) cylinder(d = REFORCO_D + 0.6, h = REFORCO_H + 0.3 + 0.1, $fn = 48);
  translate([XIAO_MIN[0] + XIAO_TAM[0]/2, 60, USB_Z]) rotate([90,0,0]) linear_extrude(20)
    offset(r = 1.2) square([USB_L - 2.4, USB_H - 2.4], center = true);
  translate([CHAVE[0] - 15, CHAVE[1] - CHAVE_L/2, Z_PCB_TOP - 0.2]) cube([17, CHAVE_L, CHAVE_H]);
  translate([CON_X[0], CON_Y[0], Z_PCB_TOP - 0.01]) cube([CON_X[1] - CON_X[0] + 0.5, CON_Y[1] - CON_Y[0] + 0.4, CON_TETO - Z_PCB_TOP]);   // +0,4 entra no bolso do XIAO (evita face colada)
  // canal do FFC na face de baixo: do furo do copo ate a borda do lobulo (para -X), sem furar a parede de fora
  em_bola() translate([-(19 + FOLGA_PCB + 0.8), -FFC_L/2, Z_PCB_TOP - 0.1]) cube([19 + FOLGA_PCB + 0.8, FFC_L, FFC_FUNDO + 0.1]);
}

// ---------- PECA 1: TOPO ----------
module topo() difference() { union() { topo_corpo(); texto_tampa(); } furo_reset(); }
// 12-08: furo para apertar o RESET do XIAO com clipe (botao a direita do USB olhando de fora,
// centro 1,2 do conector USB-C (8,94 largura) e 3,1 da borda da placa do lado do USB)
RESET_D = 2.0;
RESET_C = [XIAO_MIN[0] + XIAO_TAM[0]/2 - 8.94/2 - 1.2, XIAO_MIN[1] + 21.0 - 3.1];
module furo_reset() translate([RESET_C[0], RESET_C[1], Z_TAMPA - TAMPA_TETO - 0.5]) cylinder(d = RESET_D, h = TAMPA_TETO + TEXTO_ALT + 2, $fn = 32);
module topo_corpo() difference() {
  intersection() {
    externo();
    translate([-200, -200, Z_PCB_TOP]) cube([400, 400, 50]);
  }
  vazios_topo();
  for (f = FUROS) translate([f[0], f[1], Z_PCB_TOP - 0.1]) cylinder(d = PILOTO_D, h = PILOTO_H + 0.1, $fn = 24);
  translate([0, 0, Z_PCB_TOP - 0.1]) linear_extrude(CANAL_H + 0.1) canal2d();   // C) canal do labio
  rebaixos_clipes();                                                             // D) trava dos clipes
}

// ---------- texto em alto-relevo na tampa do XIAO/bateria (12-07) ----------
TEXTO = ["W.K.", "42"];
TEXTO_TAM = 6.0;  TEXTO_ESP = 9.0;  TEXTO_ALT = 0.6;   // altura da letra, distancia entre linhas, relevo (3 camadas de 0,2)
TEXTO_FONTE = "Liberation Sans:style=Bold";
TEXTO_C = [XIAO_MIN[0] + XIAO_TAM[0]/2 - 1.0, (XIAO_MIN[1] + BAT_MIN[1]) / 2 + 6];   // centro: coluna do XIAO/bateria
module texto2d() translate(TEXTO_C) for (i = [0:len(TEXTO)-1])
  translate([0, TEXTO_ESP/2 - i*TEXTO_ESP]) text(TEXTO[i], size = TEXTO_TAM, font = TEXTO_FONTE, halign = "center", valign = "center");
// 12-07: W.K./42 trocado por desenho dos teclados (split em V) + hanko em cima. COM_TEXTO = 1 volta o texto.
COM_TEXTO = 0;
DESENHO = 3;   // 3 = WK no octogono + 42 + split em V (escolhido 12-07); 1 = split em V generico, 2 = silhueta da propria metade (contorno real + teclas + bola/dial)
LOGO_C = [TEXTO_C[0], XIAO_MIN[1] + 11.2];   // centro do hanko (em cima do XIAO)
module oct2(r) rotate([0, 0, 22.5]) circle(r = r, $fn = 8);
module kanji_vert(s, f = "Noto Sans CJK JP:style=Bold") { g = s * 1.5;
  translate([0,  g/2]) text("W", size = s, font = f, halign = "center", valign = "center");
  translate([0, -g/2]) text("K", size = s, font = f, halign = "center", valign = "center"); }
module hanko2d() translate(LOGO_C) {
  difference() { oct2(9.4 / cos(22.5)); oct2(8.4 / cos(22.5)); }   // octogono (igual a base do copo)
  kanji_vert(4.8);
}
module split2d() translate(TEXTO_C) for (sd = [-1, 1]) translate([sd * 5.1, 0]) rotate(-sd * 8) difference() {
  offset(r = 0.8) square([5.5, 13], center = true);
  for (i = [0:2], j = [0:3]) translate([-1.95 + i*1.95, -4.65 + j*3.1]) square([1.1, 2.2], center = true);
}
MEIA_K = 0.103;  MEIA_C = [(-60.995 + 102.279)/2, (-35.995 + 48.25)/2];   // escala ~1:10 do contorno da PCB
module meia2d() translate(TEXTO_C + [0, 1.0]) difference() {
  offset(r = 0.9) scale(MEIA_K) translate(-MEIA_C) polygon(CONTORNO);
  scale(MEIA_K) translate(-MEIA_C) {
    for (t = TECLAS) translate([t[0], t[1]]) rotate(t[2]) square(10, center = true);
    translate(BOLA) circle(d = 27, $fn = 48);   // bola
  }
}
// DESENHO 3: octogono com WK grande, "42" logo abaixo (fora), split em V embaixo
WKO_Y = [XIAO_MIN[1] + 13.2, XIAO_MIN[1] - 0.6, XIAO_MIN[1] - 13.3];   // centros: octogono, 42, split
module wk_oct2d() translate([TEXTO_C[0], 0]) {
  translate([0, WKO_Y[0]]) {
    difference() { oct2(9.4 / cos(22.5)); oct2(8.3 / cos(22.5)); }
    text("WK", size = 7.0, font = TEXTO_FONTE, halign = "center", valign = "center");
  }
  translate([0, WKO_Y[1]]) text("42", size = 5.5, font = TEXTO_FONTE, halign = "center", valign = "center");
}
module wk_oct_tudo2d() { wk_oct2d(); translate([0, WKO_Y[2] - TEXTO_C[1]]) split2d(); }
module texto_tampa() translate([0, 0, Z_TAMPA - 0.01]) linear_extrude(TEXTO_ALT + 0.01) {
  if (COM_TEXTO) texto2d(); else if (DESENHO == 1) split2d(); else if (DESENHO == 2) meia2d();
  if (DESENHO == 3) wk_oct_tudo2d(); else hanko2d();
}

// ---------- PECA 2: FUNDO ----------
module fundo() difference() {
  union() {
    difference() {
      intersection() {
        externo();
        translate([-200, -200, -1]) cube([400, 400, Z_PCB_TOP + 1]);
      }
      translate([0, 0, Z_FUNDO]) linear_extrude(10) contorno(FOLGA_PCB);           // bandeja da PCB
    }
    for (f = FUROS) translate([f[0], f[1], Z_FUNDO - 0.01]) cylinder(d = TORRE_D, h = Z_PCB_BOT - Z_FUNDO + 0.01, $fn = 48);
    if (COM_APOIOS) for (a = APOIOS) translate([a[0], a[1], Z_FUNDO - 0.01]) cylinder(d = APOIO_D, h = Z_PCB_BOT - APOIO_FOLGA - Z_FUNDO + 0.01, $fn = 32);   // A)
    translate([0, 0, Z_PCB_TOP - 0.01]) linear_extrude(LABIO_H + 0.01) labio2d();   // C)
    dentes();                                                                        // D)
  }
  fendas_clipes();                                                                   // D) solta as linguetas
  for (f = FUROS) translate([f[0], f[1], 0]) {
    translate([0,0,-1]) cylinder(d = PASSA_D, h = 10, $fn = 24);
    translate([0,0,-1]) cylinder(d = CAB_D, h = CAB_H + 1, $fn = 48);
  }
  // bolso da plaquinha adaptadora do sensor
  translate([ADAPT_C[0], ADAPT_C[1], Z_FUNDO - ADAPT_FUNDO]) rotate([0,0,ADAPT_ANG]) translate([-ADAPT[0]/2, -ADAPT[1]/2, 0]) cube([ADAPT[0], ADAPT[1], 5]);
  // 12-08: plaquinha ficou soldada com fios curtos (posicao/angulo livres) -> rebaixo redondo r 17 em volta da bola
  translate([0, 0, Z_FUNDO - ADAPT_FUNDO]) intersection() { em_bola() cylinder(r = BOLSO_R, h = 5, $fn = 96); linear_extrude(5) contorno(FOLGA_PCB - 2.0); }
  // FFC desce pela borda do lobulo: entalhe de 1 mm na parede, do chao ate a PCB
  em_bola() translate([-(19 + FOLGA_PCB + 1.0), -FFC_L/2, Z_FUNDO]) cube([1.2, FFC_L, 10]);
  // chave PCM12 (o rasgo passa um pouco abaixo do topo da PCB)
  translate([CHAVE[0] - 15, CHAVE[1] - CHAVE_L/2, Z_PCB_TOP - 0.2]) cube([17, CHAVE_L, CHAVE_H]);
}

// ---------- montagem ----------
COR_CASE = "#3a3d42";  COR_FUNDO = "#30333a";  COR_COPO = "#2c2f33";  COR_KEYCAP = "#26282b";
module fantasmas() {
  color(COR_COPO) translate([BOLA[0], BOLA[1], Z_PCB_TOP]) copo();
  color("#c0161c") translate([BOLA[0], BOLA[1], ZC]) sphere(d = 25, $fn = 64);
  color("#1d5a2a") translate([0, 0, Z_PCB_BOT]) linear_extrude(Z_PCB_TOP - Z_PCB_BOT) difference() { contorno(0); polygon(RASGO_BAT); }
  color("#3b6fd6") translate([BAT_MIN[0], BAT_MIN[1], Z_FUNDO]) cube([BAT[0], BAT[1], BAT[2]]);
  color(COR_KEYCAP) for (t = TECLAS) translate([t[0], t[1], Z_KEYCAP - 3]) rotate([0,0,t[2]]) translate([-KEYCAP[0]/2, -KEYCAP[1]/2, 0]) cube([KEYCAP[0], KEYCAP[1], 3]);
  color("#151515") for (t = TECLAS) translate([t[0], t[1], Z_PCB_TOP]) rotate([0,0,t[2]]) translate([-7, -7, 0]) cube([14, 14, Z_KEYCAP - 3 - Z_PCB_TOP]);
}
if (PECA == 9) linear_extrude(1) { if (COM_TEXTO) texto2d(); else if (DESENHO == 1) split2d(); else if (DESENHO == 2) meia2d(); if (DESENHO == 3) wk_oct_tudo2d(); else hanko2d(); }   // so o texto (conferencia)
if (PECA == 1) translate([0, 0, -Z_PCB_TOP]) topo();     // face de baixo na mesa (z 0)
if (PECA == 2) fundo();
if (PECA == 0) { color(COR_CASE) topo(); color(COR_FUNDO) fundo(); fantasmas(); }
if (PECA == 3) { color(COR_CASE) translate([0,0,25]) topo(); color(COR_FUNDO) fundo(); translate([0,0,12]) fantasmas(); }
