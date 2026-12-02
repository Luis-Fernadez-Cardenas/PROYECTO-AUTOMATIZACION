PROGRAM Main
VAR_INPUT
  (* ---- Panel HMI: parametros de entrada ---- *)
  frutas_seleccionadas : INT := 3;        (* bits: 1 fresa, 2 mango, 4 pina *)
  suplementos_seleccionados : INT := 1;   (* bits: 1 proteina, 2 vitaminas *)
  lote_jugos_leche : INT := 4;            (* botellas con base de leche *)
  lote_jugos_agua : INT := 6;             (* botellas con base de agua *)
  btn_iniciar : BOOL;                     (* arranque desde el panel *)
  BotonInicio : BOOL;                     (* pulsador fisico junto al panel *)
  (* ---- Fase 2: embotellado ---- *)
  SensorLlenado : BOOL;
  LL_Llenando : BOOL;
  LL_Lleno : BOOL;
  BotellasDispensadas : DINT;
  (* ---- Fase 3: etiquetado ---- *)
  Lector_Lectura : BOOL;
  Lector_Codigo : DINT;
  SensorEtiqueta : BOOL;
  ET_Hecho : BOOL;
  ET_Tipo : INT;
  (* ---- Fase 4: clasificacion y encajonado ---- *)
  SensorClasif : BOOL;
  SensorFinLinea : BOOL;
  EL_Hecho : BOOL;                        (* encajonadora: botella dejada en su caja *)
  EL_Listo : BOOL;                        (* encajonadora: en reposo, lista para tomar *)
  EL_Fallo : BOOL;
  CajaLecheEnPosicion : BOOL;
  CajasLecheDispensadas : DINT;
  CajaAguaEnPosicion : BOOL;
  CajasAguaDispensadas : DINT;
  (* ---- Fase 5: envoltura y despacho ---- *)
  CajaEnEnvolvedora : BOOL;
  Envolviendo : BOOL;
  Envuelto : BOOL;
  ColorCaja : INT;                        (* 1 caja de leche, 2 caja de agua *)
  CajasDespachadas : DINT;
  (* ---- Fase 6: paletizado y linea de palets ---- *)
  CajaEnRecogida : BOOL;                  (* la caja envuelta espera en el tope de recogida *)
  ColorRecogida : INT;                    (* color de la caja en recogida: 1 leche, 2 agua, 0 nada *)
  PaletEnCarga : BOOL;                    (* un palet esta en el puesto de carga del robot *)
  PL_Ocupado : BOOL;                      (* el dispensador esta bajando un palet *)
  PL_EnBahia : BOOL;                      (* hay un palet bajo el almacen del dispensador *)
  PalletsDispensados : DINT;
  RB_Listo : BOOL;                        (* robot en reposo, listo para otro job *)
END_VAR
VAR_OUTPUT
  (* ---- Fase 1: dosificacion y mezcla ---- *)
  NivelAgua : REAL := 100.0;
  NivelLeche : REAL := 100.0;
  NivelFresa : REAL := 100.0;
  NivelMango : REAL := 100.0;
  NivelPina : REAL := 100.0;
  NivelProteina : REAL := 100.0;
  NivelVitaminas : REAL := 100.0;
  NivelMezclador : REAL;
  V_Agua : BOOL;
  V_Leche : BOOL;
  V_Fresa : BOOL;
  V_Mango : BOOL;
  V_Pina : BOOL;
  V_Proteina : BOOL;
  V_Vitaminas : BOOL;
  V_Salida : BOOL;
  Agitador : BOOL;
  (* ---- Fase 2: medicion y embotellado ---- *)
  FT101_Caudal : REAL;                    (* L/min *)
  PT101_Presion : REAL;                   (* bar *)
  C101_Marcha : BOOL;
  AlimentarBotella : BOOL;
  TopeLlenado : BOOL;
  LL_Llenar : BOOL;
  LL_Tipo : INT;
  LL_Codigo : INT;
  (* ---- Fase 3: etiquetado ---- *)
  TopeEtiqueta : BOOL;
  ET_Etiquetar : BOOL;
  (* ---- Fase 4: clasificacion y encajonado ---- *)
  TopeClasif : BOOL;
  EL_Tomar : BOOL;                        (* flanco: tomar la botella del tope y encajonarla *)
  EL_Destino : INT;                       (* 1 caja de leche, 2 caja de agua *)
  EL_Slot : INT;                          (* hueco en la caja, desde 0 *)
  CL_Marcha : BOOL;
  AlimentarCajaLeche : BOOL;
  TopeCajaLeche : BOOL;
  CA_Marcha : BOOL;
  AlimentarCajaAgua : BOOL;
  TopeCajaAgua : BOOL;
  (* ---- Fase 5: envoltura y despacho ---- *)
  CC_Marcha : BOOL;
  Envolver : BOOL;
  EnvolvedoraHabilitada : BOOL;
  (* ---- Fase 6: paletizado y linea de palets ---- *)
  TopeRecogida : BOOL;
  CP_Marcha : BOOL;                       (* linea de palets C-601 *)
  PL_Dispensar : BOOL;                    (* flanco: el dispensador baja un palet vacio *)
  RB_Job : INT;                           (* 1/2 caja de leche al hueco 1/2 del palet, 3/4 caja de agua *)
  RB_Ejecutar : BOOL;                     (* flanco: el robot ejecuta el job *)
  RB_Habilitar : BOOL;
  (* ---- Panel HMI: estado ---- *)
  Baliza : INT;                           (* bits: 1 verde en marcha, 2 ambar fin de lote, 4 rojo error *)
  panel_frutas : INT;
  panel_suplementos : INT;
  panel_lote_leche : INT;
  panel_lote_agua : INT;
  estado : INT;                           (* 0 reposo, 1 dosificando, 2 mezclando, 3 embotellando, 4 vaciando, 5 fin, 6 error *)
  base_actual : INT;                      (* 1 leche, 2 agua *)
  llenas_leche : INT;
  llenas_agua : INT;
  etiquetadas_leche : INT;
  etiquetadas_agua : INT;
  ultimo_codigo_leido : DINT;
  cajas_leche_completadas : INT;
  cajas_agua_completadas : INT;
  botellas_caja_leche : INT;              (* botellas dentro de la caja de leche en curso *)
  botellas_caja_agua : INT;               (* botellas dentro de la caja de agua en curso *)
  cajas_en_palet : INT;                   (* cajas sobre el palet en carga *)
  cajas_paletizadas : INT;                (* total de cajas que el robot puso en palets *)
  palets_despachados : INT;               (* palets cargados que salieron hacia el muelle *)
END_VAR
VAR
  CAP_PALET : INT := 2;                   (* cajas por palet: una al hueco 1, otra al hueco 2 *)
  st_pl : INT;                            (* linea de palets *)
  st_rb : INT;                            (* robot paletizador *)
  esperadas_lote : INT;                   (* cajas llenas que dara el lote: las que hay que paletizar *)
  paletizadas_lote : INT;
  t_caja_rec : TON;
  t_salida_pl : TON;
  CAP_MEZCLADOR : REAL := 20.0;           (* litros *)
  CAP_TANQUE : REAL := 60.0;              (* litros por tanque de base *)
  CAP_TOLVA : REAL := 15.0;               (* litros equivalentes por tolva *)
  VOL_BOTELLA : REAL := 0.5;              (* litros *)
  T_LLENADO : REAL := 2.5;                (* s, igual a la llenadora *)
  pulso : TON;                            (* base de tiempo de 100 ms para integrar caudales *)
  tick : BOOL;
  arranque : R_TRIG;
  lectura : R_TRIG;
  t_mezcla : TON;
  t_dispensar : TON;
  t_asentar_ll : TON;
  t_libre_ll : TON;
  t_asentar_et : TON;
  t_libre_et : TON;
  pend_leche : BOOL;
  pend_agua : BOOL;
  lote_actual : INT;
  dispensadas_lote : INT;
  llenas_lote : INT;
  vol_objetivo : REAL;
  vol_mezclador : REAL;
  obj_base : REAL;
  obj_fruta : REAL;
  obj_supl : REAL;
  dos_base : REAL;
  dos_fruta : REAL;
  dos_supl : REAL;
  sel_fresa : BOOL;
  sel_mango : BOOL;
  sel_pina : BOOL;
  sel_proteina : BOOL;
  sel_vitaminas : BOOL;
  n_frutas : INT;
  n_supl : INT;
  q : REAL;
  st_ll : INT;
  st_et : INT;
  disp_previas : DINT;
  linea : BOOL;
  (* Fase 4: cola de tipos entre etiquetadora y clasificacion *)
  CAP_LECHE : INT := 4;                   (* botellas por caja de leche *)
  CAP_AGUA : INT := 6;                    (* botellas por caja de agua *)
  cola : ARRAY [0..15] OF INT;
  cola_in : INT;
  cola_out : INT;
  tipo_dv : INT;
  pend_dv : INT;                          (* botellas que pasaron el sensor de entrada y esperan en el tope *)
  st_dv : INT;
  f_clasif : F_TRIG;
  t_asentar_dv : TON;
  lote_leche_run : INT;
  lote_agua_run : INT;
  base_leche : INT;                       (* botellas que ya estaban en la caja al arrancar *)
  base_agua : INT;
  disp_leche : INT;
  disp_agua : INT;
  lib_leche : INT;                        (* cajas de leche liberadas *)
  lib_agua : INT;
  puede_dispensar : BOOL;
  st_cl : INT;
  st_ca : INT;
  cl_prev : DINT;
  ca_prev : DINT;
  t_pos_cl : TON;
  t_sal_cl : TON;
  t_pos_ca : TON;
  t_sal_ca : TON;
  (* Fase 5 *)
  st_wr : INT;
  t_sin_color : TON;
  color_armado : BOOL := TRUE;
END_VAR

(* ================= base de tiempo ================= *)
pulso(IN := NOT pulso.Q, PT := T#100ms);
tick := pulso.Q;

(* lo que el panel muestra de sus propias entradas *)
panel_frutas := frutas_seleccionadas;
panel_suplementos := suplementos_seleccionados;
panel_lote_leche := lote_jugos_leche;
panel_lote_agua := lote_jugos_agua;

(* selecciones del panel, codificadas en bits *)
sel_fresa := (frutas_seleccionadas MOD 2) = 1;
sel_mango := ((frutas_seleccionadas / 2) MOD 2) = 1;
sel_pina := ((frutas_seleccionadas / 4) MOD 2) = 1;
sel_proteina := (suplementos_seleccionados MOD 2) = 1;
sel_vitaminas := ((suplementos_seleccionados / 2) MOD 2) = 1;

n_frutas := 0;
IF sel_fresa THEN n_frutas := n_frutas + 1; END_IF;
IF sel_mango THEN n_frutas := n_frutas + 1; END_IF;
IF sel_pina THEN n_frutas := n_frutas + 1; END_IF;
n_supl := 0;
IF sel_proteina THEN n_supl := n_supl + 1; END_IF;
IF sel_vitaminas THEN n_supl := n_supl + 1; END_IF;

(* ================= maquina de estados del proceso ================= *)
arranque(CLK := btn_iniciar OR BotonInicio);

CASE estado OF
  0, 5, 6: (* reposo / fin / error: espera el arranque *)
    IF arranque.Q THEN
      IF lote_jugos_leche + lote_jugos_agua > 0 THEN
        pend_leche := lote_jugos_leche > 0;
        pend_agua := lote_jugos_agua > 0;
        llenas_leche := 0; llenas_agua := 0;
        etiquetadas_leche := 0; etiquetadas_agua := 0;
        cajas_leche_completadas := 0; cajas_agua_completadas := 0;
        (* encajonado: una caja que ya esta en su puesto conserva sus botellas *)
        lote_leche_run := lote_jugos_leche; lote_agua_run := lote_jugos_agua;
        base_leche := botellas_caja_leche; base_agua := botellas_caja_agua;
        disp_leche := botellas_caja_leche; disp_agua := botellas_caja_agua;
        (* solo salen cajas llenas: esas son las que el robot paletiza en este lote *)
        esperadas_lote := (lote_leche_run + base_leche) / CAP_LECHE + (lote_agua_run + base_agua) / CAP_AGUA;
        paletizadas_lote := 0;
        lib_leche := 0; lib_agua := 0;
        estado := 10;   (* elegir la siguiente base *)
      ELSE
        estado := 6;    (* lote vacio: no arranca *)
      END_IF;
    END_IF;

  10: (* prepara el lote de la base pendiente: primero leche, luego agua *)
    IF pend_leche THEN
      base_actual := 1; lote_actual := lote_jugos_leche; pend_leche := FALSE;
    ELSE
      base_actual := 2; lote_actual := lote_jugos_agua; pend_agua := FALSE;
    END_IF;
    vol_objetivo := INT_TO_REAL(lote_actual) * VOL_BOTELLA;
    obj_fruta := 0.0; obj_supl := 0.0;
    IF n_frutas > 0 THEN obj_fruta := 0.2 * vol_objetivo; END_IF;
    IF n_supl > 0 THEN obj_supl := 0.1 * vol_objetivo; END_IF;
    obj_base := vol_objetivo - obj_fruta - obj_supl;
    dos_base := 0.0; dos_fruta := 0.0; dos_supl := 0.0;
    dispensadas_lote := 0; llenas_lote := 0;
    estado := 1;

  1: (* DOSIFICANDO: valvulas de la base y de los ingredientes seleccionados *)
    V_Leche := base_actual = 1 AND dos_base < obj_base;
    V_Agua := base_actual = 2 AND dos_base < obj_base;
    V_Fresa := sel_fresa AND dos_fruta < obj_fruta;
    V_Mango := sel_mango AND dos_fruta < obj_fruta;
    V_Pina := sel_pina AND dos_fruta < obj_fruta;
    V_Proteina := sel_proteina AND dos_supl < obj_supl;
    V_Vitaminas := sel_vitaminas AND dos_supl < obj_supl;
    IF tick THEN
      (* caudales de dosificacion por 100 ms: base 0.4 L, cada fruta 0.1 L, cada suplemento 0.05 L *)
      IF V_Leche THEN dos_base := dos_base + 0.4; NivelLeche := NivelLeche - 0.4 / CAP_TANQUE * 100.0; END_IF;
      IF V_Agua THEN dos_base := dos_base + 0.4; NivelAgua := NivelAgua - 0.4 / CAP_TANQUE * 100.0; END_IF;
      IF V_Fresa THEN dos_fruta := dos_fruta + 0.1; NivelFresa := NivelFresa - 0.1 / CAP_TOLVA * 100.0; END_IF;
      IF V_Mango THEN dos_fruta := dos_fruta + 0.1; NivelMango := NivelMango - 0.1 / CAP_TOLVA * 100.0; END_IF;
      IF V_Pina THEN dos_fruta := dos_fruta + 0.1; NivelPina := NivelPina - 0.1 / CAP_TOLVA * 100.0; END_IF;
      IF V_Proteina THEN dos_supl := dos_supl + 0.05; NivelProteina := NivelProteina - 0.05 / CAP_TOLVA * 100.0; END_IF;
      IF V_Vitaminas THEN dos_supl := dos_supl + 0.05; NivelVitaminas := NivelVitaminas - 0.05 / CAP_TOLVA * 100.0; END_IF;
    END_IF;
    vol_mezclador := dos_base + dos_fruta + dos_supl;
    IF dos_base >= obj_base AND dos_fruta >= obj_fruta AND dos_supl >= obj_supl THEN
      V_Leche := FALSE; V_Agua := FALSE; V_Fresa := FALSE; V_Mango := FALSE; V_Pina := FALSE;
      V_Proteina := FALSE; V_Vitaminas := FALSE;
      estado := 2;
    END_IF;

  2: (* MEZCLANDO *)
    Agitador := TRUE;
    IF t_mezcla.Q THEN
      Agitador := FALSE;
      estado := 3;
    END_IF;

  3: (* EMBOTELLANDO: el mezclador alimenta la llenadora *)
    IF llenas_lote >= lote_actual THEN
      estado := 4;
    END_IF;

  4: (* VACIANDO: lote terminado; siguiente base o fin *)
    vol_mezclador := 0.0;
    IF pend_leche OR pend_agua THEN
      estado := 10;
    ELSE
      estado := 5;
    END_IF;
END_CASE;

t_mezcla(IN := estado = 2, PT := T#6s);

(* ================= Fase 2: medicion y embotellado ================= *)
V_Salida := LL_Llenando;
IF LL_Llenando THEN
  q := VOL_BOTELLA / T_LLENADO * 60.0;            (* L/min mientras llena *)
  FT101_Caudal := q;
  PT101_Presion := 1.2 + 0.5 * vol_mezclador / CAP_MEZCLADOR;
  IF tick THEN
    vol_mezclador := vol_mezclador - VOL_BOTELLA / T_LLENADO * 0.1;
    IF vol_mezclador < 0.0 THEN vol_mezclador := 0.0; END_IF;
  END_IF;
ELSE
  FT101_Caudal := 0.0;
  PT101_Presion := 0.2 + 0.5 * vol_mezclador / CAP_MEZCLADOR;
END_IF;
NivelMezclador := vol_mezclador / CAP_MEZCLADOR * 100.0;

linea := estado <> 0 AND estado <> 6;
Baliza := 0;
IF linea AND estado <> 5 THEN Baliza := 1; END_IF;
IF estado = 5 THEN Baliza := 2; END_IF;
IF estado = 6 THEN Baliza := 4; END_IF;
C101_Marcha := linea;

(* alimentador: una botella vacia cada 6 s (mas que un ciclo de llenado) mientras falten botellas del lote,
   y solo si cabe en la caja en curso de su base: lo dispensado y aun no encajonado nunca supera la caja *)
IF base_actual = 1 THEN
  puede_dispensar := disp_leche - lib_leche * CAP_LECHE < CAP_LECHE;
ELSE
  puede_dispensar := disp_agua - lib_agua * CAP_AGUA < CAP_AGUA;
END_IF;
t_dispensar(IN := estado = 3 AND dispensadas_lote < lote_actual AND puede_dispensar AND NOT AlimentarBotella, PT := T#6s);
IF t_dispensar.Q THEN
  AlimentarBotella := TRUE;
  disp_previas := BotellasDispensadas;
END_IF;
IF AlimentarBotella AND BotellasDispensadas > disp_previas THEN
  AlimentarBotella := FALSE;
  dispensadas_lote := dispensadas_lote + 1;
  IF base_actual = 1 THEN disp_leche := disp_leche + 1; ELSE disp_agua := disp_agua + 1; END_IF;
END_IF;

(* estacion de llenado: tope arriba, botella asentada, llenar, liberar *)
t_asentar_ll(IN := SensorLlenado AND st_ll = 0, PT := T#400ms);
t_libre_ll(IN := NOT SensorLlenado AND st_ll = 2, PT := T#300ms);
CASE st_ll OF
  0:
    TopeLlenado := TRUE;
    LL_Llenar := FALSE;
    IF t_asentar_ll.Q AND estado = 3 THEN
      LL_Tipo := base_actual;
      LL_Codigo := base_actual * 100 + frutas_seleccionadas * 10 + suplementos_seleccionados;
      st_ll := 1;
    END_IF;
  1:
    LL_Llenar := TRUE;
    IF LL_Lleno THEN
      LL_Llenar := FALSE;
      TopeLlenado := FALSE;
      llenas_lote := llenas_lote + 1;
      IF base_actual = 1 THEN llenas_leche := llenas_leche + 1; ELSE llenas_agua := llenas_agua + 1; END_IF;
      st_ll := 2;
    END_IF;
  2:
    TopeLlenado := FALSE;
    IF t_libre_ll.Q THEN st_ll := 0; END_IF;
END_CASE;

(* ================= Fase 3: lectura y etiquetado ================= *)
lectura(CLK := Lector_Lectura);
IF lectura.Q THEN
  ultimo_codigo_leido := Lector_Codigo;
END_IF;

t_asentar_et(IN := SensorEtiqueta AND st_et = 0, PT := T#400ms);
t_libre_et(IN := NOT SensorEtiqueta AND st_et = 2, PT := T#300ms);
CASE st_et OF
  0:
    TopeEtiqueta := TRUE;
    ET_Etiquetar := FALSE;
    IF t_asentar_et.Q THEN st_et := 1; END_IF;
  1:
    ET_Etiquetar := TRUE;
    IF ET_Hecho THEN
      ET_Etiquetar := FALSE;
      IF ET_Tipo = 1 THEN etiquetadas_leche := etiquetadas_leche + 1; END_IF;
      IF ET_Tipo = 2 THEN etiquetadas_agua := etiquetadas_agua + 1; END_IF;
      (* el tipo leido de la botella viaja con ella hasta la clasificacion *)
      cola[cola_in] := ET_Tipo;
      cola_in := (cola_in + 1) MOD 16;
      st_et := 2;
    END_IF;
  2:
    TopeEtiqueta := FALSE;
    IF t_libre_et.Q THEN st_et := 0; END_IF;
END_CASE;

(* ================= Fase 4: clasificacion y encajonado ================= *)
(* La botella llega al tope de clasificacion; la encajonadora la toma y la deja de pie en el hueco que le toca de la
   caja de su tipo. Una botella que cae de la cinta a la caja se vuelca: por eso no se desvia ni se deja caer. *)
f_clasif(CLK := SensorClasif);
IF f_clasif.Q THEN pend_dv := pend_dv + 1; END_IF;       (* la botella paso el sensor y rueda hacia el tope *)
t_asentar_dv(IN := pend_dv > 0 AND st_dv = 0, PT := T#3500ms);
CASE st_dv OF
  0:
    TopeClasif := TRUE;
    EL_Tomar := FALSE;
    IF t_asentar_dv.Q AND cola_in <> cola_out AND EL_Listo THEN
      tipo_dv := cola[cola_out];
      IF tipo_dv = 1 AND st_cl = 2 AND botellas_caja_leche < CAP_LECHE THEN
        EL_Destino := 1;
        EL_Slot := botellas_caja_leche;
        st_dv := 1;
      ELSIF tipo_dv = 2 AND st_ca = 2 AND botellas_caja_agua < CAP_AGUA THEN
        EL_Destino := 2;
        EL_Slot := botellas_caja_agua;
        st_dv := 1;
      END_IF;
    END_IF;
  1: (* la encajonadora la lleva; cuenta en la caja cuando la deja *)
    EL_Tomar := TRUE;
    IF EL_Hecho THEN
      EL_Tomar := FALSE;
      IF tipo_dv = 1 THEN botellas_caja_leche := botellas_caja_leche + 1; ELSE botellas_caja_agua := botellas_caja_agua + 1; END_IF;
      cola_out := (cola_out + 1) MOD 16;
      pend_dv := pend_dv - 1;
      st_dv := 0;
    END_IF;
END_CASE;

(* ================= Fase 4: cajas. Una caja sale solo llena: 4 de leche, 6 de agua ================= *)
CL_Marcha := linea;
CA_Marcha := linea;

t_pos_cl(IN := st_cl = 3 AND CajaLecheEnPosicion, PT := T#1500ms);
t_sal_cl(IN := st_cl = 4 AND NOT CajaLecheEnPosicion, PT := T#3500ms);   (* la caja ya paso sobre el tope *)
CASE st_cl OF
  0: (* sin caja: pide una si quedan botellas de leche por encajonar *)
    TopeCajaLeche := TRUE;
    AlimentarCajaLeche := FALSE;
    IF linea AND lote_leche_run + base_leche > lib_leche * CAP_LECHE THEN
      cl_prev := CajasLecheDispensadas;
      st_cl := 1;
    END_IF;
  1:
    AlimentarCajaLeche := TRUE;
    IF CajasLecheDispensadas > cl_prev THEN
      AlimentarCajaLeche := FALSE;
      st_cl := 3;
    END_IF;
  3: (* la caja viaja hasta el tope *)
    IF t_pos_cl.Q THEN st_cl := 2; END_IF;
  2: (* en posicion, recibiendo botellas *)
    IF botellas_caja_leche >= CAP_LECHE THEN st_cl := 4; END_IF;
  4: (* llena: baja el tope y la caja sale hacia el colector *)
    TopeCajaLeche := FALSE;
    IF t_sal_cl.Q THEN
      TopeCajaLeche := TRUE;
      botellas_caja_leche := 0;
      lib_leche := lib_leche + 1;
      st_cl := 0;
    END_IF;
END_CASE;

t_pos_ca(IN := st_ca = 3 AND CajaAguaEnPosicion, PT := T#1500ms);
t_sal_ca(IN := st_ca = 4 AND NOT CajaAguaEnPosicion, PT := T#3500ms);
CASE st_ca OF
  0:
    TopeCajaAgua := TRUE;
    AlimentarCajaAgua := FALSE;
    IF linea AND lote_agua_run + base_agua > lib_agua * CAP_AGUA THEN
      ca_prev := CajasAguaDispensadas;
      st_ca := 1;
    END_IF;
  1:
    AlimentarCajaAgua := TRUE;
    IF CajasAguaDispensadas > ca_prev THEN
      AlimentarCajaAgua := FALSE;
      st_ca := 3;
    END_IF;
  3:
    IF t_pos_ca.Q THEN st_ca := 2; END_IF;
  2:
    IF botellas_caja_agua >= CAP_AGUA THEN st_ca := 4; END_IF;
  4:
    TopeCajaAgua := FALSE;
    IF t_sal_ca.Q THEN
      TopeCajaAgua := TRUE;
      botellas_caja_agua := 0;
      lib_agua := lib_agua + 1;
      st_ca := 0;
    END_IF;
END_CASE;

(* ================= Fase 5: envoltura, conteo y despacho ================= *)
EnvolvedoraHabilitada := linea;
CASE st_wr OF
  0: (* el colector corre hasta que una caja corta el haz de la estacion *)
    CC_Marcha := linea;
    Envolver := FALSE;
    IF CajaEnEnvolvedora THEN st_wr := 1; END_IF;
  1: (* caja centrada bajo el brazo: envolver con film *)
    CC_Marcha := FALSE;
    Envolver := TRUE;
    IF Envuelto THEN
      Envolver := FALSE;
      st_wr := 2;
    END_IF;
  2: (* envuelta: sigue hacia el despacho *)
    CC_Marcha := linea;
    IF NOT CajaEnEnvolvedora THEN st_wr := 0; END_IF;
END_CASE;

(* conteo por color de caja, una vez por caja: el sensor debe ver vacio 0.5 s antes de contar otra *)
t_sin_color(IN := ColorCaja = 0, PT := T#500ms);
IF t_sin_color.Q THEN color_armado := TRUE; END_IF;
IF color_armado AND ColorCaja <> 0 THEN
  (* solo cuenta una caja que salio llena de su puesto: una lectura falsa no inventa cajas *)
  IF ColorCaja = 1 AND cajas_leche_completadas < lib_leche THEN cajas_leche_completadas := cajas_leche_completadas + 1; END_IF;
  IF ColorCaja = 2 AND cajas_agua_completadas < lib_agua THEN cajas_agua_completadas := cajas_agua_completadas + 1; END_IF;
  color_armado := FALSE;
END_IF;

(* ================= Fase 6: paletizado y linea de palets ================= *)
(* La caja envuelta espera en el tope de recogida. El robot R-601 la toma con su ventosa y la deja en el hueco
   libre del palet que espera en C-601. Con dos cajas, o con la ultima caja del lote, el palet sale hacia el
   muelle y el dispensador baja uno vacio si el lote aun dara mas cajas. *)
TopeRecogida := TRUE;
RB_Habilitar := linea;
t_caja_rec(IN := CajaEnRecogida, PT := T#1s);
t_salida_pl(IN := st_pl = 3 AND NOT PaletEnCarga, PT := T#2s);

CASE st_pl OF
  0: (* sin palet en carga: la linea corre (un palet cargado puede ir camino del muelle) *)
    CP_Marcha := linea;
    PL_Dispensar := FALSE;
    IF linea AND paletizadas_lote < esperadas_lote THEN
      IF PaletEnCarga THEN
        st_pl := 2;
      ELSIF NOT PL_Ocupado THEN
        PL_Dispensar := NOT PL_EnBahia;            (* la bahia vacia: bajar un palet *)
        st_pl := 1;
      END_IF;
    END_IF;
  1: (* el palet baja del almacen y rueda hasta el sensor de carga *)
    IF PL_Ocupado THEN PL_Dispensar := FALSE; END_IF;
    CP_Marcha := linea AND NOT PL_Ocupado;         (* quieta bajo el almacen mientras las horquillas trabajan *)
    IF PaletEnCarga THEN
      CP_Marcha := FALSE;
      PL_Dispensar := FALSE;
      st_pl := 2;
    END_IF;
  2: (* en carga: quieta mientras el robot deja las cajas *)
    CP_Marcha := FALSE;
    IF st_rb = 0 AND cajas_en_palet > 0 AND (cajas_en_palet >= CAP_PALET OR paletizadas_lote >= esperadas_lote) THEN
      st_pl := 3;
    END_IF;
  3: (* cargado: sale hacia el muelle *)
    CP_Marcha := TRUE;
    IF t_salida_pl.Q THEN
      palets_despachados := palets_despachados + 1;
      cajas_en_palet := 0;
      st_pl := 0;
    END_IF;
END_CASE;

CASE st_rb OF
  0: (* espera una caja en recogida y un palet en carga con hueco libre *)
    RB_Ejecutar := FALSE;
    IF t_caja_rec.Q AND (ColorRecogida = 1 OR ColorRecogida = 2) AND st_pl = 2 AND RB_Listo AND cajas_en_palet < CAP_PALET THEN
      (* cada tipo de caja se toma centrada bajo la ventosa: el job dice el tipo y el hueco *)
      RB_Job := (ColorRecogida - 1) * 2 + cajas_en_palet + 1;
      RB_Ejecutar := TRUE;
      st_rb := 1;
    END_IF;
  1: (* flanco dado: el robot arranca el job *)
    RB_Ejecutar := TRUE;
    IF NOT RB_Listo THEN st_rb := 2; END_IF;
  2: (* toma, gira, deja y vuelve a reposo *)
    RB_Ejecutar := FALSE;
    IF RB_Listo THEN
      cajas_en_palet := cajas_en_palet + 1;
      cajas_paletizadas := cajas_paletizadas + 1;
      paletizadas_lote := paletizadas_lote + 1;
      st_rb := 0;
    END_IF;
END_CASE;
END_PROGRAM
