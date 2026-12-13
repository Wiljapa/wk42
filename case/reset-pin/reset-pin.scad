// Pino do RESET do XIAO (wk42, 12-08) - estilo Sofle: T invertido, o PE fica embaixo da tampa e encosta no botao.
// Colocar por baixo da tampa antes de montar o topo; a gravidade deixa o pe apoiado no botao.
// Pe REDONDO (nao pode ter aba comprida: o pino gira e a aba bateria no USB, que fica a ~1,2 do centro do botao).
// Imprimir de pe (pe na mesa), sem suporte.
// Alturas (case-wk42*.scad, ELEVA 1.6): Z_PCB_TOP 6.6, placa do XIAO ~1.2, botao ~0.5 -> topo do botao ~8.3
// baixo da tampa 11.4, cima da tampa (Z_TAMPA) 12.9, furo d2.0.
Z_BOTAO   = 6.6 + 1.2 + 0.5;
Z_TAMPA   = 12.9;
SOBRA     = 1.5;      // quanto o pino aparece acima da tampa (botao ~0.5 estimado -> 1.1 a 1.9 na pratica)
PE_D      = 2.4;      // pe: maior que o furo (2.0 desenhado, ~1.9 impresso) e menor que 2x a distancia do USB
PE_H      = 0.6;
HASTE_D   = 1.6;
HASTE_H   = Z_TAMPA + SOBRA - Z_BOTAO - PE_H;
CHANF     = 0.3;
echo(TOTAL = PE_H + HASTE_H, HASTE_H = HASTE_H, FOLGA_SUBIR = 11.4 - (Z_BOTAO + PE_H));

module pino() {
  cylinder(d = PE_D, h = PE_H, $fn = 48);
  translate([0, 0, PE_H - 0.05]) cylinder(d = HASTE_D, h = HASTE_H - CHANF + 0.05, $fn = 32);
  translate([0, 0, PE_H + HASTE_H - CHANF]) cylinder(d1 = HASTE_D, d2 = HASTE_D - 2*CHANF, h = CHANF, $fn = 32);
}
// 4 pinos (2 lados + 2 reserva), afastados para esfriar
for (i = [0 : 3]) translate([i * 8, 0, 0]) pino();
