using System.Collections.Generic;

namespace Entidades
{
    public class E_Rol
    {
        public int Id { get; set; }
        public string Nombre { get; set; }
        public string Descripcion { get; set; }
        public bool ControlTotal { get; set; }
        public bool Estado { get; set; } = true;                              //-- true = activo
        public List<int> IdsModulos { get; set; } = new List<int>();          //-- modulos que puede usar
        public string ModulosTexto { get; set; }                              //-- nombres de los modulos, para el grid
    }
}
