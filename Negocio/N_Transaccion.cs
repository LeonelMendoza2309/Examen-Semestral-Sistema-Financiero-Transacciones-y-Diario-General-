using System;
using System.Collections.Generic;
using System.Linq;
using Datos;
using Entidades;

namespace Negocio
{
    public class N_Transaccion
    {
        private readonly D_Transaccion datos = new D_Transaccion();

        public int Registrar(E_Transaccion tx, int idUsuario, out string mensaje)
        {
            mensaje = "";
            if (!Seguridad.Permitir(Seguridad.AsientoRegistrar, idUsuario, out mensaje))
                return 0;

            if (tx == null || tx.Detalles == null || tx.Detalles.Count < 2)
            {
                mensaje = "Un asiento contable requiere al menos dos líneas de detalle.";
                return 0;
            }
            if (string.IsNullOrWhiteSpace(tx.Descripcion))
            {
                mensaje = "La descripción del asiento es obligatoria.";
                return 0;
            }

            decimal totalDebe = 0m;
            decimal totalHaber = 0m;

            foreach (E_DetalleTransaccion d in tx.Detalles)
            {
                if (d.IdCuenta <= 0)
                {
                    mensaje = "Todas las líneas deben tener una cuenta contable válida.";
                    return 0;
                }
                if (d.Debe < 0m || d.Haber < 0m)
                {
                    mensaje = "Los montos de Debe y Haber no pueden ser negativos.";
                    return 0;
                }
                if (d.Debe > 0m && d.Haber > 0m)
                {
                    mensaje = "Una misma línea no puede tener monto en Debe y Haber a la vez.";
                    return 0;
                }
                if (d.Debe == 0m && d.Haber == 0m)
                {
                    mensaje = "Cada línea debe tener un monto mayor a cero en Debe o en Haber.";
                    return 0;
                }

                totalDebe += d.Debe;
                totalHaber += d.Haber;
            }

            if (totalDebe <= 0m || totalHaber <= 0m)
            {
                mensaje = "El total del asiento debe ser mayor a cero.";
                return 0;
            }

            if (Math.Round(totalDebe, 2) != Math.Round(totalHaber, 2))
            {
                mensaje = string.Format("El asiento no está cuadrado: Debe ({0:N2}) != Haber ({1:N2}).", totalDebe, totalHaber);
                return 0;
            }

            D_Cuenta dCuenta = new D_Cuenta();
            foreach (E_DetalleTransaccion d in tx.Detalles)
            {
                E_Cuenta cuenta = dCuenta.ObtenerPorId(d.IdCuenta);
                if (cuenta == null || !cuenta.Estado)
                {
                    mensaje = "No se puede usar una cuenta inexistente o desactivada.";
                    return 0;
                }
            }

            tx.RegistradoPor = idUsuario;
            tx.Estado = "Activa";
            return datos.Registrar(tx);
        }

        public bool Anular(int idTransaccion, string motivo, int idUsuario, out string mensaje)
        {
            mensaje = "";
            if (!Seguridad.Permitir(Seguridad.AsientoAnular, idUsuario, out mensaje))
                return false;

            if (idTransaccion <= 0)
            {
                mensaje = "Transacción inválida.";
                return false;
            }
            if (string.IsNullOrWhiteSpace(motivo))
            {
                mensaje = "Debes indicar el motivo de anulación.";
                return false;
            }

            return datos.Anular(idTransaccion, motivo.Trim(), idUsuario, out mensaje);
        }

        public List<E_Transaccion> Listar(DateTime? desde = null, DateTime? hasta = null, string estado = null)
        {
            return datos.Listar(desde, hasta, estado);
        }

        public List<E_DetalleTransaccion> ObtenerDetalle(int idTransaccion)
        {
            return datos.ObtenerDetalle(idTransaccion);
        }
    }
}