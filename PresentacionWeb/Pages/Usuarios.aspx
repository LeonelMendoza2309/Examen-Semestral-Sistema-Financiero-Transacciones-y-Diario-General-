<%@ Page Title="Usuarios" Language="C#" MasterPageFile="~/Principal.master" AutoEventWireup="true" CodeBehind="Usuarios.aspx.cs" Inherits="PresentacionWeb.Pages.Usuarios" %>

<asp:Content ID="Content1" ContentPlaceHolderID="cphContenido" runat="server">

    <h2 class="h3 mb-3">Usuarios</h2>

    <%-- mensajes de exito / aviso / error --%>
    <asp:Label ID="lblMensaje" runat="server" Visible="false"></asp:Label>

    <div class="row g-4">

        <%-- ===== formulario ===== --%>
        <div class="col-12 col-lg-4">
            <div class="card">
                <div class="card-header">
                    <asp:Label ID="lblModo" runat="server" Text="Nuevo usuario"></asp:Label>
                </div>
                <div class="card-body">

                    <div class="mb-3">
                        <label for="<%= txtNombre.ClientID %>" class="form-label">Nombre</label>
                        <asp:TextBox ID="txtNombre" runat="server" CssClass="form-control" MaxLength="100"></asp:TextBox>
                    </div>

                    <div class="mb-3">
                        <label for="<%= txtUsuario.ClientID %>" class="form-label">Usuario</label>
                        <asp:TextBox ID="txtUsuario" runat="server" CssClass="form-control" MaxLength="50"></asp:TextBox>
                    </div>

                    <div class="mb-3">
                        <label for="<%= txtCorreo.ClientID %>" class="form-label">Correo <span class="text-muted">(opcional)</span></label>
                        <asp:TextBox ID="txtCorreo" runat="server" CssClass="form-control" MaxLength="100" TextMode="Email"></asp:TextBox>
                    </div>

                    <div class="mb-3">
                        <label for="<%= txtPassword.ClientID %>" class="form-label">Contraseña</label>
                        <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" TextMode="Password" MaxLength="100" autocomplete="new-password"></asp:TextBox>
                        <div class="form-text">Mínimo 6 caracteres. Al editar, déjala vacía si no la quieres cambiar.</div>
                    </div>

                    <div class="mb-3">
                        <label class="form-label">Roles</label>
                        <asp:CheckBoxList ID="cblRoles" runat="server" CssClass="roles-check"></asp:CheckBoxList>
                        <div class="form-text">Puedes marcar uno o varios roles.</div>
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
                <div class="card-header">Lista de usuarios</div>
                <div class="card-body">

                    <%-- Enter dentro de la caja de busqueda presiona "Buscar" --%>
                    <asp:Panel ID="pnlBuscar" runat="server" DefaultButton="btnBuscar" CssClass="input-group mb-3">
                        <asp:TextBox ID="txtBuscar" runat="server" CssClass="form-control" placeholder="Buscar por usuario o nombre..."></asp:TextBox>
                        <asp:Button ID="btnBuscar" runat="server" Text="Buscar" CssClass="btn btn-outline-primary" OnClick="btnBuscar_Click" />
                    </asp:Panel>

                    <div class="table-responsive">
                        <asp:GridView ID="gvUsuarios" runat="server" AutoGenerateColumns="false"
                            CssClass="table table-hover table-sm tabla-datos mb-0" GridLines="None"
                            EmptyDataText="No hay usuarios para mostrar." OnRowCommand="gvUsuarios_RowCommand">
                            <Columns>
                                <asp:BoundField DataField="Id" HeaderText="Id" />
                                <asp:BoundField DataField="Usuario" HeaderText="Usuario" />
                                <asp:BoundField DataField="Nombre" HeaderText="Nombre" />
                                <asp:BoundField DataField="Rol" HeaderText="Roles" NullDisplayText="Sin rol" />
                                <asp:TemplateField HeaderText="Estado">
                                    <ItemTemplate>
                                        <span class='badge <%# (bool)Eval("Estado") ? "bg-success" : "bg-secondary" %>'><%# (bool)Eval("Estado") ? "Activo" : "Inactivo" %></span>
                                    </ItemTemplate>
                                </asp:TemplateField>
                                <asp:BoundField DataField="FechaCreacion" HeaderText="Creado" DataFormatString="{0:dd/MM/yyyy HH:mm}" HtmlEncode="false" />
                                <asp:BoundField DataField="CreadoPorNombre" HeaderText="Creado por" NullDisplayText="-" />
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
