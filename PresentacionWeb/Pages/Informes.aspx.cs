using System;
using System.Collections.Generic;
using System.Globalization;
using System.Web.Script.Serialization;
using Entidades;
using Negocio;

namespace PresentacionWeb.Pages
{
    public partial class Informes : PaginaBase
    {
        private readonly N_Informe nInforme = new N_Informe();

        //-- true cuando la respuesta es el archivo PDF y no la pagina
        private bool descargando = false;

        protected override string ModuloRequerido
        {
            get { return "Informes"; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            //-- solo comodidad: el permiso real se comprueba en Negocio (Seguridad)
            if (!Seguridad.TieneAccion(Seguridad.InformeGenerar))
            {
                btnGenerar.Enabled = false;
                btnGenerar.ToolTip = "Tu rol no tiene permiso para generar informes.";
            }

            if (IsPostBack) return;

            if (string.IsNullOrWhiteSpace(dtpDesde.Text))
                dtpDesde.Text = DateTime.Today.ToString("yyyy-MM-dd");
            if (string.IsNullOrWhiteSpace(dtpHasta.Text))
                dtpHasta.Text = DateTime.Today.ToString("yyyy-MM-dd");

            gvVistaPrevia.DataSource = new List<FilaVistaPrevia>();
            gvVistaPrevia.DataBind();

            CargarInformes();
        }

        private void CargarInformes()
        {
            gvInformes.DataSource = nInforme.Listar();
            gvInformes.DataBind();
        }

        protected void gvInformes_RowCommand(object sender, System.Web.UI.WebControls.GridViewCommandEventArgs e)
        {
            if (e.CommandName != "DescargarPdf") return;

            int idInforme = Convert.ToInt32(e.CommandArgument);
            string nombreArchivo;
            string mensaje;
            byte[] pdf = nInforme.DescargarPdfFirmado(idInforme, out nombreArchivo, out mensaje);

            if (pdf == null)
            {
                MostrarMensaje(mensaje, "alert-warning");
                return;
            }

            //-- se responde con el archivo en lugar de la pagina
            descargando = true;
            Response.Clear();
            Response.ContentType = "application/pdf";
            Response.AddHeader("Content-Disposition", "attachment; filename=\"" + nombreArchivo + "\"");
            Response.BinaryWrite(pdf);
        }

        //-- si se esta descargando, no se agrega el HTML al final del PDF
        protected override void Render(System.Web.UI.HtmlTextWriter writer)
        {
            if (descargando) return;
            base.Render(writer);
        }

        protected void btnVerificarPdf_Click(object sender, EventArgs e)
        {
            if (!fuPdf.HasFile)
            {
                MostrarMensaje("Selecciona el PDF que quieres verificar.", "alert-warning");
                return;
            }

            //-- el archivo se revisa en memoria, no se guarda en el servidor
            string mensaje;
            bool ok = nInforme.VerificarPdf(fuPdf.FileBytes, out mensaje);
            MostrarMensaje(mensaje, ok ? "alert-success" : "alert-danger");
        }

        protected void btnGenerar_Click(object sender, EventArgs e)
        {
            DateTime fechaDesde;
            DateTime fechaHasta;

            if (!IntentarParsearFecha(dtpDesde.Text, out fechaDesde) ||
                !IntentarParsearFecha(dtpHasta.Text, out fechaHasta))
            {
                MostrarMensaje("Ingresa fechas válidas en Desde y Hasta.", "alert-warning");
                return;
            }

            if (Sesion.Usuario == null)
            {
                MostrarMensaje("No se encontró una sesión de usuario activa.", "alert-danger");
                return;
            }

            string tipoNormalizado = NormalizarTipoInforme(cmbInforme.SelectedValue);
            string mensaje;
            int idGenerado = nInforme.Generar(tipoNormalizado, fechaDesde, fechaHasta, Sesion.Usuario.Id, out mensaje);

            if (idGenerado <= 0)
            {
                MostrarMensaje(mensaje, "alert-warning");
                return;
            }

            MostrarMensaje(mensaje + " (ID #" + idGenerado + ")", "alert-success");
            CargarVistaPrevia(idGenerado);
            CargarInformes();
        }

        private void CargarVistaPrevia(int idInforme)
        {
            E_Informe inf = nInforme.ObtenerPorId(idInforme);
            if (inf == null) return;

            lblEstadoInforme.Text = inf.Estado;
            lblEstadoInforme.CssClass = string.Equals(inf.Estado, "Autorizado", StringComparison.OrdinalIgnoreCase)
                ? "badge bg-success"
                : "badge bg-warning text-dark";

            var filas = new List<FilaVistaPrevia>();

            if (!string.IsNullOrWhiteSpace(inf.ContenidoJson))
            {
                var serializer = new JavaScriptSerializer();
                var data = serializer.Deserialize<Dictionary<string, object>>(inf.ContenidoJson);

                if (data != null && data.ContainsKey("Movimientos") && data["Movimientos"] is System.Collections.IEnumerable movimientos)
                {
                    foreach (object item in movimientos)
                    {
                        if (item is Dictionary<string, object> dict)
                        {
                            decimal debe = ConvertirDecimal(dict, "Debe");
                            decimal haber = ConvertirDecimal(dict, "Haber");

                            filas.Add(new FilaVistaPrevia
                            {
                                Codigo = ObtenerTexto(dict, "CodigoCuenta"),
                                Cuenta = ObtenerTexto(dict, "NombreCuenta"),
                                Debe = debe,
                                Haber = haber,
                                Saldo = ConvertirDecimal(dict, "Saldo")
                            });
                        }
                    }
                }

                MostrarTotales(data);
            }

            gvVistaPrevia.DataSource = filas;
            gvVistaPrevia.DataBind();
        }

        private void MostrarTotales(Dictionary<string, object> data)
        {
            txtUtilidad.Text = ConvertirDecimal(data, "Utilidad").ToString("N2");

            if (!data.ContainsKey("Cuadrado"))
            {
                lblVerificacionBalance.Text = "No aplica";
                lblVerificacionBalance.CssClass = "badge bg-secondary";
                return;
            }

            bool cuadrado = Convert.ToBoolean(data["Cuadrado"]);
            decimal activo = ConvertirDecimal(data, "Activo");
            decimal pasivoPatrimonio = ConvertirDecimal(data, "Pasivo") + ConvertirDecimal(data, "Patrimonio");

            lblVerificacionBalance.Text = (cuadrado ? "Cuadrado: " : "No cuadra: ") +
                activo.ToString("N2") + (cuadrado ? " = " : " / ") + pasivoPatrimonio.ToString("N2");
            lblVerificacionBalance.CssClass = cuadrado ? "badge bg-success" : "badge bg-danger";
        }

        private void MostrarMensaje(string texto, string cssAlert)
        {
            pnlMensaje.Visible = true;
            pnlMensaje.CssClass = "alert " + cssAlert;
            litMensaje.Text = System.Web.HttpUtility.HtmlEncode(texto);
        }
        private static string NormalizarTipoInforme(string valorUi)
        {
            if (string.IsNullOrWhiteSpace(valorUi)) return "";
            string limpio = valorUi.Trim();
            if (string.Equals(limpio, "DiarioGeneral", StringComparison.OrdinalIgnoreCase))
                return "Diario general";
            return limpio;
        }

        private static bool IntentarParsearFecha(string texto, out DateTime fecha)
        {
            fecha = DateTime.MinValue;
            if (string.IsNullOrWhiteSpace(texto)) return false;

            string[] formatos = { "yyyy-MM-dd", "MM/dd/yyyy", "dd/MM/yyyy" };
            return DateTime.TryParseExact(
                texto.Trim(),
                formatos,
                CultureInfo.InvariantCulture,
                DateTimeStyles.None,
                out fecha
            ) || DateTime.TryParse(texto.Trim(), out fecha);
        }

        private static string ObtenerTexto(Dictionary<string, object> dict, string key)
        {
            if (dict == null || !dict.ContainsKey(key) || dict[key] == null) return "";
            return dict[key].ToString();
        }

        private static decimal ConvertirDecimal(Dictionary<string, object> dict, string key)
        {
            if (dict == null || !dict.ContainsKey(key) || dict[key] == null) return 0m;
            return Convert.ToDecimal(dict[key], CultureInfo.InvariantCulture);
        }

        public class FilaVistaPrevia
        {
            public string Codigo { get; set; }
            public string Cuenta { get; set; }
            public decimal Debe { get; set; }
            public decimal Haber { get; set; }
            public decimal Saldo { get; set; }
        }
    }
}