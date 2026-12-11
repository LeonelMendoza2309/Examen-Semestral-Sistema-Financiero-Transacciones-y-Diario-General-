<%@ Page Title="Diario general" Language="C#" MasterPageFile="~/Principal.master" AutoEventWireup="true" CodeBehind="DiarioGeneral.aspx.cs" Inherits="PresentacionWeb.Pages.DiarioGeneral" %>

<asp:Content ID="Content1" ContentPlaceHolderID="cphContenido" runat="server">

    <h2 class="h3 mb-3">Diario general</h2>

    <asp:Panel ID="pnlMensaje" runat="server" Visible="false" CssClass="alert alert-info">
        <asp:Literal ID="litMensaje" runat="server" />
    </asp:Panel>

    <div class="card mb-4">
        <div class="card-header">Asiento</div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-6 col-md-2">
                    <label for="<%= txtNumero.ClientID %>" class="form-label">N.º</label>
                    <asp:TextBox ID="txtNumero" runat="server" CssClass="form-control" ReadOnly="true" />
                </div>
                <div class="col-6 col-md-3">
                    <label for="<%= dtpFecha.ClientID %>" class="form-label">Fecha</label>
                    <asp:TextBox ID="dtpFecha" runat="server" TextMode="Date" CssClass="form-control" />
                </div>
                <div class="col-12 col-md-4">
                    <label for="<%= txtDescripcion.ClientID %>" class="form-label">Descripción</label>
                    <asp:TextBox ID="txtDescripcion" runat="server" CssClass="form-control" />
                </div>
                <div class="col-6 col-md-2">
                    <label for="<%= txtRegistradoPor.ClientID %>" class="form-label">Registrado por</label>
                    <asp:TextBox ID="txtRegistradoPor" runat="server" CssClass="form-control" ReadOnly="true" />
                </div>
                <div class="col-6 col-md-1">
                    <label for="<%= txtEstado.ClientID %>" class="form-label">Estado</label>
                    <asp:TextBox ID="txtEstado" runat="server" CssClass="form-control" ReadOnly="true" />
                </div>
            </div>
        </div>
    </div>

    <div class="card mb-4">
        <div class="card-header">Agregar línea</div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-12 col-md-5">
                    <label for="<%= cmbCuenta.ClientID %>" class="form-label">Cuenta</label>
                    <asp:DropDownList ID="cmbCuenta" runat="server" CssClass="form-select" />
                </div>
                <div class="col-6 col-md-2">
                    <label for="<%= txtDebe.ClientID %>" class="form-label">Debe</label>
                    <asp:TextBox ID="txtDebe" runat="server" TextMode="Number" step="0.01" CssClass="form-control" />
                </div>
                <div class="col-6 col-md-2">
                    <label for="<%= txtHaber.ClientID %>" class="form-label">Haber</label>
                    <asp:TextBox ID="txtHaber" runat="server" TextMode="Number" step="0.01" CssClass="form-control" />
                </div>
                <div class="col-12 col-md-3 d-flex align-items-end">
                    <asp:Button ID="btnAgregarLinea" runat="server" Text="Agregar línea" CssClass="btn btn-primary w-100" OnClick="btnAgregarLinea_Click" />
                </div>
            </div>

            <div class="mt-3">
                <div class="table-responsive">
                    <asp:GridView ID="gvLineas" runat="server"
                        AutoGenerateColumns="False"
                        ShowHeaderWhenEmpty="True"
                        EmptyDataText="Sin datos"
                        CssClass="table table-hover table-sm tabla-datos mb-0">
                        <Columns>
                            <asp:BoundField DataField="CodigoCuenta" HeaderText="Código" />
                            <asp:BoundField DataField="NombreCuenta" HeaderText="Cuenta" />
                            <asp:BoundField DataField="Debe" HeaderText="Debe" DataFormatString="{0:N2}" />
                            <asp:BoundField DataField="Haber" HeaderText="Haber" DataFormatString="{0:N2}" />
                        </Columns>
                        <EmptyDataRowStyle CssClass="text-center text-muted py-3" />
                    </asp:GridView>
                </div>
            </div>

            <div class="row g-3 mt-1 justify-content-end">
                <div class="col-6 col-md-3">
                    <label for="<%= txtTotalDebe.ClientID %>" class="form-label">Total debe</label>
                    <asp:TextBox ID="txtTotalDebe" runat="server" CssClass="form-control" ReadOnly="true" Text="0.00" />
                </div>
                <div class="col-6 col-md-3">
                    <label for="<%= txtTotalHaber.ClientID %>" class="form-label">Total haber</label>
                    <asp:TextBox ID="txtTotalHaber" runat="server" CssClass="form-control" ReadOnly="true" Text="0.00" />
                </div>
            </div>

            <div class="row g-2 mt-3 align-items-center">
                <div class="col-12 col-md-auto d-flex flex-wrap gap-2">
                    <asp:Button ID="btnNuevo" runat="server" Text="Nuevo" CssClass="btn btn-outline-secondary" OnClick="btnNuevo_Click" />
                    <asp:Button ID="btnGuardar" runat="server" Text="Guardar" CssClass="btn btn-sf" OnClick="btnGuardar_Click" />
                    <asp:Button ID="btnAnular" runat="server" Text="Anular" CssClass="btn btn-outline-danger" OnClick="btnAnular_Click" />
                </div>
                <div class="col-12 col-md">
                    <asp:TextBox ID="txtMotivoAnulacion" runat="server" CssClass="form-control" placeholder="Motivo de anulación (requerido para anular el asiento cargado en N.º)..." />
                </div>
            </div>
        </div>
    </div>

    <div class="card mb-4">
        <div class="card-header">Historial de transacciones</div>
        <div class="card-body">
            <p class="text-muted small">Las transacciones no se eliminan, solo se anulan.</p>
            <div class="table-responsive">
                <asp:GridView ID="gvHistorial" runat="server"
                    AutoGenerateColumns="False"
                    ShowHeaderWhenEmpty="True"
                    EmptyDataText="Sin datos"
                    DataKeyNames="Id"
                    OnSelectedIndexChanged="gvHistorial_SelectedIndexChanged"
                    CssClass="table table-hover table-sm tabla-datos mb-0">
                    <Columns>
                        <asp:BoundField DataField="Id" HeaderText="N.º" />
                        <asp:BoundField DataField="Fecha" HeaderText="Fecha" DataFormatString="{0:yyyy-MM-dd}" />
                        <asp:BoundField DataField="Descripcion" HeaderText="Descripción" />
                        <asp:BoundField DataField="NombreRegistrador" HeaderText="Registrado por" />
                        <asp:BoundField DataField="Estado" HeaderText="Estado" />
                        <asp:CommandField ShowSelectButton="True" SelectText="Ver" ControlStyle-CssClass="btn btn-sm btn-outline-primary" />
                    </Columns>
                    <EmptyDataRowStyle CssClass="text-center text-muted py-3" />
                </asp:GridView>
            </div>
        </div>
    </div>

</asp:Content>