using System;
using System.Configuration;
using MySql.Data.MySqlClient;

namespace Datos
{
    //-- Clase unica de conexion a BD
    public class Conexion
    {
        //-- la cadena de conexion ya NO esta en el codigo: se lee de Web.config (web) o App.config (escritorio)
        private const string nombreCadena = "SistemaFinanciero";

        private static string CadenaConexion()
        {
            ConnectionStringSettings cs = ConfigurationManager.ConnectionStrings[nombreCadena];

            if (cs == null || string.IsNullOrWhiteSpace(cs.ConnectionString))
                throw new InvalidOperationException("Falta la cadena de conexion '" + nombreCadena + "' en Web.config o App.config.");

            return cs.ConnectionString;
        }

        //-- devuelve una conexion YA ABIERTA. Quien la pide la cierra con "using"
        //-- ejemplo: using (MySqlConnection con = conexion.Conectar()) { ... }
        public MySqlConnection Conectar()
        {
            MySqlConnection con = new MySqlConnection(CadenaConexion());
            con.Open();
            return con;
        }

        //-- sirve para probar que la conexion funciona (true = conecto bien)
        public bool Probar()
        {
            try
            {
                using (MySqlConnection con = Conectar())
                {
                    return true;
                }
            }
            catch (Exception)
            {
                return false;
            }
        }
    }
}