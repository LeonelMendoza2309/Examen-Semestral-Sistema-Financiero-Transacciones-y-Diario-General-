<%@ Page Language="C#" %>
<script runat="server">
    //-- la direccion raiz manda al login
    protected void Page_Load(object sender, EventArgs e)
    {
        Response.Redirect("~/Pages/Login.aspx");
    }
</script>
