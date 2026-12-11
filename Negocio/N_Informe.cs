using System;
using System.Collections.Generic;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using System.Web.Script.Serialization;
using System.Configuration;
using Datos;
using Entidades;

namespace Negocio
{
    public class N_Informe
    {
        private static readonly JavaScriptSerializer serializer = new JavaScriptSerializer();
        private readonly D_Informe datos = new D_Informe();
        private readonly D_Transaccion dTransaccion = new D_Transaccion();

        public static readonly string[] TiposValidos = new[]
        {
    "Diario general",
    "Estado de resultados",
    "Balance general"
};

        public int Generar(string tipo, DateTime fechaDesde, DateTime fechaHasta, int idUsuario, out string mensaje)
        {
            mensaje = "";
            if (!Seguridad.Permitir(Seguridad.InformeGenerar, idUsuario, out mensaje))
                return 0;

            if (string.IsNullOrWhiteSpace(tipo) || !TiposValidos.Contains(tipo))
            {
                mensaje = "Tipo de informe no válido.";
                return 0;
            }

            if (fechaHasta.Date < fechaDesde.Date)
            {
                mensaje = "La fecha final no puede ser menor que la fecha inicial.";
                return 0;
            }

            object estructuraInforme = ConstruirContenido(tipo, fechaDesde.Date, fechaHasta.Date);
            string contenidoJson = serializer.Serialize(estructuraInforme);
            string hashSha512 = CalcularSha512Hex(contenidoJson);

            E_Informe informe = new E_Informe
            {
                Tipo = tipo,
                FechaDesde = fechaDesde.Date,
                FechaHasta = fechaHasta.Date,
                GeneradoPor = idUsuario,
                ContenidoJson = contenidoJson,
                HashContenido = hashSha512,
                Estado = "Pendiente"
            };

            int idGenerado = datos.Insertar(informe);
            mensaje = "Informe generado correctamente en estado Pendiente.";
            return idGenerado;
        }

        public List<E_Informe> Listar(string tipo = null, string estado = null)
        {
            if (!Seguridad.PuedeVer("Informes", "Autorización y firma")) return new List<E_Informe>();
            return datos.Listar(tipo, estado);
        }

        //-- revisa TODOS los informes en el momento: true = integro, false = alterado.
        //-- compara el contenido con su hash; si el informe esta autorizado tambien verifica la firma.
        public Dictionary<int, bool> VerificarIntegridadTodos()
        {
            var resultado = new Dictionary<int, bool>();
            if (!Seguridad.PuedeVer("Informes", "Autorización y firma")) return resultado;

            try
            {
                foreach (E_Informe i in datos.ListarParaVerificar())
                {
                    bool ok = string.Equals(CalcularSha512Hex(i.ContenidoJson), i.HashContenido, StringComparison.OrdinalIgnoreCase);
                    bool autorizado = string.Equals(i.Estado, "Autorizado", StringComparison.OrdinalIgnoreCase);

                    if (ok && autorizado)
                    {
                        if (i.Firma == null || i.Firma.Length == 0)
                        {
                            ok = false;   //-- autorizado pero sin firma: alguien la borro
                        }
                        else
                        {
                            try { ok = FirmaInformeHelper.VerificarFirma(i.ContenidoJson, i.HashContenido, i.Firma); }
                            catch (Exception ex)
                            {
                                ok = false;   //-- si la firma no se puede comprobar, NO se marca como integro
                                ManejadorErrores.RegError(ex);
                            }
                        }
                    }
                    resultado[i.Id] = ok;
                }
            }
            catch (Exception ex)
            {
                ManejadorErrores.RegError(ex);
            }
            return resultado;
        }

        public E_Informe ObtenerPorId(int idInforme)
        {
            if (!Seguridad.PuedeVer("Informes", "Autorización y firma")) return null;
            return datos.ObtenerPorId(idInforme);
        }

        private object ConstruirContenido(string tipo, DateTime desde, DateTime hasta)
        {
            if (tipo == "Estado de resultados") return ConstruirEstadoResultados(desde, hasta);
            if (tipo == "Balance general") return ConstruirBalance(desde, hasta);
            return ConstruirDiario(tipo, desde, hasta);
        }

        private object ConstruirDiario(string tipo, DateTime desde, DateTime hasta)
        {
            List<E_Transaccion> transacciones = dTransaccion.Listar(desde, hasta, "Activa");
            var filasDetalladas = new List<object>();
            decimal totalDebe = 0m;
            decimal totalHaber = 0m;

            foreach (var tx in transacciones)
            {
                List<E_DetalleTransaccion> dets = dTransaccion.ObtenerDetalle(tx.Id);
                foreach (var d in dets)
                {
                    totalDebe += d.Debe;
                    totalHaber += d.Haber;

                    filasDetalladas.Add(new
                    {
                        tx.Id,
                        Fecha = tx.Fecha.ToString("yyyy-MM-dd"),
                        tx.Descripcion,
                        d.IdCuenta,
                        d.CodigoCuenta,
                        d.NombreCuenta,
                        d.Debe,
                        d.Haber,
                        Saldo = d.Debe - d.Haber
                    });
                }
            }

            return new
            {
                TipoInforme = tipo,
                FechaDesde = desde.ToString("yyyy-MM-dd"),
                FechaHasta = hasta.ToString("yyyy-MM-dd"),
                TotalDebe = totalDebe,
                TotalHaber = totalHaber,
                Movimientos = filasDetalladas
            };
        }

        //-- suma Debe y Haber por cuenta (solo asientos activos). desde = null: desde el inicio
        private List<E_DetalleTransaccion> SaldosPorCuenta(DateTime? desde, DateTime hasta)
        {
            return dTransaccion.Listar(desde, hasta, "Activa")
                .SelectMany(tx => dTransaccion.ObtenerDetalle(tx.Id))
                .GroupBy(d => d.IdCuenta)
                .Select(g => new E_DetalleTransaccion
                {
                    IdCuenta = g.Key,
                    CodigoCuenta = g.First().CodigoCuenta,
                    NombreCuenta = g.First().NombreCuenta,
                    Clase = g.First().Clase,
                    Debe = g.Sum(x => x.Debe),
                    Haber = g.Sum(x => x.Haber)
                })
                .OrderBy(c => c.CodigoCuenta)
                .ToList();
        }

        //-- Activo, costos y gastos: Debe - Haber. Las demas clases: Haber - Debe
        private static object Fila(E_DetalleTransaccion c)
        {
            bool deudora = c.Clase == 1 || c.Clase == 5 || c.Clase == 6;
            return new
            {
                c.CodigoCuenta,
                c.NombreCuenta,
                c.Clase,
                c.Debe,
                c.Haber,
                Saldo = deudora ? c.Debe - c.Haber : c.Haber - c.Debe
            };
        }

        private object ConstruirEstadoResultados(DateTime desde, DateTime hasta)
        {
            var cuentas = SaldosPorCuenta(desde, hasta).Where(c => c.Clase >= 4).ToList();

            decimal ingresos = cuentas.Where(c => c.Clase == 4).Sum(c => c.Haber - c.Debe);
            decimal costos = cuentas.Where(c => c.Clase == 5).Sum(c => c.Debe - c.Haber);
            decimal gastos = cuentas.Where(c => c.Clase == 6).Sum(c => c.Debe - c.Haber);
            //-- clase 7: suma o resta segun su saldo
            decimal otros = cuentas.Where(c => c.Clase == 7).Sum(c => c.Haber - c.Debe);

            return new
            {
                TipoInforme = "Estado de resultados",
                FechaDesde = desde.ToString("yyyy-MM-dd"),
                FechaHasta = hasta.ToString("yyyy-MM-dd"),
                Ingresos = ingresos,
                Costos = costos,
                Gastos = gastos,
                Otros = otros,
                Utilidad = ingresos - costos - gastos + otros,
                Movimientos = cuentas.Select(Fila).ToList()
            };
        }

        //-- el balance usa los saldos acumulados hasta la fecha final
        private object ConstruirBalance(DateTime desde, DateTime hasta)
        {
            var cuentas = SaldosPorCuenta(null, hasta);

            decimal activo = cuentas.Where(c => c.Clase == 1).Sum(c => c.Debe - c.Haber);
            decimal pasivo = cuentas.Where(c => c.Clase == 2).Sum(c => c.Haber - c.Debe);
            decimal capital = cuentas.Where(c => c.Clase == 3).Sum(c => c.Haber - c.Debe);
            decimal resultado = cuentas.Where(c => c.Clase >= 4).Sum(c => c.Haber - c.Debe);
            decimal patrimonio = capital + resultado;

            var filas = cuentas.Where(c => c.Clase <= 3).Select(Fila).ToList();
            filas.Add(new
            {
                CodigoCuenta = "",
                NombreCuenta = "Resultado del ejercicio",
                Clase = 3,
                Debe = 0m,
                Haber = 0m,
                Saldo = resultado
            });

            return new
            {
                TipoInforme = "Balance general",
                FechaDesde = desde.ToString("yyyy-MM-dd"),
                FechaHasta = hasta.ToString("yyyy-MM-dd"),
                Activo = activo,
                Pasivo = pasivo,
                Patrimonio = patrimonio,
                Utilidad = resultado,
                Cuadrado = activo == pasivo + patrimonio,
                Movimientos = filas
            };
        }

        public static string CalcularSha512Hex(string texto)
        {
            using (SHA512 sha = SHA512.Create())
            {
                byte[] bytes = sha.ComputeHash(Encoding.UTF8.GetBytes(texto ?? ""));
                StringBuilder sb = new StringBuilder(bytes.Length * 2);
                foreach (byte b in bytes)
                {
                    sb.Append(b.ToString("x2")); //-- 128 caracteres hexadecimales
                }
                return sb.ToString();
            }
        }

        //-- devuelve el PDF firmado, o null si no se puede descargar (el motivo va en mensaje)
        public byte[] DescargarPdfFirmado(int idInforme, out string nombreArchivo, out string mensaje)
        {
            nombreArchivo = "";
            mensaje = "";

            E_Informe informe = ObtenerPorId(idInforme);   //-- aqui se revisa el permiso
            if (informe == null)
            {
                mensaje = "El informe no existe o no tienes permiso para verlo.";
                return null;
            }

            if (!string.Equals(informe.Estado, "Autorizado", StringComparison.OrdinalIgnoreCase))
            {
                mensaje = "Solo se pueden descargar informes autorizados por el Gerente Financiero.";
                return null;
            }

            try
            {
                //-- antes de crear el PDF se comprueba que el JSON y su firma sigan intactos
                if (!FirmaInformeHelper.VerificarFirma(informe.ContenidoJson, informe.HashContenido, informe.Firma))
                {
                    ManejadorErrores.RegSeguridad("INTEGRIDAD VIOLADA informe=" + informe.Id + " (intento de descarga)");
                    mensaje = "El informe no pasó la verificación de integridad. No se puede descargar.";
                    return null;
                }

                byte[] pdf = PdfInformeHelper.GenerarFirmado(informe);
                nombreArchivo = informe.Tipo.Replace(" ", "_") + "_" + informe.Id + ".pdf";
                return pdf;
            }
            catch (Exception ex)
            {
                ManejadorErrores.RegError(ex);
                mensaje = "No se pudo generar el PDF firmado. Revisa el certificado (Web.config) y su clave (Secretos.config).";
                return null;
            }
        }

        public bool VerificarPdf(byte[] pdf, out string mensaje)
        {
            if (!Seguridad.PuedeVer("Informes", "Autorización y firma"))
            {
                mensaje = "No tienes permiso para verificar informes.";
                return false;
            }

            try
            {
                bool ok = PdfInformeHelper.Verificar(pdf, out mensaje);
                if (!ok) ManejadorErrores.RegSeguridad("PDF NO VALIDO: " + mensaje);
                return ok;
            }
            catch (Exception ex)
            {
                //-- si no se puede leer o comprobar, nunca se da por valido
                ManejadorErrores.RegError(ex);
                mensaje = "No se pudo comprobar el PDF: está dañado, no es un PDF o falló el certificado.";
                return false;
            }
        }

        public bool Autorizar(int idInforme, int idUsuarioAutorizador, out string mensaje)
        {
            mensaje = "";

            //-- solo quien tiene el permiso INFORME_AUTORIZAR (Gerente Financiero) y tiene la sesion abierta puede firmar.
            //-- El Administrador y el Contador no pueden, aunque entren al modulo.
            if (!Seguridad.Permitir(Seguridad.InformeAutorizar, idUsuarioAutorizador, out mensaje))
                return false;

            if (idInforme <= 0)
            {
                mensaje = "Informe inválido.";
                return false;
            }

            E_Informe informe = datos.ObtenerPorId(idInforme);
            if (informe == null)
            {
                mensaje = "El informe no existe.";
                return false;
            }

            if (string.Equals(informe.Estado, "Autorizado", StringComparison.OrdinalIgnoreCase))
            {
                mensaje = "El informe ya está autorizado.";
                return false;
            }

            if (informe.GeneradoPor == idUsuarioAutorizador)
            {
                mensaje = "No puedes autorizar un informe que generaste tú.";
                return false;
            }

            //-- no se firma un informe cuyo contenido ya no coincide con su hash
            if (!string.Equals(CalcularSha512Hex(informe.ContenidoJson), informe.HashContenido, StringComparison.OrdinalIgnoreCase))
            {
                mensaje = "El contenido del informe fue modificado. No se puede autorizar.";
                return false;
            }

            try
            {
                string huella;
                byte[] firma = FirmaInformeHelper.FirmarHashHex(informe.HashContenido, out huella);
                return datos.Autorizar(idInforme, idUsuarioAutorizador, firma, huella, out mensaje);
            }
            catch (Exception ex)
            {
                ManejadorErrores.RegError(ex);
                mensaje = "No se pudo firmar el informe. Revisa el certificado (Web.config) y su clave (Secretos.config).";
                return false;
            }
        }
    }
}