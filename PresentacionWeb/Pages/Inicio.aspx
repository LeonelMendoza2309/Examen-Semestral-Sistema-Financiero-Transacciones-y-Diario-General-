<%@ Page Title="Inicio" Language="C#" MasterPageFile="~/Principal.master" AutoEventWireup="true" CodeBehind="Inicio.aspx.cs" Inherits="PresentacionWeb.Pages.Inicio" %>

<asp:Content ID="Content1" ContentPlaceHolderID="cphContenido" runat="server">

    <asp:Label ID="lblAviso" runat="server" Visible="false" CssClass="alert alert-warning d-block"></asp:Label>

    <div class="mb-4">
        <h2 class="h3 mb-1">Bienvenido, <asp:Label ID="lblNombre" runat="server"></asp:Label></h2>
        <p class="text-muted mb-0">
            Rol: <asp:Label ID="lblRolActual" runat="server"></asp:Label>
            &nbsp;·&nbsp; Ingreso: <asp:Label ID="lblHora" runat="server"></asp:Label>
        </p>
    </div>

    <asp:Label ID="lblSinModulos" runat="server" Visible="false" CssClass="alert alert-info d-block"
        Text="Tu usuario todavía no tiene módulos asignados. Pídele al administrador que revise tus roles."></asp:Label>

    <%-- una tarjeta por cada modulo que el usuario puede usar --%>
    <div class="row g-3">
        <asp:Repeater ID="rptModulos" runat="server">
            <ItemTemplate>
                <div class="col-12 col-sm-6 col-lg-4 col-xl-3">
                    <div class='card modulo <%# (bool)Eval("Disponible") ? "activo" : "pendiente" %>'>
                        <div class="card-body">
                            <h3 class="h5"><%# Eval("Nombre") %></h3>
                            <p class="text-muted small mb-0"><%# Eval("Descripcion") %></p>
                            <asp:PlaceHolder runat="server" Visible='<%# (bool)Eval("Disponible") %>'>
                                <a href='<%# ResolveUrl((string)Eval("Url")) %>' class="stretched-link"></a>
                            </asp:PlaceHolder>
                        </div>
                    </div>
                </div>
            </ItemTemplate>
        </asp:Repeater>
    </div>

</asp:Content>
