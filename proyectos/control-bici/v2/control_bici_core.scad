// =============================================================================
// Core Paramétrico Compartido — Familia Control Remoto Bici (v2.0)
// Borrador v2 del proyecto control-bici (no es plantilla de lib/).
// Pendiente etapa 6b: importar los componentes en lugar de usar lib/ en vivo.
//
// Soporta en una sola arquitectura:
//   - Batch #3  (Inalámbrico): ESP32-C3 + LiPo 402030 + carga USB-C
//   - Batch #3b (Slim USB-C):  ESP32-C3 sin batería + canal strain relief USB
//   - Tandas homogéneas de producción (Estructura ASA/PETG vs. Membrana TPU)
// =============================================================================

include <BOSL2/std.scad>
include <../../../lib/perfiles.scad>
use <../../../lib/electronica/esp32_c3.scad>
use <../../../lib/electronica/lipo_402030.scad>
use <../../../lib/electronica/switch_6x6.scad>
use <../../../lib/fijaciones/fijaciones.scad>

/* [Preview / Customizer] */
preview_tanda        = "ensamblado"; // [ensamblado, tanda_a_estructura, tanda_b_tpu, piloto_carcasas, piloto_tpu]
preview_con_bateria  = true;
preview_strain_relief = false;
preview_alto_frente  = 15.0; // [10:0.5:25]
preview_alto_atras   = 21.0; // [12:0.5:30]

// -----------------------------------------------------------------------------
// Funciones puras compartidas (DRY: única fuente de verdad para dimensiones)
// -----------------------------------------------------------------------------
function _dims_caja(
    con_bateria     = true,
    pcb_largo       = 22.5,
    pcb_ancho       = 18.0,
    bat_largo       = 30.0,
    bat_ancho       = 20.0,
    holgura_interna = 2.0,
    largo_extra_btn = 18.0,
    espesor_pared   = 2.2
) =
    let(
        int_ancho = max(pcb_ancho, con_bateria ? bat_ancho : 0) + 2 * holgura_interna + 4.0,
        int_largo = (con_bateria ? max(pcb_largo, bat_largo) : pcb_largo) + largo_extra_btn + 2 * holgura_interna,
        ext_ancho = int_ancho + 2 * espesor_pared,
        ext_largo = int_largo + 2 * espesor_pared
    )
    [int_ancho, int_largo, ext_ancho, ext_largo];

function _postes_xy(int_ancho, int_largo, inserto_m2_od = 3.2) =
    let(
        poste_od = max(6.4, inserto_m2_od * 2.0),
        px = int_ancho / 2 - poste_od / 2 + 0.4,
        py = int_largo / 2 - poste_od / 2 + 0.4
    )
    [[-px, -py], [px, -py], [-px, py], [px, py]];

// Helper interno: cuerpo inclinado ergonómico con esquinas redondeadas apoyado en Z = 0
module _bloque_inclinado(ancho, largo, h_frente, h_atras, radio) {
    h_max = max(h_frente, h_atras);
    pendiente_ang = atan2(h_atras - h_frente, largo);
    h_media = (h_frente + h_atras) / 2;

    intersection() {
        cuboid([ancho, largo, h_max + 4], rounding = radio, edges = "Z", anchor = BOTTOM);
        // Plano de corte inclinado hacia Y- (pulgar del ciclista)
        translate([0, 0, h_media])
        rotate([pendiente_ang, 0, 0])
        cuboid([ancho + 4, largo * 1.6, h_max * 2], anchor = TOP);
    }
}

// Carcasa rígida v2.0 (Estructura ASA / PETG) con insertos M2 y canal de sello TPU
module control_bici_carcasa_v2(
    perfil_material   = "ASA_04",
    con_bateria       = true,
    con_strain_relief = false,
    alto_frente       = 15.0,
    alto_atras        = 21.0,
    espesor_pared     = 2.2,
    espesor_piso      = 3.2,
    radio_borde       = 5.0,
    pcb_largo         = 22.5,
    pcb_ancho         = 18.0,
    bat_largo         = 30.0,
    bat_ancho         = 20.0,
    holgura_interna   = 2.0,
    largo_extra_btn   = 18.0,
    btn_paso_y        = 11.0,
    dovetail_ancho    = 11.0,
    dovetail_alto     = 1.8,
    inserto_m2_od     = 3.2,
    inserto_m2_l      = 4.0
) {
    dims      = _dims_caja(con_bateria, pcb_largo, pcb_ancho, bat_largo, bat_ancho, holgura_interna, largo_extra_btn, espesor_pared);
    int_ancho = dims[0];
    int_largo = dims[1];
    ext_ancho = dims[2];
    ext_largo = dims[3];
    h_max     = max(alto_frente, alto_atras);
    postes_xy = _postes_xy(int_ancho, int_largo, inserto_m2_od);

    difference() {
        union() {
            // 1. Casco exterior orgánico inclinado
            _bloque_inclinado(ext_ancho, ext_largo, alto_frente, alto_atras, radio_borde);
        }

        // 2. Cavidad interna principal (desde espesor_piso hasta arriba)
        translate([0, 0, espesor_piso])
        cuboid(
            [int_ancho, int_largo, h_max + 2],
            rounding = max(1.5, radio_borde - espesor_pared),
            edges = "Z",
            anchor = BOTTOM
        );

        // 3. Canal cola de milano en la base (Z = 0)
        translate([0, -ext_largo * 0.1, -$profile_eps])
        prismoid(
            size1 = [dovetail_ancho + 1.2, ext_largo * 0.75],
            size2 = [dovetail_ancho, ext_largo * 0.75],
            h = dovetail_alto + $profile_eps,
            anchor = BOTTOM
        );

        // 4. Puerto USB-C o salida de cable con chicane (Y+)
        if (!con_strain_relief) {
            // Ventana USB-C directa para carga (Batch #3)
            translate([0, ext_largo / 2, espesor_piso + 3.2])
            cuboid([10.5, espesor_pared * 2 + 2 * $profile_eps, 5.2], rounding = 1.5, edges = "Y", anchor = CENTER);
        } else {
            // Ranura de salida para cable USB en Batch #3b Slim
            translate([0, ext_largo / 2, espesor_piso + 2.2])
            cuboid([4.2, espesor_pared * 2 + 2 * $profile_eps, 4.4], rounding = 1.0, edges = "Y", anchor = CENTER);
        }
    }

    // 5. Postes receptores de insertos M2 en las 4 esquinas (con penetración $profile_eps)
    for (p = postes_xy) {
        h_local = alto_frente + (alto_atras - alto_frente) * ((p[1] + ext_largo / 2) / ext_largo) - 2.2;
        translate([p[0], p[1], espesor_piso - $profile_eps])
        poste_inserto_heatset(
            h = max(5.5, h_local - espesor_piso),
            od_inserto = inserto_m2_od,
            l_inserto = inserto_m2_l
        );
    }

    // 6. Tabique interno de alivio de tensión (chicane S) para cable USB en #3b
    if (con_strain_relief) {
        translate([-3.5, int_largo / 2 - 4.5, espesor_piso - $profile_eps])
        cuboid([8.0, 2.0, 5.0 + $profile_eps], rounding = 0.6, edges = "Z", anchor = BOTTOM);

        translate([3.5, int_largo / 2 - 9.0, espesor_piso - $profile_eps])
        cuboid([8.0, 2.0, 5.0 + $profile_eps], rounding = 0.6, edges = "Z", anchor = BOTTOM);
    }
}

// Membrana única en TPU (tapa superior + 3 botones táctiles + sello perimetral)
// Se imprime plana boca abajo en Z = 0 para máxima calidad superficial sin soportes.
module control_bici_membrana_tpu_v2(
    con_bateria       = true,
    espesor_pared     = 2.2,
    radio_borde       = 5.0,
    pcb_largo         = 22.5,
    pcb_ancho         = 18.0,
    bat_largo         = 30.0,
    bat_ancho         = 20.0,
    holgura_interna   = 2.0,
    largo_extra_btn   = 18.0,
    btn_paso_y        = 11.0,
    espesor_membrana  = 0.9,  // 0.8-0.9 mm (TPU 95A) / 1.0-1.2 mm (TPU 85A)
    espesor_brida     = 1.8,
    inserto_m2_od     = 3.2,
    tornillo_m2_hole  = 2.4
) {
    dims      = _dims_caja(con_bateria, pcb_largo, pcb_ancho, bat_largo, bat_ancho, holgura_interna, largo_extra_btn, espesor_pared);
    int_ancho = dims[0];
    int_largo = dims[1];
    ext_ancho = dims[2];
    ext_largo = dims[3];
    postes_xy = _postes_xy(int_ancho, int_largo, inserto_m2_od);

    difference() {
        union() {
            // Base perimetral rígida de apoyo (brida)
            cuboid([ext_ancho, ext_largo, espesor_brida], rounding = radio_borde, edges = "Z", anchor = BOTTOM);

            // Labio perimetral de sello hacia arriba (encastra dentro de la carcasa)
            translate([0, 0, espesor_brida - $profile_eps])
            difference() {
                cuboid([int_ancho - 0.3, int_largo - 0.3, 1.2 + $profile_eps], rounding = max(1.5, radio_borde - espesor_pared), edges = "Z", anchor = BOTTOM);
                translate([0, 0, -$profile_eps])
                cuboid([int_ancho - 2.7, int_largo - 2.7, 1.2 + 3 * $profile_eps], rounding = max(1.0, radio_borde - espesor_pared - 1.2), edges = "Z", anchor = BOTTOM);
            }
        }

        // Rebaje de zona de flexión sobre los 3 switches (deja espesor_membrana en el centro)
        translate([0, -ext_largo * 0.14, espesor_membrana])
        cuboid([12.0, 2 * btn_paso_y + 10.0, espesor_brida + 2.0], rounding = 3.0, edges = "Z", anchor = BOTTOM);

        // 4 orificios pasantes para tornillos M2
        for (p = postes_xy) {
            translate([p[0], p[1], -$profile_eps])
            cyl(h = espesor_brida + 3.0, d = tornillo_m2_hole, anchor = BOTTOM);
        }
    }

    // 3 tetones actuadores internos sobre los switches 6x6 mm
    for (i = [-1 : 1]) {
        translate([0, -ext_largo * 0.14 + i * btn_paso_y, espesor_membrana - $profile_eps])
        cyl(h = 1.4 + $profile_eps, d = 3.4, chamfer2 = 0.3, anchor = BOTTOM);
    }
}

// Banda antideslizante en TPU para cuna de manillar (Batch #3 / #3b)
module control_bici_banda_manillar_tpu(
    d_manillar = 22.2,
    largo      = 30.0,
    espesor    = 1.2
) {
    ancho_arco = PI * d_manillar * 0.42;
    cuboid([ancho_arco, largo, espesor], rounding = 1.0, edges = "Z", anchor = BOTTOM);
}

// Renderizador unificado por tanda de impresión o vista ensamblada
module control_bici_render_tanda(
    tanda_export      = "ensamblado", // [ensamblado, tanda_a_estructura, tanda_b_tpu, piloto_carcasas, piloto_tpu]
    con_bateria       = true,
    con_strain_relief = false,
    alto_frente       = 15.0,
    alto_atras        = 21.0,
    filas_piloto      = 2,
    cols_piloto       = 4
) {
    if (tanda_export == "ensamblado") {
        color("#37474F", 0.85)
        control_bici_carcasa_v2(
            con_bateria = con_bateria,
            con_strain_relief = con_strain_relief,
            alto_frente = alto_frente,
            alto_atras = alto_atras
        );

        // Dummies internos de referencia
        translate([0, 10.0, 3.4])
        dummy_esp32_c3(con_usbc = !con_strain_relief);

        if (con_bateria) {
            translate([0, -6.0, 3.4])
            dummy_lipo_402030();
        }

        for (i = [-1 : 1]) {
            translate([0, -8.0 + i * 11.0, 8.2])
            dummy_switch_6x6();
        }
    } else if (tanda_export == "tanda_a_estructura") {
        control_bici_carcasa_v2(
            con_bateria = con_bateria,
            con_strain_relief = con_strain_relief,
            alto_frente = alto_frente,
            alto_atras = alto_atras
        );
    } else if (tanda_export == "tanda_b_tpu") {
        control_bici_membrana_tpu_v2(con_bateria = con_bateria);
        translate([38.0, 0, 0])
        control_bici_banda_manillar_tpu();
    } else if (tanda_export == "piloto_carcasas") {
        paso_x = 36.0;
        paso_y = 62.0;
        for (ix = [0 : cols_piloto - 1], iy = [0 : filas_piloto - 1]) {
            translate([(ix - (cols_piloto - 1) / 2) * paso_x, (iy - (filas_piloto - 1) / 2) * paso_y, 0])
            control_bici_carcasa_v2(
                con_bateria = con_bateria,
                con_strain_relief = con_strain_relief,
                alto_frente = alto_frente,
                alto_atras = alto_atras
            );
        }
    } else if (tanda_export == "piloto_tpu") {
        paso_x = 36.0;
        paso_y = 62.0;
        for (ix = [0 : cols_piloto - 1], iy = [0 : filas_piloto - 1]) {
            translate([(ix - (cols_piloto - 1) / 2) * paso_x, (iy - (filas_piloto - 1) / 2) * paso_y, 0])
            control_bici_membrana_tpu_v2(con_bateria = con_bateria);
        }
    }
}

// Vista previa individual (ignorada al importar con `use`)
$fn = 48;
control_bici_render_tanda(
    tanda_export      = preview_tanda,
    con_bateria       = preview_con_bateria,
    con_strain_relief = preview_strain_relief,
    alto_frente       = preview_alto_frente,
    alto_atras        = preview_alto_atras
);
