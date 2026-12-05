// =============================================================================
// Módulo 1 - Batch #1: Calibración Física FDM (PLA 0.4 mm)
// Impresora destino: Creality SPARKX i7
//
// Contenido de la placa única (.STL):
//   1. Peine de tolerancias (6 orificios pasantes con holguras +0.10 a +0.40 mm)
//   2. Perno de prueba (eje nominal) + bloque de referencia X/Y/Z (20x20x10 mm)
//   3. Torre de voladizos (30°, 45°, 55°, 65°) + puente de 20 mm
// =============================================================================

include <BOSL2/std.scad>

/* [Parámetros de Calibración] */
// Diámetro nominal del eje de prueba en mm
diametro_nominal = 8.0; // [5:0.5:12]
// Altura de la placa de agujeros en mm
espesor_placa = 8.0; // [5:1:15]
// Luz del puente horizontal en mm
largo_puente = 20.0; // [10:5:40]

/* [Layout de Placa (Batch)] */
// Separación entre piezas en la cama en mm
espaciado_placa = 8.0; // [4:1:20]

/* [Calidad de Malla] */
$fn = 64; // [32:16:128]

/* [Hidden] */
version       = "1.0.0"; // Versión del producto calibracion-fdm (METODO.md §3)
version_placa = "1.0.0"; // Versión de la pieza placa
holguras = [0.10, 0.15, 0.20, 0.25, 0.30, 0.40];
angulos_voladizo = [30, 45, 55, 65];
chaflan_elefante = 0.4; // Compensa aplastamiento de primera capa

// -----------------------------------------------------------------------------
// MÓDULO 1: Peine de tolerancias (orificios pasantes + etiquetas grabadas)
// -----------------------------------------------------------------------------
module peine_tolerancias(d_nom, espesor, lista_holguras) {
    paso_x = d_nom + 8;
    ancho_x = len(lista_holguras) * paso_x + 6;
    prof_y = d_nom + 14;

    difference() {
        cuboid([ancho_x, prof_y, espesor], rounding=2, edges="Z", anchor=BOTTOM);

        for (i = [0 : len(lista_holguras) - 1]) {
            h = lista_holguras[i];
            pos_x = -ancho_x/2 + 3 + paso_x/2 + i * paso_x;

            // Orificio pasante = diámetro nominal + holgura
            translate([pos_x, -3, -0.1])
                cyl(h=espesor + 0.2, d=d_nom + h, chamfer=-chaflan_elefante, anchor=BOTTOM);

            // Etiqueta grabada en la cara superior ("10", "15", ..., "40")
            translate([pos_x, prof_y/2 - 4.5, espesor - 0.8])
                linear_extrude(height=1.0)
                    text(str(round(h * 100)), size=4.0, halign="center", valign="center", font="Liberation Sans:style=Bold");
        }
    }
}

// -----------------------------------------------------------------------------
// MÓDULO 2: Perno de prueba (eje nominal + mango hexagonal)
// -----------------------------------------------------------------------------
module perno_prueba(d_nom, largo_eje) {
    union() {
        // Mango hexagonal para agarrar y girar con los dedos
        cyl(h=6, d=d_nom + 6, $fn=6, chamfer1=chaflan_elefante, anchor=BOTTOM);
        // Eje calibrado al diámetro nominal exacto
        translate([0, 0, 6])
            cyl(h=largo_eje, d=d_nom, chamfer2=0.5, anchor=BOTTOM);
    }
}

// -----------------------------------------------------------------------------
// MÓDULO 3: Bloque de referencia dimensional (20 x 20 x 10 mm)
// -----------------------------------------------------------------------------
module referencia_dimensional() {
    difference() {
        cuboid([20, 20, 10], chamfer=0.4, edges=BOTTOM, anchor=BOTTOM);

        // Marca de eje X para orientar al medir con el calibre
        translate([0, 0, 10 - 0.8])
            linear_extrude(height=1.0)
                text("X>", size=6, halign="center", valign="center", font="Liberation Sans:style=Bold");
    }
}

// -----------------------------------------------------------------------------
// MÓDULO 4: Test de voladizos (30° a 65°) + puente horizontal
// -----------------------------------------------------------------------------
module test_voladizos_y_puente(angulos, puente_len) {
    ancho_ala = 10;
    alto_torre = 14;

    union() {
        // 4 alas de voladizo en ángulo creciente
        for (i = [0 : len(angulos) - 1]) {
            ang = angulos[i];
            pos_x = i * (ancho_ala + 2);
            // Proyección horizontal según ángulo respecto a la vertical
            desplazamiento_y = alto_torre * tan(ang);

            translate([pos_x, 0, 0]) {
                // Base extendida hacia el frente para alojar la etiqueta sin que la tape el voladizo
                cuboid([ancho_ala, 16, 3], anchor=BOTTOM+FRONT);

                // Columna inclinada (arranca en y = 6, dejando 6 mm libres al frente para el número)
                hull() {
                    translate([0, 6, 0])
                        cuboid([ancho_ala, 6, 3], anchor=BOTTOM+FRONT);
                    translate([0, 6 + desplazamiento_y, alto_torre - 3])
                        cuboid([ancho_ala, 6, 3], anchor=BOTTOM+FRONT);
                }

                // Etiqueta del ángulo grabada en la zona frontal despejada
                translate([0, 3, 3])
                    linear_extrude(height=0.8)
                        text(str(ang), size=3.5, halign="center", valign="center", font="Liberation Sans:style=Bold");
            }
        }

        // Puente horizontal (bridge) al costado derecho, rotado 90° para compactar la placa
        offset_puente_x = len(angulos) * (ancho_ala + 2) + 4;
        translate([offset_puente_x + 10, 6, 0])
            rotate([0, 0, 90]) {
                // Pilar izquierdo
                cuboid([6, 10, alto_torre], anchor=BOTTOM+FRONT+LEFT);
                // Pilar derecho
                translate([6 + puente_len, 0, 0])
                    cuboid([6, 10, alto_torre], anchor=BOTTOM+FRONT+LEFT);
                // Viga puente superior (2.4 mm de espesor)
                translate([0, 0, alto_torre])
                    cuboid([12 + puente_len, 10, 2.4], anchor=BOTTOM+FRONT+LEFT);
            }
    }
}

// -----------------------------------------------------------------------------
// ENSAMBLAJE DE PLACA ÚNICA (BATCH #1)
// Todas las piezas apoyadas en Z = 0 listas para exportar a un único .STL
// -----------------------------------------------------------------------------
module batch_01() {
    // Centrado global del conjunto en X/Y alrededor de (0, 0) -> ~117 x 71 mm
    translate([-19.5, -24.5, 0]) {
        // 1. Peine de tolerancias centrado debajo de la fila superior
        translate([19.5, 0, 0])
            peine_tolerancias(diametro_nominal, espesor_placa, holguras);

        // 2. Perno de prueba a la izquierda
        translate([-32, 24, 0])
            perno_prueba(diametro_nominal, espesor_placa + 4);

        // 3. Bloque de referencia 20x20x10 mm
        translate([-8, 24, 0])
            referencia_dimensional();

        // 4. Test de voladizos y puente a la derecha
        translate([16, 18, 0])
            test_voladizos_y_puente(angulos_voladizo, largo_puente);
    }
}

batch_01();
