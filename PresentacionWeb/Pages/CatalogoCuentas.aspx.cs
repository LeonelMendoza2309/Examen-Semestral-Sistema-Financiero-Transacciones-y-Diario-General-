using System;
using Entidades;
using Negocio;

namespace PresentacionWeb.Pages
{
    public partial class CatalogoCuentas : PaginaBase
    {
        private readonly N_Cuenta nCuenta = new N_Cuenta();

        protected override string ModuloRequerido
        {
            get { return "Catálogo de cuentas"; }
        }

        private int CuentaSeleccionadaId
        {
            get { return ViewState["CuentaSeleccionadaId"] != null ? (int)ViewState["CuentaSeleccionadaId"] : 0; }
            set { ViewState["CuentaSeleccionadaId"] = value; }
        }

        //-- solo comodidad: el permiso real se comprueba en Negocio (Seguridad)
        private void AplicarPermisos()
        {
            Deshabilitar(btnGuardar, Seguridad.CuentaCrear);
            Deshabilitar(btnActualizar, Seguridad.CuentaEditar);
            Deshabilitar(btnEstado, Seguridad.CuentaEstado);
        }

        private static void Deshabilitar(System.Web.UI.WebControls.Button boton, string accion)
        {
            if (Seguridad.TieneAccion(accion)) return;
            boton.Enabled = false;
            boton.ToolTip = "Tu rol no tiene permiso para esta acción.";
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            AplicarPermisos();
            if (IsPostBack) return;
            PrepararNuevo(false);
            CargarCuentas();
        }

        protected void btnNuevo_Click(object sender, EventArgs e)
        {
            PrepararNuevo(true);
            txtNombre.Focus();
        }

        //-- al elegir la clase: sugiere la naturaleza y muestra el codigo que se generara
        protected void cmbClase_SelectedIndexChanged(object sender, EventArgs e)
        {
            int clase;
            int.TryParse(cmbClase.SelectedValue, out clase);

            string naturaleza = (clase == 1 || clase == 5 || clase == 6) ? "Deudora"
                              : (clase >= 2 && clase <= 4) ? "Acreedora" : null;   //-- clase 7: la elige el usuario
            if (naturaleza != null && cmbNaturaleza.Items.FindByValue(naturaleza) != null)
                cmbNaturaleza.SelectedValue = naturaleza;

            if (CuentaSeleccionadaId == 0)   //-- cuenta nueva: vista previa del codigo
                txtCodigo.Text = nCuenta.SiguienteCodigo(clase);
        }

        protected void btnLimpiar_Click(object sender, EventArgs e)
        {
            PrepararNuevo(true);
            txtBuscar.Text = "";
            CargarCuentas();
        }

        protected void btnGuardar_Click(object sender, EventArgs e)
        {
            if (Sesion.Usuario == null)
            {
                MostrarMensaje("No hay una sesión activa.", "alert-danger");
                return;
            }

            E_Cuenta cuenta = LeerFormulario(0);
            string mensaje;
            int idNuevo = nCuenta.Guardar(cuenta, Sesion.Usuario.Id, out mensaje);

            if (idNuevo <= 0)
            {
                MostrarMensaje(mensaje, "alert-warning");
                return;
            }

            CuentaSeleccionadaId = idNuevo;
            E_Cuenta guardada = nCuenta.ObtenerPorId(idNuevo);
            if (guardada != null)
            {
                txtCodigo.Text = guardada.Codigo;   //-- el codigo generado
                txtFechaRegistro.Text = guardada.FechaRegistro.ToString("yyyy-MM-dd HH:mm");
            }

            CargarCuentas();
            MostrarMensaje(mensaje, "alert-success");
        }

        protected void btnActualizar_Click(object sender, EventArgs e)
        {
            if (Sesion.Usuario == null)
            {
                MostrarMensaje("No hay una sesión activa.", "alert-danger");
                return;
            }

            int id = ObtenerIdSeleccionado();
            if (id <= 0)
            {
                MostrarMensaje("Selecciona una cuenta de la tabla para actualizar.", "alert-warning");
                return;
            }

            E_Cuenta cuenta = LeerFormulario(id);
            string mensaje;
            bool ok = nCuenta.Actualizar(cuenta, Sesion.Usuario.Id, out mensaje);
            MostrarMensaje(mensaje, ok ? "alert-success" : "alert-warning");

            if (ok)
            {
                E_Cuenta guardada = nCuenta.ObtenerPorId(id);
                if (guardada != null) txtCodigo.Text = guardada.Codigo;   //-- cambia si cambio la clase
                CargarCuentas();
            }
        }

        protected void btnEstado_Click(object sender, EventArgs e)
        {
            if (Sesion.Usuario == null)
            {
                MostrarMensaje("No hay una sesión activa.", "alert-danger");
                return;
            }

            int id = ObtenerIdSeleccionado();
            if (id <= 0)
            {
                MostrarMensaje("Selecciona una cuenta de la tabla.", "alert-warning");
                return;
            }

            string mensaje;
            bool ok = nCuenta.CambiarEstado(id, Sesion.Usuario.Id, out mensaje);
            MostrarMensaje(mensaje, ok ? "alert-success" : "alert-warning");

            if (ok)
                CargarCuentas();
        }

        protected void btnConsultar_Click(object sender, EventArgs e)
        {
            pnlMensaje.Visible = false;
            CargarCuentas();
        }

        protected void gvCuentas_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (gvCuentas.SelectedDataKey == null) return;
            int id = Convert.ToInt32(gvCuentas.SelectedDataKey.Value);
            E_Cuenta cuenta = nCuenta.ObtenerPorId(id);
            if (cuenta == null) return;

            CuentaSeleccionadaId = cuenta.Id;
            txtCodigo.Text = cuenta.Codigo;
            txtNombre.Text = cuenta.Nombre;

            if (cmbClase.Items.FindByValue(cuenta.Clase.ToString()) != null)
                cmbClase.SelectedValue = cuenta.Clase.ToString();

            if (cmbNaturaleza.Items.FindByValue(cuenta.Naturaleza) != null)
                cmbNaturaleza.SelectedValue = cuenta.Naturaleza;

            txtRegistradoPor.Text = cuenta.RegistradoPor.ToString();
            txtFechaRegistro.Text = cuenta.FechaRegistro != DateTime.MinValue
                ? cuenta.FechaRegistro.ToString("yyyy-MM-dd HH:mm")
                : "";

            pnlMensaje.Visible = false;
        }

        private int ObtenerIdSeleccionado()
        {
            if (CuentaSeleccionadaId > 0)
                return CuentaSeleccionadaId;

            if (gvCuentas.SelectedDataKey != null)
            {
                CuentaSeleccionadaId = Convert.ToInt32(gvCuentas.SelectedDataKey.Value);
                return CuentaSeleccionadaId;
            }

            return 0;
        }

        private E_Cuenta LeerFormulario(int id)
        {
            int clase = 1;
            int.TryParse(cmbClase.SelectedValue, out clase);

            return new E_Cuenta
            {
                Id = id,
                Codigo = txtCodigo.Text,
                Nombre = txtNombre.Text,
                Clase = clase,
                Naturaleza = cmbNaturaleza.SelectedValue,
                Estado = true
            };
        }

        private void PrepararNuevo(bool ocultarMensaje)
        {
            CuentaSeleccionadaId = 0;
            txtNombre.Text = "";
            cmbClase.SelectedIndex = 0;
            cmbNaturaleza.SelectedIndex = 0;
            txtCodigo.Text = nCuenta.SiguienteCodigo(1);   //-- vista previa del codigo de la primera clase
            txtRegistradoPor.Text = Sesion.Usuario != null ? Sesion.Usuario.Nombre : "";
            txtFechaRegistro.Text = DateTime.Now.ToString("yyyy-MM-dd HH:mm");
            if (ocultarMensaje)
                pnlMensaje.Visible = false;
        }

        private void CargarCuentas()
        {
            gvCuentas.DataSource = nCuenta.Listar(txtBuscar.Text);
            gvCuentas.DataBind();
        }

        private void MostrarMensaje(string texto, string cssAlert)
        {
            pnlMensaje.Visible = true;
            pnlMensaje.CssClass = "alert " + cssAlert;
            litMensaje.Text = System.Web.HttpUtility.HtmlEncode(texto);
        }
    }
}