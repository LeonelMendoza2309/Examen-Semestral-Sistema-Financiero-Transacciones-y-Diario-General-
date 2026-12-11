using System;
using System.Collections.Generic;
using System.Text;
using System.Web;
using System.Web.Script.Serialization;
using Entidades;
using MySql.Data.MySqlClient;

namespace Datos
{
    public class D_Informe
    {
        private readonly Conexion conexion = new Conexion();

        public int Insertar(E_Informe inf)
        {
            string sql = @"INSERT INTO informes
                           (tipo, fecha_desde, fecha_hasta, generado_por, contenido_json, hash_contenido, estado)
                           VALUES
                           (@tipo, @fecha_desde, @fecha_hasta, @generado_por, @contenido_json, @hash_contenido, 'Pendiente')";

            using (MySqlConnection con = conexion.Conectar())
            using (MySqlTransaction tx = con.BeginTransaction())
            {
                int idNuevo;

                using (MySqlCommand cmd = new MySqlCommand(sql, con, tx))
                {
                    cmd.Parameters.AddWithValue("@tipo", inf.Tipo);
                    cmd.Parameters.AddWithValue("@fecha_desde", inf.FechaDesde.Date);
                    cmd.Parameters.AddWithValue("@fecha_hasta", inf.FechaHasta.Date);
                    cmd.Parameters.AddWithValue("@generado_por", inf.GeneradoPor);
                    cmd.Parameters.Add("@contenido_json", MySqlDbType.LongText).Value = inf.ContenidoJson;
                    cmd.Parameters.AddWithValue("@hash_contenido", inf.HashContenido);
                    cmd.ExecuteNonQuery();
                    idNuevo = Convert.ToInt32(cmd.LastInsertedId);
                }

                D_Auditoria audit = new D_Auditoria();
                JavaScriptSerializer serializer = new JavaScriptSerializer();

                audit.Registrar(new E_Auditoria
                {
                    TableName = "informes",
                    RecordId = idNuevo,
                    Action = "INSERT",
                    UserId = inf.GeneradoPor,
                    IpAddress = ObtenerIpActual(),
                    ValoresAnteriores = null,
                    ValoresNuevos = serializer.Serialize(new
                    {
                        inf.Tipo,
                        FechaDesde = inf.FechaDesde.ToString("yyyy-MM-dd"),
                        FechaHasta = inf.FechaHasta.ToString("yyyy-MM-dd"),
                        inf.HashContenido,
                        Estado = "Pendiente"
                    })
                }, con, tx);

                tx.Commit();
                return idNuevo;
            }
        }

        //-- id, estado, contenido, hash y firma de todos los informes (para detectar alteraciones)
        public List<E_Informe> ListarParaVerificar()
        {
            string sql = "SELECT id, estado, contenido_json, hash_contenido, firma FROM informes";
            List<E_Informe> lista = new List<E_Informe>();

            using (MySqlConnection con = conexion.Conectar())
            using (MySqlCommand cmd = new MySqlCommand(sql, con))
            using (MySqlDataReader r = cmd.ExecuteReader())
            {
                while (r.Read())
                {
                    lista.Add(new E_Informe
                    {
                        Id = r.GetInt32("id"),
                        Estado = Texto(r["estado"]),
                        ContenidoJson = Texto(r["contenido_json"]),
                        HashContenido = Texto(r["hash_contenido"]),
                        Firma = r["firma"] == DBNull.Value ? null : (byte[])r["firma"]
                    });
                }
            }
            return lista;
        }

        public List<E_Informe> Listar(string tipo, string estado)
        {
            string sql = @"SELECT i.id, i.tipo, i.fecha_desde, i.fecha_hasta, i.generado_por,
                                  i.fecha_generacion, i.hash_contenido, i.estado,
                                  i.huella_certificado, i.autorizado_por, i.fecha_autorizacion,
                                  ug.nombre AS nombre_generador,
                                  ua.nombre AS nombre_autorizador
                           FROM informes i
                           LEFT JOIN usuarios ug ON ug.id = i.generado_por
                           LEFT JOIN usuarios ua ON ua.id = i.autorizado_por
                           WHERE (@tipo = '' OR i.tipo = @tipo)
                             AND (@estado = '' OR i.estado = @estado)
                           ORDER BY i.fecha_generacion DESC, i.id DESC";

            List<E_Informe> lista = new List<E_Informe>();

            using (MySqlConnection con = conexion.Conectar())
            using (MySqlCommand cmd = new MySqlCommand(sql, con))
            {
                cmd.Parameters.AddWithValue("@tipo", string.IsNullOrWhiteSpace(tipo) ? "" : tipo);
                cmd.Parameters.AddWithValue("@estado", string.IsNullOrWhiteSpace(estado) ? "" : estado);

                using (MySqlDataReader r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        lista.Add(MapearBasico(r));
                    }
                }
            }
            return lista;
        }

        public E_Informe ObtenerPorId(int idInforme)
        {
            string sql = @"SELECT i.id, i.tipo, i.fecha_desde, i.fecha_hasta, i.generado_por,
                                  i.fecha_generacion, i.contenido_json, i.hash_contenido, i.estado,
                                  i.firma, i.huella_certificado, i.autorizado_por, i.fecha_autorizacion,
                                  ug.nombre AS nombre_generador,
                                  ua.nombre AS nombre_autorizador
                           FROM informes i
                           LEFT JOIN usuarios ug ON ug.id = i.generado_por
                           LEFT JOIN usuarios ua ON ua.id = i.autorizado_por
                           WHERE i.id = @id";

            using (MySqlConnection con = conexion.Conectar())
            using (MySqlCommand cmd = new MySqlCommand(sql, con))
            {
                cmd.Parameters.AddWithValue("@id", idInforme);
                using (MySqlDataReader r = cmd.ExecuteReader())
                {
                    if (!r.Read()) return null;

                    E_Informe item = MapearBasico(r);
                    item.ContenidoJson = Texto(r["contenido_json"]);
                    item.Firma = r["firma"] == DBNull.Value ? null : (byte[])r["firma"];
                    return item;
                }
            }
        }

        private static E_Informe MapearBasico(MySqlDataReader r)
        {
            return new E_Informe
            {
                Id = r.GetInt32("id"),
                Tipo = Texto(r["tipo"]),
                FechaDesde = r.GetDateTime("fecha_desde"),
                FechaHasta = r.GetDateTime("fecha_hasta"),
                GeneradoPor = r.GetInt32("generado_por"),
                FechaGeneracion = r.GetDateTime("fecha_generacion"),
                HashContenido = Texto(r["hash_contenido"]),
                Estado = Texto(r["estado"]),
                HuellaCertificado = Texto(r["huella_certificado"]),
                AutorizadoPor = r["autorizado_por"] == DBNull.Value ? (int?)null : r.GetInt32("autorizado_por"),
                FechaAutorizacion = r["fecha_autorizacion"] == DBNull.Value ? (DateTime?)null : r.GetDateTime("fecha_autorizacion"),
                NombreGenerador = Texto(r["nombre_generador"]),
                NombreAutorizador = Texto(r["nombre_autorizador"])
            };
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
        public bool Autorizar(int idInforme, int idUsuarioAutorizador, byte[] firma, string huellaCertificado, out string mensaje)
        {
            mensaje = "";

            using (MySqlConnection con = conexion.Conectar())
            using (MySqlTransaction tx = con.BeginTransaction())
            {
                string estadoActual = null;
                string hashActual = null;

                string sqlSel = @"SELECT estado, hash_contenido
                        FROM informes
                        WHERE id = @id FOR UPDATE";

                using (MySqlCommand cmdSel = new MySqlCommand(sqlSel, con, tx))
                {
                    cmdSel.Parameters.AddWithValue("@id", idInforme);
                    using (MySqlDataReader r = cmdSel.ExecuteReader())
                    {
                        if (!r.Read())
                        {
                            mensaje = "El informe no existe.";
                            tx.Rollback();
                            return false;
                        }
                        estadoActual = Texto(r["estado"]);
                        hashActual = Texto(r["hash_contenido"]);
                    }
                }

                if (string.Equals(estadoActual, "Autorizado", StringComparison.OrdinalIgnoreCase))
                {
                    mensaje = "El informe ya se encuentra autorizado y firmado.";
                    tx.Rollback();
                    return false;
                }

                string sqlUpd = @"UPDATE informes
                        SET estado = 'Autorizado',
                            firma = @firma,
                            huella_certificado = @huella,
                            autorizado_por = @autorizado_por,
                            fecha_autorizacion = NOW()
                        WHERE id = @id";

                using (MySqlCommand cmdUpd = new MySqlCommand(sqlUpd, con, tx))
                {
                    cmdUpd.Parameters.Add("@firma", MySqlDbType.VarBinary, 1024).Value = firma;
                    cmdUpd.Parameters.AddWithValue("@huella", huellaCertificado);
                    cmdUpd.Parameters.AddWithValue("@autorizado_por", idUsuarioAutorizador);
                    cmdUpd.Parameters.AddWithValue("@id", idInforme);
                    cmdUpd.ExecuteNonQuery();
                }

                D_Auditoria audit = new D_Auditoria();
                JavaScriptSerializer serializer = new JavaScriptSerializer();

                audit.Registrar(new E_Auditoria
                {
                    TableName = "informes",
                    RecordId = idInforme,
                    Action = "AUTHORIZE",
                    UserId = idUsuarioAutorizador,
                    IpAddress = ObtenerIpActual(),
                    ValoresAnteriores = serializer.Serialize(new { Estado = estadoActual }),
                    ValoresNuevos = serializer.Serialize(new
                    {
                        Estado = "Autorizado",
                        HashContenido = hashActual,
                        HuellaCertificado = huellaCertificado,
                        AutorizadoPor = idUsuarioAutorizador
                    })
                }, con, tx);

                tx.Commit();
                mensaje = "Informe autorizado y firmado correctamente.";
                return true;
            }
        }
    }
}