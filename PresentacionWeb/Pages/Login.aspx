<%@ Page Title="Acceso" Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="PresentacionWeb.Pages.Login" %>

<!DOCTYPE html>
<html lang="es">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Acceso | Sistema Financiero</title>
    <link href="~/Content/bootstrap.min.css" rel="stylesheet" />
    <link href="~/Content/estilos.css" rel="stylesheet" />
</head>
<body class="login-body">
    <form id="form1" runat="server" class="w-100 px-3 d-flex justify-content-center">

        <div class="card login-card shadow-lg">
            <div class="card-body p-4 p-md-5">

                <div class="logo">$</div>
                <h1 class="h4 text-center mb-1">Sistema Financiero</h1>
                <p class="text-center text-muted mb-4">Inicia sesión para continuar</p>

                <%-- DefaultButton: al dar Enter se presiona "Acceder" --%>
                <asp:Panel runat="server" DefaultButton="btnAcceder">
                    <div class="mb-3">
                        <label for="txtUsuario" class="form-label">Correo electrónico</label>
                        <asp:TextBox ID="txtUsuario" runat="server" CssClass="form-control" MaxLength="100" autocomplete="email"></asp:TextBox>
                    </div>

                    <div class="mb-3">
                        <label for="txtPassword" class="form-label">Contraseña</label>
                        <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" TextMode="Password" MaxLength="100" autocomplete="current-password"></asp:TextBox>
                    </div>

                    <asp:Button ID="btnAcceder" runat="server" Text="Acceder" CssClass="btn btn-sf w-100 py-2" OnClick="btnAcceder_Click" />
                </asp:Panel>

                <asp:Label ID="lblMensaje" runat="server" Visible="false" CssClass="alert alert-danger d-block mt-3 mb-0 py-2"></asp:Label>

            </div>
        </div>

    </form>
</body>
</html>
