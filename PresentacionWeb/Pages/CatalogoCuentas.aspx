<%@ Page Title="Catálogo de cuentas" Language="C#" MasterPageFile="~/Principal.master" AutoEventWireup="true" CodeBehind="CatalogoCuentas.aspx.cs" Inherits="PresentacionWeb.Pages.CatalogoCuentas" %>

<asp:Content ID="Content1" ContentPlaceHolderID="cphContenido" runat="server">

    <h2 class="h3 mb-3">Catálogo de cuentas</h2>

    <asp:Panel ID="pnlMensaje" runat="server" Visible="false" CssClass="alert alert-info">
        <asp:Literal ID="litMensaje" runat="server" />
    </asp:Panel>

    <div class="card mb-4">
        <div class="card-header">Datos de la cuenta</div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-12 col-md-6">
                    <label for="<%= txtCodigo.ClientID %>" class="form-label">Código</label>
                    <asp:TextBox ID="txtCodigo" runat="server" CssClass="form-control" MaxLength="30" ReadOnly="true" />
                    <div class="form-text">Se genera automáticamente según la clase.</div>
                </div>
                <div class="col-12 col-md-6">
                    <label for="<%= txtNombre.ClientID %>" class="form-label">Nombre de la cuenta</label>
                    <asp:TextBox ID="txtNombre" runat="server" CssClass="form-control" MaxLength="120" />
                </div>
                <div class="col-12 col-md-6">
                    <label for="<%= cmbClase.ClientID %>" class="form-label">Clase</label>
                    <asp:DropDownList ID="cmbClase" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="cmbClase_SelectedIndexChanged">
                        <asp:ListItem Value="1">1 - Activo</asp:ListItem>
                        <asp:ListItem Value="2">2 - Pasivo</asp:ListItem>
                        <asp:ListItem Value="3">3 - Patrimonio</asp:ListItem>
                        <asp:ListItem Value="4">4 - Ingresos</asp:ListItem>
                        <asp:ListItem Value="5">5 - Costos</asp:ListItem>
                        <asp:ListItem Value="6">6 - Gastos</asp:ListItem>
                        <asp:ListItem Value="7">7 - Otros ingresos / gastos</asp:ListItem>
                    </asp:DropDownList>
                </div>
                <div class="col-12 col-md-6">
                    <label for="<%= cmbNaturaleza.ClientID %>" class="form-label">Naturaleza</label>
                    <asp:DropDownList ID="cmbNaturaleza" runat="server" CssClass="form-select">
                        <asp:ListItem Value="Deudora">Deudora</asp:ListItem>
                        <asp:ListItem Value="Acreedora">Acreedora</asp:ListItem>
                    </asp:DropDownList>
                </div>
                <div class="col-12 col-md-6">
                    <label for="<%= txtRegistradoPor.ClientID %>" class="form-label">Registrado por</label>
                    <asp:TextBox ID="txtRegistradoPor" runat="server" CssClass="form-control" ReadOnly="true" />
                </div>
                <div class="col-12 col-md-6">
                    <label for="<%= txtFechaRegistro.ClientID %>" class="form-label">Fecha de registro</label>
                    <asp:TextBox ID="txtFechaRegistro" runat="server" CssClass="form-control" ReadOnly="true" />
                </div>
            </div>

            <div class="d-flex flex-wrap gap-2 mt-3">
                <asp:Button ID="btnNuevo" runat="server" Text="Nuevo" CssClass="btn btn-outline-secondary" OnClick="btnNuevo_Click" />
                <asp:Button ID="btnGuardar" runat="server" Text="Guardar" CssClass="btn btn-sf" OnClick="btnGuardar_Click" />
                <asp:Button ID="btnActualizar" runat="server" Text="Actualizar" CssClass="btn btn-primary" OnClick="btnActualizar_Click" />
                <asp:Button ID="btnEstado" runat="server" Text="Activar / Desactivar" CssClass="btn btn-outline-danger" OnClick="btnEstado_Click" />
                <asp:Button ID="btnLimpiar" runat="server" Text="Limpiar" CssClass="btn btn-outline-secondary" OnClick="btnLimpiar_Click" />
            </div>
        </div>
    </div>

    <div class="card mb-4">
        <div class="card-header">Cuentas registradas</div>
        <div class="card-body">
            <div class="input-group mb-3">
                <asp:TextBox ID="txtBuscar" runat="server" CssClass="form-control" placeholder="Buscar por código o nombre..." />
                <asp:Button ID="btnConsultar" runat="server" Text="Consultar" CssClass="btn btn-outline-primary" OnClick="btnConsultar_Click" />
            </div>
            <div class="table-responsive">
                <asp:GridView ID="gvCuentas" runat="server"
                    AutoGenerateColumns="False"
                    ShowHeaderWhenEmpty="True"
                    EmptyDataText="Sin datos"
                    DataKeyNames="Id"
                    OnSelectedIndexChanged="gvCuentas_SelectedIndexChanged"
                    CssClass="table table-hover table-sm tabla-datos mb-0">
                    <Columns>
                        <asp:BoundField DataField="Codigo" HeaderText="Código" />
                        <asp:BoundField DataField="Nombre" HeaderText="Cuenta" />
                        <asp:BoundField DataField="Clase" HeaderText="Clase" />
                        <asp:BoundField DataField="Naturaleza" HeaderText="Naturaleza" />
                        <asp:TemplateField HeaderText="Estado">
                            <ItemTemplate><%# (bool)Eval("Estado") ? "Activa" : "Inactiva" %></ItemTemplate>
                        </asp:TemplateField>
                        <asp:BoundField DataField="RegistradoPor" HeaderText="Registrado por" />
                        <asp:BoundField DataField="FechaRegistro" HeaderText="Fecha de registro" DataFormatString="{0:yyyy-MM-dd HH:mm}" />
                        <asp:CommandField ShowSelectButton="True" SelectText="Seleccionar" ControlStyle-CssClass="btn btn-sm btn-outline-secondary" />
                    </Columns>
                    <EmptyDataRowStyle CssClass="text-center text-muted py-3" />
                </asp:GridView>
            </div>
        </div>
    </div>

</asp:Content>