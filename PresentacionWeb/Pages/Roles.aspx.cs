using System;
using System.Collections.Generic;
using System.Web;
using System.Web.UI.WebControls;
using Entidades;
using Negocio;

namespace PresentacionWeb.Pages
{
    public partial class Roles : PaginaBase
    {
        //-- la pagina NUNCA toca la base de datos: todo pasa por Negocio
        private N_Rol n_rol = new N_Rol();

        //-- solo entran los roles que tengan el modulo "Roles y permisos" (normalmente el Administrador)
        protected override string ModuloRequerido
        {
            get { return "Roles y permisos"; }
        }

        //-- id del rol que se esta editando (0 = rol nuevo)
        private int IdSeleccionado
        {
            get
            {
                object valor = ViewState["idRol"];
                return valor == null ? 0 : (int)valor;
            }
            set { ViewState["idRol"] = value; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack)
            {
                lblMensaje.Visible = false;
                return;
            }

            try
            {
                CargarModulos();
                Limpiar();
                CargarGrid();
            }
            catch (Exception ex)
            {
                MostrarError(ex);
            }
        }

        private void CargarModulos()
        {
            cblModulos.DataSource = n_rol.ListarModulos();
            cblModulos.DataTextField = "Value";
            cblModulos.DataValueField = "Key";
            cblModulos.DataBind();
        }

        private void CargarGrid()
        {
            gvRoles.DataSource = n_rol.ListarTodos();
            gvRoles.DataBind();
        }

        private void Limpiar()
        {
            IdSeleccionado = 0;
            lblModo.Text = "Nuevo rol";
            txtNombre.Text = "";
            txtDescripcion.Text = "";
            chkControlTotal.Checked = false;
            cblModulos.ClearSelection();
            ddlEstado.SelectedValue = "1";
            ddlEstado.Enabled = false;
            btnGuardar.Enabled = true;
            btnActualizar.Enabled = false;
        }

        private E_Rol LeerFormulario()
        {
            E_Rol r = new E_Rol();
            r.Id = IdSeleccionado;
            r.Nombre = txtNombre.Text;
            r.Descripcion = txtDescripcion.Text;
            r.ControlTotal = chkControlTotal.Checked;
            r.Estado = ddlEstado.SelectedValue == "1";

            foreach (ListItem item in cblModulos.Items)
            {
                int id;
                if (item.Selected && int.TryParse(item.Value, out id)) r.IdsModulos.Add(id);
            }
            return r;
        }

        protected void btnGuardar_Click(object sender, EventArgs e)
        {
            Guardar();
        }

        protected void btnActualizar_Click(object sender, EventArgs e)
        {
            Guardar();
        }

        private void Guardar()
        {
            try
            {
                string mensaje;
                bool ok = n_rol.GuardarRol(LeerFormulario(), out mensaje);
                Avisar(mensaje, ok ? "success" : "warning");

                if (ok)
                {
                    Limpiar();
                    CargarGrid();
                }
            }
            catch (Exception ex)
            {
                MostrarError(ex);
            }
        }

        protected void btnLimpiar_Click(object sender, EventArgs e)
        {
            Limpiar();
        }

        //-- clic en "Editar": pasa los datos del rol al formulario
        protected void gvRoles_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "Editar") return;

            try
            {
                int id = Convert.ToInt32(e.CommandArgument);
                E_Rol r = n_rol.ListarTodos().Find(x => x.Id == id);
                if (r == null)
                {
                    Avisar("No se encontró el rol.", "warning");
                    return;
                }

                IdSeleccionado = r.Id;
                lblModo.Text = "Editando: " + HttpUtility.HtmlEncode(r.Nombre);
                txtNombre.Text = r.Nombre;
                txtDescripcion.Text = r.Descripcion;
                chkControlTotal.Checked = r.ControlTotal;
                ddlEstado.SelectedValue = r.Estado ? "1" : "0";
                ddlEstado.Enabled = true;

                cblModulos.ClearSelection();
                foreach (int idModulo in r.IdsModulos)
                {
                    ListItem item = cblModulos.Items.FindByValue(idModulo.ToString());
                    if (item != null) item.Selected = true;
                }

                btnGuardar.Enabled = false;
                btnActualizar.Enabled = true;
            }
            catch (Exception ex)
            {
                MostrarError(ex);
            }
        }

        private void Avisar(string mensaje, string tipo)
        {
            lblMensaje.Text = HttpUtility.HtmlEncode(mensaje);
            lblMensaje.CssClass = "alert alert-" + tipo + " d-block";
            lblMensaje.Visible = true;
        }

        private void MostrarError(Exception ex)
        {
            ManejadorErrores.RegError(ex);
            Avisar(ManejadorErrores.ObtnMensaje(ex), "danger");
        }
    }
}
