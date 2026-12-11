using System;namespace Entidades
{
    public class E_Informe
    {
            public int Id { get; set; }
            public string Tipo { get; set; }                //-- 'DiarioGeneral', 'Estado de resultados', 'Balance general'
            public DateTime FechaDesde { get; set; }
            public DateTime FechaHasta { get; set; }
            public int GeneradoPor { get; set; }
            public DateTime FechaGeneracion { get; set; }
            public string ContenidoJson { get; set; }
            public string HashContenido { get; set; }       //-- SHA-512 hex (128 chars)
            public string Estado { get; set; }              //-- 'Pendiente' o 'Autorizado'
            public byte[] Firma { get; set; }
            public string HuellaCertificado { get; set; }
            public int? AutorizadoPor { get; set; }
            public DateTime? FechaAutorizacion { get; set; }

            //-- Auxiliares para visualización
            public string NombreGenerador { get; set; }
            public string NombreAutorizador { get; set; }
        }
    }