using Datos;
using Entidades;
using MySql.Data.MySqlClient;
using System;
using System.Collections.Generic;
using System.Text;
using System.Web;
using System.Web.Script.Serialization;

    public class D_Transaccion
    {
        private readonly Conexion conexion = new Conexion();

    public int Registrar(E_Transaccion txModel)
    {
        string sqlCab = @"INSERT INTO transacciones
                      (fecha, descripcion, estado, registrado_por)
                      VALUES
                      (@fecha, @descripcion, 'Activa', @registrado_por)";

        string sqlDet = @"INSERT INTO detalle_transaccion
                      (id_transaccion, id_cuenta, debe, haber)
                      VALUES
                      (@id_transaccion, @id_cuenta, @debe, @haber)";

        using (MySqlConnection con = conexion.Conectar())
        using (MySqlTransaction tx = con.BeginTransaction())
        {
            int idTransaccion;

            using (MySqlCommand cmd = new MySqlCommand(sqlCab, con, tx))
            {
                cmd.Parameters.AddWithValue("@fecha", txModel.Fecha.Date);
                cmd.Parameters.AddWithValue("@descripcion", txModel.Descripcion.Trim());
                cmd.Parameters.AddWithValue("@registrado_por", txModel.RegistradoPor);
                cmd.ExecuteNonQuery();
                idTransaccion = Convert.ToInt32(cmd.LastInsertedId);
            }

            foreach (E_DetalleTransaccion det in txModel.Detalles)
            {
                using (MySqlCommand cmdDet = new MySqlCommand(sqlDet, con, tx))
                {
                    cmdDet.Parameters.AddWithValue("@id_transaccion", idTransaccion);
                    cmdDet.Parameters.AddWithValue("@id_cuenta", det.IdCuenta);
                    cmdDet.Parameters.Add("@debe", MySqlDbType.Decimal).Value = det.Debe;
                    cmdDet.Parameters.Add("@haber", MySqlDbType.Decimal).Value = det.Haber;
                    cmdDet.ExecuteNonQuery();
                }
            }

            D_Auditoria audit = new D_Auditoria();
            JavaScriptSerializer serializer = new JavaScriptSerializer();

            audit.Registrar(new E_Auditoria
            {
                TableName = "transacciones",
                RecordId = idTransaccion,
                Action = "INSERT",
                UserId = txModel.RegistradoPor,
                IpAddress = ObtenerIpActual(),
                ValoresAnteriores = null,
                ValoresNuevos = serializer.Serialize(new
                {
                    txModel.Fecha,
                    txModel.Descripcion,
                    Estado = "Activa",
                    Lineas = txModel.Detalles
                })
            }, con, tx);

            tx.Commit();
            return idTransaccion;
        }
    }

    public bool Anular(int idTransaccion, string motivo, int idUsuario, out string mensaje)
        {
            mensaje = "";

            using (MySqlConnection con = conexion.Conectar())
            using (MySqlTransaction tx = con.BeginTransaction())
            {
                string estadoActual = null;
                object anteriorObj = null;

                string sqlConsulta = @"SELECT fecha, descripcion, estado
                                       FROM transacciones
                                       WHERE id = @id FOR UPDATE";

                using (MySqlCommand cmdSel = new MySqlCommand(sqlConsulta, con, tx))
                {
                    cmdSel.Parameters.AddWithValue("@id", idTransaccion);
                    using (MySqlDataReader r = cmdSel.ExecuteReader())
                    {
                        if (!r.Read())
                        {
                            mensaje = "La transacción no existe.";
                            tx.Rollback();
                            return false;
                        }
                        estadoActual = Texto(r["estado"]);
                        anteriorObj = new
                        {
                            Id = idTransaccion,
                            Fecha = r.GetDateTime("fecha"),
                            Descripcion = Texto(r["descripcion"]),
                            Estado = estadoActual
                        };
                    }
                }

                if (string.Equals(estadoActual, "Anulada", StringComparison.OrdinalIgnoreCase))
                {
                    mensaje = "La transacción ya se encuentra anulada.";
                    tx.Rollback();
                    return false;
                }

                string sqlUpd = @"UPDATE transacciones
                                SET estado = 'Anulada',
                                    anulado_por = @anulado_por,
                                    fecha_anulacion = NOW(),
                                    motivo_anulacion = @motivo
                                WHERE id = @id";
            D_Auditoria audit = new D_Auditoria();
            JavaScriptSerializer serializer = new JavaScriptSerializer();

            audit.Registrar(new E_Auditoria
            {
                TableName = "transacciones",
                RecordId = idTransaccion,
                Action = "ANULAR",
                UserId = idUsuario,
                IpAddress = ObtenerIpActual(),
                ValoresAnteriores = anteriorObj != null ? serializer.Serialize(anteriorObj) : null,
                ValoresNuevos = serializer.Serialize(new
                {
                    Id = idTransaccion,
                    Estado = "Anulada",
                    MotivoAnulacion = motivo
                })
            }, con, tx);

            using (MySqlCommand cmdUpd = new MySqlCommand(sqlUpd, con, tx))
                {
                    cmdUpd.Parameters.AddWithValue("@anulado_por", idUsuario);
                    cmdUpd.Parameters.AddWithValue("@motivo", motivo);
                    cmdUpd.Parameters.AddWithValue("@id", idTransaccion);
                    cmdUpd.ExecuteNonQuery();
                }

                tx.Commit();
                mensaje = "Transacción anulada correctamente.";
                return true;
            }
        }

        public List<E_Transaccion> Listar(DateTime? desde, DateTime? hasta, string estado)
        {
            string sql = @"SELECT t.id, t.fecha, t.descripcion, t.estado, t.registrado_por,
                                  t.fecha_registro, t.anulado_por, t.fecha_anulacion, t.motivo_anulacion,
                                  ur.nombre AS nombre_registrador,
                                  ua.nombre AS nombre_anulador
                           FROM transacciones t
                           LEFT JOIN usuarios ur ON ur.id = t.registrado_por
                           LEFT JOIN usuarios ua ON ua.id = t.anulado_por
                           WHERE (@desde IS NULL OR t.fecha >= @desde)
                             AND (@hasta IS NULL OR t.fecha <= @hasta)
                             AND (@estado = '' OR t.estado = @estado)
                           ORDER BY t.fecha DESC, t.id DESC";

            List<E_Transaccion> lista = new List<E_Transaccion>();

            using (MySqlConnection con = conexion.Conectar())
            using (MySqlCommand cmd = new MySqlCommand(sql, con))
            {
                cmd.Parameters.AddWithValue("@desde", desde.HasValue ? (object)desde.Value.Date : DBNull.Value);
                cmd.Parameters.AddWithValue("@hasta", hasta.HasValue ? (object)hasta.Value.Date : DBNull.Value);
                cmd.Parameters.AddWithValue("@estado", string.IsNullOrWhiteSpace(estado) ? "" : estado);

                using (MySqlDataReader r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        lista.Add(new E_Transaccion
                        {
                            Id = r.GetInt32("id"),
                            Fecha = r.GetDateTime("fecha"),
                            Descripcion = Texto(r["descripcion"]),
                            Estado = Texto(r["estado"]),
                            RegistradoPor = r.GetInt32("registrado_por"),
                            FechaRegistro = r.GetDateTime("fecha_registro"),
                            AnuladoPor = r["anulado_por"] == DBNull.Value ? (int?)null : r.GetInt32("anulado_por"),
                            FechaAnulacion = r["fecha_anulacion"] == DBNull.Value ? (DateTime?)null : r.GetDateTime("fecha_anulacion"),
                            MotivoAnulacion = Texto(r["motivo_anulacion"]),
                            NombreRegistrador = Texto(r["nombre_registrador"]),
                            NombreAnulador = Texto(r["nombre_anulador"])
                        });
                    }
                }
            }
            return lista;
        }

        public List<E_DetalleTransaccion> ObtenerDetalle(int idTransaccion)
        {
            string sql = @"SELECT d.id, d.id_transaccion, d.id_cuenta, d.debe, d.haber,
                                  c.codigo, c.nombre, c.clase
                           FROM detalle_transaccion d
                           JOIN cuentas c ON c.id = d.id_cuenta
                           WHERE d.id_transaccion = @id
                           ORDER BY d.id";

            List<E_DetalleTransaccion> lista = new List<E_DetalleTransaccion>();

            using (MySqlConnection con = conexion.Conectar())
            using (MySqlCommand cmd = new MySqlCommand(sql, con))
            {
                cmd.Parameters.AddWithValue("@id", idTransaccion);
                using (MySqlDataReader r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        lista.Add(new E_DetalleTransaccion
                        {
                            Id = r.GetInt32("id"),
                            IdTransaccion = r.GetInt32("id_transaccion"),
                            IdCuenta = r.GetInt32("id_cuenta"),
                            Debe = r.GetDecimal("debe"),
                            Haber = r.GetDecimal("haber"),
                            CodigoCuenta = Texto(r["codigo"]),
                            NombreCuenta = Texto(r["nombre"]),
                            Clase = Convert.ToInt32(r["clase"])
                        });
                    }
                }
            }
            return lista;
        }

        private static string Texto(object valor)
        {
            if (valor == null || valor == DBNull.Value) return null;
            if (valor is byte[]) return Encoding.UTF8.GetString((byte[])valor);
            return valor.ToString();
        }
    private static string ObtenerIpActual()
    {
        HttpContext ctx = HttpContext.Current;
        if (ctx == null || ctx.Request == null) return null;

        string forwarded = ctx.Request.ServerVariables["HTTP_X_FORWARDED_FOR"];
        if (!string.IsNullOrWhiteSpace(forwarded))
        {
            string primeraIp = forwarded.Split(',')[0].Trim();
            if (!string.IsNullOrEmpty(primeraIp)) return primeraIp;
        }

        return ctx.Request.UserHostAddress;
    }
}
