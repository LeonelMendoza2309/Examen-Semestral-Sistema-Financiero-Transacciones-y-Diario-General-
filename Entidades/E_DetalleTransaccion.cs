namespace Entidades
{
    [System.Serializable]
    public class E_DetalleTransaccion
    {
            public int Id { get; set; }
            public int IdTransaccion { get; set; }
            public int IdCuenta { get; set; }
            public decimal Debe { get; set; }
            public decimal Haber { get; set; }
            public int Clase { get; set; }               //-- clase de la cuenta (1 a 7)

            //-- Campos auxiliares para mostrar en grilla
            public string CodigoCuenta { get; set; }
            public string NombreCuenta { get; set; }
        }
    }