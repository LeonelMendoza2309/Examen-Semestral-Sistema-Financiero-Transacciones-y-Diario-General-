using System;
using System.Collections.Generic;
using System.Web;
using System.Web.UI.WebControls;
using Entidades;
using Negocio;

namespace PresentacionWeb.Pages
{
    public partial class Usuarios : PaginaBase
    {
        //-- capas de negocio que usa esta pagina (la pagina NUNCA toca la base de datos)
        private N_Usuario n_usuario = new N_Usuario();
        private N_Rol n_rol = new N_Rol();

        //-- PaginaBase revisa que el rol tenga este modulo antes de mostrar la pagina
        protected override string ModuloRequerido
        {
            get { return "Usuarios"; }
        }

        //-- id del usuario que se esta editando (0 = usuario nuevo). Se guarda en ViewState
        //-- porque la pagina web "se olvida" de todo entre un clic y otro
        private int IdSeleccionado
        {
            get
            {
                object valor = ViewState["idSeleccionado"];
                return valor == null ? 0 : (int)valor;
            }
            set { ViewState["idSeleccionado"] = value; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            //-- en cada clic se esconde el mensaje anterior (si hay uno nuevo se muestra despues)
            if (IsPostBack)
            {
                lblMensaje.Visible = false;
                return;
            }

            try
            {
                CargarRoles();
                Limpiar();
                CargarGrid();
            }
            catch (Exception ex)
            {
                MostrarError(ex);
            }
        }

        //-- llena la lista de roles (checkboxes: se pueden marcar varios)
        private void CargarRoles()
        {
            cblRoles.DataSource = n_rol.Listar();
            cblRoles.DataTextField = "Nombre";
            cblRoles.DataValueField = "Id";
            cblRoles.DataBind();
        }

        private void CargarGrid()
        {
            gvUsuarios.DataSource = n_usuario.Listar(txtBuscar.Text);
            gvUsuarios.DataBind();
        }

        //-- deja el formulario listo para un usuario nuevo
        private void Limpiar()
        {
            IdSeleccionado = 0;
            lblModo.Text = "Nuevo usuario";

            txtNombre.Text = "";
            txtUsuario.Text = "";
            txtUsuario.ReadOnly = false;
            txtCorreo.Text = "";
            txtPassword.Text = "";
            cblRoles.ClearSelection();
            ddlEstado.SelectedIndex = 0;
            ddlEstado.Enabled = false;

            btnGuardar.Enabled = true;
            btnActualizar.Enabled = false;
        }

        protected void btnGuardar_Click(object sender, EventArgs e)
        {
            try
            {
                string mensaje;
                bool ok = n_usuario.RegistrarUser(txtUsuario.Text, txtPassword.Text, txtNombre.Text,
                                                  txtCorreo.Text, RolesSeleccionados(), out mensaje);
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

        protected void btnActualizar_Click(object sender, EventArgs e)
        {
            try
            {
                string mensaje;
                bool ok = n_usuario.ActualizarUser(IdSeleccionado, txtNombre.Text, txtCorreo.Text, txtPassword.Text,
                                                   RolesSeleccionados(), ddlEstado.SelectedValue == "1", out mensaje);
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

        protected void btnBuscar_Click(object sender, EventArgs e)
        {
            try
            {
                CargarGrid();
            }
            catch (Exception ex)
            {
                MostrarError(ex);
            }
        }

        //-- clic en el boton "Editar" de una fila: pasa los datos de ese usuario al formulario
        protected void gvUsuarios_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "Editar") return;

            try
            {
                int id = Convert.ToInt32(e.CommandArgument);

                //-- se busca en la lista completa (sin filtro) para no depender de la busqueda actual
                E_Usuario u = n_usuario.Listar("").Find(x => x.Id == id);
                if (u == null)
                {
                    Avisar("No se encontró el usuario.", "warning");
                    return;
                }

                IdSeleccionado = u.Id;
                lblModo.Text = "Editando: " + HttpUtility.HtmlEncode(u.Usuario);

                txtNombre.Text = u.Nombre;
                txtUsuario.Text = u.Usuario;
                txtUsuario.ReadOnly = true;
                txtCorreo.Text = u.Correo;
                txtPassword.Text = "";

                //-- marca todos los roles que tiene el usuario (los inactivos no aparecen en la lista)
                cblRoles.ClearSelection();
                foreach (int idRol in u.IdsRoles)
                {
                    ListItem rol = cblRoles.Items.FindByValue(idRol.ToString());
                    if (rol != null) rol.Selected = true;
                }

                ddlEstado.SelectedValue = u.Estado ? "1" : "0";
                ddlEstado.Enabled = true;

                btnGuardar.Enabled = false;
                btnActualizar.Enabled = true;
            }
            catch (Exception ex)
            {
                MostrarError(ex);
            }
        }

        private List<int> RolesSeleccionados()
        {
            List<int> ids = new List<int>();
            foreach (ListItem item in cblRoles.Items)
            {
                int id;
                if (item.Selected && int.TryParse(item.Value, out id)) ids.Add(id);
            }
            return ids;
        }

        //-- tipo: "success" (verde), "warning" (amarillo) o "danger" (rojo)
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
