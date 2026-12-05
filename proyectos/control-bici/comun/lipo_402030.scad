// =============================================================================
// origen: lib/electronica/lipo_402030.scad@1.1.0 (importado 2026-12-05)
// Copia propia del proyecto: se adapta libremente; lib/ no se entera (METODO.md §4).
// Batería LiPo 402030 — ficha técnica + dummy de ensamble
// Uso en un proyecto: importar a comun/ (METODO.md §4).
// =============================================================================

include <BOSL2/std.scad>
include <../proceso/perfiles.scad>

/* [Hidden] */
version = "1.1.0"; // Versión del componente (METODO.md §5)

// Ficha técnica (mm). La designación LiPo "402030" es espesor 4.0 × ancho 20 × largo 30.
// El alojamiento usa una envolvente de 4.5 mm de espesor: nominal + 0.5 mm de margen
// por hinchamiento de la celda con el uso y la carga.
function lipo_402030_specs() = struct_set([], [
    "nombre",           "LiPo 402030",
    "largo",            30.0,
    "ancho",            20.0,
    "espesor_nominal",  4.0,
    "alto",             4.5,  // envolvente usada para el alojamiento
    "redondeo",         1.0
]);

module dummy_lipo_402030(specs = lipo_402030_specs()) {
    color("#78909C")
    cuboid([struct_val(specs, "ancho"), struct_val(specs, "largo"), struct_val(specs, "alto")],
           rounding = struct_val(specs, "redondeo"), edges = "Z", anchor = BOTTOM);
}

// Vista previa individual (ignorada al importar con `use`)
$fn = 48;
dummy_lipo_402030();
