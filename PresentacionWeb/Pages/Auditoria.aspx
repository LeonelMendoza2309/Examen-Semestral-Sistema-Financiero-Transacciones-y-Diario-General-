<%@ Page Title="Auditoría (bitácora)" Language="C#" MasterPageFile="~/Principal.master" AutoEventWireup="true" CodeBehind="Auditoria.aspx.cs" Inherits="PresentacionWeb.Pages.Auditoria" %>

<asp:Content ID="Content1" ContentPlaceHolderID="cphContenido" runat="server">

    <h2 class="h3 mb-3">Auditoría (bitácora)</h2>

    <asp:Panel ID="pnlMensaje" runat="server" Visible="false" CssClass="alert alert-info">
        <asp:Literal ID="litMensaje" runat="server" />
    </asp:Panel>

    <div class="card mb-4">
        <div class="card-header">Filtros</div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-12 col-md-3">
                    <label for="<%= cmbTabla.ClientID %>" class="form-label">Tabla</label>
                    <asp:DropDownList ID="cmbTabla" runat="server" CssClass="form-select">
                        <asp:ListItem Value="">Todas</asp:ListItem>
                        <asp:ListItem Value="usuarios">usuarios</asp:ListItem>
                        <asp:ListItem Value="roles">roles</asp:ListItem>
                        <asp:ListItem Value="cuentas">cuentas</asp:ListItem>
                        <asp:ListItem Value="transacciones">transacciones</asp:ListItem>
                        <asp:ListItem Value="informes">informes</asp:ListItem>
                    </asp:DropDownList>
                </div>
                <div class="col-12 col-md-3">
                    <label for="<%= cmbAccion.ClientID %>" class="form-label">Acción</label>
                    <asp:DropDownList ID="cmbAccion" runat="server" CssClass="form-select">
                        <asp:ListItem Value="">Todas</asp:ListItem>
                        <asp:ListItem Value="INSERT">INSERT</asp:ListItem>
                        <asp:ListItem Value="UPDATE">UPDATE</asp:ListItem>
                        <asp:ListItem Value="DELETE">DELETE</asp:ListItem>
                        <asp:ListItem Value="AUTHORIZE">AUTHORIZE</asp:ListItem>
                        <asp:ListItem Value="ANULAR">ANULAR</asp:ListItem>
                    </asp:DropDownList>
                </div>
                <div class="col-6 col-md-2">
                    <label for="<%= dtpDesde.ClientID %>" class="form-label">Desde</label>
                    <asp:TextBox ID="dtpDesde" runat="server" TextMode="Date" CssClass="form-control" />
                </div>
                <div class="col-6 col-md-2">
                    <label for="<%= dtpHasta.ClientID %>" class="form-label">Hasta</label>
                    <asp:TextBox ID="dtpHasta" runat="server" TextMode="Date" CssClass="form-control" />
                </div>
                <div class="col-12 col-md-2 d-flex align-items-end">
                    <asp:Button ID="btnFiltrar" runat="server" Text="Filtrar" CssClass="btn btn-primary w-100" OnClick="btnFiltrar_Click" />
                </div>
            </div>
        </div>
    </div>

    <div class="card mb-4">
        <div class="card-header">Bitácora</div>
        <div class="card-body">
            <div class="table-responsive">
                <asp:GridView ID="gvBitacora" runat="server"
                    AutoGenerateColumns="False"
                    ShowHeaderWhenEmpty="True"
                    EmptyDataText="Sin datos"
                    DataKeyNames="Id"
                    OnSelectedIndexChanged="gvBitacora_SelectedIndexChanged"
                    CssClass="table table-hover table-sm tabla-datos mb-0">
                    <Columns>
                        <asp:BoundField DataField="Id" HeaderText="Id" />
                        <asp:BoundField DataField="TableName" HeaderText="Tabla" />
                        <asp:BoundField DataField="RecordId" HeaderText="Registro" />
                        <asp:BoundField DataField="Action" HeaderText="Acción" />
                        <asp:BoundField DataField="NombreUsuario" HeaderText="Usuario" />
                        <asp:BoundField DataField="CreatedAt" HeaderText="Fecha y hora" DataFormatString="{0:yyyy-MM-dd HH:mm:ss}" />
                        <asp:BoundField DataField="IpAddress" HeaderText="IP" />
                        <asp:CommandField ShowSelectButton="True" SelectText="JSON" ControlStyle-CssClass="btn btn-sm btn-outline-secondary" />
                    </Columns>
                    <EmptyDataRowStyle CssClass="text-center text-muted py-3" />
                </asp:GridView>
            </div>

            <div class="row g-3 mt-2">
                <div class="col-12 col-md-6">
                    <label for="<%= txtAnterior.ClientID %>" class="form-label">Valor anterior (JSON)</label>
                    <asp:TextBox ID="txtAnterior" runat="server" TextMode="MultiLine" Rows="5" CssClass="form-control font-monospace small" ReadOnly="true" />
                </div>
                <div class="col-12 col-md-6">
                    <label for="<%= txtNuevo.ClientID %>" class="form-label">Valor nuevo (JSON)</label>
                    <asp:TextBox ID="txtNuevo" runat="server" TextMode="MultiLine" Rows="5" CssClass="form-control font-monospace small" ReadOnly="true" />
                </div>
            </div>
        </div>
    </div>

</asp:Content>