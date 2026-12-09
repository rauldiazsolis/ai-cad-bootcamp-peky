// =============================================================================
// tapa-salero · Tapa de salero "pokitín" (sombrerito)
//
// v1.1.0 — reconstrucción desde las medidas del cuello (OI-002 no entraba):
//   - El tubo se define por su medida interior (diámetro y altura), no por el cuello
//     más una holgura: el cuello real mide Ø 30.8–31.0 x 12.65 mm.
//   - Ala medida como vuelo desde la unión visible cono/ala (cara superior del ala)
//     hasta el borde exterior del cordón (5.1–5.5 mm), como se mide con calibre.
//   - Perfil exterior continuo: cono recto → cúpula Bézier tangente al cono (G1)
//     que llega horizontal al eje (cima plana). La pared interior de la cúpula es
//     un offset normal del exterior: espesor uniforme.
//
// v1.1.1 — versión grabada bajo el ala (cara de la cama), legible dando vuelta la
//   tapa: identifica la pieza impresa sin depender del registro del operador.
//
// Sección (medio perfil, r = radio, z = altura), boca abajo sobre la cama:
//
//        z = altura_total ─  ____
//                               ‾‾‾‾──__        cúpula Bézier
//        z = alto_int_tubo ─ ┃┃         ╲       (las dos paredes ya son una)
//                            ┃┃ tubo    ╱ cono
//                            ┃┃  aire  ╱
//        z = 0 ───────────── ┃┃      ╱══════════◯  ala + cordón
//                           r_int   r_union_ala   r_union_ala + vuelo_ala
//
// Ejes y origen: Z = 0 plano de cama (base del ala y boca del tubo); eje de
// revolución en (0, 0).
// =============================================================================

include <BOSL2/std.scad>
include <../../proceso/perfiles.scad>

// Customizer: solo decisiones de diseño. Hechos medidos y ajustes finos en [Hidden].
// Una personalización se guarda como set del Customizer (tapa_salero.json, al lado
// de este archivo); al aprobarla se vuelca acá como default (METODO.md §6).

/* [1. Encastre en el cuello] */
// Diámetro interior del tubo en mm (cuello Ø 30.8–31.0; objetivo 31.15–31.20)
d_int_tubo = 31.18; // [30.80:0.01:32.00]
// Altura interior del tubo desde la boca en mm (cuello 12.65; objetivo 12.70–12.76)
alto_int_tubo = 12.73; // [12.00:0.01:14.00]

/* [2. Forma] */
// Altura total desde la base del ala hasta la cima en mm
altura_total = 20.0; // [15:0.1:30]
// Vuelo del ala desde la unión cono/ala hasta el borde del cordón en mm
vuelo_ala = 5.3; // [3.0:0.1:8.0]
// Planitud de la cima (más = más plana, menos = más esférica)
planitud_cima = 0.70; // [0.30:0.05:0.95]

/* [3. Marca] */
// Mostrar el texto en relieve sobre la cúpula
mostrar_marca = true;
// Texto en relieve
texto_marca = "pokitín";
// Grabar la versión de la pieza bajo el ala
grabar_version = true;

/* [Vista (no afecta el STL)] */
// Cortar a la mitad para inspeccionar la sección
ver_corte_mitad = false;
// Mostrar el cuello del salero como referencia transparente
mostrar_cuello_ref = false;

/* [Hidden] */
version      = "1.1.1"; // Versión del producto tapa-salero (METODO.md §5)
version_tapa = "1.1.1"; // Versión de la pieza tapa
perfil_material = "PLA_04"; // Perfil congelado en proceso/perfiles.scad
$fn          = 96;      // Facetas de revolución
pasos_cupula = 48;      // Muestras de la curva Bézier

// Cuello del salero (medido con calibre): solo para verificar el encastre
d_cuello_max = 31.00;
alto_cuello  = 12.65;

// Cuerpo
espesor_pared    = 1.0;  // Tubo, cono y cúpula (≈ 2–3 perímetros de 0.4)
camara_aire_base = 1.0;  // Aire entre tubo y cono en la base
tension_hombro   = 0.55; // Cuánto sigue la cúpula la dirección del cono (0..1)

// Ala
espesor_ala = 1.7; // Lámina
d_borde_ala = 2.0; // Cordón redondo del borde

// Marca
fuente_marca         = "Liberation Sans:style=Bold";
altura_relieve_marca = 0.6;  // Relieve sobre la cúpula
radio_arco_marca     = 10.5; // Radio del arco de letras
tamano_letra_marca   = 4.5;  // >= 4.0 mm (regla de texto FDM)
paso_angular_marca   = 22.0; // Grados por carácter ancho

// Versión grabada bajo el ala (deboss en la cara de la cama, METODO.md §5.2)
tamano_letra_version = 4.0; // Mínimo de la regla de texto FDM
refuerzo_trazo_version = 0.1; // Engrosa el trazo (Bold 4 mm ≈ 0.6 → 0.8) y compensa la pata de elefante
alto_cifra_rel         = 0.72; // Alto de una cifra / tamaño (centra el renglón con línea base común)
espaciado_version      = 0.80; // Avance por carácter / tamaño: letras separadas (sin tocarse)

r_int        = d_int_tubo / 2;                          // Radio interior del tubo
r_tubo_ext   = r_int + espesor_pared;                   // Cara exterior del tubo
r_cono_cima  = r_tubo_ext;                              // El cono termina sobre el tubo: una sola pared
r_cono_base  = r_tubo_ext + camara_aire_base + espesor_pared;
pendiente_cono = (r_cono_base - r_cono_cima) / alto_int_tubo; // dr/dz (> 0: se cierra al subir)
r_union_ala  = r_cono_base - pendiente_cono * espesor_ala;   // Unión visible cono/ala (cara superior del ala)
r_ala_ext    = r_union_ala + vuelo_ala;
esp_h_cono   = espesor_pared * sqrt(1 + pendiente_cono * pendiente_cono); // Espesor horizontal del cono
r_cono_int_base = r_cono_base - esp_h_cono;            // Cara interior del cono en la base
r_cara_ala   = r_ala_ext - d_borde_ala / 2;             // Fin de la cara plana inferior (centro del cordón)
abocinado    = profile_chaflan_elefante(perfil_material) - $profile_eps; // Ensanche radial de la boca

assert(d_int_tubo > d_cuello_max, "El tubo no cubre el cuello: diámetro interior <= cuello");
assert(alto_int_tubo > alto_cuello, "El tubo no cubre el cuello: altura interior <= cuello");
assert(altura_total > alto_int_tubo + 2 * espesor_pared, "altura_total no deja lugar a la cúpula");

// -----------------------------------------------------------------------------
// FUNCIONES PURAS: geometría del perfil
// -----------------------------------------------------------------------------
function _unit(v) = v / norm(v);

// Cúpula exterior: Bézier cúbica de (r_cono_cima, alto_int_tubo) a (0, altura_total).
//   P1 sigue la dirección del cono (G1 con el cono); P2 está a la altura de la
//   cima (tangente horizontal en el eje: sin pico).
function cupula_exterior() =
    let(
        p0  = [r_cono_cima, alto_int_tubo],
        h   = altura_total - alto_int_tubo,
        dir = _unit([-pendiente_cono, 1]),
        p1  = p0 + dir * h * tension_hombro,
        p2  = [r_cono_cima * planitud_cima, altura_total],
        p3  = [0, altura_total]
    )
    bezier_curve([p0, p1, p2, p3], pasos_cupula, endpoint = true);

// Offset normal hacia adentro de una polilínea que sube y va hacia el eje.
// Normal exterior = tangente rotada -90°: (tx, tz) -> (tz, -tx).
function offset_interior(pts, d) =
    let(n = len(pts))
    [for (i = [0 : n - 1])
        let(
            t  = _unit(pts[min(i + 1, n - 1)] - pts[max(i - 1, 0)]),
            nx = [t.y, -t.x]
        )
        pts[i] - d * nx];

// Cúpula interior: offset uniforme, recortado para arrancar justo en la cima del
// tubo (r <= r_int, z > alto_int_tubo) y terminar sobre el eje.
function cupula_interior() =
    let(off = offset_interior(cupula_exterior(), espesor_pared))
    concat(
        [for (p = off) if (p.x < r_int && p.y > alto_int_tubo && p.x > 0) p],
        [[0, altura_total - espesor_pared]]
    );

// -----------------------------------------------------------------------------
// PERFIL 2D COMPLETO (un solo polígono revolucionado → malla estanca)
// -----------------------------------------------------------------------------
module perfil_tapa_2d() {
    z_cierre_camara = (r_cono_int_base - r_tubo_ext) / pendiente_cono;     // donde cono y tubo se tocan
    r_borde = d_borde_ala / 2;

    union() {
        difference() {
            // Sólido exterior: eje → base del cono → cono → cúpula → eje
            polygon(concat([[0, 0], [r_cono_base, 0]], cupula_exterior()));

            // Hueco del tubo + interior de la cúpula (con abocinado en la boca)
            polygon(concat(
                [[0, -$profile_eps],
                 [r_int + abocinado + $profile_eps, -$profile_eps],
                 [r_int, abocinado],
                 [r_int, alto_int_tubo]],
                cupula_interior()
            ));

            // Cámara de aire entre tubo y cono, abierta en la base
            polygon([
                [r_tubo_ext, -$profile_eps],
                [r_cono_int_base + pendiente_cono * $profile_eps, -$profile_eps],
                [r_tubo_ext, z_cierre_camara]
            ]);
        }

        // Ala: lámina que penetra media pared en el cono + cordón redondo en el borde
        translate([r_cono_base - espesor_pared / 2, 0])
            square([r_ala_ext - r_borde - r_cono_base + espesor_pared / 2, espesor_ala]);
        translate([r_ala_ext - r_borde, r_borde])
            circle(r = r_borde);
    }
}

// -----------------------------------------------------------------------------
// MARCA EN RELIEVE: texto en arco que copia la curvatura de la cúpula
// -----------------------------------------------------------------------------
function _ancho_rel_char(c) =
    (c == "i" || c == "í" || c == "l" || c == "I") ? 0.55 :
    (c == "t" || c == "f" || c == "r") ? 0.70 :
    (c == "m" || c == "w" || c == "M" || c == "W") ? 1.35 :
    (c == ".") ? 0.60 : 1.05;

function _angulos_arco(txt, paso) =
    let(
        pesos = [for (i = [0 : len(txt) - 1]) _ancho_rel_char(txt[i])],
        acum = cumsum([0, each [for (i = [0 : len(pesos) - 2]) (pesos[i] + pesos[i + 1]) / 2]]),
        total = acum[len(acum) - 1]
    )
    [for (a = acum) (a - total / 2) * paso];

module marca_pokitin() {
    anclaje = 0.25; // Penetración de las letras bajo la superficie de la cúpula
    casquete = concat([[0, alto_int_tubo - 1]], cupula_exterior());
    angulos = _angulos_arco(texto_marca, paso_angular_marca);

    color("DarkOrange")
    intersection() {
        // Cáscara: entre la cúpula (-anclaje) y la cúpula + altura del relieve
        difference() {
            translate([0, 0, altura_relieve_marca]) rotate_extrude() polygon(casquete);
            translate([0, 0, -anclaje])             rotate_extrude() polygon(casquete);
        }
        // Letras en arco (base hacia el borde, cabeza hacia el centro)
        translate([0, 0, alto_int_tubo])
            linear_extrude(height = altura_total - alto_int_tubo + altura_relieve_marca + 1)
                for (i = [0 : len(texto_marca) - 1])
                    rotate([0, 0, angulos[i]])
                        translate([0, -radio_arco_marca, 0])
                            text(texto_marca[i], size = tamano_letra_marca,
                                 halign = "center", valign = "center", font = fuente_marca);
    }
}

// -----------------------------------------------------------------------------
// REFERENCIA VISUAL (%): cuello del salero (no forma parte del STL)
// -----------------------------------------------------------------------------
module cuello_referencia() {
    %color("Ivory", 0.5) cyl(h = alto_cuello, d = d_cuello_max, anchor = BOTTOM);
}

// -----------------------------------------------------------------------------
// VERSIÓN GRABADA: "v<version_tapa>" en arco sobre la cara inferior plana del ala
// (cono + ala, entre la cámara de aire y el cordón). Espejada en X para leerse
// mirando la base, con la tapa dada vuelta.
// -----------------------------------------------------------------------------
module grabado_version() {
    txt      = str("v", version_tapa);
    r_texto  = (r_cono_int_base + r_cara_ala) / 2;
    alto_txt = tamano_letra_version + 2 * refuerzo_trazo_version; // Cota radial conservadora
    paso     = espaciado_version * tamano_letra_version / r_texto * 180 / PI; // Grados por carácter ancho
    angulos  = _angulos_arco(txt, paso);
    assert(r_texto - alto_txt / 2 > r_cono_int_base && r_texto + alto_txt / 2 < r_cara_ala,
           "La versión no entra en la cara inferior del ala");

    translate([0, 0, -$profile_eps])
        linear_extrude(height = $profile_prof_grabado + $profile_eps)
            mirror([1, 0, 0])
                for (i = [0 : len(txt) - 1])
                    rotate([0, 0, angulos[i]])
                        translate([0, -r_texto - alto_cifra_rel * tamano_letra_version / 2, 0])
                            offset(delta = refuerzo_trazo_version)
                                text(txt[i], size = tamano_letra_version,
                                     halign = "center", valign = "baseline", font = fuente_marca);
}

module pieza_completa() {
    difference() {
        union() {
            color("Gold") rotate_extrude() perfil_tapa_2d();
            if (mostrar_marca) marca_pokitin();
        }
        if (grabar_version) grabado_version();
    }
}

// -----------------------------------------------------------------------------
// LAYOUT
// -----------------------------------------------------------------------------
if (mostrar_cuello_ref) cuello_referencia();

if (ver_corte_mitad) {
    difference() {
        pieza_completa();
        translate([-(r_ala_ext + 1), -(r_ala_ext + 1), -$profile_eps])
            cube([2 * (r_ala_ext + 1), r_ala_ext + 1, altura_total + 2]);
    }
} else {
    pieza_completa();
}
