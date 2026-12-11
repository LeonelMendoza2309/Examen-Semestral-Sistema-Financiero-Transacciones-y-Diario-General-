using System;
using System.Collections.Generic;
using System.Data;
using System.Text;
using System.Web;
using System.Web.Script.Serialization;
using MySql.Data.MySqlClient;
using Entidades;

namespace Datos
{
    //-- acceso a datos de: usuarios y login
    public class D_Usuario
    {
        private Conexion conexion = new Conexion();

        //-- busca un usuario por su nombre de usuario (null si no existe)
        public E_Usuario BuscarPorUsuario(string usuario)
        {
            using (MySqlConnection con = conexion.Conectar())
            using (MySqlCommand cmd = new MySqlCommand("sp_login_usuario", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("p_usuario", usuario);

                using (MySqlDataReader lector = cmd.ExecuteReader())
                {
                    if (!lector.Read()) return null;

                    E_Usuario u = new E_Usuario();
                    u.Id = lector.GetInt32("id");
                    u.Usuario = lector.GetString("usuario");
                    u.Nombre = lector.GetString("nombre");
                    u.Password = (byte[])lector["password"];
                    u.Estado = Convert.ToInt32(lector["estado"]) == 1;
                    return u;
                }
            }
        }


        //-- busca por correo para el acceso web (el nombre de usuario se conserva como identificador interno)
        public E_Usuario BuscarPorCorreo(string correo)
        {
            using (MySqlConnection con = conexion.Conectar())
            using (MySqlCommand cmd = new MySqlCommand("sp_login_correo", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("p_correo", (correo ?? "").Trim());

                using (MySqlDataReader lector = cmd.ExecuteReader())
                {
                    if (!lector.Read()) return null;

                    E_Usuario u = new E_Usuario();
                    u.Id = lector.GetInt32("id");
                    u.Usuario = lector.GetString("usuario");
                    u.Nombre = lector.GetString("nombre");
                    u.Correo = lector.IsDBNull(lector.GetOrdinal("correo")) ? null : lector.GetString("correo");
                    u.Password = (byte[])lector["password"];
                    u.Estado = Convert.ToInt32(lector["estado"]) == 1;
                    return u;
                }
            }
        }

        //-- nombres de los modulos que puede usar el usuario (segun sus roles)
        public List<string> ObtenerModulos(int idUsuario)
        {
            List<string> modulos = new List<string>();

            using (MySqlConnection con = conexion.Conectar())
            using (MySqlCommand cmd = new MySqlCommand("sp_permisos_usuario", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("p_id_usuario", idUsuario);

                using (MySqlDataReader lector = cmd.ExecuteReader())
                {
                    while (lector.Read())
                    {
                        modulos.Add(lector.GetString("nombre"));
                    }
                }
            }
            return modulos;
        }

        //-- roles del usuario en un solo texto, ejemplo: "Administrador, Contador"
        public string ObtenerRoles(int idUsuario)
        {
            string sql = "SELECT GROUP_CONCAT(r.nombre SEPARATOR ', ') " +
                         "FROM usuario_rol ur JOIN roles r ON r.id = ur.id_rol " +
                         "WHERE ur.id_usuario = @id AND r.estado = 1";

            using (MySqlConnection con = conexion.Conectar())
            using (MySqlCommand cmd = new MySqlCommand(sql, con))
            {
                cmd.Parameters.AddWithValue("@id", idUsuario);
                object resultado = cmd.ExecuteScalar();

                if (resultado == null || resultado == DBNull.Value) return "";
                if (resultado is byte[]) return Encoding.UTF8.GetString((byte[])resultado);
                return resultado.ToString();
            }
        }

        //-- crea el usuario y su rol en una sola transaccion
        public int Registrar(E_Usuario usuario)
        {
            string sql = @"INSERT INTO usuarios
                   (usuario, nombre, correo, password, estado, creado_por)
                   VALUES
                   (@usuario, @nombre, @correo, @password, @estado, @creado_por)";

            using (MySqlConnection con = conexion.Conectar())
            using (MySqlTransaction tx = con.BeginTransaction())
            {
                int id;
                using (MySqlCommand cmd = new MySqlCommand(sql, con, tx))
                {
                    cmd.Parameters.AddWithValue("@usuario", usuario.Usuario);
                    cmd.Parameters.AddWithValue("@nombre", usuario.Nombre);
                    cmd.Parameters.AddWithValue("@correo", CorreoODbNull(usuario.Correo));
                    cmd.Parameters.Add("@password", MySqlDbType.VarBinary, 64).Value = usuario.Password;
                    cmd.Parameters.AddWithValue("@estado", usuario.Estado ? 1 : 0);
                    cmd.Parameters.AddWithValue("@creado_por",
                        usuario.CreadoPor.HasValue ? (object)usuario.CreadoPor.Value : DBNull.Value);

                    cmd.ExecuteNonQuery();
                    id = Convert.ToInt32(cmd.LastInsertedId);
                }

                AsignarRoles(con, tx, id, RolesDe(usuario));

                //-- auditoria en la MISMA transaccion: si falla, se revierte el alta
                new D_Auditoria().Registrar(new E_Auditoria
                {
                    TableName = "usuarios",
                    RecordId = id,
                    Action = "INSERT",
                    UserId = usuario.CreadoPor,
                    IpAddress = ObtenerIpActual(),
                    ValoresAnteriores = null,
                    ValoresNuevos = new JavaScriptSerializer().Serialize(Instantanea(con, tx, id))
                }, con, tx);

                tx.Commit();
                return id;
            }
        }

        //-- guarda solo el hash de la contraseña (migracion del formato viejo al nuevo en el login)
        public void ActualizarPassword(int idUsuario, byte[] hash)
        {
            using (MySqlConnection con = conexion.Conectar())
            using (MySqlCommand cmd = new MySqlCommand("UPDATE usuarios SET password = @password WHERE id = @id", con))
            {
                cmd.Parameters.Add("@password", MySqlDbType.VarBinary, 64).Value = hash;
                cmd.Parameters.AddWithValue("@id", idUsuario);
                cmd.ExecuteNonQuery();
            }
        }

        //-- si Password viene null no se cambia la contraseña
        public void Actualizar(E_Usuario u, int? idUsuarioAuditoria = null)
        {
            string sql = "UPDATE usuarios SET nombre = @nombre, correo = @correo, estado = @estado" +
                         (u.Password != null ? ", password = @password" : "") +
                         " WHERE id = @id";

            using (MySqlConnection con = conexion.Conectar())
            using (MySqlTransaction tx = con.BeginTransaction())
            {
                var anterior = Instantanea(con, tx, u.Id);   //-- estado antes del cambio

                using (MySqlCommand cmd = new MySqlCommand(sql, con, tx))
                {
                    cmd.Parameters.AddWithValue("@nombre", u.Nombre);
                    cmd.Parameters.AddWithValue("@correo", CorreoODbNull(u.Correo));
                    cmd.Parameters.AddWithValue("@estado", u.Estado ? 1 : 0);
                    cmd.Parameters.AddWithValue("@id", u.Id);
                    if (u.Password != null)
                        cmd.Parameters.Add("@password", MySqlDbType.VarBinary, 64).Value = u.Password;

                    cmd.ExecuteNonQuery();
                }

                AsignarRoles(con, tx, u.Id, RolesDe(u));

                var nuevo = Instantanea(con, tx, u.Id);
                nuevo["PasswordCambiada"] = u.Password != null;   //-- nunca se guarda el hash en la bitacora

                //-- auditoria en la MISMA transaccion: si falla, se revierte el cambio
                var js = new JavaScriptSerializer();
                new D_Auditoria().Registrar(new E_Auditoria
                {
                    TableName = "usuarios",
                    RecordId = u.Id,
                    Action = "UPDATE",
                    UserId = idUsuarioAuditoria,
                    IpAddress = ObtenerIpActual(),
                    ValoresAnteriores = js.Serialize(anterior),
                    ValoresNuevos = js.Serialize(nuevo)
                }, con, tx);

                tx.Commit();
            }
        }

        //-- datos del usuario (sin contraseña) y sus roles, leidos dentro de la transaccion
        private static Dictionary<string, object> Instantanea(MySqlConnection con, MySqlTransaction tx, int id)
        {
            var d = new Dictionary<string, object>();
            d["Id"] = id;

            using (MySqlCommand cmd = new MySqlCommand("SELECT usuario, nombre, correo, estado FROM usuarios WHERE id = @id", con, tx))
            {
                cmd.Parameters.AddWithValue("@id", id);
                using (MySqlDataReader r = cmd.ExecuteReader())
                {
                    if (r.Read())
                    {
                        d["Usuario"] = Texto(r["usuario"]);
                        d["Nombre"] = Texto(r["nombre"]);
                        d["Correo"] = Texto(r["correo"]);
                        d["Estado"] = Convert.ToInt32(r["estado"]) == 1;
                    }
                }
            }

            using (MySqlCommand cmd = new MySqlCommand(
                "SELECT GROUP_CONCAT(r.nombre ORDER BY r.nombre SEPARATOR ', ') FROM usuario_rol ur JOIN roles r ON r.id = ur.id_rol WHERE ur.id_usuario = @id", con, tx))
            {
                cmd.Parameters.AddWithValue("@id", id);
                d["Roles"] = Texto(cmd.ExecuteScalar()) ?? "";
            }
            return d;
        }

        private static string ObtenerIpActual()
        {
            HttpContext ctx = HttpContext.Current;
            if (ctx == null || ctx.Request == null) return null;
            string forwarded = ctx.Request.ServerVariables["HTTP_X_FORWARDED_FOR"];
            if (!string.IsNullOrWhiteSpace(forwarded))
            {
                string primera = forwarded.Split(',')[0].Trim();
                if (primera != "") return primera;
            }
            return ctx.Request.UserHostAddress;
        }

        //-- lista para el grid; filtro vacio = todos
        public List<E_Usuario> Listar(string filtro)
        {
            //-- todos los roles del usuario en una sola fila (ids y nombres)
            string sql = @"SELECT u.id, u.usuario, u.nombre, u.correo, u.estado, u.fecha_creacion,
                                  c.nombre AS creador,
                                  GROUP_CONCAT(r.id ORDER BY r.id SEPARATOR ',') AS ids_roles,
                                  GROUP_CONCAT(r.nombre ORDER BY r.id SEPARATOR ', ') AS roles
                           FROM usuarios u
                           LEFT JOIN usuario_rol ur ON ur.id_usuario = u.id
                           LEFT JOIN roles r ON r.id = ur.id_rol
                           LEFT JOIN usuarios c ON c.id = u.creado_por
                           WHERE @filtro = '' OR u.usuario LIKE @like OR u.nombre LIKE @like
                           GROUP BY u.id, u.usuario, u.nombre, u.correo, u.estado, u.fecha_creacion, c.nombre
                           ORDER BY u.id";

            List<E_Usuario> lista = new List<E_Usuario>();

            using (MySqlConnection con = conexion.Conectar())
            using (MySqlCommand cmd = new MySqlCommand(sql, con))
            {
                cmd.Parameters.AddWithValue("@filtro", filtro ?? "");
                cmd.Parameters.AddWithValue("@like", "%" + filtro + "%");

                using (MySqlDataReader lector = cmd.ExecuteReader())
                {
                    while (lector.Read())
                    {
                        E_Usuario u = new E_Usuario();
                        u.Id = lector.GetInt32("id");
                        u.Usuario = lector.GetString("usuario");
                        u.Nombre = lector.GetString("nombre");
                        u.Correo = Texto(lector["correo"]) ?? "";
                        u.Estado = Convert.ToInt32(lector["estado"]) == 1;
                        u.FechaCreacion = lector.GetDateTime("fecha_creacion");
                        foreach (string parte in (Texto(lector["ids_roles"]) ?? "").Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries))
                        {
                            int idRol;
                            if (int.TryParse(parte, out idRol)) u.IdsRoles.Add(idRol);
                        }
                        u.IdRol = u.IdsRoles.Count > 0 ? u.IdsRoles[0] : 0;
                        u.Rol = Texto(lector["roles"]);
                        u.CreadoPorNombre = Texto(lector["creador"]);
                        lista.Add(u);
                    }
                }
            }
            return lista;
        }

        //-- cuantos administradores activos hay sin contar a ese usuario
        public int OtrosAdminsActivos(int idUsuario)
        {
            string sql = @"SELECT COUNT(DISTINCT u.id)
                           FROM usuarios u
                           JOIN usuario_rol ur ON ur.id_usuario = u.id
                           JOIN roles r ON r.id = ur.id_rol AND r.estado = 1 AND r.control_total = 1
                           WHERE u.estado = 1 AND u.id <> @id";

            using (MySqlConnection con = conexion.Conectar())
            using (MySqlCommand cmd = new MySqlCommand(sql, con))
            {
                cmd.Parameters.AddWithValue("@id", idUsuario);
                return Convert.ToInt32(cmd.ExecuteScalar());
            }
        }

        //-- lista de roles de un usuario (si solo viene IdRol se usa ese)
        private static List<int> RolesDe(E_Usuario u)
        {
            if (u.IdsRoles != null && u.IdsRoles.Count > 0) return u.IdsRoles;
            List<int> uno = new List<int>();
            if (u.IdRol > 0) uno.Add(u.IdRol);
            return uno;
        }

        //-- reemplaza los roles del usuario por la lista recibida (misma transaccion)
        private void AsignarRoles(MySqlConnection con, MySqlTransaction tx, int idUsuario, List<int> idsRoles)
        {
            using (MySqlCommand del = new MySqlCommand("DELETE FROM usuario_rol WHERE id_usuario = @u", con, tx))
            {
                del.Parameters.AddWithValue("@u", idUsuario);
                del.ExecuteNonQuery();
            }
            foreach (int idRol in idsRoles)
            {
                using (MySqlCommand ins = new MySqlCommand("INSERT INTO usuario_rol (id_usuario, id_rol) VALUES (@u, @r)", con, tx))
                {
                    ins.Parameters.AddWithValue("@u", idUsuario);
                    ins.Parameters.AddWithValue("@r", idRol);
                    ins.ExecuteNonQuery();
                }
            }
        }

        private static object CorreoODbNull(string correo)
        {
            return string.IsNullOrWhiteSpace(correo) ? (object)DBNull.Value : correo;
        }

        private static string Texto(object valor)
        {
            if (valor == null || valor == DBNull.Value) return null;
            if (valor is byte[]) return Encoding.UTF8.GetString((byte[])valor);
            return valor.ToString();
        }
    }
}
