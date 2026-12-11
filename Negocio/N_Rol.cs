using System;
using System.Collections.Generic;
using System.Linq;
using Datos;
using Entidades;

namespace Negocio
{
    //-- logica de: roles, permisos y alcance
    public class N_Rol
    {
        private D_Rol datos = new D_Rol();

        public List<E_Rol> Listar()
        {
            return datos.ListarActivos();
        }

        public List<E_Rol> ListarTodos()
        {
            return datos.ListarTodos();
        }

        public List<KeyValuePair<int, string>> ListarModulos()
        {
            return datos.ListarModulos();
        }

        //-- crea (Id = 0) o actualiza un rol con sus modulos
        public bool GuardarRol(E_Rol rol, out string ms)
        {
            ms = "";
            if (!Seguridad.Permitir(Seguridad.RolAdministrar, Sesion.Usuario != null ? Sesion.Usuario.Id : 0, out ms))
                return false;
            rol.Nombre = Validador.LimpiaTxt(rol.Nombre);
            rol.Descripcion = (rol.Descripcion ?? "").Trim();

            if (Validador.EspBlanc(rol.Nombre))
            {
                ms = "Escribe el nombre del rol";
                return false;
            }
            if (rol.Nombre.Length > 50 || (rol.Descripcion ?? "").Length > 150)
            {
                ms = "ERROR. El nombre (máx. 50) o la descripción (máx. 150) son muy largos";
                return false;
            }

            //-- un rol con control total ya tiene todos los modulos; los demas necesitan al menos uno
            rol.IdsModulos = (rol.IdsModulos ?? new List<int>()).Distinct().ToList();
            if (rol.ControlTotal)
            {
                rol.IdsModulos.Clear();
            }
            else if (rol.IdsModulos.Count == 0)
            {
                ms = "Marca al menos un módulo o activa el control total";
                return false;
            }

            try
            {
                //-- los permisos de accion dependen del nombre de los roles del sistema: no se renombran
                if (rol.Id != 0)
                {
                    E_Rol existente = datos.ListarTodos().Find(r => r.Id == rol.Id);
                    if (existente != null && Seguridad.EsRolDelSistema(existente.Nombre) &&
                        !string.Equals(existente.Nombre, rol.Nombre, StringComparison.OrdinalIgnoreCase))
                    {
                        ms = "ERROR. Los roles del sistema (Administrador, Contador, Gerente Financiero) no se pueden renombrar";
                        return false;
                    }
                }

                if (datos.ExisteNombre(rol.Nombre, rol.Id))
                {
                    ms = "ERROR. Ya existe un rol con ese nombre";
                    return false;
                }

                //-- los modulos enviados tienen que existir
                if (rol.IdsModulos.Count > 0)
                {
                    List<int> validos = datos.ListarModulos().Select(m => m.Key).ToList();
                    if (rol.IdsModulos.Any(id => !validos.Contains(id)))
                    {
                        ms = "ERROR. Alguno de los módulos no es válido";
                        return false;
                    }
                }

                //-- siempre debe quedar al menos un rol activo con control total
                bool seguiraAdmin = rol.Estado && rol.ControlTotal;
                if (rol.Id != 0 && !seguiraAdmin && datos.OtrosRolesAdminActivos(rol.Id) == 0)
                {
                    ms = "ERROR. Debe quedar al menos un rol activo con control total";
                    return false;
                }

                bool nuevo = rol.Id == 0;
                datos.Guardar(rol, Sesion.Usuario != null ? (int?)Sesion.Usuario.Id : null);   //-- auditoria en la misma transaccion

                ms = nuevo ? "Rol creado correctamente." : "Rol actualizado. Los usuarios con este rol verán los cambios al volver a iniciar sesión.";
                return true;
            }
            catch (Exception ex)
            {
                ManejadorErrores.RegError(ex);
                ms = ManejadorErrores.ObtnMensaje(ex);
                return false;
            }
        }
    }
}
