// =============================================================================
// control-bici — Control remoto BLE para manillar (con batería LiPo)
// Solo geometría: piezas + vista de ensamble. Las camas de impresión las arma
// la orden (scripts/, METODO.md §6), no este archivo.
//
// Export de una pieza:
//   python scripts/export.py proyectos/control-bici/productos/control-bici/control_bici.scad \
//       -D vista=pieza -D pieza=tapa -o proyectos/control-bici/productos/control-bici/stl/tapa_v1.3.stl
// =============================================================================

// 1. Imports ------------------------------------------------------------------
include <BOSL2/std.scad>
include <../../proceso/perfiles.scad>
use <../../comun/carcasa_inclinada.scad>
use <../../comun/keycap.scad>
use <../../comun/montura_manillar.scad>
use <../../comun/esp32_c3.scad>
use <../../comun/lipo_402030.scad>
use <../../comun/switch_6x6.scad>

// 2. Customizer ---------------------------------------------------------------
/* [Vista] */
// Qué mostrar: ensamble para diseñar, o una pieza sola apoyada en Z = 0 para exportar
vista = "ensamblado"; // [ensamblado, pieza]
// Pieza a mostrar/exportar en vista "pieza"
pieza = "carcasa"; // [carcasa, tapa, bandeja, keycap, montura]
// Mostrar la tapa y los keycaps en el ensamble
ver_tapa = true;
// Cortar el ensamble a la mitad (plano X = 0)
ver_corte_mitad = false;
// Mostrar electrónica de referencia (fantasma) en el ensamble
ver_electronica = false;

/* [Perfil de impresión] */
// Perfil de tolerancias (lib/perfiles.scad)
perfil_material = "PLA_04"; // [PLA_04, PETG_04, ASA_04, TPU_04]

/* [Componentes] */
// Placa de control (las medidas salen de su ficha técnica en comun/)
placa = "esp32-c3-supermini"; // [esp32-c3-supermini]
// Batería
bateria = "lipo-402030"; // [lipo-402030]
// Pulsadores
pulsador = "tactil-6x6"; // [tactil-6x6]

/* [Carcasa] */
// Espacio libre por lado alrededor de batería/PCB en mm
holgura_interna = 2.0; // [0.5:0.1:5]
// Largo interno extra para la zona de los 3 pulsadores en mm
largo_extra_botones = 12.0; // [0:0.5:30]
// Espesor de pared en mm (>= 5 perímetros con boquilla 0.4)
espesor_pared = 2.2; // [1.2:0.2:4]
// Espesor de piso en mm (1.8 canal cola de milano + 1.4 sólido)
espesor_piso = 3.2; // [2:0.2:6]
// Radio de las esquinas verticales en mm
radio_borde = 4.0; // [1:0.5:8]

/* [Ergonomía] */
// Altura en Y- (lado del ciclista) en mm
alto_frente = 16.0; // [8:0.5:30]
// Altura en Y+ (lado hacia adelante) en mm
alto_atras = 23.0; // [10:0.5:35]

/* [Puerto USB-C] */
// Holgura del calado a cada lado del conector en mm
usbc_holgura_lateral = 0.75; // [0:0.05:2]
// Holgura del calado debajo del conector en mm
usbc_holgura_abajo = 1.5; // [0:0.1:3]
// Holgura del calado encima del conector en mm
usbc_holgura_arriba = 0.3; // [0:0.1:3]
// Radio de las esquinas del calado en mm
usbc_radio = 1.5; // [0.5:0.1:3]

/* [Tapa y snap-fit] */
// Espesor de la tapa en mm
espesor_tapa = 2.0; // [1.2:0.2:4]
// Profundidad del labio guía que entra en la carcasa en mm
alto_labio = 3.0; // [1.5:0.1:6]
// Espesor del labio en mm
espesor_labio = 1.4; // [0.8:0.2:3]
// Saliente del diente snap-fit en mm
snap_saliente = 0.6; // [0.2:0.1:1.5]
// Largo del diente snap-fit en mm
snap_largo = 8.0; // [3:0.5:20]
// Altura del centro del diente medida desde el borde del labio en mm
snap_z_desde_borde = 1.1; // [0.6:0.1:2.5]

/* [Botones] */
// Separación entre pulsadores en mm
btn_paso_y = 11.5; // [8:0.5:20]
// Desplazamiento de la botonera hacia atrás (Y+ de la tapa) en mm
btn_y_centro = 3.0; // [-10:0.5:10]
// Diámetro del orificio en la tapa en mm
btn_orificio_d = 7.2; // [4:0.1:12]
// Cuánto sobresale el keycap por encima de la tapa en mm
keycap_saliente = 1.2; // [0:0.1:4]
// Espesor del ala anti-escape del keycap en mm
keycap_ala_h = 1.4; // [0.8:0.1:3]
// Diámetro extra del ala respecto del orificio en mm
keycap_ala_extra = 2.4; // [1:0.2:5]
// Profundidad del rebaje que centra el vástago en mm
keycap_rebaje_prof = 0.8; // [0.4:0.1:2]
// Luz libre entre el ala del keycap y el cuerpo del switch en mm
keycap_luz_switch = 0.5; // [0:0.1:2]

/* [Bandeja porta-switches] */
// Piso de la bandeja bajo cada switch en mm
bandeja_piso_h = 1.2; // [0.8:0.2:3]
// Altura del bolsillo que abraza el cuerpo del switch en mm
bandeja_pared_h = 2.0; // [1:0.2:4]
// Ancho de la bandeja en mm (debe calzar en el ancho interno)
bandeja_ancho = 23.4; // [15:0.1:35]
// Largo extra de la bandeja más allá de los switches en mm
bandeja_margen = 8.0; // [4:0.5:16]

/* [Montura al manillar] */
// Diámetro del manillar en mm (22.2 zona de puños · 31.8 cerca del stem)
d_manillar = 22.2; // [22.2, 25.4, 31.8]
// Largo de la montura en mm
montura_largo = 32.0; // [20:1:50]
// Ancho superior del trapecio cola de milano en mm
dovetail_ancho = 11.0; // [6:0.5:16]
// Alto de la cola de milano en mm
dovetail_alto = 1.8; // [1:0.1:3]
// Juego vertical del riel macho (recorte del techo) en mm
riel_recorte = 0.15; // [0:0.05:0.5]
// Ancho de la ranura para precinto en mm
precinto_ancho = 4.8; // [2:0.2:8]
// Alto de la ranura para precinto en mm
precinto_alto = 2.2; // [1:0.2:4]

/* [Calidad de malla] */
$fn = 48; // [24:8:128]

// 3. Hidden -------------------------------------------------------------------
/* [Hidden] */
// Versiones (METODO.md §3). Producto = composición de piezas.
version          = "1.3.1";
version_carcasa  = "1.3.1";
version_tapa     = "1.3.1";
version_bandeja  = "1.3.1";
version_keycap   = "1.3.1";
version_montura  = "1.3.1";

// Constantes de diseño
luz_sobre_bateria      = 1.0;  // Separación vertical entre LiPo y PCB
margen_bateria_frente  = 1.5;  // Distancia de la LiPo a la pared frontal interna
tope_bat_alto          = 2.0;  // Topes de la LiPo en el piso
tope_bat_espesor       = 1.6;
tope_bat_largo_frac    = 0.65; // Fracción del largo de la LiPo que cubren los topes laterales
tope_bat_frente_frac   = 0.6;  // Fracción del ancho de la LiPo que cubre el tope frontal
tope_bat_redondeo      = 0.5;
riel_solapa            = 1.2;  // Escalón que entra bajo el borde del PCB
riel_alto_guia         = 1.8;  // Pared lateral que evita que el PCB deslice en X
tope_pcb_espesor       = 1.6;  // Topes frontales del PCB (sobre los rieles)
tope_pcb_extension     = 1.5;  // Cuánto avanzan los topes desde el riel hacia el centro
tope_pcb_bajada        = 0.8;  // Bajada bajo z_base_pcb (= chaflán de apoyo sin soportes)
inset_pernos_x         = 1.8;  // Pernos de la bandeja: distancia a la pared interna
inset_pernos_y         = 3.0;  // Pernos de la bandeja: distancia al extremo de la bandeja
espesor_cresta_montura = 4.5;  // Material de la montura sobre la cresta del manillar

// Componentes elegidos → fichas técnicas (struct). Las medidas físicas no se editan acá.
function placa_specs(n) = n == "esp32-c3-supermini" ? esp32_c3_supermini_specs() : undef;
function bateria_specs(n) = n == "lipo-402030" ? lipo_402030_specs() : undef;
function pulsador_specs(n) = n == "tactil-6x6" ? switch_6x6_specs() : undef;
pcb = placa_specs(placa);
bat = bateria_specs(bateria);
sw  = pulsador_specs(pulsador);
assert(!is_undef(pcb) && !is_undef(sw) && !is_undef(bat), "Componente sin ficha técnica");
pcb_largo     = struct_val(pcb, "largo");
pcb_ancho     = struct_val(pcb, "ancho");
bat_largo     = struct_val(bat, "largo");
bat_ancho     = struct_val(bat, "ancho");
bat_alto      = struct_val(bat, "alto");
btn_lado      = struct_val(sw, "lado");
btn_cuerpo_h  = struct_val(sw, "cuerpo_h");
btn_vastago_d = struct_val(sw, "vastago_d");
// Calado USB-C = conector de la ficha + holguras elegidas
usbc_ancho    = struct_val(pcb, "usbc_ancho") + 2 * usbc_holgura_lateral;
usbc_alto     = struct_val(pcb, "usbc_alto") + usbc_holgura_abajo + usbc_holgura_arriba;
usbc_centro_z = esp32_c3_usbc_centro_z(pcb) + (usbc_holgura_arriba - usbc_holgura_abajo) / 2;

// Derivados
holgura_pcb  = profile_holgura_deslizante(perfil_material);
holgura_tapa = profile_holgura_presion(perfil_material);
int_ancho = max(pcb_ancho, bat_ancho) + 2 * holgura_interna;
int_largo = max(pcb_largo, bat_largo) + largo_extra_botones + 2 * holgura_interna;
g = carcasa_geom(int_ancho, int_largo, espesor_pared, espesor_piso, alto_frente, alto_atras, radio_borde);
ext_ancho = struct_val(g, "ext_ancho");
ext_largo = struct_val(g, "ext_largo");

z_base_bat   = espesor_piso;
z_base_pcb   = z_base_bat + bat_alto + luz_sobre_bateria;
y_centro_pcb = int_largo / 2 - pcb_largo / 2 - holgura_pcb;
y_centro_bat = -int_largo / 2 + bat_largo / 2 + margen_bateria_frente;

bandeja_largo   = 2 * btn_paso_y + btn_lado + bandeja_margen;
x_pernos        = int_ancho / 2 - inset_pernos_x;
y_pernos        = bandeja_largo / 2 - inset_pernos_y;
// Distancia vertical del plano superior a la base de la bandeja (pila keycap + switch + piso)
descuento_bandeja = keycap_ala_h + keycap_luz_switch + btn_cuerpo_h + bandeja_piso_h;
keycap_d        = btn_orificio_d - 2 * holgura_pcb;
keycap_rebaje_d = btn_vastago_d + 2 * holgura_pcb;

// 4. Módulos del producto -------------------------------------------------------

// Topes bajos en el piso que centran la LiPo sin apretar los cables
module topes_bateria() {
    dx = bat_ancho / 2 + holgura_pcb + tope_bat_espesor / 2;
    for (sx = [-1, 1])
        translate([sx * dx, y_centro_bat, z_base_bat - $profile_eps])
            cuboid([tope_bat_espesor, bat_largo * tope_bat_largo_frac, tope_bat_alto + $profile_eps],
                   rounding = tope_bat_redondeo, edges = "Z", anchor = BOTTOM);
    translate([0, y_centro_bat - bat_largo / 2 - holgura_pcb - tope_bat_espesor / 2, z_base_bat - $profile_eps])
        cuboid([bat_ancho * tope_bat_frente_frac, tope_bat_espesor, tope_bat_alto + $profile_eps],
               rounding = tope_bat_redondeo, edges = "Z", anchor = BOTTOM);
}

// Rieles laterales desde el piso hasta z_base_pcb + topes frontales apoyados en ellos
module rieles_pcb() {
    ancho_rieles = (int_ancho - (pcb_ancho + 2 * holgura_pcb)) / 2;
    for (sx = [-1, 1]) {
        translate([sx * (int_ancho / 2 - (ancho_rieles + riel_solapa) / 2), y_centro_pcb, z_base_bat - $profile_eps])
            cuboid([ancho_rieles + riel_solapa + $profile_eps, pcb_largo, z_base_pcb - z_base_bat + $profile_eps],
                   anchor = BOTTOM);
        translate([sx * (int_ancho / 2 - ancho_rieles / 2), y_centro_pcb, z_base_pcb - $profile_eps])
            cuboid([ancho_rieles + $profile_eps, pcb_largo, riel_alto_guia + $profile_eps], anchor = BOTTOM);
    }
    y_tope = y_centro_pcb - pcb_largo / 2 - holgura_pcb - tope_pcb_espesor / 2;
    for (sx = [-1, 1])
        translate([sx * (int_ancho / 2 - (ancho_rieles + tope_pcb_extension) / 2), y_tope, z_base_pcb - tope_pcb_bajada])
            cuboid([ancho_rieles + tope_pcb_extension + $profile_eps, tope_pcb_espesor, riel_alto_guia + tope_pcb_bajada],
                   chamfer = tope_pcb_bajada, edges = [BOTTOM + (sx > 0 ? LEFT : RIGHT)], anchor = BOTTOM);
}

module carcasa() {
    difference() {
        union() {
            carcasa_hueca(g);
            topes_bateria();
            rieles_pcb();
            pilares_bandeja(g, x_pernos, y_pernos, -btn_y_centro, descuento_bandeja);
        }
        calado_usbc(g, z_base_pcb + usbc_centro_z, usbc_ancho, usbc_alto, usbc_radio);
        muescas_snap(g, snap_saliente, snap_largo, holgura_tapa, alto_labio, snap_z_desde_borde);
        canal_cola_milano(ext_largo, dovetail_ancho, dovetail_alto, holgura_pcb);
    }
}

module tapa() {
    tapa_inclinada(g, holgura_tapa, espesor_tapa, alto_labio, espesor_labio,
                   snap_saliente, snap_largo, snap_z_desde_borde,
                   btn_orificio_d, btn_paso_y, btn_y_centro);
}

module bandeja() {
    bandeja_switches(bandeja_ancho, bandeja_largo, bandeja_piso_h, bandeja_pared_h, btn_lado,
                     holgura_tapa, btn_paso_y, x_pernos, y_pernos);
}

module keycap_boton() {
    keycap(keycap_d, espesor_tapa + keycap_saliente, btn_orificio_d + keycap_ala_extra, keycap_ala_h,
           keycap_rebaje_d, keycap_rebaje_prof);
}

module montura() {
    montura_manillar(d_manillar, montura_largo, ext_ancho, dovetail_ancho, dovetail_alto,
                     precinto_ancho, precinto_alto, riel_recorte, espesor_cresta = espesor_cresta_montura);
}

// Pieza sola, apoyada en Z = 0 en su orientación de impresión
module pieza_sola(nombre) {
    if (nombre == "carcasa") carcasa();
    else if (nombre == "tapa") tapa();
    else if (nombre == "bandeja") bandeja();
    else if (nombre == "keycap") keycap_boton();
    else if (nombre == "montura") montura();
}

// Electrónica fantasma (%): dummies de comun/ dibujados desde sus fichas técnicas
module electronica_referencia() {
    %translate([0, y_centro_bat, z_base_bat])
        dummy_lipo_402030(bat);
    %translate([0, y_centro_pcb, z_base_pcb])
        dummy_esp32_c3(pcb);
    %en_plano_superior(g)
        for (i = [-1, 0, 1])
            translate([0, -btn_y_centro + i * btn_paso_y, -(keycap_ala_h + keycap_luz_switch) - btn_cuerpo_h])
                dummy_switch_6x6(sw);
}

module ensamble() {
    color("Gold") carcasa();
    color("OliveDrab")
        en_plano_superior(g)
            translate([0, -btn_y_centro, -descuento_bandeja])
                bandeja();
    if (ver_tapa) {
        color("SteelBlue") tapa_en_carcasa(g, espesor_tapa) tapa();
        // La tapa rota 180° en X: la botonera queda en -btn_y_centro
        color("OrangeRed")
            en_plano_superior(g)
                for (i = [-1, 0, 1])
                    translate([0, -btn_y_centro + i * btn_paso_y, -keycap_ala_h])
                        keycap_boton();
    }
    color("DimGray")
        montura_bajo_carcasa(d_manillar, ext_largo, montura_largo, espesor_cresta_montura)
            montura();
    if (ver_electronica) electronica_referencia();
}

// 5. Vista --------------------------------------------------------------------
if (vista == "pieza") {
    pieza_sola(pieza);
} else if (ver_corte_mitad) {
    difference() {
        ensamble();
        translate([0, -ext_largo, -(d_manillar + espesor_cresta_montura + $profile_eps)])
            cube([ext_ancho, 2 * ext_largo, alto_atras + d_manillar + 2 * espesor_cresta_montura]);
    }
} else {
    ensamble();
}
