using System;namespace Entidades
{
    public class E_Auditoria
    {
            public long Id { get; set; }
            public string TableName { get; set; }
            public int RecordId { get; set; }
            public string Action { get; set; }          //-- 'INSERT', 'UPDATE', 'DELETE', 'AUTHORIZE', 'ANULAR'
            public int? UserId { get; set; }
            public DateTime CreatedAt { get; set; }
            public string IpAddress { get; set; }
            public string ValoresAnteriores { get; set; } //-- JSON o null
            public string ValoresNuevos { get; set; }    //-- JSON o null

            //-- Campos opcional para visualización en grilla
            public string NombreUsuario { get; set; }
        }
    }//-- TODO: atributos -> id, tabla, id del registro, accion (INSERT/UPDATE/DELETE/AUTHORIZE), usuario, fecha y hora, ip, valor anterior y nuevo (JSON)

