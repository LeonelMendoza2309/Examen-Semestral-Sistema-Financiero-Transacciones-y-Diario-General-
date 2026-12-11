using Datos;
using Entidades;
using System;
using System.Collections.Generic;
using System.Linq;

namespace Negocio
{
    public class N_Usuario
    {
        private D_Usuario dat = new D_Usuario();
        private D_Rol datRol = new D_Rol();
        private IServicioCriptografico hash = new ServicioHash();

        public bool Login(string usr, string pw, out string ms)
        {
            ms = "";
            usr = Validador.LimpiaTxt(usr).Trim();
            pw = (pw ?? "");

            if (Validador.EspBlanc(usr) || Validador.EspBlanc(pw))
            {
                ms = "Escribe tu correo electrónico y contraseña";
                return false;
            }

            //-- demasiados intentos fallidos seguidos: se bloquea un rato (protege contra adivinar claves)
            if (EstaBloqueado(usr))
            {
                ManejadorErrores.RegSeguridad("LOGIN BLOQUEADO correo=" + usr);
                ms = "ERROR. Demasiados intentos. Espera unos minutos e inténtalo de nuevo";
                return false;
            }

            E_Usuario u = dat.BuscarPorCorreo(usr);

            //-- si el usuario no existe se calcula igual un hash, para que no se note por el tiempo de respuesta
            bool claveOk = false;
            if (u != null) claveOk = hash.Verificar(pw, u.Password);
            else hash.Verificar(pw, new byte[48]);

            //-- mismo mensaje para usuario inexistente, clave incorrecta o usuario inactivo
            if (u == null || !claveOk || !u.Estado)
            {
                RegistrarFallo(usr);
                ManejadorErrores.RegSeguridad("LOGIN FALLIDO correo=" + usr);
                ms = "ERROR. Usuario o contraseña incorrectos";
                return false;
            }

            LimpiarFallos(usr);

            //-- si la clave estaba en el formato viejo (SHA-512 simple) se vuelve a guardar con sal y PBKDF2
            if (ServicioHash.EsFormatoViejo(u.Password))
            {
                try { dat.ActualizarPassword(u.Id, hash.Procesar(pw)); }
                catch (Exception ex) { ManejadorErrores.RegError(ex); }   //-- si falla, el login sigue valiendo
            }

            //-- primero se consulta todo en variables locales; si algo falla no queda una sesion a medias
            string roles = dat.ObtenerRoles(u.Id);
            List<string> modulos = dat.ObtenerModulos(u.Id);

            u.Password = null;
            Sesion.Usuario = u;
            Sesion.Roles = roles;
            Sesion.Modulos = modulos;
            return true;
        }

        //-- intentos fallidos por usuario, en memoria (se reinicia al reiniciar la aplicacion)
        private class Intentos { public int Fallos; public DateTime BloqueadoHasta; }
        private static readonly Dictionary<string, Intentos> fallosLogin = new Dictionary<string, Intentos>();
        private const int MaxFallos = 5;
        private static readonly TimeSpan TiempoBloqueo = TimeSpan.FromMinutes(5);

        private static bool EstaBloqueado(string usr)
        {
            lock (fallosLogin)
            {
                Intentos i;
                return fallosLogin.TryGetValue(usr.ToLowerInvariant(), out i) && i.BloqueadoHasta > DateTime.Now;
            }
        }

        private static void RegistrarFallo(string usr)
        {
            lock (fallosLogin)
            {
                string clave = usr.ToLowerInvariant();
                Intentos i;
                if (!fallosLogin.TryGetValue(clave, out i)) { i = new Intentos(); fallosLogin[clave] = i; }
                if (i.BloqueadoHasta != DateTime.MinValue && i.BloqueadoHasta <= DateTime.Now) { i.Fallos = 0; i.BloqueadoHasta = DateTime.MinValue; }
                i.Fallos++;
                if (i.Fallos >= MaxFallos) i.BloqueadoHasta = DateTime.Now.Add(TiempoBloqueo);
            }
        }

        private static void LimpiarFallos(string usr)
        {
            lock (fallosLogin) { fallosLogin.Remove(usr.ToLowerInvariant()); }
        }

        public List<E_Usuario> Listar(string filtro)
        {
            if (!Seguridad.PuedeVer("Usuarios", "Roles y permisos")) return new List<E_Usuario>();
            return dat.Listar(Validador.LimpiaTxt(filtro));
        }

        //-- sobrecarga para la version de escritorio (un solo rol)
        public bool RegistrarUser(string usr, string pw, string nombre, string correo, int idRol, out string ms)
        {
            return RegistrarUser(usr, pw, nombre, correo, new List<int> { idRol }, out ms);
        }

        //-- sobrecarga para actualizar con un solo rol (escritorio)
        public bool ActualizarUser(int id, string nombre, string correo, string pw, int idRol, bool estado, out string ms)
        {
            return ActualizarUser(id, nombre, correo, pw, new List<int> { idRol }, estado, out ms);
        }

        //-- comprueba que haya al menos un rol y que cada uno exista y este activo
        private bool ValidarRoles(List<int> ids, out List<E_Rol> roles, out string ms)
        {
            ms = "";
            roles = new List<E_Rol>();

            List<int> distintos = (ids ?? new List<int>()).Where(x => x > 0).Distinct().ToList();
            if (distintos.Count == 0)
            {
                ms = "Selecciona al menos un rol";
                return false;
            }

            List<E_Rol> activos = datRol.ListarActivos();
            foreach (int idRol in distintos)
            {
                E_Rol rol = activos.Find(r => r.Id == idRol);
                if (rol == null)
                {
                    ms = "ERROR. Alguno de los roles no es valido";
                    return false;
                }
                roles.Add(rol);
            }
            return true;
        }

        public bool RegistrarUser(string usr, string pw, string nombre, string correo, List<int> idsRoles, out string ms)
        {
            ms = "";
            if (!Seguridad.Permitir(Seguridad.UsuarioAdministrar, Sesion.Usuario != null ? Sesion.Usuario.Id : 0, out ms))
                return false;
            usr = Validador.LimpiaTxt(usr);
            pw = (pw ?? "");
            nombre = Validador.LimpiaTxt(nombre);
            correo = Validador.LimpiaTxt(correo);

            if (Validador.EspBlanc(usr) || Validador.EspBlanc(pw) || Validador.EspBlanc(nombre))
            {
                ms = "Escribe los datos Solicitados";
                return false;
            }
            if (pw.Length < 8)
            {
                ms = "ERROR. La contraseña debe tener al menos 8 caracteres";
                return false;
            }
            if (!Validador.EspBlanc(correo) && !Validador.CorrValid(correo))
            {
                ms = "ERROR. El correo no es valido";
                return false;
            }

            try
            {
                List<E_Rol> roles;
                if (!ValidarRoles(idsRoles, out roles, out ms))
                    return false;

                if (dat.BuscarPorUsuario(usr) != null)
                {
                    ms = "ERROR. Este usuario ya existe";
                    return false;
                }

                E_Usuario u = new E_Usuario();
                u.Usuario = usr;
                u.Password = hash.Procesar(pw);
                u.Nombre = nombre;
                u.Correo = correo;
                u.Estado = true;
                u.IdsRoles = roles.Select(r => r.Id).ToList();
                u.IdRol = u.IdsRoles[0];
                u.CreadoPor = Sesion.Usuario != null ? (int?)Sesion.Usuario.Id : null;

                dat.Registrar(u);   //-- la auditoria se guarda dentro de la misma transaccion (D_Usuario)

                ms = "Usuario registrado correctamente.";
                return true;
            }
            catch (Exception ex)
            {
                ManejadorErrores.RegError(ex);
                ms = ManejadorErrores.ObtnMensaje(ex);
                return false;
            }
        }

        //-- pw vacio = no se cambia la contraseña
        public bool ActualizarUser(int id, string nombre, string correo, string pw, List<int> idsRoles, bool estado, out string ms)
        {
            ms = "";
            if (!Seguridad.Permitir(Seguridad.UsuarioAdministrar, Sesion.Usuario != null ? Sesion.Usuario.Id : 0, out ms))
                return false;
            nombre = Validador.LimpiaTxt(nombre);
            correo = Validador.LimpiaTxt(correo);
            pw = (pw ?? "");

            if (id <= 0)
            {
                ms = "Selecciona un usuario de la tabla";
                return false;
            }
            if (Validador.EspBlanc(nombre))
            {
                ms = "Escribe los datos Solicitados";
                return false;
            }
            if (!Validador.EspBlanc(correo) && !Validador.CorrValid(correo))
            {
                ms = "ERROR. El correo no es valido";
                return false;
            }
            if (pw != "" && pw.Length < 8)
            {
                ms = "ERROR. La contraseña debe tener al menos 8 caracteres";
                return false;
            }
            if (!estado && Sesion.Usuario != null && Sesion.Usuario.Id == id)
            {
                ms = "ERROR. No puedes desactivar tu propio usuario";
                return false;
            }

            try
            {
                List<E_Rol> roles;
                if (!ValidarRoles(idsRoles, out roles, out ms))
                    return false;

                //-- nadie se da a si mismo permisos que no tiene (ej. un administrador asignandose Gerente Financiero)
                if (Seguridad.ConcedeAccionesNuevasASiMismo(id, roles.Select(r => r.Nombre)))
                {
                    ms = "ERROR. No puedes asignarte a ti mismo un rol con permisos que no tienes. Pídelo a otro administrador.";
                    return false;
                }

                //-- sera administrador si alguno de sus roles tiene control total
                bool seraAdmin = estado && roles.Any(r => r.ControlTotal);
                if (!seraAdmin && dat.OtrosAdminsActivos(id) == 0)
                {
                    ms = "ERROR. Debe quedar al menos un administrador activo";
                    return false;
                }

                E_Usuario u = new E_Usuario();
                u.Id = id;
                u.Nombre = nombre;
                u.Correo = correo;
                u.Estado = estado;
                u.IdsRoles = roles.Select(r => r.Id).ToList();
                u.IdRol = u.IdsRoles[0];
                u.Password = pw == "" ? null : hash.Procesar(pw);

                dat.Actualizar(u, Sesion.Usuario != null ? (int?)Sesion.Usuario.Id : null);   //-- auditoria en la misma transaccion

                ms = "Usuario actualizado correctamente.";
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
