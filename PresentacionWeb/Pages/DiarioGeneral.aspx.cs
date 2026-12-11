using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Web.UI.WebControls;
using Entidades;
using Negocio;

namespace PresentacionWeb.Pages
{
    public partial class DiarioGeneral : PaginaBase
    {
        private readonly N_Transaccion nTransaccion = new N_Transaccion();
        private readonly N_Cuenta nCuenta = new N_Cuenta();

        protected override string ModuloRequerido
        {
            get { return "Diario general"; }
        }

        private List<E_DetalleTransaccion> LineasActuales
        {
            get
            {
                if (ViewState["LineasActuales"] == null)
                    ViewState["LineasActuales"] = new List<E_DetalleTransaccion>();
                return (List<E_DetalleTransaccion>)ViewState["LineasActuales"];
            }
            set { ViewState["LineasActuales"] = value; }
        }

        //-- solo comodidad: el permiso real se comprueba en Negocio (Seguridad)
        private void AplicarPermisos()
        {
            Deshabilitar(btnAgregarLinea, Seguridad.AsientoRegistrar);
            Deshabilitar(btnGuardar, Seguridad.AsientoRegistrar);
            Deshabilitar(btnAnular, Seguridad.AsientoAnular);
        }

        private static void Deshabilitar(Button boton, string accion)
        {
            if (Seguridad.TieneAccion(accion)) return;
            boton.Enabled = false;
            boton.ToolTip = "Tu rol no tiene permiso para esta acción.";
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            AplicarPermisos();
            if (IsPostBack) return;

            if (Sesion.Usuario != null)
                txtRegistradoPor.Text = Sesion.Usuario.Nombre;

            LimpiarFormulario(false);
            CargarCuentas();
            CargarHistorial();
        }

        protected void btnAgregarLinea_Click(object sender, EventArgs e)
        {
            if (AsientoYaGuardado()) return;

            int idCuenta;
            if (!int.TryParse(cmbCuenta.SelectedValue, out idCuenta) || idCuenta <= 0)
            {
                MostrarMensaje("Selecciona una cuenta válida.", "alert-warning");
                return;
            }

            decimal debe = ParseDecimal(txtDebe.Text);
            decimal haber = ParseDecimal(txtHaber.Text);

            if (debe < 0m || haber < 0m || (debe == 0m && haber == 0m) || (debe > 0m && haber > 0m))
            {
                MostrarMensaje("Ingresa un monto mayor a cero en Debe o en Haber (no ambos ni negativos).", "alert-warning");
                return;
            }

            string textoSeleccionado = cmbCuenta.SelectedItem != null ? cmbCuenta.SelectedItem.Text : "";
            string codigo = "";
            string nombreCuenta = textoSeleccionado;
            int sep = textoSeleccionado.IndexOf(" - ", StringComparison.Ordinal);
            if (sep > 0)
            {
                codigo = textoSeleccionado.Substring(0, sep).Trim();
                nombreCuenta = textoSeleccionado.Substring(sep + 3).Trim();
            }

            var lista = LineasActuales;
            lista.Add(new E_DetalleTransaccion
            {
                IdCuenta = idCuenta,
                CodigoCuenta = codigo,
                NombreCuenta = nombreCuenta,
                Debe = debe,
                Haber = haber
            });
            LineasActuales = lista;

            txtDebe.Text = "";
            txtHaber.Text = "";
            RefrescarGrillaLineas();
            pnlMensaje.Visible = false;
        }

        protected void btnGuardar_Click(object sender, EventArgs e)
        {
            if (Sesion.Usuario == null)
            {
                MostrarMensaje("No hay una sesión activa.", "alert-danger");
                return;
            }

            if (AsientoYaGuardado()) return;

            DateTime fecha;
            if (!DateTime.TryParse(dtpFecha.Text, out fecha))
            {
                MostrarMensaje("Ingresa una fecha válida.", "alert-warning");
                return;
            }

            E_Transaccion tx = new E_Transaccion
            {
                Fecha = fecha,
                Descripcion = txtDescripcion.Text,
                Detalles = LineasActuales
            };

            string mensaje;
            int idGenerado = nTransaccion.Registrar(tx, Sesion.Usuario.Id, out mensaje);

            if (idGenerado <= 0)
            {
                MostrarMensaje(mensaje, "alert-warning");
                return;
            }

            txtNumero.Text = idGenerado.ToString();
            txtEstado.Text = "Activa";
            CargarHistorial();
            MostrarMensaje("Asiento #" + idGenerado + " guardado correctamente.", "alert-success");
        }

        //-- si el formulario muestra un asiento guardado, no se puede volver a guardar (se duplicaria)
        private bool AsientoYaGuardado()
        {
            if (string.IsNullOrWhiteSpace(txtNumero.Text)) return false;

            MostrarMensaje("Este asiento ya está guardado. Pulsa \"Nuevo\" para registrar otro.", "alert-warning");
            return true;
        }

        protected void btnAnular_Click(object sender, EventArgs e)
        {
            if (Sesion.Usuario == null)
            {
                MostrarMensaje("No hay una sesión activa.", "alert-danger");
                return;
            }

            int idTx;
            if (!int.TryParse(txtNumero.Text, out idTx) || idTx <= 0)
            {
                MostrarMensaje("Selecciona una transacción del historial para anular.", "alert-warning");
                return;
            }

            string mensaje;
            bool ok = nTransaccion.Anular(idTx, txtMotivoAnulacion.Text, Sesion.Usuario.Id, out mensaje);
            MostrarMensaje(mensaje, ok ? "alert-success" : "alert-warning");

            if (ok)
            {
                txtEstado.Text = "Anulada";
                txtMotivoAnulacion.Text = "";
                CargarHistorial();
            }
        }

        protected void btnNuevo_Click(object sender, EventArgs e)
        {
            LimpiarFormulario(true);
            pnlMensaje.Visible = false;
        }

        protected void gvHistorial_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (gvHistorial.SelectedDataKey == null) return;
            int idTx = Convert.ToInt32(gvHistorial.SelectedDataKey.Value);

            E_Transaccion tx = nTransaccion.Listar().FirstOrDefault(x => x.Id == idTx);
            if (tx == null) return;

            txtNumero.Text = tx.Id.ToString();
            dtpFecha.Text = tx.Fecha.ToString("yyyy-MM-dd");
            txtDescripcion.Text = tx.Descripcion;
            txtRegistradoPor.Text = tx.NombreRegistrador ?? "";
            txtEstado.Text = tx.Estado;

            LineasActuales = nTransaccion.ObtenerDetalle(idTx);
            RefrescarGrillaLineas();
        }

        private void LimpiarFormulario(bool ocultarAlerta)
        {
            txtNumero.Text = "";
            dtpFecha.Text = DateTime.Today.ToString("yyyy-MM-dd");
            txtDescripcion.Text = "";
            txtEstado.Text = "Nuevo";
            txtDebe.Text = "";
            txtHaber.Text = "";
            txtMotivoAnulacion.Text = "";
            LineasActuales = new List<E_DetalleTransaccion>();
            RefrescarGrillaLineas();
            if (ocultarAlerta) pnlMensaje.Visible = false;
        }

        private void RefrescarGrillaLineas()
        {
            var lista = LineasActuales;
            gvLineas.DataSource = lista;
            gvLineas.DataBind();

            decimal totalDebe = lista.Sum(x => x.Debe);
            decimal totalHaber = lista.Sum(x => x.Haber);

            txtTotalDebe.Text = totalDebe.ToString("N2");
            txtTotalHaber.Text = totalHaber.ToString("N2");
        }

        private void CargarCuentas()
        {
            cmbCuenta.Items.Clear();
            cmbCuenta.Items.Add(new ListItem("-- Selecciona una cuenta --", "0"));

            //-- Ajusta el método/propiedades según tu N_Cuenta / E_Cuenta
            var cuentas = nCuenta.Listar(soloActivas: true);
            if (cuentas != null)
            {
                foreach (var c in cuentas)
                {
                    cmbCuenta.Items.Add(new ListItem(c.Codigo + " - " + c.Nombre, c.Id.ToString()));
                }
            }
        }

        private void CargarHistorial()
        {
            gvHistorial.DataSource = nTransaccion.Listar();
            gvHistorial.DataBind();
        }

        private static decimal ParseDecimal(string texto)
        {
            if (string.IsNullOrWhiteSpace(texto)) return 0m;
            decimal valor;
            if (decimal.TryParse(texto.Trim(), NumberStyles.Any, CultureInfo.CurrentCulture, out valor))
                return valor;
            if (decimal.TryParse(texto.Trim(), NumberStyles.Any, CultureInfo.InvariantCulture, out valor))
                return valor;
            return 0m;
        }

        private void MostrarMensaje(string texto, string cssAlert)
        {
            pnlMensaje.Visible = true;
            pnlMensaje.CssClass = "alert " + cssAlert;
            litMensaje.Text = System.Web.HttpUtility.HtmlEncode(texto);
        }
    }
}