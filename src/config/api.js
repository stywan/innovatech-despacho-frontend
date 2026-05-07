// =============================================================================
// Configuración centralizada de URLs de APIs
// Las variables VITE_* se "hornean" en el bundle durante el build de producción.
// Para desarrollo local, crear .env.local con los valores correspondientes.
// =============================================================================

/**
 * URL base del servicio de Despachos
 * Ejemplo producción: http://10.0.2.15:8081
 */
export const DESPACHOS_API_URL =
  import.meta.env.VITE_API_DESPACHOS_URL || "http://localhost:8081";

/**
 * URL base del servicio de Ventas
 * Ejemplo producción: http://10.0.2.16:8081
 */
export const VENTAS_API_URL =
  import.meta.env.VITE_API_VENTAS_URL || "http://localhost:8082";
