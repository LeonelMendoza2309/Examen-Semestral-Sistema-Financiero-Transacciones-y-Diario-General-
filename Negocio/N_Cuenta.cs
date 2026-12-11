using System;
using System.Collections.Generic;
using System.Linq;
using Datos;
using Entidades;

namespace Negocio
{
    public class N_Cuenta
    {
        private readonly D_Cuenta datos = new D_Cuenta();
        private static readonly string[] NaturalezasValidas = new[] { "Deudora", "Acreedora" };

        public List<E_Cuenta> Listar(string filtro = "", bool soloActivas = false)
        {
            var lista = datos.Listar(filtro);
            if (soloActivas && lista != null)
                return lista.Where(c => c.Estado).ToList();
            return lista;
        }

        public E_Cuenta ObtenerPorId(int id)
        {
            if (id <= 0) return null;
            return datos.ObtenerPorId(id);
        }

        //-- codigo que se le asignaria a una cuenta nueva de esa clase ("" si la clase no es valida, null si se agotaron)
        public string SiguienteCodigo(int clase)
        {
            if (clase < 1 || clase > 7) return "";
            try { return datos.SiguienteCodigo(clase); }
            catch (Exception ex) { ManejadorErrores.RegError(ex); return ""; }
        }

        public int Guardar(E_Cuenta cuenta, int userId, out string mensaje)
        {
            mensaje = "";
            if (!Seguridad.Permitir(Seguridad.CuentaCrear, userId, out mensaje))
                return 0;

            //-- el codigo NO lo escribe el usuario: se genera segun la clase (Activo = 1xxx, Pasivo = 2xxx...)
            if (cuenta != null && cuenta.Clase >= 1 && cuenta.Clase <= 7)
            {
                string generado = SiguienteCodigo(cuenta.Clase);
                if (generado == null)
                {
                    mensaje = "Ya no hay códigos disponibles para esa clase.";
                    return 0;
                }
                cuenta.Codigo = generado;
            }
            if (!Validar(cuenta, 0, out mensaje))
                return 0;

            try
            {
                cuenta.Estado = true;
                int id = datos.Insertar(cuenta, userId);
                mensaje = "Cuenta registrada correctamente.";
                return id;
            }
            catch (Exception ex)
            {
                ManejadorErrores.RegError(ex);
                mensaje = ManejadorErrores.ObtnMensaje(ex);
                return 0;
            }
        }

        public bool Actualizar(E_Cuenta cuenta, int userId, out string mensaje)
        {
            mensaje = "";
            if (!Seguridad.Permitir(Seguridad.CuentaEditar, userId, out mensaje))
                return false;
            if (cuenta == null || cuenta.Id <= 0)
            {
                mensaje = "Selecciona una cuenta válida para actualizar.";
                return false;
            }

            //-- el codigo no se edita a mano: se conserva, o se genera uno nuevo si cambia la clase
            E_Cuenta existente = datos.ObtenerPorId(cuenta.Id);
            if (existente == null)
            {
                mensaje = "No se encontró la cuenta a actualizar.";
                return false;
            }
            if (cuenta.Clase != existente.Clase)
            {
                if (datos.TieneMovimientos(existente.Id))
                {
                    mensaje = "No se puede cambiar la clase de una cuenta que ya tiene movimientos.";
                    return false;
                }
                if (cuenta.Clase >= 1 && cuenta.Clase <= 7)
                {
                    string nuevoCodigo = datos.SiguienteCodigo(cuenta.Clase);
                    if (nuevoCodigo == null)
                    {
                        mensaje = "Ya no hay códigos disponibles para esa clase.";
                        return false;
                    }
                    cuenta.Codigo = nuevoCodigo;
                }
            }
            else
            {
                cuenta.Codigo = existente.Codigo;
            }

            if (!Validar(cuenta, cuenta.Id, out mensaje))
                return false;

            try
            {
                //-- editar no cambia el estado: eso solo se hace con CambiarEstado
                E_Cuenta actual = datos.ObtenerPorId(cuenta.Id);
                if (actual != null) cuenta.Estado = actual.Estado;

                bool ok = datos.Actualizar(cuenta, userId);
                mensaje = ok ? "Cuenta actualizada correctamente." : "No se encontró la cuenta a actualizar.";
                return ok;
            }
            catch (Exception ex)
            {
                ManejadorErrores.RegError(ex);
                mensaje = ManejadorErrores.ObtnMensaje(ex);
                return false;
            }
        }

        //-- las cuentas no se borran: se activan o desactivan (queda en auditoria)
        public bool CambiarEstado(int idCuenta, int userId, out string mensaje)
        {
            if (!Seguridad.Permitir(Seguridad.CuentaEstado, userId, out mensaje))
                return false;

            try
            {
                E_Cuenta cuenta = ObtenerPorId(idCuenta);
                if (cuenta == null)
                {
                    mensaje = "No se encontró la cuenta.";
                    return false;
                }

                cuenta.Estado = !cuenta.Estado;
                bool ok = datos.Actualizar(cuenta, userId);
                mensaje = !ok ? "No se pudo cambiar el estado."
                    : cuenta.Estado ? "Cuenta activada." : "Cuenta desactivada.";
                return ok;
            }
            catch (Exception ex)
            {
                ManejadorErrores.RegError(ex);
                mensaje = ManejadorErrores.ObtnMensaje(ex);
                return false;
            }
        }

        private bool Validar(E_Cuenta cuenta, int excluirId, out string mensaje)
        {
            mensaje = "";
            if (cuenta == null)
            {
                mensaje = "Los datos de la cuenta son obligatorios.";
                return false;
            }

            string codigo = (cuenta.Codigo ?? "").Trim();
            string nombre = (cuenta.Nombre ?? "").Trim();
            string naturaleza = (cuenta.Naturaleza ?? "").Trim();

            if (string.IsNullOrWhiteSpace(codigo))
            {
                mensaje = "El código de la cuenta es obligatorio.";
                return false;
            }

            if (string.IsNullOrWhiteSpace(nombre))
            {
                mensaje = "El nombre de la cuenta es obligatorio.";
                return false;
            }

            if (cuenta.Clase < 1 || cuenta.Clase > 7)
            {
                mensaje = "La clase de la cuenta debe estar entre 1 y 7.";
                return false;
            }

            if (!NaturalezasValidas.Contains(naturaleza, StringComparer.OrdinalIgnoreCase))
            {
                mensaje = "La naturaleza debe ser 'Deudora' o 'Acreedora'.";
                return false;
            }

            cuenta.Naturaleza = NaturalezasValidas.First(n => string.Equals(n, naturaleza, StringComparison.OrdinalIgnoreCase));

            if (datos.ExisteCodigo(codigo, excluirId))
            {
                mensaje = "Ya existe una cuenta registrada con el código '" + codigo + "'.";
                return false;
            }

            return true;
        }
    }
}