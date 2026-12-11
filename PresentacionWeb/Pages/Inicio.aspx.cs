using System;
using System.Web;
using Negocio;

namespace PresentacionWeb.Pages
{
    public partial class Inicio : PaginaBase
    {
        //-- no pide modulo: cualquiera con sesion entra al inicio
        protected override string ModuloRequerido
        {
            get { return null; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            lblNombre.Text = HttpUtility.HtmlEncode(Sesion.Usuario.Nombre);
            lblRolActual.Text = HttpUtility.HtmlEncode(Sesion.Roles);
            lblHora.Text = DateTime.Now.ToString("HH:mm");

            //-- solo se dibujan las tarjetas de los modulos que el usuario puede usar
            var permitidos = CatalogoModulos.Permitidos();
            rptModulos.DataSource = permitidos;
            rptModulos.DataBind();
            lblSinModulos.Visible = permitidos.Count == 0;

            //-- viene de PaginaBase cuando intentaron entrar a un modulo sin permiso
            if (Request.QueryString["aviso"] == "permiso")
            {
                lblAviso.Text = "No tienes permiso para entrar a ese módulo.";
                lblAviso.Visible = true;
            }
        }
    }
}
