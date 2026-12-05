// =============================================================================
// Perfiles de impresión del taller — Creality SPARKX i7
// Fuente de verdad de las tolerancias calibradas (evidencia en taller/CALIBRACION.md).
// No se incluye en vivo: cada proyecto importa una copia congelada (METODO.md §4.2).
//
// Convención de scope: todas las constantes físicas globales usan prefijo
// `$profile_` para evitar colisiones con parámetros locales del modelo.
// =============================================================================

version_perfiles = "1.0.0"; // PLA_04 calibrado en OI-001 (2026-12-02)

// Constantes geométricas y FDM transversales
$profile_eps          = 0.2; // Exceso en cortes pasantes para evitar Z-fighting (mm)
$profile_prof_grabado = 0.8; // Profundidad de texto bajo relieve = 4 capas de 0.20 mm

// -----------------------------------------------------------------------------
// Funciones puras de consulta por perfil
// Orden de campos: [holgura_deslizante, holgura_presion, chaflan_elefante, nozzle, voladizo_max]
// -----------------------------------------------------------------------------
function _perfil_tabla(nombre) =
    nombre == "PLA_04"  ? [0.25, 0.20, 0.40, 0.40, 55] : // Calibrado (OI-001, 2026-12-02)
    nombre == "PETG_04" ? [0.30, 0.18, 0.40, 0.40, 40] : // SIN CALIBRAR (estimado)
    nombre == "ASA_04"  ? [0.30, 0.22, 0.40, 0.40, 45] : // SIN CALIBRAR (estimado, K2)
    nombre == "TPU_04"  ? [0.20, 0.05, 0.30, 0.40, 40] : // SIN CALIBRAR (estimado)
                          [0.25, 0.20, 0.40, 0.40, 55]; // Fallback PLA_04

function profile_holgura_deslizante(nombre) = _perfil_tabla(nombre)[0];
function profile_holgura_presion(nombre)    = _perfil_tabla(nombre)[1];
function profile_chaflan_elefante(nombre)   = _perfil_tabla(nombre)[2];
function profile_nozzle(nombre)             = _perfil_tabla(nombre)[3];
function profile_voladizo_max(nombre)       = _perfil_tabla(nombre)[4];

// Helper: retorna espesor de pared válido como múltiplo exacto de la boquilla
function profile_pared_min(nombre, perimetros = 3) =
    profile_nozzle(nombre) * perimetros;

