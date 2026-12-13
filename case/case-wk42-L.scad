// CASE wk42 ESQUERDA - versao para imprimir (2026-12-02), espelho do esquema da direita (case-wk42.scad)
// Estilo do dial escolhido: BASE OCTOGONAL (igual a base do copo da direita).
// Duas pecas, divididas na altura do TOPO DA PCB (z 5):
//   PECA 1 = TOPO  : moldura das teclas, octogono do dial, bloco do XIAO/bateria. Imprimir com a face de baixo na mesa.
//   PECA 2 = FUNDO : chao + paredes, torres, apoios, labio com clipes, bolso da plaquinha do dial. Chao na mesa.
//   PECA 0 = montado (com dial, PCB, bateria e keycaps fantasmas) | 3 = explodido
// DIAL (sekigon hires-dial, 16,5 quadrado) com o PINO DE BAIXO CORTADO: apoia direto na PCB, no lugar do roller SW2.
//   Sem travas/plate: o octogono do topo desce por cima, num bolso quadrado, e uma BORDA por cima das quinas da
//   caixa (fora do knob) segura o modulo contra a PCB. Conector FPC na face +X local (virada para o rasgo da PCB):
//   o flat sai, dobra rente a face e desce pelo rasgo ate a plaquinha (13,8 x 6 x 2) presa com kapton embaixo da PCB.
// Fixacao igual a direita: 2x M2x6 por baixo em H1/H2, labio + 8 clipes, 21 apoios (ferramentas/reforcos_L.py).
// Coordenadas = layout da placa (x-150, 100-y do KiCad), z = altura da mesa.
include <tools/wk42_L_dados.scad>
include <tools/wk42_L_reforcos.scad>   // APOIOS e CLIPES
$fn = 64;
PECA = 0;

CONTORNO = CONTORNO_L;  RASGO_BAT = RASGO_BAT_L;  RASGO_DIAL = RASGO_DIAL_L;  TECLAS = TECLAS_L;
U1 = U1_L;  SW1 = SW1_L;  H1 = H1_L;  H2 = H2_L;

// ---- alturas (da mesa) ----
Z_FUNDO   = 1.2;
ELEVA = 1.6;   // 12-08: mesma altura da direita (la o sensor pede 1,6 a mais embaixo da PCB)
Z_PCB_BOT = 3.4 + ELEVA;
Z_PCB_TOP = 5.0 + ELEVA;
Z_CASE    = 8.0 + ELEVA;
Z_KEYCAP  = 13.0 + ELEVA;

// ---- dial ----
DIAL = [SW2_L[0], SW2_L[1]];  DIAL_ROT = SW2_L[2];   // +X local = face do conector
MOD = 16.5;  MOD_FOLGA = 0.25;
X_H = 2.0;                        // degrau em X (medido)
CAIXA_H = 6.1;                    // caixa quadrada: MEDIDO 12-06 do fundo do X ao topo da caixa = 8,1 -> 8,1 - 2,0
Z_CAIXA_TOPO = Z_PCB_TOP + X_H + CAIXA_H;     // 13,1
KNOB_D = 16.3;  KNOB_FOLGA_R = 0.5;
Z_KNOB_TOPO = Z_PCB_TOP + 14.3;               // 19,3 (sem o pino)
BORDA_H = 1.0;                                // borda sobre as quinas da caixa
Z_OCT = Z_CAIXA_TOPO + BORDA_H;               // 14,1 -> knob sobra 5,2 mm
AP_OCT = 13.4;                                // apotema; quina do quadrado em 11,67 -> parede ~1,4 na diagonal
FLAT_CANAL = [2.2, 11.0];                     // (v1, nao usado) canal reto no meio da face +X
// v2 12-06: a janela do conector pega 2 faces + a quina (6,5 de cada lado, medido; altura 3 medida).
// Canal em L na quina +X/-Y local (o rasgo da PCB fica em x 7,4..9,8 / y -7,3..6,3: o flat desce por ele).
FLAT_L = 6.5 + 0.5;          // comprimento em cada face a partir da quina (+0,5 de folga)
FLAT_FUNDO_X = 2.2;          // fundo na face +X (o flat dobra e desce para o rasgo)
FLAT_FUNDO_Y = 1.5;          // fundo na face -Y (so libera a janela)
FLAT_PAREDE_MIN = 0.8;       // parede minima que sobra no octogono na quina
BLOCO_ARCO = AP_OCT / cos(22.5) + 1.5;        // bloco do XIAO/bateria se afasta do octogono

// ---- case ----
FOLGA_PCB = 0.5;  PAREDE = 2.2;
KEYCAP = [17.5, 16.5];  FOLGA_KEYCAP = 0.75;
SWITCH = 13.8;  FOLGA_SWITCH = 0.2;   // 12-06: recorte Choc 13,8 + 0,2 = 14,2 (teste impresso; era 15,0+0,3)
  Z_KEYCAP_APERTADA = Z_PCB_TOP + 1.8;

// ---- XIAO, USB, chave ----
XIAO_MIN = [U1[0], U1[1]];  XIAO_TAM = [17.8, 22.4];
XIAO_ALT  = 4.4;
TAMPA_FOLGA = 0.5;  TAMPA_PAREDE = 2.0;  TAMPA_TETO = 1.5;  TAMPA_R = 2.0;
Z_TAMPA   = Z_PCB_TOP + XIAO_ALT + 0.4 + TAMPA_TETO;   // ~11,3
USB_L = 9.5;  USB_H = 3.8;  USB_Z = Z_PCB_TOP + 1.2 + 3.2/2;
CHAVE = [SW1[0], SW1[1]];  CHAVE_L = 8;  CHAVE_H = 3.0;

// ---- bateria 801230 (8 x 12 x 30) no rasgo da PCB, encostada no lado de dentro (x 11) ----
BAT = [12, 30, 8];
BAT_MIN = [11.0, -6.5];
BAT_MAX = BAT_MIN + [BAT[0], BAT[1]];
BAT_FOLGA = 0.3;  BAT_R = 1.5;
RASGO_BAT_YMIN = min([for (p = RASGO_BAT) p[1]]);   // -9,0
Z_BAT_TOPO = Z_FUNDO + ELEVA + BAT[2];
BLOCO_ESQ = 10.0;

// ---- conector da bateria (JST ZH, parte grossa 6 x 6 x 5) entre a chave e o XIAO ----
CON_X = [BAT_MAX[0] + BAT_FOLGA, 30.0];
CON_Y = [CHAVE[1] + CHAVE_L/2 + 1.0, XIAO_MIN[1] - TAMPA_FOLGA];
CON_TETO = Z_PCB_TOP + 5.4;

// ---- parafusos ----
FUROS = [[H1[0], H1[1]], [H2[0], H2[1]]];
TORRE_D = 6.0;  PASSA_D = 2.3;  CAB_D = 4.2;  CAB_H = 1.4;  PILOTO_D = 1.7;  PILOTO_H = 2.5;

// ---- plaquinha do dial (13,8 x 6 x 2) embaixo da PCB, centrada no dial (busca 12-02: 85 graus) ----
ADAPT = [14.8, 7.0];  ADAPT_ANG = 85;  ADAPT_FUNDO = 0.6;

// ---- reforcos (iguais a direita) ----
APOIO_D = 3.0;  APOIO_FOLGA = 0.05;
COM_APOIOS = 0;   // 12-06: 0 = sem pinos (fundo forrado com espuma); 1 = pinos de apoio
LABIO = [0.48, 1.4];  LABIO_H = 1.5;
CANAL = [0.35, 1.55];  CANAL_H = 1.7;
CLIPE_L = 8.0;  CLIPE_FENDA = 0.4;  CLIPE_VAO = 0.3;  CLIPE_RAIZ = Z_FUNDO + 0.2;
CLIPE_DENTE = [[LABIO[1] - 0.1, 0.42], [1.85, 0.8], [1.85, 0.9], [LABIO[1] - 0.1, 1.48]];
CLIPE_TRAVA_H = 0.45;  CLIPE_REBAIXO = 1.95;
module sem_labio() {   // abertura do USB e rasgo da chave (espelho da direita)
  translate([XIAO_MIN[0] + XIAO_TAM[0]/2 - 6.25, 43]) square([12.5, 10]);
  translate([24, 9]) square([16, 10]);
}
module labio2d() difference() { contorno(LABIO[1]); contorno(LABIO[0]); sem_labio(); }
module canal2d() difference() { contorno(CANAL[1]); contorno(CANAL[0]); sem_labio(); }
module no_clipe(c) translate([c[0], c[1], Z_PCB_TOP]) rotate([0, 0, c[2]]) children();
module dentes() for (c = CLIPES) no_clipe(c)
  rotate([90, 0, 90]) linear_extrude(CLIPE_L - 1.0, center = true) polygon(CLIPE_DENTE);
module fendas_clipes() for (c = CLIPES) no_clipe(c) {
  for (s = [-1, 1]) translate([s * (CLIPE_L/2 + CLIPE_FENDA/2) - CLIPE_FENDA/2, LABIO[0] - 0.01, CLIPE_RAIZ - Z_PCB_TOP])
    cube([CLIPE_FENDA, LABIO[1] - LABIO[0] + CLIPE_VAO + 0.02, LABIO_H + 0.1 - (CLIPE_RAIZ - Z_PCB_TOP)]);
  translate([-(CLIPE_L/2 + CLIPE_FENDA), LABIO[1] - 0.02, CLIPE_RAIZ - Z_PCB_TOP]) cube([CLIPE_L + 2*CLIPE_FENDA, CLIPE_VAO + 0.02, Z_PCB_TOP - CLIPE_RAIZ + 0.01]);   // -0,02: evita face colada na borda reta x 30,5
}
module rebaixos_clipes() for (c = CLIPES) no_clipe(c)
  translate([-(CLIPE_L/2 + 0.2), CANAL[1] - 0.05, CLIPE_TRAVA_H]) cube([CLIPE_L + 0.4, CLIPE_REBAIXO - CANAL[1] + 0.05, CANAL_H - CLIPE_TRAVA_H]);

module contorno(o = 0) offset(r = o) polygon(CONTORNO);
module octo(r) rotate([0,0,22.5]) circle(r = r, $fn = 8);
module no_dial() translate([DIAL[0], DIAL[1], 0]) rotate([0, 0, DIAL_ROT]) children();
module folga_teclas() for (t = TECLAS) translate([t[0], t[1], 0]) rotate([0,0,t[2]]) {
  translate([-(KEYCAP[0]/2 + FOLGA_KEYCAP), -(KEYCAP[1]/2 + FOLGA_KEYCAP), Z_KEYCAP_APERTADA])
    cube([KEYCAP[0] + 2*FOLGA_KEYCAP, KEYCAP[1] + 2*FOLGA_KEYCAP, 30]);
  translate([-(SWITCH/2 + FOLGA_SWITCH), -(SWITCH/2 + FOLGA_SWITCH), Z_PCB_TOP - 0.5])
    cube([SWITCH + 2*FOLGA_SWITCH, SWITCH + 2*FOLGA_SWITCH, 30]);
}
// XIAO: a sobra "fora" vai para +X (borda de fora da metade esquerda) e +Y (USB)
module xiao2d(o, fora = 10) translate(XIAO_MIN - [o, o]) offset(r = min(o, TAMPA_R)) offset(delta = -min(o, TAMPA_R))
  square(XIAO_TAM + [2*o + fora, 2*o + fora]);
module bat2d(o) translate(BAT_MIN - [o, o]) offset(r = BAT_R) offset(delta = -BAT_R) square([BAT[0] + 2*o, BAT[1] + 2*o]);
module bloco2d() difference() {
  union() {
    xiao2d(TAMPA_FOLGA + TAMPA_PAREDE);
    translate([BLOCO_ESQ, min(BAT_MIN[1], RASGO_BAT_YMIN) - BAT_FOLGA - TAMPA_PAREDE]) square([60, 60]);   // v4: cobre o rasgo inteiro da PCB
  }
  translate(DIAL) circle(r = BLOCO_ARCO, $fn = 160);
}

// ---------- forma externa ----------
module externo() intersection() {
  union() {
    linear_extrude(Z_CASE) contorno(FOLGA_PCB + PAREDE);
    linear_extrude(Z_TAMPA) offset(r = 1.5) offset(delta = -1.5) intersection() { bloco2d(); contorno(FOLGA_PCB + PAREDE); }   // tira lascas finas
    no_dial() linear_extrude(Z_OCT) octo(AP_OCT / cos(22.5));
  }
  linear_extrude(40) contorno(FOLGA_PCB + PAREDE);
}

// ---------- vazios do dial ----------
module vazios_dial() no_dial() {
  // bolso da caixa (de baixo ate o topo da caixa)
  translate([-MOD/2 - MOD_FOLGA, -MOD/2 - MOD_FOLGA, Z_PCB_TOP - 0.1]) cube([MOD + 2*MOD_FOLGA, MOD + 2*MOD_FOLGA, Z_CAIXA_TOPO - Z_PCB_TOP + 0.1]);
  // abertura do knob atraves da borda
  translate([0, 0, Z_CAIXA_TOPO - 0.1]) cylinder(d = KNOB_D + 2*KNOB_FOLGA_R, h = 20, $fn = 128);
  // canal do flat na face +X (fica escondido embaixo da borda)
  M = MOD/2 + MOD_FOLGA;
  translate([0, 0, Z_PCB_TOP - 0.1]) linear_extrude(Z_CAIXA_TOPO - Z_PCB_TOP + 0.1) intersection() {
    union() {
      translate([M - 0.5, -M]) square([FLAT_FUNDO_X + 0.5, FLAT_L]);              // face +X, a partir da quina
      translate([M - FLAT_L, -M - FLAT_FUNDO_Y]) square([FLAT_L, FLAT_FUNDO_Y + 0.5]); // face -Y
      translate([M - 0.5, -M - FLAT_FUNDO_Y]) square([FLAT_FUNDO_X + 0.5, FLAT_FUNDO_Y + 0.5]); // quina
    }
    octo((AP_OCT - FLAT_PAREDE_MIN) / cos(22.5));
  }
}

// ---------- vazios que passam pelo topo ----------
module vazios_topo() {
  folga_teclas();
  vazios_dial();
  translate([0,0,Z_PCB_TOP - 0.01]) linear_extrude(Z_TAMPA - TAMPA_TETO - Z_PCB_TOP) intersection() { xiao2d(TAMPA_FOLGA, 0); contorno(FOLGA_PCB); };
  translate([0, 0, Z_FUNDO - 0.01]) linear_extrude(Z_BAT_TOPO + 0.4 - Z_FUNDO) union() {
    bat2d(BAT_FOLGA);
    offset(delta = BAT_FOLGA) polygon(RASGO_BAT);   // v4 12-06: bolso casa com o rasgo da PCB (antes so o retangulo da bateria)
  }
  translate([XIAO_MIN[0] + XIAO_TAM[0]/2, 60, USB_Z]) rotate([90,0,0]) linear_extrude(20)
    offset(r = 1.2) square([USB_L - 2.4, USB_H - 2.4], center = true);
  translate([CHAVE[0] - 2, CHAVE[1] - CHAVE_L/2, Z_PCB_TOP - 0.2]) cube([17, CHAVE_L, CHAVE_H]);
  translate([CON_X[0] - 0.5, CON_Y[0], Z_PCB_TOP - 0.01]) cube([CON_X[1] - CON_X[0] + 0.5, CON_Y[1] - CON_Y[0] + 0.4, CON_TETO - Z_PCB_TOP]);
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
  translate([0, 0, Z_PCB_TOP - 0.1]) linear_extrude(CANAL_H + 0.1) canal2d();
  rebaixos_clipes();
}

// ---------- texto em alto-relevo na tampa do XIAO/bateria (12-07) ----------
TEXTO = ["W.K.", "42"];
TEXTO_TAM = 6.0;  TEXTO_ESP = 9.0;  TEXTO_ALT = 0.6;   // altura da letra, distancia entre linhas, relevo (3 camadas de 0,2)
TEXTO_FONTE = "Liberation Sans:style=Bold";
TEXTO_C = [XIAO_MIN[0] + XIAO_TAM[0]/2 - 0.2,   /* 12-08: era +2,0; -0,2 libera o furo do reset e fica dentro da tampa */ (XIAO_MIN[1] + BAT_MIN[1]) / 2 + 6];   // centro: coluna do XIAO/bateria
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
  difference() { circle(d = 18.5, $fn = 96); circle(d = 16.5, $fn = 96); }   // hanko redondo (lado do dial)
  kanji_vert(4.8, "Noto Serif CJK JP:style=Bold");
}
module split2d() translate(TEXTO_C) for (sd = [-1, 1]) translate([sd * 5.1, 0]) rotate(-sd * 8) difference() {
  offset(r = 0.8) square([5.5, 13], center = true);
  for (i = [0:2], j = [0:3]) translate([-1.95 + i*1.95, -4.65 + j*3.1]) square([1.1, 2.2], center = true);
}
MEIA_K = 0.103;  MEIA_C = [(-102.279 + 54.385)/2, (-35.462 + 48.25)/2];   // escala ~1:10 do contorno da PCB
module meia2d() translate(TEXTO_C + [0, 1.0]) difference() {
  offset(r = 0.9) scale(MEIA_K) translate(-MEIA_C) polygon(CONTORNO);
  scale(MEIA_K) translate(-MEIA_C) {
    for (t = TECLAS) translate([t[0], t[1]]) rotate(t[2]) square(10, center = true);
    translate(DIAL) circle(d = 16, $fn = 48);   // dial
  }
}
// DESENHO 3: octogono com WK grande, "42" logo abaixo (fora), split em V embaixo
WKO_Y = [XIAO_MIN[1] + 13.6, XIAO_MIN[1] - 0.2, XIAO_MIN[1] - 12.9];   /* 12-08: +0,4 (furo do reset) */   // centros: octogono, 42, split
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
      translate([0, 0, Z_FUNDO]) linear_extrude(10) contorno(FOLGA_PCB);
    }
    for (f = FUROS) translate([f[0], f[1], Z_FUNDO - 0.01]) cylinder(d = TORRE_D, h = Z_PCB_BOT - Z_FUNDO + 0.01, $fn = 48);
    if (COM_APOIOS) for (a = APOIOS) translate([a[0], a[1], Z_FUNDO - 0.01]) cylinder(d = APOIO_D, h = Z_PCB_BOT - APOIO_FOLGA - Z_FUNDO + 0.01, $fn = 32);
    translate([0, 0, Z_PCB_TOP - 0.01]) linear_extrude(LABIO_H + 0.01) labio2d();
    dentes();
  }
  fendas_clipes();
  for (f = FUROS) translate([f[0], f[1], 0]) {
    translate([0,0,-1]) cylinder(d = PASSA_D, h = 10, $fn = 24);
    translate([0,0,-1]) cylinder(d = CAB_D, h = CAB_H + 1, $fn = 48);
  }
  translate([DIAL[0], DIAL[1], Z_FUNDO - ADAPT_FUNDO]) rotate([0,0,ADAPT_ANG]) translate([-ADAPT[0]/2, -ADAPT[1]/2, 0]) cube([ADAPT[0], ADAPT[1], 5]);
  translate([CHAVE[0] - 2, CHAVE[1] - CHAVE_L/2, Z_PCB_TOP - 0.2]) cube([17, CHAVE_L, CHAVE_H]);
}

// ---------- montagem ----------
COR_CASE = "#3a3d42";  COR_FUNDO = "#30333a";  COR_KEYCAP = "#26282b";  COR_DIAL = "#e9e9e6";
module dial_fantasma() no_dial() {
  color(COR_DIAL) {
    translate([-MOD/2 + 0.6, -MOD/2 + 0.6, Z_PCB_TOP]) cube([MOD - 1.2, MOD - 1.2, X_H]);
    translate([-MOD/2, -MOD/2, Z_PCB_TOP + X_H]) cube([MOD, MOD, CAIXA_H]);
    translate([0, 0, Z_CAIXA_TOPO + 0.7]) cylinder(d = KNOB_D, h = Z_KNOB_TOPO - Z_CAIXA_TOPO - 0.7, $fn = 96);
  }
  color("#c9a227") {
    translate([MOD/2, -2, Z_PCB_TOP + 5]) cube([1.2, 4, 0.15]);
    translate([MOD/2 + 1.1, -2, Z_PCB_BOT - 1]) cube([0.15, 4, Z_PCB_TOP + 5 - Z_PCB_BOT + 1.15]);
  }
}
module fantasmas() {
  dial_fantasma();
  color("#1d5a2a") translate([0, 0, Z_PCB_BOT]) linear_extrude(Z_PCB_TOP - Z_PCB_BOT) difference() { contorno(0); polygon(RASGO_BAT); polygon(RASGO_DIAL); }
  color("#3b6fd6") translate([BAT_MIN[0], BAT_MIN[1], Z_FUNDO]) cube([BAT[0], BAT[1], BAT[2]]);
  color(COR_KEYCAP) for (t = TECLAS) translate([t[0], t[1], Z_KEYCAP - 3]) rotate([0,0,t[2]]) translate([-KEYCAP[0]/2, -KEYCAP[1]/2, 0]) cube([KEYCAP[0], KEYCAP[1], 3]);
  color("#151515") for (t = TECLAS) translate([t[0], t[1], Z_PCB_TOP]) rotate([0,0,t[2]]) translate([-7, -7, 0]) cube([14, 14, Z_KEYCAP - 3 - Z_PCB_TOP]);
}
if (PECA == 9) linear_extrude(1) { if (COM_TEXTO) texto2d(); else if (DESENHO == 1) split2d(); else if (DESENHO == 2) meia2d(); if (DESENHO == 3) wk_oct_tudo2d(); else hanko2d(); }   // so o texto (conferencia)
if (PECA == 1) translate([0, 0, -Z_PCB_TOP]) topo();
if (PECA == 2) fundo();
if (PECA == 0) { color(COR_CASE) topo(); color(COR_FUNDO) fundo(); fantasmas(); }
if (PECA == 3) { color(COR_CASE) translate([0,0,25]) topo(); color(COR_FUNDO) fundo(); translate([0,0,12]) fantasmas(); }
