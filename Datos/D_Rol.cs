using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Web;
using System.Web.Script.Serialization;
using MySql.Data.MySqlClient;
using Entidades;

namespace Datos
{
    //-- acceso a datos de: roles y permisos
    public class D_Rol
    {
        private Conexion conexion = new Conexion();

        public List<E_Rol> ListarActivos()
        {
            List<E_Rol> lista = new List<E_Rol>();
            string sql = "SELECT id, nombre, descripcion, control_total FROM roles WHERE estado = 1 ORDER BY nombre";

            using (MySqlConnection con = conexion.Conectar())
            using (MySqlCommand cmd = new MySqlCommand(sql, con))
            using (MySqlDataReader lector = cmd.ExecuteReader())
            {
                while (lector.Read())
                {
                    E_Rol r = new E_Rol();
                    r.Id = lector.GetInt32("id");
                    r.Nombre = lector.GetString("nombre");
                    r.Descripcion = lector["descripcion"] == DBNull.Value ? "" : lector.GetString("descripcion");
                    r.ControlTotal = Convert.ToInt32(lector["control_total"]) == 1;
                    lista.Add(r);
                }
            }
            return lista;
        }

        //-- todos los roles (activos e inactivos) con sus modulos, para la pantalla de Roles
        public List<E_Rol> ListarTodos()
        {
            string sql = @"SELECT r.id, r.nombre, r.descripcion, r.control_total, r.estado,
                                  GROUP_CONCAT(m.id ORDER BY m.id SEPARATOR ',') AS ids_modulos,
                                  GROUP_CONCAT(m.nombre ORDER BY m.id SEPARATOR ', ') AS modulos
                           FROM roles r
                           LEFT JOIN rol_modulo rm ON rm.id_rol = r.id
                           LEFT JOIN modulos m ON m.id = rm.id_modulo
                           GROUP BY r.id, r.nombre, r.descripcion, r.control_total, r.estado
                           ORDER BY r.id";

            List<E_Rol> lista = new List<E_Rol>();

            using (MySqlConnection con = conexion.Conectar())
            using (MySqlCommand cmd = new MySqlCommand(sql, con))
            using (MySqlDataReader lector = cmd.ExecuteReader())
            {
                while (lector.Read())
                {
                    E_Rol r = new E_Rol();
                    r.Id = lector.GetInt32("id");
                    r.Nombre = lector.GetString("nombre");
                    r.Descripcion = Texto(lector["descripcion"]) ?? "";
                    r.ControlTotal = Convert.ToInt32(lector["control_total"]) == 1;
                    r.Estado = Convert.ToInt32(lector["estado"]) == 1;
                    r.ModulosTexto = Texto(lector["modulos"]);

                    foreach (string parte in (Texto(lector["ids_modulos"]) ?? "").Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries))
                    {
                        int idModulo;
                        if (int.TryParse(parte, out idModulo)) r.IdsModulos.Add(idModulo);
                    }
                    lista.Add(r);
                }
            }
            return lista;
        }

        //-- todos los modulos del sistema: Key = id, Value = nombre
        public List<KeyValuePair<int, string>> ListarModulos()
        {
            List<KeyValuePair<int, string>> lista = new List<KeyValuePair<int, string>>();

            using (MySqlConnection con = conexion.Conectar())
            using (MySqlCommand cmd = new MySqlCommand("SELECT id, nombre FROM modulos ORDER BY id", con))
            using (MySqlDataReader lector = cmd.ExecuteReader())
            {
                while (lector.Read())
                    lista.Add(new KeyValuePair<int, string>(lector.GetInt32("id"), lector.GetString("nombre")));
            }
            return lista;
        }

        public bool ExisteNombre(string nombre, int idExcluir)
        {
            using (MySqlConnection con = conexion.Conectar())
            using (MySqlCommand cmd = new MySqlCommand("SELECT COUNT(*) FROM roles WHERE nombre = @n AND id <> @id", con))
            {
                cmd.Parameters.AddWithValue("@n", nombre);
                cmd.Parameters.AddWithValue("@id", idExcluir);
                return Convert.ToInt32(cmd.ExecuteScalar()) > 0;
            }
        }

        //-- cuantos roles activos con control total hay, sin contar ese rol
        public int OtrosRolesAdminActivos(int idRol)
        {
            using (MySqlConnection con = conexion.Conectar())
            using (MySqlCommand cmd = new MySqlCommand("SELECT COUNT(*) FROM roles WHERE estado = 1 AND control_total = 1 AND id <> @id", con))
            {
                cmd.Parameters.AddWithValue("@id", idRol);
                return Convert.ToInt32(cmd.ExecuteScalar());
            }
        }

        //-- inserta (Id = 0) o actualiza el rol y reemplaza sus modulos, todo en una transaccion
        public int Guardar(E_Rol r, int? idUsuarioAuditoria = null)
        {
            using (MySqlConnection con = conexion.Conectar())
            using (MySqlTransaction tx = con.BeginTransaction())
            {
                int id = r.Id;
                var js = new JavaScriptSerializer();
                string anterior = id == 0 ? null : js.Serialize(Instantanea(con, tx, id));   //-- estado antes del cambio

                if (id == 0)
                {
                    using (MySqlCommand cmd = new MySqlCommand(
                        "INSERT INTO roles (nombre, descripcion, control_total, estado) VALUES (@n, @d, @ct, @e)", con, tx))
                    {
                        cmd.Parameters.AddWithValue("@n", r.Nombre);
                        cmd.Parameters.AddWithValue("@d", string.IsNullOrWhiteSpace(r.Descripcion) ? (object)DBNull.Value : r.Descripcion);
                        cmd.Parameters.AddWithValue("@ct", r.ControlTotal ? 1 : 0);
                        cmd.Parameters.AddWithValue("@e", r.Estado ? 1 : 0);
                        cmd.ExecuteNonQuery();
                        id = Convert.ToInt32(cmd.LastInsertedId);
                    }
                }
                else
                {
                    using (MySqlCommand cmd = new MySqlCommand(
                        "UPDATE roles SET nombre = @n, descripcion = @d, control_total = @ct, estado = @e WHERE id = @id", con, tx))
                    {
                        cmd.Parameters.AddWithValue("@n", r.Nombre);
                        cmd.Parameters.AddWithValue("@d", string.IsNullOrWhiteSpace(r.Descripcion) ? (object)DBNull.Value : r.Descripcion);
                        cmd.Parameters.AddWithValue("@ct", r.ControlTotal ? 1 : 0);
                        cmd.Parameters.AddWithValue("@e", r.Estado ? 1 : 0);
                        cmd.Parameters.AddWithValue("@id", id);
                        cmd.ExecuteNonQuery();
                    }
                }

                using (MySqlCommand del = new MySqlCommand("DELETE FROM rol_modulo WHERE id_rol = @r", con, tx))
                {
                    del.Parameters.AddWithValue("@r", id);
                    del.ExecuteNonQuery();
                }
                foreach (int idModulo in r.IdsModulos)
                {
                    using (MySqlCommand ins = new MySqlCommand("INSERT INTO rol_modulo (id_rol, id_modulo) VALUES (@r, @m)", con, tx))
                    {
                        ins.Parameters.AddWithValue("@r", id);
                        ins.Parameters.AddWithValue("@m", idModulo);
                        ins.ExecuteNonQuery();
                    }
                }

                //-- auditoria en la MISMA transaccion: si falla, se revierte el rol
                new D_Auditoria().Registrar(new E_Auditoria
                {
                    TableName = "roles",
                    RecordId = id,
                    Action = r.Id == 0 ? "INSERT" : "UPDATE",
                    UserId = idUsuarioAuditoria,
                    IpAddress = ObtenerIpActual(),
                    ValoresAnteriores = anterior,
                    ValoresNuevos = js.Serialize(Instantanea(con, tx, id))
                }, con, tx);

                tx.Commit();
                return id;
            }
        }

        //-- datos del rol y sus modulos, leidos dentro de la transaccion
        private static Dictionary<string, object> Instantanea(MySqlConnection con, MySqlTransaction tx, int id)
        {
            var d = new Dictionary<string, object>();
            d["Id"] = id;

            using (MySqlCommand cmd = new MySqlCommand("SELECT nombre, descripcion, control_total, estado FROM roles WHERE id = @id", con, tx))
            {
                cmd.Parameters.AddWithValue("@id", id);
                using (MySqlDataReader rd = cmd.ExecuteReader())
                {
                    if (rd.Read())
                    {
                        d["Nombre"] = Texto(rd["nombre"]);
                        d["Descripcion"] = Texto(rd["descripcion"]);
                        d["ControlTotal"] = Convert.ToInt32(rd["control_total"]) == 1;
                        d["Estado"] = Convert.ToInt32(rd["estado"]) == 1;
                    }
                }
            }

            using (MySqlCommand cmd = new MySqlCommand(
                "SELECT GROUP_CONCAT(m.nombre ORDER BY m.nombre SEPARATOR ', ') FROM rol_modulo rm JOIN modulos m ON m.id = rm.id_modulo WHERE rm.id_rol = @id", con, tx))
            {
                cmd.Parameters.AddWithValue("@id", id);
                d["Modulos"] = Texto(cmd.ExecuteScalar()) ?? "";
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

        //-- GROUP_CONCAT a veces llega como bytes
        private static string Texto(object valor)
        {
            if (valor == null || valor == DBNull.Value) return null;
            if (valor is byte[]) return Encoding.UTF8.GetString((byte[])valor);
            return valor.ToString();
        }
    }
}
