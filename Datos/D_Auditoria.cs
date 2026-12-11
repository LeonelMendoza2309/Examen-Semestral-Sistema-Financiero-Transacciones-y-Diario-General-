using System;
using System.Collections.Generic;
using System.Data;
using System.Text;
using Entidades;
using MySql.Data.MySqlClient;

namespace Datos
{
    //-- acceso a datos de: tabla audit_logs
    public class D_Auditoria
    {
            private readonly Conexion conexion = new Conexion();

            public void Registrar(E_Auditoria log)
            {
                using (MySqlConnection con = conexion.Conectar())
                {
                    EjecutarInsert(log, con, null);
                }
            }

            public void Registrar(E_Auditoria log, MySqlConnection con, MySqlTransaction tx)
            {
                EjecutarInsert(log, con, tx);
            }

            private void EjecutarInsert(E_Auditoria log, MySqlConnection con, MySqlTransaction tx)
            {
                string sql = @"INSERT INTO audit_logs
                           (table_name, record_id, action, user_id, ip_address, valores_anteriores, valores_nuevos)
                           VALUES
                           (@table_name, @record_id, @action, @user_id, @ip_address, @valores_anteriores, @valores_nuevos)";

                using (MySqlCommand cmd = tx != null ? new MySqlCommand(sql, con, tx) : new MySqlCommand(sql, con))
                {
                    cmd.Parameters.AddWithValue("@table_name", log.TableName);
                    cmd.Parameters.AddWithValue("@record_id", log.RecordId);
                    cmd.Parameters.AddWithValue("@action", log.Action);
                    cmd.Parameters.AddWithValue("@user_id", log.UserId.HasValue ? (object)log.UserId.Value : DBNull.Value);
                    cmd.Parameters.AddWithValue("@ip_address",
                        string.IsNullOrWhiteSpace(log.IpAddress) ? (object)DBNull.Value : log.IpAddress);
                    cmd.Parameters.Add("@valores_anteriores", MySqlDbType.JSON).Value = JsonODbNull(log.ValoresAnteriores);
                    cmd.Parameters.Add("@valores_nuevos", MySqlDbType.JSON).Value = JsonODbNull(log.ValoresNuevos);

                    cmd.ExecuteNonQuery();
                }
            }

            public List<E_Auditoria> Listar(string tabla = null, string accion = null, int? userId = null, DateTime? desde = null, DateTime? hasta = null)
            {
                string sql = @"SELECT a.id, a.table_name, a.record_id, a.action, a.user_id, a.created_at,
                                  a.ip_address, a.valores_anteriores, a.valores_nuevos,
                                  u.nombre AS nombre_usuario
                           FROM audit_logs a
                           LEFT JOIN usuarios u ON u.id = a.user_id
                           WHERE (@tabla = '' OR a.table_name = @tabla)
                             AND (@accion = '' OR a.action = @accion)
                             AND (@user_id IS NULL OR a.user_id = @user_id)
                             AND (@desde IS NULL OR a.created_at >= @desde)
                             AND (@hasta IS NULL OR a.created_at < @hasta)
                           ORDER BY a.created_at DESC, a.id DESC";

                List<E_Auditoria> lista = new List<E_Auditoria>();

                using (MySqlConnection con = conexion.Conectar())
                using (MySqlCommand cmd = new MySqlCommand(sql, con))
                {
                    cmd.Parameters.AddWithValue("@tabla", tabla ?? "");
                    cmd.Parameters.AddWithValue("@accion", accion ?? "");
                    cmd.Parameters.AddWithValue("@user_id", userId.HasValue ? (object)userId.Value : DBNull.Value);
                    cmd.Parameters.AddWithValue("@desde", desde.HasValue ? (object)desde.Value : DBNull.Value);
                    cmd.Parameters.AddWithValue("@hasta", hasta.HasValue ? (object)hasta.Value.Date.AddDays(1) : DBNull.Value);

                    using (MySqlDataReader lector = cmd.ExecuteReader())
                    {
                        while (lector.Read())
                        {
                        E_Auditoria item = new E_Auditoria();
                            item.Id = lector.GetInt64("id");
                            item.TableName = Texto(lector["table_name"]);
                            item.RecordId = lector.GetInt32("record_id");
                            item.Action = Texto(lector["action"]);
                            item.UserId = lector["user_id"] == DBNull.Value ? (int?)null : lector.GetInt32("user_id");
                            item.CreatedAt = lector.GetDateTime("created_at");
                            item.IpAddress = Texto(lector["ip_address"]);
                            item.ValoresAnteriores = Texto(lector["valores_anteriores"]);
                            item.ValoresNuevos = Texto(lector["valores_nuevos"]);
                            item.NombreUsuario = Texto(lector["nombre_usuario"]);
                            lista.Add(item);
                        }
                    }
                }
                return lista;
            }

            private static object JsonODbNull(string json)
            {
                return string.IsNullOrWhiteSpace(json) ? (object)DBNull.Value : json;
            }

            private static string Texto(object valor)
            {
                if (valor == null || valor == DBNull.Value) return null;
                if (valor is byte[]) return Encoding.UTF8.GetString((byte[])valor);
                return valor.ToString();
            }
        }
    }