using System;
using System.Web;
using Negocio;

namespace PresentacionWeb
{
    public partial class Principal : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Sesion.Usuario == null) return;

            //-- HtmlEncode para que un nombre raro no se interprete como HTML
            lblUsuario.Text = HttpUtility.HtmlEncode(Sesion.Usuario.Nombre);
            lblRol.Text = HttpUtility.HtmlEncode(Sesion.Roles);

            //-- el menu solo muestra los modulos que el usuario puede usar
            rptMenu.DataSource = CatalogoModulos.Permitidos();
            rptMenu.DataBind();
        }

        protected void btnCerrarSesion_Click(object sender, EventArgs e)
        {
            Sesion.Cerrar();
            Page.Session.Clear();
            Page.Session.Abandon();

            //-- la cookie de sesion se expira para que no se pueda reutilizar
            HttpCookie cookieSesion = new HttpCookie("ASP.NET_SessionId", "");
            cookieSesion.Expires = DateTime.Now.AddYears(-1);
            cookieSesion.HttpOnly = true;
            Response.Cookies.Add(cookieSesion);

            Response.Redirect("~/Pages/Login.aspx", false);
            Context.ApplicationInstance.CompleteRequest();
        }
    }
}
