using System;
using System.Collections.Generic;

namespace Entidades
{
    public class E_Usuario
    {
        public int Id { get; set; }
        public string Usuario { get; set; }
        public string Nombre { get; set; }
        public string Correo { get; set; }
        public byte[] Password { get; set; }       //-- hash guardado en la base (SHA-512)
        public bool Estado { get; set; }           //-- true = activo
        public DateTime FechaCreacion { get; set; }
        public int? CreadoPor { get; set; }

        //-- un usuario puede tener varios roles
        public List<int> IdsRoles { get; set; } = new List<int>();
        public string Rol { get; set; }              //-- nombres de todos los roles, separados por coma
        public int IdRol { get; set; }               //-- primer rol (compatibilidad con la version de escritorio)
        public string CreadoPorNombre { get; set; }
    }
}
