// =============================================================================
// Pruebas unitarias del módulo de configuración de APIs (Vitest).
// Verifican que las URLs base de los servicios se exponen correctamente,
// usando el valor por defecto cuando no hay variables VITE_* definidas.
// =============================================================================
import { describe, it, expect } from "vitest";
import { DESPACHOS_API_URL, VENTAS_API_URL } from "./api";

describe("config de API", () => {
  it("expone la URL base del servicio de Despachos como string no vacío", () => {
    expect(typeof DESPACHOS_API_URL).toBe("string");
    expect(DESPACHOS_API_URL.length).toBeGreaterThan(0);
    expect(DESPACHOS_API_URL).toMatch(/^https?:\/\//);
  });

  it("expone la URL base del servicio de Ventas como string no vacío", () => {
    expect(typeof VENTAS_API_URL).toBe("string");
    expect(VENTAS_API_URL.length).toBeGreaterThan(0);
    expect(VENTAS_API_URL).toMatch(/^https?:\/\//);
  });
});
