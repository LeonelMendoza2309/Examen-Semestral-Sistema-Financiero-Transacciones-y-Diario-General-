using System;
using System.Collections.Generic;namespace Entidades
{
    public class E_Transaccion
    {
        public int Id { get; set; }
        public DateTime Fecha { get; set; }
        public string Descripcion { get; set; }
        public string Estado { get; set; }            //-- 'Activa' o 'Anulada'
        public int RegistradoPor { get; set; }
        public DateTime FechaRegistro { get; set; }
        public int? AnuladoPor { get; set; }
        public DateTime? FechaAnulacion { get; set; }
        public string MotivoAnulacion { get; set; }

        //-- Auxiliares para UI
        public string NombreRegistrador { get; set; }
        public string NombreAnulador { get; set; }
        public List<E_DetalleTransaccion> Detalles { get; set; } = new List<E_DetalleTransaccion>();
    }
}
