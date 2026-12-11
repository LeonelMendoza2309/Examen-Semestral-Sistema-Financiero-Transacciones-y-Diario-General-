using System;

namespace Entidades
{
    public class E_Cuenta
    {
        public int Id { get; set; }
        public string Codigo { get; set; }
        public string Nombre { get; set; }
        public int Clase { get; set; }               //-- 1 a 7
        public string Naturaleza { get; set; }        //-- 'Deudora' o 'Acreedora'
        public bool Estado { get; set; }              //-- true = activa
        public int RegistradoPor { get; set; }
        public DateTime FechaRegistro { get; set; }
    }
}