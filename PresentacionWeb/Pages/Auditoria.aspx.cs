using System;
using System.Collections.Generic;
using System.Linq;
using Entidades;
using Negocio;

namespace PresentacionWeb.Pages
{
    public partial class Auditoria : PaginaBase
    {
        private readonly N_Auditoria nAuditoria = new N_Auditoria();

        protected override string ModuloRequerido
        {
            get { return "Auditoría"; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;
            CargarBitacora();
        }

        protected void btnFiltrar_Click(object sender, EventArgs e)
        {
            txtAnterior.Text = "";
            txtNuevo.Text = "";
            pnlMensaje.Visible = false;
            CargarBitacora();
        }

        protected void gvBitacora_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (gvBitacora.SelectedDataKey == null) return;
            int idLog = Convert.ToInt32(gvBitacora.SelectedDataKey.Value);

            var registros = ObtenerRegistrosFiltrados();
            E_Auditoria item = registros != null ? registros.FirstOrDefault(x => x.Id == idLog) : null;
            if (item == null) return;

            txtAnterior.Text = FormatearJson(item.ValoresAnteriores);
            txtNuevo.Text = FormatearJson(item.ValoresNuevos);
        }

        private List<E_Auditoria> ObtenerRegistrosFiltrados()
        {
            string tabla = cmbTabla.SelectedValue;
            string accion = cmbAccion.SelectedValue;

            DateTime? desde = null;
            DateTime? hasta = null;

            DateTime dTemp;
            if (DateTime.TryParse(dtpDesde.Text, out dTemp))
                desde = dTemp.Date;

            if (DateTime.TryParse(dtpHasta.Text, out dTemp))
                hasta = dTemp.Date.AddDays(1).AddSeconds(-1);

            return nAuditoria.Listar(tabla, accion, null, desde, hasta);
        }

        private void CargarBitacora()
        {
            try
            {
                var lista = ObtenerRegistrosFiltrados();
                gvBitacora.DataSource = lista;
                gvBitacora.DataBind();
            }
            catch (Exception ex)
            {
                ManejadorErrores.RegError(ex);
                MostrarMensaje("No se pudo consultar la bitácora.", "alert-danger");
            }
        }

        private static string FormatearJson(string json)
        {
            if (string.IsNullOrWhiteSpace(json)) return "";
            return json.Replace(",", ",\r\n");
        }

        private void MostrarMensaje(string texto, string cssAlert)
        {
            pnlMensaje.Visible = true;
            pnlMensaje.CssClass = "alert " + cssAlert;
            litMensaje.Text = System.Web.HttpUtility.HtmlEncode(texto);
        }
    }
}