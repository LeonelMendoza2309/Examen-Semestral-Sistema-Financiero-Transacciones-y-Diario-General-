<%@ Page Title="Roles y permisos" Language="C#" MasterPageFile="~/Principal.master" AutoEventWireup="true" CodeBehind="Roles.aspx.cs" Inherits="PresentacionWeb.Pages.Roles" %>

<asp:Content ID="Content1" ContentPlaceHolderID="cphContenido" runat="server">

    <h2 class="h3 mb-3">Roles y permisos</h2>

    <asp:Label ID="lblMensaje" runat="server" Visible="false"></asp:Label>

    <div class="row g-4">

        <%-- ===== formulario ===== --%>
        <div class="col-12 col-lg-4">
            <div class="card">
                <div class="card-header">
                    <asp:Label ID="lblModo" runat="server" Text="Nuevo rol"></asp:Label>
                </div>
                <div class="card-body">

                    <div class="mb-3">
                        <label for="<%= txtNombre.ClientID %>" class="form-label">Nombre del rol</label>
                        <asp:TextBox ID="txtNombre" runat="server" CssClass="form-control" MaxLength="50"></asp:TextBox>
                    </div>

                    <div class="mb-3">
                        <label for="<%= txtDescripcion.ClientID %>" class="form-label">Descripción <span class="text-muted">(opcional)</span></label>
                        <asp:TextBox ID="txtDescripcion" runat="server" CssClass="form-control" MaxLength="150"></asp:TextBox>
                    </div>

                    <div class="mb-3">
                        <asp:CheckBox ID="chkControlTotal" runat="server" Text=" Control total (acceso a todos los módulos)" />
                    </div>

                    <div class="mb-3">
                        <label class="form-label">Módulos que puede usar</label>
                        <asp:CheckBoxList ID="cblModulos" runat="server" RepeatLayout="Flow"></asp:CheckBoxList>
                        <div class="form-text">Si activas el control total no hace falta marcar módulos.</div>
                    </div>

                    <div class="mb-4">
                        <label for="<%= ddlEstado.ClientID %>" class="form-label">Estado</label>
                        <asp:DropDownList ID="ddlEstado" runat="server" CssClass="form-select">
                            <asp:ListItem Value="1" Text="Activo"></asp:ListItem>
                            <asp:ListItem Value="0" Text="Inactivo"></asp:ListItem>
                        </asp:DropDownList>
                    </div>

                    <div class="d-flex flex-wrap gap-2">
                        <asp:Button ID="btnGuardar" runat="server" Text="Guardar" CssClass="btn btn-sf" OnClick="btnGuardar_Click" />
                        <asp:Button ID="btnActualizar" runat="server" Text="Actualizar" CssClass="btn btn-primary" OnClick="btnActualizar_Click" />
                        <asp:Button ID="btnLimpiar" runat="server" Text="Limpiar" CssClass="btn btn-outline-secondary" OnClick="btnLimpiar_Click" />
                    </div>

                </div>
            </div>
        </div>

        <%-- ===== lista ===== --%>
        <div class="col-12 col-lg-8">
            <div class="card">
                <div class="card-header">Lista de roles</div>
                <div class="card-body">
                    <div class="table-responsive">
                        <asp:GridView ID="gvRoles" runat="server" AutoGenerateColumns="false"
                            CssClass="table table-hover table-sm tabla-datos mb-0" GridLines="None"
                            EmptyDataText="No hay roles para mostrar." OnRowCommand="gvRoles_RowCommand">
                            <Columns>
                                <asp:BoundField DataField="Id" HeaderText="Id" />
                                <asp:BoundField DataField="Nombre" HeaderText="Rol" />
                                <asp:BoundField DataField="Descripcion" HeaderText="Descripción" />
                                <asp:TemplateField HeaderText="Módulos">
                                    <ItemTemplate>
                                        <%# (bool)Eval("ControlTotal") ? "<span class='badge bg-primary'>Control total</span>" : System.Web.HttpUtility.HtmlEncode(Eval("ModulosTexto") ?? "Ninguno") %>
                                    </ItemTemplate>
                                </asp:TemplateField>
                                <asp:TemplateField HeaderText="Estado">
                                    <ItemTemplate>
                                        <span class='badge <%# (bool)Eval("Estado") ? "bg-success" : "bg-secondary" %>'><%# (bool)Eval("Estado") ? "Activo" : "Inactivo" %></span>
                                    </ItemTemplate>
                                </asp:TemplateField>
                                <asp:TemplateField>
                                    <ItemTemplate>
                                        <asp:Button ID="btnEditar" runat="server" Text="Editar" CssClass="btn btn-sm btn-outline-primary"
                                            CommandName="Editar" CommandArgument='<%# Eval("Id") %>' />
                                    </ItemTemplate>
                                </asp:TemplateField>
                            </Columns>
                        </asp:GridView>
                    </div>
                </div>
            </div>
        </div>

    </div>

</asp:Content>
