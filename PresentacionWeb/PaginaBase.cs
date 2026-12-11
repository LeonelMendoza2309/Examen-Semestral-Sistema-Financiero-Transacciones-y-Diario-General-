using System;
using System.Web;
using System.Web.UI;
using Negocio;

namespace PresentacionWeb
{
    //-- Todas las paginas internas (Inicio, Usuarios, ...) heredan de esta.
    //-- Antes de mostrar nada revisa que haya sesion y que el rol tenga permiso al modulo.
    public class PaginaBase : Page
    {
        //-- true si ya se mando una redireccion (sin sesion o sin permiso)
        private bool bloqueada = false;

        //-- cada pagina escribe aqui el nombre del modulo que necesita (igual que en la tabla "modulos")
        //-- null = basta con haber iniciado sesion
        protected virtual string ModuloRequerido
        {
            get { return "Autorización y firma"; }
        }

        protected override void OnInit(EventArgs e)
        {
            //-- que el navegador no guarde copia de la pagina (asi "atras" no muestra datos despues de cerrar sesion)
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            Response.Cache.SetNoStore();
            Response.Cache.SetExpires(DateTime.UtcNow.AddMinutes(-1));

            //-- sin sesion -> al login
            if (Sesion.Usuario == null)
            {
                Redirigir("~/Pages/Login.aspx");
                return;
            }

            //-- con sesion pero sin permiso -> al inicio con aviso
            if (ModuloRequerido != null && !Sesion.TienePermiso(ModuloRequerido))
            {
                Redirigir("~/Pages/Inicio.aspx?aviso=permiso");
                return;
            }

            //-- el ViewState queda ligado a la sesion: un formulario copiado de otra sesion no se acepta (anti-CSRF)
            ViewStateUserKey = Session.SessionID;

            base.OnInit(e);
        }

        //-- Redirect sin Response.End (evita ThreadAbortException). Como la pagina sigue su ciclo,
        //-- se marca como bloqueada y los metodos de abajo ya no ejecutan nada ni dibujan la pagina.
        private void Redirigir(string url)
        {
            bloqueada = true;
            Response.Redirect(url, false);
            Context.ApplicationInstance.CompleteRequest();
        }

        //-- Page_Load de la pagina hija no se ejecuta si esta bloqueada
        protected override void OnLoad(EventArgs e)
        {
            if (bloqueada) return;
            base.OnLoad(e);
        }

        //-- los clics de botones (Guardar, Editar...) tampoco
        protected override void RaisePostBackEvent(IPostBackEventHandler sourceControl, string eventArgument)
        {
            if (bloqueada) return;
            base.RaisePostBackEvent(sourceControl, eventArgument);
        }

        //-- y no se manda el HTML de la pagina junto con la redireccion
        protected override void Render(HtmlTextWriter writer)
        {
            if (bloqueada) return;
            base.Render(writer);
        }

    }
}
