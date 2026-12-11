<%@ Page Title="Autorización de informes" Language="C#" MasterPageFile="~/Principal.master" AutoEventWireup="true" CodeBehind="Autorizacion.aspx.cs" Inherits="PresentacionWeb.Pages.Autorizacion" %>

<asp:Content ID="Content1" ContentPlaceHolderID="cphContenido" runat="server">

    <h2 class="h3 mb-3">Autorización de informes</h2>

    <asp:Panel ID="pnlMensaje" runat="server" Visible="false" CssClass="alert alert-info">
        <asp:Literal ID="litMensaje" runat="server" />
    </asp:Panel>

    <asp:Panel ID="pnlAlteracion" runat="server" Visible="false" CssClass="alert alert-danger">
        <strong>¡ALERTA DE SEGURIDAD!</strong>
        <asp:Literal ID="litAlteracion" runat="server" />
    </asp:Panel>

    <div class="card mb-4">
        <div class="card-header d-flex flex-wrap justify-content-between align-items-center gap-2">
            <span>Informes para autorización</span>
            <div class="d-flex align-items-center gap-2">
                <label for="<%= ddlFiltroEstado.ClientID %>" class="form-label mb-0 small">Estado:</label>
                <asp:DropDownList ID="ddlFiltroEstado" runat="server" CssClass="form-select form-select-sm" AutoPostBack="true" OnSelectedIndexChanged="ddlFiltroEstado_SelectedIndexChanged">
                    <asp:ListItem Value="" Selected="True">Todos</asp:ListItem>
                    <asp:ListItem Value="Pendiente">Pendiente</asp:ListItem>
                    <asp:ListItem Value="Autorizado">Autorizado</asp:ListItem>
                </asp:DropDownList>
            </div>
        </div>
        <div class="card-body">
            <div class="table-responsive">
                <asp:GridView ID="gvInformes" runat="server"
                    AutoGenerateColumns="False"
                    ShowHeaderWhenEmpty="True"
                    EmptyDataText="Sin datos"
                    DataKeyNames="Id"
                    OnSelectedIndexChanged="gvInformes_SelectedIndexChanged"
                    OnRowDataBound="gvInformes_RowDataBound"
                    CssClass="table table-hover table-sm tabla-datos mb-0">
                    <Columns>
                        <asp:BoundField DataField="Id" HeaderText="Id" />
                        <asp:BoundField DataField="Tipo" HeaderText="Informe" />
                        <asp:BoundField DataField="FechaDesde" HeaderText="Desde" DataFormatString="{0:yyyy-MM-dd}" />
                        <asp:BoundField DataField="FechaHasta" HeaderText="Hasta" DataFormatString="{0:yyyy-MM-dd}" />
                        <asp:BoundField DataField="GeneradoPor" HeaderText="Generado por" />
                        <asp:BoundField DataField="FechaGeneracion" HeaderText="Fecha" DataFormatString="{0:yyyy-MM-dd HH:mm}" />
                        <asp:BoundField DataField="Estado" HeaderText="Estado" />
                        <asp:TemplateField HeaderText="Integridad">
                            <ItemTemplate>
                                <asp:Label ID="lblIntegridad" runat="server" CssClass="badge bg-secondary" Text="—" />
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:CommandField ShowSelectButton="True" SelectText="Seleccionar" ControlStyle-CssClass="btn btn-sm btn-outline-secondary" />
                    </Columns>
                    <EmptyDataRowStyle CssClass="text-center text-muted py-3" />
                </asp:GridView>
            </div>

            <div class="d-flex flex-wrap gap-2 mt-3">
                <asp:Button ID="btnAutorizar" runat="server" Text="Autorizar" CssClass="btn btn-sf" OnClick="btnAutorizar_Click" />
                <asp:Button ID="btnVerificarIntegridad" runat="server" Text="Verificar integridad" CssClass="btn btn-outline-primary" OnClick="btnVerificarIntegridad_Click" />
            </div>
        </div>
    </div>

    <div class="card mb-4">
        <div class="card-header">Sello de confiabilidad</div>
        <div class="card-body">
            <p class="mb-2">
                <asp:Label ID="lblSello" runat="server" CssClass="badge bg-secondary fs-6" Text="SIN VERIFICAR" />
            </p>
            <p class="mb-2"><asp:Literal ID="litDetalleFirma" runat="server" /></p>
            <div class="form-text">La firma digital (RSA SHA-256) se genera sola al autorizar y se guarda protegida en la base de datos; aquí solo se muestra su estado.</div>
        </div>
    </div>

</asp:Content>