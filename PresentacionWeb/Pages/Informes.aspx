<%@ Page Title="Informes financieros" Language="C#" MasterPageFile="~/Principal.master" AutoEventWireup="true" CodeBehind="Informes.aspx.cs" Inherits="PresentacionWeb.Pages.Informes" %>

<asp:Content ID="Content1" ContentPlaceHolderID="cphContenido" runat="server">

    <h2 class="h3 mb-3">Informes financieros</h2>

    <asp:Panel ID="pnlMensaje" runat="server" Visible="false" CssClass="alert alert-info">
        <asp:Literal ID="litMensaje" runat="server" />
    </asp:Panel>

    <div class="card mb-4">
        <div class="card-header">Parámetros</div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-12 col-md-4">
                    <label for="<%= cmbInforme.ClientID %>" class="form-label">Informe</label>
                    <asp:DropDownList ID="cmbInforme" runat="server" CssClass="form-select">
                        <asp:ListItem Text="Diario general" Value="Diario general" />
                        <asp:ListItem Text="Estado de resultados" Value="Estado de resultados" />
                        <asp:ListItem Text="Balance general" Value="Balance general" />
                    </asp:DropDownList>
                </div>
                <div class="col-6 col-md-3">
                    <label for="<%= dtpDesde.ClientID %>" class="form-label">Desde</label>
                    <asp:TextBox ID="dtpDesde" runat="server" TextMode="Date" CssClass="form-control" />
                </div>
                <div class="col-6 col-md-3">
                    <label for="<%= dtpHasta.ClientID %>" class="form-label">Hasta</label>
                    <asp:TextBox ID="dtpHasta" runat="server" TextMode="Date" CssClass="form-control" />
                </div>
                <div class="col-12 col-md-2 d-flex align-items-end">
                    <asp:Button ID="btnGenerar" runat="server" Text="Generar" CssClass="btn btn-sf w-100" OnClick="btnGenerar_Click" />
                </div>
            </div>
        </div>
    </div>

    <div class="card mb-4">
        <div class="card-header">Vista previa</div>
        <div class="card-body">
            <div class="table-responsive">
                <asp:GridView ID="gvVistaPrevia" runat="server"
                    AutoGenerateColumns="False"
                    ShowHeaderWhenEmpty="True"
                    EmptyDataText="Sin datos"
                    CssClass="table table-hover table-sm tabla-datos mb-0">
                    <Columns>
                        <asp:BoundField DataField="Codigo" HeaderText="Código" />
                        <asp:BoundField DataField="Cuenta" HeaderText="Cuenta" />
                        <asp:BoundField DataField="Debe" HeaderText="Debe" DataFormatString="{0:N2}" />
                        <asp:BoundField DataField="Haber" HeaderText="Haber" DataFormatString="{0:N2}" />
                        <asp:BoundField DataField="Saldo" HeaderText="Saldo" DataFormatString="{0:N2}" />
                    </Columns>
                    <EmptyDataRowStyle CssClass="text-center text-muted py-3" />
                </asp:GridView>
            </div>

            <div class="row g-3 mt-2">
                <div class="col-12 col-md-4">
                    <span class="text-muted">Estado del informe:</span>
                    <asp:Label ID="lblEstadoInforme" runat="server" CssClass="badge bg-secondary" Text="Sin autorizar" />
                </div>
                <div class="col-12 col-md-5">
                    <span class="text-muted">Verificación: Activo = Pasivo + Patrimonio</span>
                    <asp:Label ID="lblVerificacionBalance" runat="server" CssClass="badge bg-secondary" Text="Sin verificar" />
                </div>
                <div class="col-12 col-md-3">
                    <label for="<%= txtUtilidad.ClientID %>" class="form-label">Utilidad neta</label>
                    <asp:TextBox ID="txtUtilidad" runat="server" CssClass="form-control" ReadOnly="true" Text="0.00" />
                </div>
            </div>
        </div>
    </div>

    <div class="card mb-4">
        <div class="card-header">Informes generados</div>
        <div class="card-body">
            <div class="table-responsive">
                <asp:GridView ID="gvInformes" runat="server"
                    AutoGenerateColumns="False"
                    ShowHeaderWhenEmpty="True"
                    EmptyDataText="Sin informes"
                    OnRowCommand="gvInformes_RowCommand"
                    CssClass="table table-hover table-sm tabla-datos mb-0">
                    <Columns>
                        <asp:BoundField DataField="Id" HeaderText="Id" />
                        <asp:BoundField DataField="Tipo" HeaderText="Informe" />
                        <asp:BoundField DataField="FechaDesde" HeaderText="Desde" DataFormatString="{0:yyyy-MM-dd}" />
                        <asp:BoundField DataField="FechaHasta" HeaderText="Hasta" DataFormatString="{0:yyyy-MM-dd}" />
                        <asp:BoundField DataField="NombreGenerador" HeaderText="Generado por" />
                        <asp:BoundField DataField="Estado" HeaderText="Estado" />
                        <asp:TemplateField HeaderText="PDF">
                            <ItemTemplate>
                                <asp:LinkButton ID="btnPdf" runat="server"
                                    Text="Descargar PDF firmado"
                                    CssClass="btn btn-sm btn-outline-primary"
                                    CommandName="DescargarPdf"
                                    CommandArgument='<%# Eval("Id") %>'
                                    Visible='<%# (string)Eval("Estado") == "Autorizado" %>' />
                                <asp:Label runat="server" CssClass="text-muted small"
                                    Text="Falta autorizar"
                                    Visible='<%# (string)Eval("Estado") != "Autorizado" %>' />
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                    <EmptyDataRowStyle CssClass="text-center text-muted py-3" />
                </asp:GridView>
            </div>
        </div>
    </div>

    <div class="card mb-4">
        <div class="card-header">Verificar PDF</div>
        <div class="card-body">
            <div class="d-flex flex-wrap gap-2 align-items-center">
                <asp:FileUpload ID="fuPdf" runat="server" CssClass="form-control w-auto" accept=".pdf" />
                <asp:Button ID="btnVerificarPdf" runat="server" Text="Verificar" CssClass="btn btn-outline-primary" OnClick="btnVerificarPdf_Click" />
            </div>
        </div>
    </div>

</asp:Content>