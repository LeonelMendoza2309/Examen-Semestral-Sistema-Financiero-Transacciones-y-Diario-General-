using System;
using System.Collections.Generic;
using System.Web.UI.WebControls;
using Entidades;
using Negocio;

namespace PresentacionWeb.Pages
{
    public partial class Autorizacion : PaginaBase
    {
        private readonly N_Informe nInforme = new N_Informe();

        protected override string ModuloRequerido
        {
            get { return "Autorización y firma"; }
        }

        //-- resultado de la ultima revision de integridad: id del informe -> true = integro
        private Dictionary<int, bool> integridad = new Dictionary<int, bool>();

        private int InformeSeleccionadoId
        {
            get { return ViewState["InformeSeleccionadoId"] != null ? (int)ViewState["InformeSeleccionadoId"] : 0; }
            set { ViewState["InformeSeleccionadoId"] = value; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            //-- solo comodidad: el permiso real se comprueba en Negocio (Seguridad)
            if (!Seguridad.TieneAccion(Seguridad.InformeAutorizar))
            {
                btnAutorizar.Enabled = false;
                btnAutorizar.ToolTip = "Solo el Gerente Financiero puede autorizar y firmar.";
            }

            if (IsPostBack) return;
            ResetearSello();
            CargarInformes();
        }

        protected void ddlFiltroEstado_SelectedIndexChanged(object sender, EventArgs e)
        {
            InformeSeleccionadoId = 0;
            ResetearSello();
            CargarInformes();
        }

        protected void gvInformes_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (gvInformes.SelectedDataKey == null) return;
            InformeSeleccionadoId = Convert.ToInt32(gvInformes.SelectedDataKey.Value);
            CargarDetalleFirma(InformeSeleccionadoId, true);   //-- al seleccionar se verifica solo
        }

        //-- pone la etiqueta INTEGRO / ALTERADO en cada fila (y la pinta de rojo si fue modificado)
        protected void gvInformes_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType != DataControlRowType.DataRow) return;

            E_Informe inf = e.Row.DataItem as E_Informe;
            Label lbl = e.Row.FindControl("lblIntegridad") as Label;
            if (inf == null || lbl == null) return;

            bool ok;
            if (!integridad.TryGetValue(inf.Id, out ok)) return;

            if (ok)
            {
                lbl.Text = "ÍNTEGRO";
                lbl.CssClass = "badge bg-success";
            }
            else
            {
                lbl.Text = "ALTERADO";
                lbl.CssClass = "badge bg-danger";
                e.Row.CssClass = "table-danger";
            }
        }

        protected void btnAutorizar_Click(object sender, EventArgs e)
        {
            if (Sesion.Usuario == null)
            {
                MostrarMensaje("No hay una sesión activa.", "alert-danger");
                return;
            }

            int idInforme = ObtenerIdInformeActual();
            if (idInforme <= 0)
            {
                MostrarMensaje("Selecciona un informe de la tabla para autorizar.", "alert-warning");
                return;
            }

            string mensaje;
            bool ok = nInforme.Autorizar(idInforme, Sesion.Usuario.Id, out mensaje);
            MostrarMensaje(mensaje, ok ? "alert-success" : "alert-warning");

            if (ok)
            {
                CargarInformes();
                CargarDetalleFirma(idInforme, true);
            }
        }

        protected void btnVerificarIntegridad_Click(object sender, EventArgs e)
        {
            int idInforme = ObtenerIdInformeActual();
            if (idInforme <= 0)
            {
                MostrarMensaje("Selecciona un informe de la tabla para verificar su integridad.", "alert-warning");
                return;
            }

            CargarDetalleFirma(idInforme, true);
        }

        private int ObtenerIdInformeActual()
        {
            if (InformeSeleccionadoId > 0)
                return InformeSeleccionadoId;

            if (gvInformes.SelectedDataKey != null)
            {
                InformeSeleccionadoId = Convert.ToInt32(gvInformes.SelectedDataKey.Value);
                return InformeSeleccionadoId;
            }

            return 0;
        }

        private void CargarDetalleFirma(int idInforme, bool verificar)
        {
            E_Informe inf = nInforme.ObtenerPorId(idInforme);
            if (inf == null)
            {
                ResetearSello();
                return;
            }

            bool tieneFirma = inf.Firma != null && inf.Firma.Length > 0;

            //-- la firma no se muestra (son bytes sin sentido para el usuario): solo quien la puso, cuando y con que certificado
            if (tieneFirma && inf.AutorizadoPor.HasValue)
            {
                string huella = inf.HuellaCertificado ?? "";
                if (huella.Length > 16) huella = huella.Substring(0, 16) + "…";
                litDetalleFirma.Text = "Autorizado y firmado por <strong>" + System.Web.HttpUtility.HtmlEncode(inf.NombreAutorizador ?? "") + "</strong>" +
                    (inf.FechaAutorizacion.HasValue ? " el " + inf.FechaAutorizacion.Value.ToString("yyyy-MM-dd HH:mm") : "") +
                    "<br />Certificado (huella): <code>" + System.Web.HttpUtility.HtmlEncode(huella) + "</code>";
            }
            else
            {
                litDetalleFirma.Text = "Este informe todavía no tiene firma digital.";
            }

            //-- aunque este pendiente, si el contenido ya no coincide con su hash fue modificado
            if (!string.Equals(N_Informe.CalcularSha512Hex(inf.ContenidoJson), inf.HashContenido, StringComparison.OrdinalIgnoreCase))
            {
                lblSello.Text = "ALTERADO";
                lblSello.CssClass = "badge bg-danger fs-6";
                MostrarMensaje("¡Alerta! El contenido del informe #" + inf.Id + " fue modificado después de generarse.", "alert-danger");
                ManejadorErrores.RegSeguridad("INTEGRIDAD VIOLADA informe=" + inf.Id + " (contenido no coincide con su hash)");
                return;
            }

            if (!string.Equals(inf.Estado, "Autorizado", StringComparison.OrdinalIgnoreCase) || !tieneFirma)
            {
                lblSello.Text = "PENDIENTE DE FIRMA";
                lblSello.CssClass = "badge bg-warning text-dark fs-6";
                if (verificar)
                    MostrarMensaje("El informe aún no está autorizado ni firmado digitalmente.", "alert-info");
                return;
            }

            if (!verificar)
            {
                lblSello.Text = "FIRMADO (SIN VERIFICAR)";
                lblSello.CssClass = "badge bg-info text-dark fs-6";
                return;
            }

            bool valida;
            try
            {
                valida = FirmaInformeHelper.VerificarFirma(inf.ContenidoJson, inf.HashContenido, inf.Firma);
            }
            catch (Exception ex)
            {
                ManejadorErrores.RegError(ex);
                lblSello.Text = "NO SE PUDO VERIFICAR";
                lblSello.CssClass = "badge bg-secondary fs-6";
                MostrarMensaje("No se pudo verificar la firma. Revisa el certificado (Web.config) y su clave (Secretos.config).", "alert-danger");
                return;
            }
            if (valida)
            {
                lblSello.Text = "FIRMA VÁLIDA E ÍNTEGRA";
                lblSello.CssClass = "badge bg-success fs-6";
                MostrarMensaje("La firma digital RSA SHA-256 y el hash del informe son válidos.", "alert-success");
            }
            else
            {
                lblSello.Text = "FIRMA INVÁLIDA / ALTERADO";
                lblSello.CssClass = "badge bg-danger fs-6";
                ManejadorErrores.RegSeguridad("INTEGRIDAD VIOLADA informe=" + inf.Id + " (firma no valida)");
                MostrarMensaje("¡Alerta! La firma digital no coincide o el contenido del informe fue modificado.", "alert-danger");
            }
        }

        private void ResetearSello()
        {
            lblSello.Text = "SIN VERIFICAR";
            lblSello.CssClass = "badge bg-secondary fs-6";
            litDetalleFirma.Text = "";
        }

        private void CargarInformes()
        {
            string estado = ddlFiltroEstado != null ? ddlFiltroEstado.SelectedValue : "";
            integridad = nInforme.VerificarIntegridadTodos();   //-- se revisa en cada carga, no se guarda

            List<int> alterados = new List<int>();
            foreach (KeyValuePair<int, bool> par in integridad)
                if (!par.Value) alterados.Add(par.Key);

            pnlAlteracion.Visible = alterados.Count > 0;
            litAlteracion.Text = alterados.Count == 0 ? "" :
                " Se detectaron informes modificados o cuya firma no se pudo comprobar (Id: " + string.Join(", ", alterados) +
                "). No deben usarse ni autorizarse; avisa al administrador.";

            gvInformes.DataSource = nInforme.Listar(null, estado);
            gvInformes.DataBind();
        }

        private void MostrarMensaje(string texto, string cssAlert)
        {
            pnlMensaje.Visible = true;
            pnlMensaje.CssClass = "alert " + cssAlert;
            litMensaje.Text = System.Web.HttpUtility.HtmlEncode(texto);
        }
    }
}