using System;
using System.Collections.Generic;
using System.Web;
using System.Web.Script.Serialization;
using Datos;
using Entidades;
using MySql.Data.MySqlClient;

namespace Negocio
{
    //-- logica de: registrar en la bitacora
    public class N_Auditoria
    {
            private static readonly JavaScriptSerializer serializer = new JavaScriptSerializer();
            private readonly D_Auditoria datos = new D_Auditoria();

            public void Registrar(string tableName, int recordId, string action, int? userId, object anteriores, object nuevos)
            {
            E_Auditoria log = ConstruirLog(tableName, recordId, action, userId, anteriores, nuevos);
                datos.Registrar(log);
            }

            public void Registrar(string tableName, int recordId, string action, int? userId, object anteriores, object nuevos, MySqlConnection con, MySqlTransaction tx)
            {
                E_Auditoria log = ConstruirLog(tableName, recordId, action, userId, anteriores, nuevos);
                datos.Registrar(log, con, tx);
            }

            public List<E_Auditoria> Listar(string tabla = null, string accion = null, int? userId = null, DateTime? desde = null, DateTime? hasta = null)
            {
                //-- la bitacora solo la ve quien tiene el modulo Auditoria
                if (!Seguridad.PuedeVer("Auditoría")) return new List<E_Auditoria>();
                return datos.Listar(tabla, accion, userId, desde, hasta);
            }

            private static E_Auditoria ConstruirLog(string tableName, int recordId, string action, int? userId, object anteriores, object nuevos)
            {
                return new E_Auditoria
                {
                    TableName = tableName,
                    RecordId = recordId,
                    Action = action,
                    UserId = userId,
                    IpAddress = ObtenerIpCliente(),
                    ValoresAnteriores = anteriores != null ? serializer.Serialize(anteriores) : null,
                    ValoresNuevos = nuevos != null ? serializer.Serialize(nuevos) : null
                };
            }

            private static string ObtenerIpCliente()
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
    }

