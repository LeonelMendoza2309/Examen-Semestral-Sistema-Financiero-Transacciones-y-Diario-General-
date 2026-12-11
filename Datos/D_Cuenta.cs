using System;
using System.Collections.Generic;
using System.Text;
using System.Web;
using System.Web.Script.Serialization;
using Entidades;
using MySql.Data.MySqlClient;

namespace Datos
{
    public class D_Cuenta
    {
        private readonly Conexion conexion = new Conexion();

        public List<E_Cuenta> Listar(string filtro = "")
        {
            var lista = new List<E_Cuenta>();
            string sql = @"
                SELECT id, codigo, nombre, clase, naturaleza, estado, registrado_por, fecha_registro
                FROM cuentas
                WHERE (@filtro = '' OR codigo LIKE @like OR nombre LIKE @like)
                ORDER BY codigo, id";

            using (MySqlConnection con = conexion.Conectar())
            using (MySqlCommand cmd = new MySqlCommand(sql, con))
            {
                string limpio = (filtro ?? "").Trim();
                cmd.Parameters.AddWithValue("@filtro", limpio);
                cmd.Parameters.AddWithValue("@like", "%" + limpio + "%");

                using (MySqlDataReader r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        lista.Add(Mapear(r));
                    }
                }
            }

            return lista;
        }

        public E_Cuenta ObtenerPorId(int id)
        {
            string sql = @"
                SELECT id, codigo, nombre, clase, naturaleza, estado, registrado_por, fecha_registro
                FROM cuentas
                WHERE id = @id
                LIMIT 1";

            using (MySqlConnection con = conexion.Conectar())
            using (MySqlCommand cmd = new MySqlCommand(sql, con))
            {
                cmd.Parameters.AddWithValue("@id", id);
                using (MySqlDataReader r = cmd.ExecuteReader())
                {
                    if (r.Read())
                        return Mapear(r);
                }
            }

            return null;
        }

        //-- siguiente codigo libre de la clase: 1101, 1102... (clase 1), 2101... (clase 2), etc.
        //-- devuelve null si la clase ya no tiene codigos disponibles
        public string SiguienteCodigo(int clase)
        {
            string sql = @"SELECT MAX(CAST(codigo AS UNSIGNED))
                           FROM cuentas
                           WHERE clase = @clase AND codigo REGEXP '^[0-9]{4}$' AND LEFT(codigo, 1) = @prefijo";

            using (MySqlConnection con = conexion.Conectar())
            using (MySqlCommand cmd = new MySqlCommand(sql, con))
            {
                cmd.Parameters.AddWithValue("@clase", clase);
                cmd.Parameters.AddWithValue("@prefijo", clase.ToString());
                object r = cmd.ExecuteScalar();

                int siguiente = (r == null || r == DBNull.Value) ? clase * 1000 + 101 : Convert.ToInt32(r) + 1;
                if (siguiente >= (clase + 1) * 1000) return null;
                return siguiente.ToString();
            }
        }

        public bool ExisteCodigo(string codigo, int excluirId = 0)
        {
            string sql = @"
                SELECT COUNT(*)
                FROM cuentas
                WHERE codigo = @codigo AND (@excluirId = 0 OR id <> @excluirId)";

            using (MySqlConnection con = conexion.Conectar())
            using (MySqlCommand cmd = new MySqlCommand(sql, con))
            {
                cmd.Parameters.AddWithValue("@codigo", codigo.Trim());
                cmd.Parameters.AddWithValue("@excluirId", excluirId);
                return Convert.ToInt32(cmd.ExecuteScalar()) > 0;
            }
        }

        public int Insertar(E_Cuenta cuenta, int userId)
        {
            var serializer = new JavaScriptSerializer();
            var audit = new D_Auditoria();

            string sql = @"
                INSERT INTO cuentas (codigo, nombre, clase, naturaleza, estado, registrado_por, fecha_registro)
                VALUES (@codigo, @nombre, @clase, @naturaleza, @estado, @registrado_por, NOW())";

            using (MySqlConnection con = conexion.Conectar())
            using (MySqlTransaction tx = con.BeginTransaction())
            {
                int idNuevo;
                using (MySqlCommand cmd = new MySqlCommand(sql, con, tx))
                {
                    cmd.Parameters.AddWithValue("@codigo", cuenta.Codigo.Trim());
                    cmd.Parameters.AddWithValue("@nombre", cuenta.Nombre.Trim());
                    cmd.Parameters.AddWithValue("@clase", cuenta.Clase);
                    cmd.Parameters.AddWithValue("@naturaleza", cuenta.Naturaleza);
                    cmd.Parameters.AddWithValue("@estado", cuenta.Estado ? 1 : 0);
                    cmd.Parameters.AddWithValue("@registrado_por", userId);
                    cmd.ExecuteNonQuery();
                    idNuevo = Convert.ToInt32(cmd.LastInsertedId);
                }

                audit.Registrar(new E_Auditoria
                {
                    TableName = "cuentas",
                    RecordId = idNuevo,
                    Action = "INSERT",
                    UserId = userId,
                    IpAddress = ObtenerIpActual(),
                    ValoresAnteriores = null,
                    ValoresNuevos = serializer.Serialize(new
                    {
                        Id = idNuevo,
                        cuenta.Codigo,
                        cuenta.Nombre,
                        cuenta.Clase,
                        cuenta.Naturaleza,
                        cuenta.Estado
                    })
                }, con, tx);

                tx.Commit();
                return idNuevo;
            }
        }

        public bool Actualizar(E_Cuenta cuenta, int userId)
        {
            E_Cuenta anterior = ObtenerPorId(cuenta.Id);
            if (anterior == null) return false;

            var serializer = new JavaScriptSerializer();
            var audit = new D_Auditoria();

            string sql = @"
                UPDATE cuentas
                SET codigo = @codigo,
                    nombre = @nombre,
                    clase = @clase,
                    naturaleza = @naturaleza,
                    estado = @estado
                WHERE id = @id";

            using (MySqlConnection con = conexion.Conectar())
            using (MySqlTransaction tx = con.BeginTransaction())
            {
                int afectadas;
                using (MySqlCommand cmd = new MySqlCommand(sql, con, tx))
                {
                    cmd.Parameters.AddWithValue("@codigo", cuenta.Codigo.Trim());
                    cmd.Parameters.AddWithValue("@nombre", cuenta.Nombre.Trim());
                    cmd.Parameters.AddWithValue("@clase", cuenta.Clase);
                    cmd.Parameters.AddWithValue("@naturaleza", cuenta.Naturaleza);
                    cmd.Parameters.AddWithValue("@estado", cuenta.Estado ? 1 : 0);
                    cmd.Parameters.AddWithValue("@id", cuenta.Id);
                    afectadas = cmd.ExecuteNonQuery();
                }

                if (afectadas <= 0)
                {
                    tx.Rollback();
                    return false;
                }

                audit.Registrar(new E_Auditoria
                {
                    TableName = "cuentas",
                    RecordId = cuenta.Id,
                    Action = "UPDATE",
                    UserId = userId,
                    IpAddress = ObtenerIpActual(),
                    ValoresAnteriores = serializer.Serialize(new
                    {
                        anterior.Id,
                        anterior.Codigo,
                        anterior.Nombre,
                        anterior.Clase,
                        anterior.Naturaleza,
                        anterior.Estado
                    }),
                    ValoresNuevos = serializer.Serialize(new
                    {
                        cuenta.Id,
                        cuenta.Codigo,
                        cuenta.Nombre,
                        cuenta.Clase,
                        cuenta.Naturaleza,
                        cuenta.Estado
                    })
                }, con, tx);

                tx.Commit();
                return true;
            }
        }

        public bool TieneMovimientos(int idCuenta)
        {
            string sql = "SELECT COUNT(*) FROM detalle_transaccion WHERE id_cuenta = @idCuenta";
            using (MySqlConnection con = conexion.Conectar())
            using (MySqlCommand cmd = new MySqlCommand(sql, con))
            {
                cmd.Parameters.AddWithValue("@idCuenta", idCuenta);
                return Convert.ToInt32(cmd.ExecuteScalar()) > 0;
            }
        }

        private static E_Cuenta Mapear(MySqlDataReader r)
        {
            return new E_Cuenta
            {
                Id = r.GetInt32("id"),
                Codigo = Texto(r["codigo"]),
                Nombre = Texto(r["nombre"]),
                Clase = r["clase"] != DBNull.Value ? Convert.ToInt32(r["clase"]) : 0,
                Naturaleza = Texto(r["naturaleza"]),
                Estado = r["estado"] != DBNull.Value && Convert.ToInt32(r["estado"]) == 1,
                RegistradoPor = r["registrado_por"] != DBNull.Value ? Convert.ToInt32(r["registrado_por"]) : 0,
                FechaRegistro = r["fecha_registro"] != DBNull.Value ? Convert.ToDateTime(r["fecha_registro"]) : DateTime.MinValue
            };
        }

        private static string Texto(object valor)
        {
            if (valor == null || valor == DBNull.Value) return "";
            if (valor is byte[]) return Encoding.UTF8.GetString((byte[])valor);
            return valor.ToString();
        }

        private static string ObtenerIpActual()
        {
            var ctx = HttpContext.Current;
            if (ctx == null || ctx.Request == null) return "127.0.0.1";
            string forwarded = ctx.Request.ServerVariables["HTTP_X_FORWARDED_FOR"];
            if (!string.IsNullOrWhiteSpace(forwarded))
                return forwarded.Split(',')[0].Trim();
            return ctx.Request.UserHostAddress ?? "127.0.0.1";
        }
    }
}