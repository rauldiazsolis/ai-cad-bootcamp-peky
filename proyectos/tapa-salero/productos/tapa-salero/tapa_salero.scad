// =============================================================================
// Módulo 2 - Batch #2: Tapa de Salero ("Sombrerito")
// Modelo paramétrico mínimo y acoplado:
//   - d_int_tapon = d_cuello + 2 * saliente_relieve + holgura_deslizante
//   - d_ext_base  = d_int_tapon + 6 * espesor_pared  (pared + aire + pared en Z = 0)
//   - d_ext_top   = d_int_tapon + 2 * espesor_pared  (se funde exacto en Z = alto_cuello)
//
// Ejes y origen:
//   - Z = 0: plano de cama (base del ala y boca del tapón).
//   - (0, 0) en X/Y: eje de simetría de revolución.
// =============================================================================

include <BOSL2/std.scad>
include <../../../../lib/perfiles.scad>

/* [Perfil de Impresión] */
perfil_material = "PLA_04"; // [PLA_04:PLA 0.4mm (SPARKX i7), PETG_04:PETG 0.4mm, TPU_04:TPU 0.4mm]

/* [1. Cuello del Salero] */
// Diámetro exterior liso del cuello en mm
d_cuello = 30.79; // [20:0.1:45]
// Altura útil del cuello (donde el cono se funde con el tapón) en mm
alto_cuello = 12.5; // [8:0.5:18]
// Saliente radial de cada uno de los 5 relieves en mm
saliente_relieve = 0.14; // [0:0.02:0.5]

/* [2. Geometría del Sombrero] */
// Espesor uniforme de pared (tapón, cámara de aire en base y carcasa) en mm
espesor_pared = 1.0; // [0.8:0.2:2.0]
// Altura total de la tapa terminada en mm
altura_total = 20.0; // [15:0.5:30]

/* [3. Ala Perimetral] */
// Ancho del ala (vuelo desde el cuerpo) en mm
ancho_ala = 5.4; // [2:0.1:10]
// Espesor del ala en mm
espesor_ala = 1.7; // [1:0.1:4]
// Diámetro del cordón redondeado del borde del ala en mm
d_borde_ala = 2.0; // [1:0.1:4]

/* [4. Marca en Relieve] */
// Activar o desactivar texto curvo sobre la cúpula
mostrar_marca = true;
// Texto a grabar en relieve
texto_marca = "pokitín";
// Tipografía instalada (Liberation Sans Bold / Arial Bold / Verdana Bold / Impact)
fuente_marca = "Liberation Sans:style=Bold"; // [Liberation Sans:style=Bold, Arial:style=Bold, Verdana:style=Bold, Impact]
// Altura del relieve sobre la cúpula en mm
altura_relieve_marca = 0.6; // [0.4:0.1:1.2]
// Radio del arco donde se ubican las letras en mm
radio_arco_marca = 10.5; // [6:0.5:15]
// Tamaño de fuente en mm
tamano_letra_marca = 4.5; // [3.5:0.2:7.0]
// Paso angular base por carácter ancho en grados (escalado por ancho de cada letra)
paso_angular_marca = 22.0; // [10:1:25]

/* [Ayudas Visuales (Solo Preview)] */
ver_corte_mitad = false;
mostrar_cuello_ref = false;

/* [Calidad de Malla] */
$fn = 64; // [32:16:128]

/* [Hidden] */
version      = "1.0.1"; // Versión del producto tapa-salero (METODO.md §3)
version_tapa = "1.0.1"; // Versión de la pieza tapa
d_cuello_efectivo = d_cuello + 2 * saliente_relieve;
d_int_tapon = d_cuello_efectivo + profile_holgura_deslizante(perfil_material);
d_ext_tapon = d_int_tapon + 2 * espesor_pared;
d_ext_base  = d_int_tapon + 6 * espesor_pared;
d_ext_top   = d_int_tapon + 2 * espesor_pared;
chaflan_entrada = profile_chaflan_elefante(perfil_material);

// Factores de forma de la cúpula Bézier (0..1)
tension_cupula_base = 0.55; // Continuidad tangente (G1) desde la pendiente del cono
tension_cupula_cima = 0.55; // Amplitud horizontal al llegar a la cima

// -----------------------------------------------------------------------------
// HELPER: Curva Bézier de la cúpula (reutilizada en carcasa y recorte de marca)
// -----------------------------------------------------------------------------
function puntos_cupula_bezier(r_inicio, z_inicio, z_fin, pendiente_r) =
    let(h = z_fin - z_inicio)
    bezpath_curve([
        [r_inicio, z_inicio],
        [r_inicio - pendiente_r * h * tension_cupula_base, z_inicio + h * tension_cupula_base],
        [r_inicio * tension_cupula_cima, z_fin],
        [0, z_fin]
    ], splinesteps = 28);

// -----------------------------------------------------------------------------
// COMPONENTE 1 (FUNCIONAL): Perfil 2D del tubo abierto hasta Z = alto_cuello
// Chaflán exterior anti pata de elefante y abocinado de entrada en la boca.
// Se revoluciona junto con la carcasa (ver pieza_completa) para que el anillo
// tubo/cúpula en Z = alto_cuello no genere aristas no-manifold (v1.0.1).
// -----------------------------------------------------------------------------
module perfil_tapon_2d() {
    r_int = d_int_tapon / 2;
    r_ext = d_ext_tapon / 2;
    abocinado = chaflan_entrada - $profile_eps; // Ensanche radial de la boca en Z = 0

    polygon([
        [r_int + abocinado, 0],
        [r_ext - chaflan_entrada, 0],
        [r_ext, chaflan_entrada],
        [r_ext, alto_cuello],
        [r_int, alto_cuello],
        [r_int, abocinado]
    ]);
}

// -----------------------------------------------------------------------------
// COMPONENTE 2 (ESTÉTICO): Perfil 2D de cono (Z=0..alto_cuello) + cúpula Bézier + ala
// -----------------------------------------------------------------------------
module perfil_carcasa_2d() {
    r_ext_base  = d_ext_base / 2;
    r_ext_top   = d_ext_top / 2;
    r_ala_ext   = r_ext_base + ancho_ala;
    r_borde     = d_borde_ala / 2;
    z_cima      = max(altura_total, alto_cuello + 3.0);
    pendiente_r = (r_ext_base - r_ext_top) / alto_cuello;

    curva_ext = puntos_cupula_bezier(r_ext_top, alto_cuello, z_cima, pendiente_r);
    curva_int = puntos_cupula_bezier(
        r_ext_top - espesor_pared,
        alto_cuello,
        z_cima - espesor_pared,
        pendiente_r
    );

    perfil_pared_ext = concat(
        [[r_ext_base, 0]],
        curva_ext,
        reverse(curva_int),
        [[r_ext_base - espesor_pared, 0]]
    );

    polygon(perfil_pared_ext);

    translate([r_ext_base - 0.5, 0])
        square([ancho_ala + 0.5, espesor_ala]);
    translate([r_ala_ext, r_borde])
        circle(r = r_borde);
}

// Anchos relativos aproximados para kerning proporcional en arco
function _ancho_rel_char(c) =
    (c == "i" || c == "í" || c == "l" || c == "I") ? 0.55 :
    (c == "t" || c == "f" || c == "r") ? 0.70 :
    (c == "m" || c == "w" || c == "M" || c == "W") ? 1.35 : 1.05;

function _angulos_arco(txt, paso) =
    let(
        pesos = [for (i = [0 : len(txt) - 1]) _ancho_rel_char(txt[i])],
        acum = cumsum([0, each [for (i = [0 : len(pesos) - 2]) (pesos[i] + pesos[i + 1]) / 2]]),
        total = acum[len(acum) - 1]
    )
    [for (a = acum) (a - total / 2) * paso];

// -----------------------------------------------------------------------------
// COMPONENTE 3 (DETALLE): Marca en relieve adaptada a la curvatura de la cúpula
// -----------------------------------------------------------------------------
module marca_pokitin() {
    r_ext_base  = d_ext_base / 2;
    r_ext_top   = d_ext_top / 2;
    z_cima      = max(altura_total, alto_cuello + 3.0);
    pendiente_r = (r_ext_base - r_ext_top) / alto_cuello;
    curva_ext   = puntos_cupula_bezier(r_ext_top, alto_cuello, z_cima, pendiente_r);
    angulos     = _angulos_arco(texto_marca, paso_angular_marca);

    color("DarkOrange")
    intersection() {
        // 1. Cáscara límite: solo entre la superficie exterior (-0.25 mm anclaje) y +altura_relieve_marca
        difference() {
            translate([0, 0, altura_relieve_marca])
                rotate_extrude()
                    polygon(concat([[0, alto_cuello], [r_ext_top, alto_cuello]], curva_ext));

            translate([0, 0, -0.25])
                rotate_extrude()
                    polygon(concat([[0, alto_cuello - 1], [r_ext_top, alto_cuello - 1]], curva_ext));
        }

        // 2. Letras en arco inferior (base hacia el borde, cabeza hacia el centro)
        translate([0, 0, alto_cuello])
            linear_extrude(height = (z_cima - alto_cuello) + altura_relieve_marca + 1.0)
                for (i = [0 : len(texto_marca) - 1]) {
                    rotate([0, 0, angulos[i]])
                        translate([0, -radio_arco_marca, 0])
                            text(
                                texto_marca[i],
                                size = tamano_letra_marca,
                                halign = "center",
                                valign = "center",
                                font = fuente_marca
                            );
                }
    }
}

// -----------------------------------------------------------------------------
// REFERENCIA VISUAL (%): Cuello del salero (no forma parte del STL final)
// -----------------------------------------------------------------------------
module cuello_referencia() {
    %color("Ivory", 0.5)
    union() {
        cyl(h = alto_cuello, d = d_cuello, anchor = BOTTOM);
        for (i = [0 : 4]) {
            rotate([0, 0, i * 72])
                translate([d_cuello / 2, 0, alto_cuello / 2])
                    cuboid([saliente_relieve * 2, 1.0, 8.0]);
        }
    }
}

// -----------------------------------------------------------------------------
// ENSAMBLAJE COMPLETO
// -----------------------------------------------------------------------------
module pieza_completa() {
    union() {
        // Unión en 2D antes de revolucionar: un solo sólido de revolución, malla estanca.
        color("Gold")
        rotate_extrude()
            union() {
                perfil_tapon_2d();
                perfil_carcasa_2d();
            }
        if (mostrar_marca) {
            marca_pokitin();
        }
    }
}

if (mostrar_cuello_ref) {
    cuello_referencia();
}

if (ver_corte_mitad) {
    difference() {
        pieza_completa();
        translate([-50, -50, -$profile_eps])
            cube([100, 50, max(alto_cuello, altura_total) + 2 * $profile_eps]);
    }
} else {
    pieza_completa();
}
