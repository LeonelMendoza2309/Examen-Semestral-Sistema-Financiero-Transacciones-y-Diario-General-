using System;
using Negocio;

namespace PresentacionWeb.Pages
{
    public partial class Login : System.Web.UI.Page
    {
        //-- la pagina solo habla con Negocio (nunca con la base de datos)
        private N_Usuario n_usuario = new N_Usuario();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            //-- si ya inicio sesion no tiene que volver a poner la clave
            if (Sesion.Usuario != null)
            {
                Response.Redirect("~/Pages/Inicio.aspx");
            }

            txtUsuario.Focus();
        }

        protected void btnAcceder_Click(object sender, EventArgs e)
        {
            try
            {
                string mensaje;

                if (n_usuario.Login(txtUsuario.Text, txtPassword.Text, out mensaje))
                {
                    //-- false + CompleteRequest para que el redirect no choque con el try/catch
                    Response.Redirect("~/Pages/Inicio.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                }
                else
                {
                    Avisar(mensaje);
                }
            }
            catch (Exception ex)
            {
                ManejadorErrores.RegError(ex);
                Avisar(ManejadorErrores.ObtnMensaje(ex));
            }
        }

        private void Avisar(string mensaje)
        {
            lblMensaje.Text = Server.HtmlEncode(mensaje);
            lblMensaje.Visible = true;
            txtPassword.Text = "";
            txtPassword.Focus();
        }
    }
}
