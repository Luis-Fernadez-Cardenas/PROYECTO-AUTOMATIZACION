PROGRAM Main
(* Linea de jugos en LADDER (IEC 61131-3 LD): la misma maquina que la version en texto estructurado,
   con los mismos nombres de variables. Cada maquina de estados copia su paso una vez por scan y cada
   estado prueba la copia, como un CASE. Las comparaciones van al inicio de su renglon y guardan su
   resultado en un bit c_... que los renglones siguientes usan como contacto. *)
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
VAR
  (* Ladder: copia del paso de cada maquina de estados, tomada una vez por scan *)
  estado_ahora : INT;
  ll_ahora : INT;
  et_ahora : INT;
  dv_ahora : INT;
  cl_ahora : INT;
  ca_ahora : INT;
  wr_ahora : INT;
  pl_ahora : INT;
  rb_ahora : INT;
  (* Ladder: resultados intermedios de las cajas aritmeticas *)
  i_tmp : INT;
  i_tmp2 : INT;
  i_bit : INT;
  r_tmp : REAL;
  (* Ladder: bits de estado (e_, ll_, et_, dv_, cl_, ca_, wr_, pl_, rb_) y de condicion (c_) *)
  CLK : BOOL;
  e_reposo : BOOL;
  e_prepara : BOOL;
  e_dosifica : BOOL;
  e_mezcla : BOOL;
  e_embotella : BOOL;
  e_vacia : BOOL;
  c_hay_lote : BOOL;
  c_hay_leche : BOOL;
  c_hay_agua : BOOL;
  c_arranca : BOOL;
  c_inicia : BOOL;
  c_toca_leche : BOOL;
  c_con_fruta : BOOL;
  c_con_supl : BOOL;
  c_base_leche : BOOL;
  c_base_agua : BOOL;
  c_falta_base : BOOL;
  c_falta_fruta : BOOL;
  c_falta_supl : BOOL;
  c_ok_base : BOOL;
  c_ok_fruta : BOOL;
  c_ok_supl : BOOL;
  c_est0 : BOOL;
  c_est3 : BOOL;
  c_est5 : BOOL;
  c_est6 : BOOL;
  c_cabe_leche : BOOL;
  c_cabe_agua : BOOL;
  c_faltan_botellas : BOOL;
  c_salio_botella : BOOL;
  ll_espera : BOOL;
  ll_en_llenado : BOOL;
  ll_libera : BOOL;
  c_llenar : BOOL;
  c_lleno : BOOL;
  et_espera : BOOL;
  et_etiquetando : BOOL;
  et_libera : BOOL;
  c_etiquetada : BOOL;
  c_et_leche : BOOL;
  c_et_agua : BOOL;
  c_hay_pend : BOOL;
  dv_espera : BOOL;
  dv_lleva : BOOL;
  c_toma : BOOL;
  c_dv_leche : BOOL;
  c_dv_agua : BOOL;
  c_cl_recibe : BOOL;
  c_ca_recibe : BOOL;
  c_cl_hueco : BOOL;
  c_ca_hueco : BOOL;
  c_a_leche : BOOL;
  c_a_agua : BOOL;
  c_dejada : BOOL;
  cl_sin_caja : BOOL;
  cl_pide : BOOL;
  cl_viaja : BOOL;
  cl_recibe : BOOL;
  cl_sale : BOOL;
  ca_sin_caja : BOOL;
  ca_pide : BOOL;
  ca_viaja : BOOL;
  ca_recibe : BOOL;
  ca_sale : BOOL;
  wr_espera : BOOL;
  wr_envuelve : BOOL;
  wr_sale : BOOL;
  c_color_nuevo : BOOL;
  c_color_leche : BOOL;
  c_color_agua : BOOL;
  c_cl_pendiente : BOOL;
  c_ca_pendiente : BOOL;
  pl_sin_palet : BOOL;
  pl_llega : BOOL;
  pl_carga : BOOL;
  pl_sale : BOOL;
  c_falta_palet : BOOL;
  c_cp_libre : BOOL;
  c_rb_reposo : BOOL;
  c_palet_con_cajas : BOOL;
  c_palet_lleno : BOOL;
  c_lote_paletizado : BOOL;
  rb_espera : BOOL;
  rb_arranca : BOOL;
  rb_trabaja : BOOL;
  c_color_valido : BOOL;
  c_palet_en_carga : BOOL;
  c_hueco_libre : BOOL;
  c_rb_toma : BOOL;
END_VAR

LADDER
  (* ===== BASE DE TIEMPO: tick dura un scan cada 100 ms; con el se integran caudales y niveles ===== *)
  |/pulso.Q| pulso(IN, PT := T#100ms);
  |pulso.Q| (tick);

  (* ===== PANEL HMI: muestra sus propias entradas ===== *)
  MOVE(IN := frutas_seleccionadas, OUT => panel_frutas);
  MOVE(IN := suplementos_seleccionados, OUT => panel_suplementos);
  MOVE(IN := lote_jugos_leche, OUT => panel_lote_leche);
  MOVE(IN := lote_jugos_agua, OUT => panel_lote_agua);

  (* Selecciones codificadas en bits. Frutas: 1 fresa, 2 mango, 4 pina *)
  MOD(IN1 := frutas_seleccionadas, IN2 := 2, OUT => i_bit);
  EQ(IN1 := i_bit, IN2 := 1, OUT) (sel_fresa);
  DIV(IN1 := frutas_seleccionadas, IN2 := 2, OUT => i_tmp) MOD(IN1 := i_tmp, IN2 := 2, OUT => i_bit);
  EQ(IN1 := i_bit, IN2 := 1, OUT) (sel_mango);
  DIV(IN1 := frutas_seleccionadas, IN2 := 4, OUT => i_tmp) MOD(IN1 := i_tmp, IN2 := 2, OUT => i_bit);
  EQ(IN1 := i_bit, IN2 := 1, OUT) (sel_pina);
  (* Suplementos: 1 proteina, 2 vitaminas *)
  MOD(IN1 := suplementos_seleccionados, IN2 := 2, OUT => i_bit);
  EQ(IN1 := i_bit, IN2 := 1, OUT) (sel_proteina);
  DIV(IN1 := suplementos_seleccionados, IN2 := 2, OUT => i_tmp) MOD(IN1 := i_tmp, IN2 := 2, OUT => i_bit);
  EQ(IN1 := i_bit, IN2 := 1, OUT) (sel_vitaminas);

  (* Cuantas frutas y suplementos se eligieron *)
  MOVE(IN := 0, OUT => n_frutas);
  |sel_fresa| ADD(IN1 := n_frutas, IN2 := 1, OUT => n_frutas);
  |sel_mango| ADD(IN1 := n_frutas, IN2 := 1, OUT => n_frutas);
  |sel_pina| ADD(IN1 := n_frutas, IN2 := 1, OUT => n_frutas);
  MOVE(IN := 0, OUT => n_supl);
  |sel_proteina| ADD(IN1 := n_supl, IN2 := 1, OUT => n_supl);
  |sel_vitaminas| ADD(IN1 := n_supl, IN2 := 1, OUT => n_supl);

  (* ===== MAQUINA DE ESTADOS DEL PROCESO. Pulsador fisico o boton del panel ===== *)
  [|btn_iniciar|, |BotonInicio|] arranque(CLK);
  (* El paso se copia una vez por scan y cada estado prueba la copia: un solo estado actua por scan *)
  MOVE(IN := estado, OUT => estado_ahora);
  [EQ(IN1 := estado_ahora, IN2 := 0, OUT), EQ(IN1 := estado_ahora, IN2 := 5, OUT), EQ(IN1 := estado_ahora, IN2 := 6, OUT)] (e_reposo);
  EQ(IN1 := estado_ahora, IN2 := 10, OUT) (e_prepara);
  EQ(IN1 := estado_ahora, IN2 := 1, OUT) (e_dosifica);
  EQ(IN1 := estado_ahora, IN2 := 2, OUT) (e_mezcla);
  EQ(IN1 := estado_ahora, IN2 := 3, OUT) (e_embotella);
  EQ(IN1 := estado_ahora, IN2 := 4, OUT) (e_vacia);

  (* Estados 0, 5 y 6 (reposo, fin, error): esperan el arranque. Un lote vacio no arranca *)
  ADD(IN1 := lote_jugos_leche, IN2 := lote_jugos_agua, OUT => i_tmp);
  GT(IN1 := i_tmp, IN2 := 0, OUT) (c_hay_lote);
  GT(IN1 := lote_jugos_leche, IN2 := 0, OUT) (c_hay_leche);
  GT(IN1 := lote_jugos_agua, IN2 := 0, OUT) (c_hay_agua);
  |e_reposo| |arranque.Q| (c_arranca);
  |c_arranca| |c_hay_lote| (c_inicia);
  |c_arranca| |/c_hay_lote| MOVE(IN := 6, OUT => estado);
  (* Arranque valido: bases pendientes y contadores del lote a cero *)
  |c_inicia| [MOVE(IN := c_hay_leche, OUT => pend_leche), MOVE(IN := c_hay_agua, OUT => pend_agua)];
  |c_inicia| [MOVE(IN := 0, OUT => llenas_leche), MOVE(IN := 0, OUT => llenas_agua), MOVE(IN := 0, OUT => etiquetadas_leche), MOVE(IN := 0, OUT => etiquetadas_agua), MOVE(IN := 0, OUT => cajas_leche_completadas), MOVE(IN := 0, OUT => cajas_agua_completadas)];
  (* Encajonado: una caja que ya esta en su puesto conserva sus botellas *)
  |c_inicia| [MOVE(IN := lote_jugos_leche, OUT => lote_leche_run), MOVE(IN := lote_jugos_agua, OUT => lote_agua_run), MOVE(IN := botellas_caja_leche, OUT => base_leche), MOVE(IN := botellas_caja_agua, OUT => base_agua), MOVE(IN := botellas_caja_leche, OUT => disp_leche), MOVE(IN := botellas_caja_agua, OUT => disp_agua)];
  (* Solo salen cajas llenas: esas son las que el robot paletiza en este lote *)
  |c_inicia| ADD(IN1 := lote_leche_run, IN2 := base_leche, OUT => i_tmp) DIV(IN1 := i_tmp, IN2 := CAP_LECHE, OUT => i_tmp) ADD(IN1 := lote_agua_run, IN2 := base_agua, OUT => i_tmp2) DIV(IN1 := i_tmp2, IN2 := CAP_AGUA, OUT => i_tmp2) ADD(IN1 := i_tmp, IN2 := i_tmp2, OUT => esperadas_lote);
  |c_inicia| [MOVE(IN := 0, OUT => paletizadas_lote), MOVE(IN := 0, OUT => lib_leche), MOVE(IN := 0, OUT => lib_agua), MOVE(IN := 10, OUT => estado)];

  (* Estado 10: prepara el lote de la base pendiente, primero leche y luego agua *)
  |e_prepara| |pend_leche| (c_toca_leche);
  |c_toca_leche| [MOVE(IN := 1, OUT => base_actual), MOVE(IN := lote_jugos_leche, OUT => lote_actual), (R pend_leche)];
  |e_prepara| |/c_toca_leche| [MOVE(IN := 2, OUT => base_actual), MOVE(IN := lote_jugos_agua, OUT => lote_actual), (R pend_agua)];
  (* Volumen del lote y objetivos: frutas 20 %, suplementos 10 %, el resto base *)
  |e_prepara| INT_TO_REAL(IN := lote_actual, OUT => r_tmp) MUL(IN1 := r_tmp, IN2 := VOL_BOTELLA, OUT => vol_objetivo);
  |e_prepara| [MOVE(IN := 0.0, OUT => obj_fruta), MOVE(IN := 0.0, OUT => obj_supl)];
  GT(IN1 := n_frutas, IN2 := 0, OUT) (c_con_fruta);
  GT(IN1 := n_supl, IN2 := 0, OUT) (c_con_supl);
  |e_prepara| |c_con_fruta| MUL(IN1 := 0.2, IN2 := vol_objetivo, OUT => obj_fruta);
  |e_prepara| |c_con_supl| MUL(IN1 := 0.1, IN2 := vol_objetivo, OUT => obj_supl);
  |e_prepara| SUB(IN1 := vol_objetivo, IN2 := obj_fruta, OUT => r_tmp) SUB(IN1 := r_tmp, IN2 := obj_supl, OUT => obj_base);
  |e_prepara| [MOVE(IN := 0.0, OUT => dos_base), MOVE(IN := 0.0, OUT => dos_fruta), MOVE(IN := 0.0, OUT => dos_supl), MOVE(IN := 0, OUT => dispensadas_lote), MOVE(IN := 0, OUT => llenas_lote), MOVE(IN := 1, OUT => estado)];

  (* Estado 1: DOSIFICANDO. Valvula de la base y de cada ingrediente elegido hasta su objetivo *)
  EQ(IN1 := base_actual, IN2 := 1, OUT) (c_base_leche);
  EQ(IN1 := base_actual, IN2 := 2, OUT) (c_base_agua);
  LT(IN1 := dos_base, IN2 := obj_base, OUT) (c_falta_base);
  LT(IN1 := dos_fruta, IN2 := obj_fruta, OUT) (c_falta_fruta);
  LT(IN1 := dos_supl, IN2 := obj_supl, OUT) (c_falta_supl);
  |e_dosifica| |c_base_leche| |c_falta_base| (V_Leche);
  |e_dosifica| |c_base_agua| |c_falta_base| (V_Agua);
  |e_dosifica| |sel_fresa| |c_falta_fruta| (V_Fresa);
  |e_dosifica| |sel_mango| |c_falta_fruta| (V_Mango);
  |e_dosifica| |sel_pina| |c_falta_fruta| (V_Pina);
  |e_dosifica| |sel_proteina| |c_falta_supl| (V_Proteina);
  |e_dosifica| |sel_vitaminas| |c_falta_supl| (V_Vitaminas);
  (* Cada 100 ms: base 0.4 L, cada fruta 0.1 L, cada suplemento 0.05 L; baja el nivel de su tanque o tolva *)
  |e_dosifica| |tick| |V_Leche| ADD(IN1 := dos_base, IN2 := 0.4, OUT => dos_base) DIV(IN1 := 0.4, IN2 := CAP_TANQUE, OUT => r_tmp) MUL(IN1 := r_tmp, IN2 := 100.0, OUT => r_tmp) SUB(IN1 := NivelLeche, IN2 := r_tmp, OUT => NivelLeche);
  |e_dosifica| |tick| |V_Agua| ADD(IN1 := dos_base, IN2 := 0.4, OUT => dos_base) DIV(IN1 := 0.4, IN2 := CAP_TANQUE, OUT => r_tmp) MUL(IN1 := r_tmp, IN2 := 100.0, OUT => r_tmp) SUB(IN1 := NivelAgua, IN2 := r_tmp, OUT => NivelAgua);
  |e_dosifica| |tick| |V_Fresa| ADD(IN1 := dos_fruta, IN2 := 0.1, OUT => dos_fruta) DIV(IN1 := 0.1, IN2 := CAP_TOLVA, OUT => r_tmp) MUL(IN1 := r_tmp, IN2 := 100.0, OUT => r_tmp) SUB(IN1 := NivelFresa, IN2 := r_tmp, OUT => NivelFresa);
  |e_dosifica| |tick| |V_Mango| ADD(IN1 := dos_fruta, IN2 := 0.1, OUT => dos_fruta) DIV(IN1 := 0.1, IN2 := CAP_TOLVA, OUT => r_tmp) MUL(IN1 := r_tmp, IN2 := 100.0, OUT => r_tmp) SUB(IN1 := NivelMango, IN2 := r_tmp, OUT => NivelMango);
  |e_dosifica| |tick| |V_Pina| ADD(IN1 := dos_fruta, IN2 := 0.1, OUT => dos_fruta) DIV(IN1 := 0.1, IN2 := CAP_TOLVA, OUT => r_tmp) MUL(IN1 := r_tmp, IN2 := 100.0, OUT => r_tmp) SUB(IN1 := NivelPina, IN2 := r_tmp, OUT => NivelPina);
  |e_dosifica| |tick| |V_Proteina| ADD(IN1 := dos_supl, IN2 := 0.05, OUT => dos_supl) DIV(IN1 := 0.05, IN2 := CAP_TOLVA, OUT => r_tmp) MUL(IN1 := r_tmp, IN2 := 100.0, OUT => r_tmp) SUB(IN1 := NivelProteina, IN2 := r_tmp, OUT => NivelProteina);
  |e_dosifica| |tick| |V_Vitaminas| ADD(IN1 := dos_supl, IN2 := 0.05, OUT => dos_supl) DIV(IN1 := 0.05, IN2 := CAP_TOLVA, OUT => r_tmp) MUL(IN1 := r_tmp, IN2 := 100.0, OUT => r_tmp) SUB(IN1 := NivelVitaminas, IN2 := r_tmp, OUT => NivelVitaminas);
  |e_dosifica| ADD(IN1 := dos_base, IN2 := dos_fruta, OUT => r_tmp) ADD(IN1 := r_tmp, IN2 := dos_supl, OUT => vol_mezclador);
  (* Todo dosificado: cierra las valvulas y pasa a mezclar *)
  GE(IN1 := dos_base, IN2 := obj_base, OUT) (c_ok_base);
  GE(IN1 := dos_fruta, IN2 := obj_fruta, OUT) (c_ok_fruta);
  GE(IN1 := dos_supl, IN2 := obj_supl, OUT) (c_ok_supl);
  |e_dosifica| |c_ok_base| |c_ok_fruta| |c_ok_supl| [(R V_Leche), (R V_Agua), (R V_Fresa), (R V_Mango), (R V_Pina), (R V_Proteina), (R V_Vitaminas), MOVE(IN := 2, OUT => estado)];

  (* Estado 2: MEZCLANDO con el agitador durante 6 s *)
  |e_mezcla| (S Agitador);
  |e_mezcla| |t_mezcla.Q| [(R Agitador), MOVE(IN := 3, OUT => estado)];

  (* Estado 3: EMBOTELLANDO hasta llenar el lote *)
  GE(IN1 := llenas_lote, IN2 := lote_actual, OUT) |e_embotella| MOVE(IN := 4, OUT => estado);

  (* Estado 4: VACIANDO. Siguiente base pendiente, o fin de lote *)
  |e_vacia| MOVE(IN := 0.0, OUT => vol_mezclador);
  |e_vacia| [|pend_leche|, |pend_agua|] MOVE(IN := 10, OUT => estado);
  |e_vacia| |/pend_leche| |/pend_agua| MOVE(IN := 5, OUT => estado);

  (* Temporizador de mezcla *)
  EQ(IN1 := estado, IN2 := 2, OUT) t_mezcla(IN, PT := T#6s);

  (* ===== FASE 2: MEDICION Y EMBOTELLADO ===== *)
  (* Mientras llena: caudal FT-101 en L/min, presion PT-101 en bar y el mezclador se vacia *)
  |LL_Llenando| (V_Salida);
  |LL_Llenando| DIV(IN1 := VOL_BOTELLA, IN2 := T_LLENADO, OUT => r_tmp) MUL(IN1 := r_tmp, IN2 := 60.0, OUT => q) MOVE(IN := q, OUT => FT101_Caudal) MUL(IN1 := 0.5, IN2 := vol_mezclador, OUT => r_tmp) DIV(IN1 := r_tmp, IN2 := CAP_MEZCLADOR, OUT => r_tmp) ADD(IN1 := 1.2, IN2 := r_tmp, OUT => PT101_Presion);
  |LL_Llenando| |tick| DIV(IN1 := VOL_BOTELLA, IN2 := T_LLENADO, OUT => r_tmp) MUL(IN1 := r_tmp, IN2 := 0.1, OUT => r_tmp) SUB(IN1 := vol_mezclador, IN2 := r_tmp, OUT => vol_mezclador);
  LT(IN1 := vol_mezclador, IN2 := 0.0, OUT) |LL_Llenando| |tick| MOVE(IN := 0.0, OUT => vol_mezclador);
  (* Sin llenar: caudal cero y presion de reposo *)
  |/LL_Llenando| MOVE(IN := 0.0, OUT => FT101_Caudal) MUL(IN1 := 0.5, IN2 := vol_mezclador, OUT => r_tmp) DIV(IN1 := r_tmp, IN2 := CAP_MEZCLADOR, OUT => r_tmp) ADD(IN1 := 0.2, IN2 := r_tmp, OUT => PT101_Presion);
  DIV(IN1 := vol_mezclador, IN2 := CAP_MEZCLADOR, OUT => r_tmp) MUL(IN1 := r_tmp, IN2 := 100.0, OUT => NivelMezclador);

  (* Linea en marcha y baliza: 1 verde en marcha, 2 ambar fin de lote, 4 rojo error *)
  EQ(IN1 := estado, IN2 := 0, OUT) (c_est0);
  EQ(IN1 := estado, IN2 := 3, OUT) (c_est3);
  EQ(IN1 := estado, IN2 := 5, OUT) (c_est5);
  EQ(IN1 := estado, IN2 := 6, OUT) (c_est6);
  |/c_est0| |/c_est6| (linea);
  MOVE(IN := 0, OUT => Baliza);
  |linea| |/c_est5| MOVE(IN := 1, OUT => Baliza);
  |c_est5| MOVE(IN := 2, OUT => Baliza);
  |c_est6| MOVE(IN := 4, OUT => Baliza);
  |linea| (C101_Marcha);

  (* Alimentador: una botella vacia cada 6 s mientras falten botellas del lote y quepa en la caja en curso *)
  MUL(IN1 := lib_leche, IN2 := CAP_LECHE, OUT => i_tmp) SUB(IN1 := disp_leche, IN2 := i_tmp, OUT => i_tmp);
  LT(IN1 := i_tmp, IN2 := CAP_LECHE, OUT) (c_cabe_leche);
  MUL(IN1 := lib_agua, IN2 := CAP_AGUA, OUT => i_tmp) SUB(IN1 := disp_agua, IN2 := i_tmp, OUT => i_tmp);
  LT(IN1 := i_tmp, IN2 := CAP_AGUA, OUT) (c_cabe_agua);
  [|c_base_leche| |c_cabe_leche|, |/c_base_leche| |c_cabe_agua|] (puede_dispensar);
  LT(IN1 := dispensadas_lote, IN2 := lote_actual, OUT) (c_faltan_botellas);
  |c_est3| |c_faltan_botellas| |puede_dispensar| |/AlimentarBotella| t_dispensar(IN, PT := T#6s);
  |t_dispensar.Q| [(S AlimentarBotella), MOVE(IN := BotellasDispensadas, OUT => disp_previas)];
  GT(IN1 := BotellasDispensadas, IN2 := disp_previas, OUT) |AlimentarBotella| (c_salio_botella);
  |c_salio_botella| [(R AlimentarBotella), ADD(IN1 := dispensadas_lote, IN2 := 1, OUT => dispensadas_lote)];
  |c_salio_botella| |c_base_leche| ADD(IN1 := disp_leche, IN2 := 1, OUT => disp_leche);
  |c_salio_botella| |/c_base_leche| ADD(IN1 := disp_agua, IN2 := 1, OUT => disp_agua);

  (* Estacion de llenado: tope arriba, botella asentada, llenar, liberar *)
  EQ(IN1 := st_ll, IN2 := 0, OUT) |SensorLlenado| t_asentar_ll(IN, PT := T#400ms);
  EQ(IN1 := st_ll, IN2 := 2, OUT) |/SensorLlenado| t_libre_ll(IN, PT := T#300ms);
  MOVE(IN := st_ll, OUT => ll_ahora);
  EQ(IN1 := ll_ahora, IN2 := 0, OUT) (ll_espera);
  EQ(IN1 := ll_ahora, IN2 := 1, OUT) (ll_en_llenado);
  EQ(IN1 := ll_ahora, IN2 := 2, OUT) (ll_libera);
  |ll_espera| [(S TopeLlenado), (R LL_Llenar)];
  (* Botella asentada: tipo y codigo de producto (base x100 + frutas x10 + suplementos) *)
  |ll_espera| |t_asentar_ll.Q| |c_est3| (c_llenar);
  |c_llenar| MOVE(IN := base_actual, OUT => LL_Tipo) MUL(IN1 := base_actual, IN2 := 100, OUT => i_tmp) MUL(IN1 := frutas_seleccionadas, IN2 := 10, OUT => i_tmp2) ADD(IN1 := i_tmp, IN2 := i_tmp2, OUT => i_tmp) ADD(IN1 := i_tmp, IN2 := suplementos_seleccionados, OUT => LL_Codigo) MOVE(IN := 1, OUT => st_ll);
  |ll_en_llenado| (S LL_Llenar);
  |ll_en_llenado| |LL_Lleno| (c_lleno);
  |c_lleno| [(R LL_Llenar), (R TopeLlenado), ADD(IN1 := llenas_lote, IN2 := 1, OUT => llenas_lote), MOVE(IN := 2, OUT => st_ll)];
  |c_lleno| |c_base_leche| ADD(IN1 := llenas_leche, IN2 := 1, OUT => llenas_leche);
  |c_lleno| |/c_base_leche| ADD(IN1 := llenas_agua, IN2 := 1, OUT => llenas_agua);
  |ll_libera| (R TopeLlenado);
  |ll_libera| |t_libre_ll.Q| MOVE(IN := 0, OUT => st_ll);

  (* ===== FASE 3: LECTURA Y ETIQUETADO ===== *)
  |Lector_Lectura| lectura(CLK);
  |lectura.Q| MOVE(IN := Lector_Codigo, OUT => ultimo_codigo_leido);
  EQ(IN1 := st_et, IN2 := 0, OUT) |SensorEtiqueta| t_asentar_et(IN, PT := T#400ms);
  EQ(IN1 := st_et, IN2 := 2, OUT) |/SensorEtiqueta| t_libre_et(IN, PT := T#300ms);
  MOVE(IN := st_et, OUT => et_ahora);
  EQ(IN1 := et_ahora, IN2 := 0, OUT) (et_espera);
  EQ(IN1 := et_ahora, IN2 := 1, OUT) (et_etiquetando);
  EQ(IN1 := et_ahora, IN2 := 2, OUT) (et_libera);
  |et_espera| [(S TopeEtiqueta), (R ET_Etiquetar)];
  |et_espera| |t_asentar_et.Q| MOVE(IN := 1, OUT => st_et);
  |et_etiquetando| (S ET_Etiquetar);
  |et_etiquetando| |ET_Hecho| (c_etiquetada);
  EQ(IN1 := ET_Tipo, IN2 := 1, OUT) (c_et_leche);
  EQ(IN1 := ET_Tipo, IN2 := 2, OUT) (c_et_agua);
  |c_etiquetada| (R ET_Etiquetar);
  |c_etiquetada| |c_et_leche| ADD(IN1 := etiquetadas_leche, IN2 := 1, OUT => etiquetadas_leche);
  |c_etiquetada| |c_et_agua| ADD(IN1 := etiquetadas_agua, IN2 := 1, OUT => etiquetadas_agua);
  (* El tipo leido de la botella viaja con ella en una cola de 16 hasta la clasificacion *)
  |c_etiquetada| MOVE(IN := ET_Tipo, OUT => cola[cola_in]) ADD(IN1 := cola_in, IN2 := 1, OUT => i_tmp) MOD(IN1 := i_tmp, IN2 := 16, OUT => cola_in) MOVE(IN := 2, OUT => st_et);
  |et_libera| (R TopeEtiqueta);
  |et_libera| |t_libre_et.Q| MOVE(IN := 0, OUT => st_et);

  (* ===== FASE 4: CLASIFICACION Y ENCAJONADO. La encajonadora deja cada botella de pie en su caja ===== *)
  |SensorClasif| f_clasif(CLK);
  |f_clasif.Q| ADD(IN1 := pend_dv, IN2 := 1, OUT => pend_dv);
  GT(IN1 := pend_dv, IN2 := 0, OUT) (c_hay_pend);
  EQ(IN1 := st_dv, IN2 := 0, OUT) |c_hay_pend| t_asentar_dv(IN, PT := T#3500ms);
  MOVE(IN := st_dv, OUT => dv_ahora);
  EQ(IN1 := dv_ahora, IN2 := 0, OUT) (dv_espera);
  EQ(IN1 := dv_ahora, IN2 := 1, OUT) (dv_lleva);
  |dv_espera| [(S TopeClasif), (R EL_Tomar)];
  (* Botella asentada en el tope y encajonadora lista: saca su tipo de la cola *)
  NE(IN1 := cola_in, IN2 := cola_out, OUT) |dv_espera| |t_asentar_dv.Q| |EL_Listo| (c_toma);
  |c_toma| MOVE(IN := cola[cola_out], OUT => tipo_dv);
  EQ(IN1 := tipo_dv, IN2 := 1, OUT) (c_dv_leche);
  EQ(IN1 := tipo_dv, IN2 := 2, OUT) (c_dv_agua);
  EQ(IN1 := st_cl, IN2 := 2, OUT) (c_cl_recibe);
  EQ(IN1 := st_ca, IN2 := 2, OUT) (c_ca_recibe);
  LT(IN1 := botellas_caja_leche, IN2 := CAP_LECHE, OUT) (c_cl_hueco);
  LT(IN1 := botellas_caja_agua, IN2 := CAP_AGUA, OUT) (c_ca_hueco);
  (* Solo si su caja esta en posicion y tiene hueco: el destino y el hueco van a la encajonadora *)
  |c_toma| |c_dv_leche| |c_cl_recibe| |c_cl_hueco| (c_a_leche);
  |c_toma| |/c_a_leche| |c_dv_agua| |c_ca_recibe| |c_ca_hueco| (c_a_agua);
  |c_a_leche| MOVE(IN := 1, OUT => EL_Destino) MOVE(IN := botellas_caja_leche, OUT => EL_Slot) MOVE(IN := 1, OUT => st_dv);
  |c_a_agua| MOVE(IN := 2, OUT => EL_Destino) MOVE(IN := botellas_caja_agua, OUT => EL_Slot) MOVE(IN := 1, OUT => st_dv);
  (* La encajonadora la lleva; cuenta en la caja cuando la deja *)
  |dv_lleva| (S EL_Tomar);
  |dv_lleva| |EL_Hecho| (c_dejada);
  |c_dejada| (R EL_Tomar);
  |c_dejada| |c_dv_leche| ADD(IN1 := botellas_caja_leche, IN2 := 1, OUT => botellas_caja_leche);
  |c_dejada| |/c_dv_leche| ADD(IN1 := botellas_caja_agua, IN2 := 1, OUT => botellas_caja_agua);
  |c_dejada| ADD(IN1 := cola_out, IN2 := 1, OUT => i_tmp) MOD(IN1 := i_tmp, IN2 := 16, OUT => cola_out) SUB(IN1 := pend_dv, IN2 := 1, OUT => pend_dv) MOVE(IN := 0, OUT => st_dv);

  (* ===== FASE 4: CAJAS. Una caja sale solo llena: 4 de leche, 6 de agua ===== *)
  |linea| [(CL_Marcha), (CA_Marcha)];
  (* Caja de leche *)
  EQ(IN1 := st_cl, IN2 := 3, OUT) |CajaLecheEnPosicion| t_pos_cl(IN, PT := T#1500ms);
  EQ(IN1 := st_cl, IN2 := 4, OUT) |/CajaLecheEnPosicion| t_sal_cl(IN, PT := T#3500ms);
  MOVE(IN := st_cl, OUT => cl_ahora);
  EQ(IN1 := cl_ahora, IN2 := 0, OUT) (cl_sin_caja);
  EQ(IN1 := cl_ahora, IN2 := 1, OUT) (cl_pide);
  EQ(IN1 := cl_ahora, IN2 := 3, OUT) (cl_viaja);
  EQ(IN1 := cl_ahora, IN2 := 2, OUT) (cl_recibe);
  EQ(IN1 := cl_ahora, IN2 := 4, OUT) (cl_sale);
  (* Sin caja: pide una si quedan botellas de leche por encajonar *)
  |cl_sin_caja| [(S TopeCajaLeche), (R AlimentarCajaLeche)];
  ADD(IN1 := lote_leche_run, IN2 := base_leche, OUT => i_tmp) MUL(IN1 := lib_leche, IN2 := CAP_LECHE, OUT => i_tmp2);
  GT(IN1 := i_tmp, IN2 := i_tmp2, OUT) |cl_sin_caja| |linea| MOVE(IN := CajasLecheDispensadas, OUT => cl_prev) MOVE(IN := 1, OUT => st_cl);
  |cl_pide| (S AlimentarCajaLeche);
  GT(IN1 := CajasLecheDispensadas, IN2 := cl_prev, OUT) |cl_pide| [(R AlimentarCajaLeche), MOVE(IN := 3, OUT => st_cl)];
  |cl_viaja| |t_pos_cl.Q| MOVE(IN := 2, OUT => st_cl);
  GE(IN1 := botellas_caja_leche, IN2 := CAP_LECHE, OUT) |cl_recibe| MOVE(IN := 4, OUT => st_cl);
  (* Llena: baja el tope y la caja sale hacia el colector *)
  |cl_sale| (R TopeCajaLeche);
  |cl_sale| |t_sal_cl.Q| [(S TopeCajaLeche), MOVE(IN := 0, OUT => botellas_caja_leche), ADD(IN1 := lib_leche, IN2 := 1, OUT => lib_leche), MOVE(IN := 0, OUT => st_cl)];
  (* Caja de agua *)
  EQ(IN1 := st_ca, IN2 := 3, OUT) |CajaAguaEnPosicion| t_pos_ca(IN, PT := T#1500ms);
  EQ(IN1 := st_ca, IN2 := 4, OUT) |/CajaAguaEnPosicion| t_sal_ca(IN, PT := T#3500ms);
  MOVE(IN := st_ca, OUT => ca_ahora);
  EQ(IN1 := ca_ahora, IN2 := 0, OUT) (ca_sin_caja);
  EQ(IN1 := ca_ahora, IN2 := 1, OUT) (ca_pide);
  EQ(IN1 := ca_ahora, IN2 := 3, OUT) (ca_viaja);
  EQ(IN1 := ca_ahora, IN2 := 2, OUT) (ca_recibe);
  EQ(IN1 := ca_ahora, IN2 := 4, OUT) (ca_sale);
  |ca_sin_caja| [(S TopeCajaAgua), (R AlimentarCajaAgua)];
  ADD(IN1 := lote_agua_run, IN2 := base_agua, OUT => i_tmp) MUL(IN1 := lib_agua, IN2 := CAP_AGUA, OUT => i_tmp2);
  GT(IN1 := i_tmp, IN2 := i_tmp2, OUT) |ca_sin_caja| |linea| MOVE(IN := CajasAguaDispensadas, OUT => ca_prev) MOVE(IN := 1, OUT => st_ca);
  |ca_pide| (S AlimentarCajaAgua);
  GT(IN1 := CajasAguaDispensadas, IN2 := ca_prev, OUT) |ca_pide| [(R AlimentarCajaAgua), MOVE(IN := 3, OUT => st_ca)];
  |ca_viaja| |t_pos_ca.Q| MOVE(IN := 2, OUT => st_ca);
  GE(IN1 := botellas_caja_agua, IN2 := CAP_AGUA, OUT) |ca_recibe| MOVE(IN := 4, OUT => st_ca);
  |ca_sale| (R TopeCajaAgua);
  |ca_sale| |t_sal_ca.Q| [(S TopeCajaAgua), MOVE(IN := 0, OUT => botellas_caja_agua), ADD(IN1 := lib_agua, IN2 := 1, OUT => lib_agua), MOVE(IN := 0, OUT => st_ca)];

  (* ===== FASE 5: ENVOLTURA, CONTEO Y DESPACHO ===== *)
  |linea| (EnvolvedoraHabilitada);
  MOVE(IN := st_wr, OUT => wr_ahora);
  EQ(IN1 := wr_ahora, IN2 := 0, OUT) (wr_espera);
  EQ(IN1 := wr_ahora, IN2 := 1, OUT) (wr_envuelve);
  EQ(IN1 := wr_ahora, IN2 := 2, OUT) (wr_sale);
  (* El colector corre hasta que una caja corta el haz de la estacion *)
  |wr_espera| [MOVE(IN := linea, OUT => CC_Marcha), (R Envolver)];
  |wr_espera| |CajaEnEnvolvedora| MOVE(IN := 1, OUT => st_wr);
  (* Caja centrada bajo el brazo: envolver con film *)
  |wr_envuelve| [(R CC_Marcha), (S Envolver)];
  |wr_envuelve| |Envuelto| [(R Envolver), MOVE(IN := 2, OUT => st_wr)];
  (* Envuelta: sigue hacia la recogida del robot *)
  |wr_sale| MOVE(IN := linea, OUT => CC_Marcha);
  |wr_sale| |/CajaEnEnvolvedora| MOVE(IN := 0, OUT => st_wr);
  (* Conteo por color, una vez por caja: el sensor debe ver vacio 0.5 s antes de contar otra *)
  EQ(IN1 := ColorCaja, IN2 := 0, OUT) t_sin_color(IN, PT := T#500ms);
  |t_sin_color.Q| (S color_armado);
  NE(IN1 := ColorCaja, IN2 := 0, OUT) |color_armado| (c_color_nuevo);
  EQ(IN1 := ColorCaja, IN2 := 1, OUT) (c_color_leche);
  EQ(IN1 := ColorCaja, IN2 := 2, OUT) (c_color_agua);
  (* Solo cuenta una caja que salio llena de su puesto: una lectura falsa no inventa cajas *)
  LT(IN1 := cajas_leche_completadas, IN2 := lib_leche, OUT) (c_cl_pendiente);
  LT(IN1 := cajas_agua_completadas, IN2 := lib_agua, OUT) (c_ca_pendiente);
  |c_color_nuevo| |c_color_leche| |c_cl_pendiente| ADD(IN1 := cajas_leche_completadas, IN2 := 1, OUT => cajas_leche_completadas);
  |c_color_nuevo| |c_color_agua| |c_ca_pendiente| ADD(IN1 := cajas_agua_completadas, IN2 := 1, OUT => cajas_agua_completadas);
  |c_color_nuevo| (R color_armado);

  (* ===== FASE 6: PALETIZADO Y LINEA DE PALETS ===== *)
  (* El robot R-601 deja cada caja envuelta en un hueco del palet; con dos cajas, o la ultima del lote, el palet sale al muelle *)
  MOVE(IN := TRUE, OUT => TopeRecogida);
  |linea| (RB_Habilitar);
  |CajaEnRecogida| t_caja_rec(IN, PT := T#1s);
  EQ(IN1 := st_pl, IN2 := 3, OUT) |/PaletEnCarga| t_salida_pl(IN, PT := T#2s);
  MOVE(IN := st_pl, OUT => pl_ahora);
  EQ(IN1 := pl_ahora, IN2 := 0, OUT) (pl_sin_palet);
  EQ(IN1 := pl_ahora, IN2 := 1, OUT) (pl_llega);
  EQ(IN1 := pl_ahora, IN2 := 2, OUT) (pl_carga);
  EQ(IN1 := pl_ahora, IN2 := 3, OUT) (pl_sale);
  (* Sin palet en carga: la linea corre (un palet cargado puede ir camino del muelle) *)
  |pl_sin_palet| [MOVE(IN := linea, OUT => CP_Marcha), (R PL_Dispensar)];
  LT(IN1 := paletizadas_lote, IN2 := esperadas_lote, OUT) |pl_sin_palet| |linea| (c_falta_palet);
  |c_falta_palet| |PaletEnCarga| MOVE(IN := 2, OUT => st_pl);
  (* Bahia vacia: el dispensador baja un palet *)
  |c_falta_palet| |/PaletEnCarga| |/PL_Ocupado| [|/PL_EnBahia| (S PL_Dispensar), MOVE(IN := 1, OUT => st_pl)];
  (* El palet baja del almacen y rueda hasta el sensor de carga; quieta mientras las horquillas trabajan *)
  |pl_llega| |PL_Ocupado| (R PL_Dispensar);
  |linea| |/PL_Ocupado| (c_cp_libre);
  |pl_llega| MOVE(IN := c_cp_libre, OUT => CP_Marcha);
  |pl_llega| |PaletEnCarga| [(R CP_Marcha), (R PL_Dispensar), MOVE(IN := 2, OUT => st_pl)];
  (* En carga: quieta mientras el robot deja las cajas *)
  |pl_carga| (R CP_Marcha);
  EQ(IN1 := st_rb, IN2 := 0, OUT) (c_rb_reposo);
  GT(IN1 := cajas_en_palet, IN2 := 0, OUT) (c_palet_con_cajas);
  GE(IN1 := cajas_en_palet, IN2 := CAP_PALET, OUT) (c_palet_lleno);
  GE(IN1 := paletizadas_lote, IN2 := esperadas_lote, OUT) (c_lote_paletizado);
  |pl_carga| |c_rb_reposo| |c_palet_con_cajas| [|c_palet_lleno|, |c_lote_paletizado|] MOVE(IN := 3, OUT => st_pl);
  (* Cargado: sale hacia el muelle *)
  |pl_sale| (S CP_Marcha);
  |pl_sale| |t_salida_pl.Q| ADD(IN1 := palets_despachados, IN2 := 1, OUT => palets_despachados) MOVE(IN := 0, OUT => cajas_en_palet) MOVE(IN := 0, OUT => st_pl);

  (* Robot: espera una caja en recogida (de color conocido) y un palet en carga con hueco libre *)
  MOVE(IN := st_rb, OUT => rb_ahora);
  EQ(IN1 := rb_ahora, IN2 := 0, OUT) (rb_espera);
  EQ(IN1 := rb_ahora, IN2 := 1, OUT) (rb_arranca);
  EQ(IN1 := rb_ahora, IN2 := 2, OUT) (rb_trabaja);
  |rb_espera| (R RB_Ejecutar);
  [EQ(IN1 := ColorRecogida, IN2 := 1, OUT), EQ(IN1 := ColorRecogida, IN2 := 2, OUT)] (c_color_valido);
  EQ(IN1 := st_pl, IN2 := 2, OUT) (c_palet_en_carga);
  LT(IN1 := cajas_en_palet, IN2 := CAP_PALET, OUT) (c_hueco_libre);
  |rb_espera| |t_caja_rec.Q| |c_color_valido| |c_palet_en_carga| |RB_Listo| |c_hueco_libre| (c_rb_toma);
  (* Job = (color - 1) x 2 + hueco: 1-2 caja de leche al hueco 1-2, 3-4 caja de agua *)
  |c_rb_toma| SUB(IN1 := ColorRecogida, IN2 := 1, OUT => i_tmp) MUL(IN1 := i_tmp, IN2 := 2, OUT => i_tmp) ADD(IN1 := i_tmp, IN2 := cajas_en_palet, OUT => i_tmp) ADD(IN1 := i_tmp, IN2 := 1, OUT => RB_Job) MOVE(IN := 1, OUT => st_rb);
  |c_rb_toma| (S RB_Ejecutar);
  (* Flanco dado: el robot arranca el job *)
  |rb_arranca| (S RB_Ejecutar);
  |rb_arranca| |/RB_Listo| MOVE(IN := 2, OUT => st_rb);
  (* Toma, gira, deja y vuelve a reposo: cuenta la caja en el palet *)
  |rb_trabaja| (R RB_Ejecutar);
  |rb_trabaja| |RB_Listo| ADD(IN1 := cajas_en_palet, IN2 := 1, OUT => cajas_en_palet) ADD(IN1 := cajas_paletizadas, IN2 := 1, OUT => cajas_paletizadas) ADD(IN1 := paletizadas_lote, IN2 := 1, OUT => paletizadas_lote) MOVE(IN := 0, OUT => st_rb);
END_LADDER
END_PROGRAM
