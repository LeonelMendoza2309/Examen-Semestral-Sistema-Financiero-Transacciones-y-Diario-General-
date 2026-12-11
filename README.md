<div align="center">

# UNIVERSIDAD TECNOLÓGICA DE PANAMÁ

**Facultad de Ingeniería de Sistemas Computacionales**

**Departamento de Arquitectura y Redes de Computadoras**

**Licenciatura en Ingeniería en Sistemas y Computación**

</div>

---

# Proyecto: Sistema Financiero

Aplicación web financiera desarrollada como proyecto del examen semestral de **Herramientas de Programación Aplicadas III**.

El sistema permite administrar usuarios y permisos, mantener el catálogo de cuentas contables, registrar transacciones en el Diario General y generar informes financieros con trazabilidad y autorización mediante firma digital.

**Integrantes**

- Kankibe González - 10-716-96
- Leonel Mendoza - 8-1027-139
- Luiscarlos Jiménez - 8-959-1089
- Alejandro González - 6-726-1036

**Grupo:** 1IL133

**Profesora:** Irina Fong

**Año:** 2026

**Segundo semestre**

---

## Descripción del proyecto

El Sistema Financiero registra operaciones comerciales en partida doble y controla el acceso según usuarios, roles y permisos.

Sus funciones principales son:

- Administrar usuarios, roles y módulos.
- Registrar, consultar, activar y desactivar cuentas contables.
- Registrar transacciones en el Diario General.
- Validar que los totales del Debe y el Haber sean iguales.
- Anular transacciones sin eliminarlas físicamente.
- Consultar la bitácora independiente de auditoría.
- Generar el Estado de Resultados y el Balance General.
- Autorizar informes mediante una firma digital RSA-SHA256.
- Verificar el contenido de los informes contra su hash almacenado.

---

## Alcance del sistema

### Incluye

- Autenticación de usuarios.
- Gestión de usuarios y roles.
- Permisos por módulos.
- Catálogo de cuentas contables.
- Registro y consulta de transacciones.
- Anulación de transacciones.
- Bitácora de auditoría.
- Generación de informes financieros.
- Autorización de informes con certificado digital.
- Verificación de integridad de los informes.

### No incluye

- Cuentas por pagar y cobrar.
- Nómina.
- Tesorería.
- Conciliación bancaria automática.
- Cierre independiente de períodos contables.

---

## Tecnologías utilizadas

- **Lenguaje:** C#
- **Tecnología web:** ASP.NET Web Forms
- **Framework:** .NET Framework 4.7.2
- **Interfaz:** Web Forms y controles visuales
- **Base de datos:** MySQL 8 o compatible
- **Servidor web:** IIS Express o IIS
- **IDE:** Visual Studio 2022 o superior
- **Conector de datos:** `MySqlConnection`
- **Criptografía:** SHA-512 y RSA-SHA256
- **Control de versiones:** Git y GitHub

---

## Arquitectura del sistema

El proyecto está organizado mediante arquitectura por capas:

```text
Presentación
    ASP.NET Web Forms y formularios

Entidades
    E_Usuario
    E_Rol
    E_Cuenta
    E_Transaccion
    E_DetalleTransaccion
    E_Informe
    E_Auditoria

Negocio
    Clases N_*
    Validador
    Sesion
    ManejadorErrores
    IServicioCriptografico
    ServicioHash
    ServicioFirmaDigital

Datos
    Conexion
    Clases D_*

Configuración
    Web.config
    ConnectionStrings.config
    App_Data/Certificates/
```

---

## Requisitos

### Requisitos de hardware

| Componente | Mínimo | Recomendado |
|---|---:|---:|
| Procesador | 2 núcleos | 4 núcleos |
| Memoria RAM | 2 GB | 4 GB |
| Almacenamiento | 5 GB libres | 20 GB SSD |
| Red | Conexión local o LAN | 100 Mbps |

### Requisitos de software

| Software | Versión |
|---|---|
| Sistema operativo | Windows 10 u 11 |
| Entorno de desarrollo | Visual Studio 2022 o superior |
| Framework | .NET Framework 4.7.2 |
| Tipo de aplicación | ASP.NET Web Forms y Windows Forms |
| Servidor web | IIS Express o IIS |
| Base de datos | MySQL 8 o compatible |

---

## Instalación y ejecución

### 1. Clonar el repositorio

```bash
git clone https://github.com/LeonelMendoza2309/Examen-Semestral-Sistema-Financiero-Transacciones-y-Diario-General-.git
cd Examen-Semestral-Sistema-Financiero-Transacciones-y-Diario-General-
```

### 2. Preparar Visual Studio

1. Abrir `SistemaFinanciero.slnx` con Visual Studio.
2. Instalar o verificar MySQL Server.
3. Compilar la solución.
4. Ejecutar el proyecto web mediante IIS Express.

### 3. Crear la base de datos

Crear la base de datos `sistema_financiero` y ejecutar el script:

```text
BaseDeDatos/script_sistema_financiero.sql
```

El script crea las tablas, las relaciones, los procedimientos almacenados, los datos iniciales y los registros de prueba.

### 4. Configurar la conexión

Modificar `PresentacionWeb/ConnectionStrings.config` con los datos locales de MySQL:

```xml
<connectionStrings>
  <add name="SistemaFinanciero"
       connectionString="server=localhost;database=sistema_financiero;user id=USUARIO;password=CONTRASEÑA;"
       providerName="MySql.Data.MySqlClient" />
</connectionStrings>
```

> No se deben publicar contraseñas reales ni archivos de certificados privados en el repositorio.

### 5. Configurar el certificado digital

1. Colocar el certificado `.pfx` en `PresentacionWeb/App_Data/Certificates/`.
2. Registrar la ruta y la contraseña del certificado en `PresentacionWeb/Web.config`.
3. Utilizar únicamente certificados autorizados para el entorno.

---

## Configuración de la base de datos

La base de datos utiliza tablas InnoDB, claves primarias, claves foráneas y codificación `utf8mb4`.

Las principales tablas son:

| Tabla | Función |
|---|---|
| `usuarios` | Cuentas de acceso |
| `roles` | Roles del sistema |
| `modulos` | Módulos disponibles |
| `usuario_rol` | Relación entre usuarios y roles |
| `rol_modulo` | Permisos asignados a los roles |
| `cuentas` | Catálogo de cuentas contables |
| `transacciones` | Cabeceras del Diario General |
| `detalle_transaccion` | Líneas contables en Debe y Haber |
| `informes` | Informes, hash y firma digital |
| `audit_logs` | Trazabilidad de las operaciones |

Las contraseñas iniciales de los usuarios de prueba son `123456`.

| Usuario | Rol |
|---|---|
| `admin@sistemafinanciero.com` | Administrador |
| `contador@sistemafinanciero.com` | Contador |
| `gerente@sistemafinanciero.com` | Gerente Financiero |

---

## Funcionalidades

### Usuarios y acceso

- Inicio de sesión con usuario o correo electrónico.
- Contraseñas procesadas mediante SHA-512.
- Sesiones con los roles y módulos permitidos.
- Registro, consulta, actualización, activación y desactivación de usuarios.
- Gestión de roles, permisos y control total.

### Catálogo de cuentas

- Registro de código, nombre, clase y naturaleza.
- Validación de códigos duplicados.
- Consulta y actualización de cuentas.
- Activación y desactivación en lugar de eliminación cuando existan movimientos.

### Diario General

- Registro de la fecha, descripción y detalles del asiento.
- Validación de cuentas activas.
- Exigencia de al menos dos detalles.
- Prohibición de registrar simultáneamente Debe y Haber en una línea.
- Validación de importes no negativos.
- Comprobación de que el total Debe sea igual al total Haber.
- Anulación con motivo, usuario responsable y fecha.
- Conservación histórica de las transacciones anuladas.

### Informes financieros

- Generación del Estado de Resultados.
- Generación del Balance General.
- Consulta del Diario General.
- Cálculo de hash SHA-512.
- Estado inicial `Pendiente`.
- Firma digital mediante certificado `.pfx`, RSA y SHA-256.
- Estado `Autorizado` después de la firma.
- Verificación de integridad antes y después de la autorización.

### Auditoría

- Registro independiente de operaciones.
- Consulta por tabla, acción y fechas.
- Conservación de usuario, fecha, IP y datos anteriores y nuevos en JSON.
- Protección de los registros de auditoría contra actualización y eliminación.

---

## Requisitos funcionales principales

| ID | Requisito |
|---|---|
| RF-01 | Autenticar usuarios mediante usuario y contraseña |
| RF-02 | Administrar usuarios |
| RF-03 | Registrar y consultar transacciones |
| RF-04 | Anular transacciones |
| RF-05 | Administrar el catálogo de cuentas |
| RF-06 | Administrar roles y permisos |
| RF-07 | Generar y autorizar informes |
| RF-08 | Verificar la integridad de los informes |
| RF-09 | Generar el Estado de Resultados |
| RF-10 | Generar el Balance General |
| RF-11 | Generar informes JSON firmados |
| RF-12 | Registrar operaciones en auditoría |
| RF-13 | Validar los detalles y totales de los asientos |

---

## Seguridad

- Contraseñas protegidas mediante SHA-512.
- Consultas parametrizadas para reducir riesgos de inyección SQL.
- Salida codificada para reducir riesgos de XSS.
- Control de acceso por usuario, rol y módulo.
- Validación centralizada de entradas.
- Registro controlado de excepciones.
- Firma criptográfica RSA-SHA256 de los informes.
- Protección de registros históricos y de auditoría.

---

## Rendimiento

- Las consultas deben responder en menos de 3 segundos con hasta 10 000 transacciones.
- La generación de un informe firmado debe tardar menos de 10 segundos.
- El sistema está diseñado para 20 usuarios concurrentes.
- Se utilizan índices en fecha, cuenta y estado.

---

## Uso del sistema

1. Iniciar sesión con un usuario registrado.
2. Utilizar únicamente los módulos asignados al rol.
3. Mantener el catálogo de cuentas actualizado.
4. Registrar los asientos con el Debe y el Haber equilibrados.
5. Consultar o anular transacciones cuando sea necesario.
6. Generar el Estado de Resultados o el Balance General para un período válido.
7. Permitir que el Gerente Financiero revise y firme el informe.
8. Verificar el informe antes de utilizarlo.

---

## Problemas y soluciones

| Problema | Solución |
|---|---|
| No se puede conectar a MySQL | Verificar el servidor, la base de datos y las credenciales |
| Usuario o contraseña incorrectos | Confirmar que el usuario existe y está activo |
| El asiento no cuadra | Igualar la suma del Debe con la suma del Haber |
| Cuenta duplicada | Cambiar el código o consultar la cuenta existente |
| La transacción ya está anulada | Verificar su estado antes de realizar otra anulación |
| El certificado no carga | Confirmar la ruta, la contraseña y la validez del archivo `.pfx` |
| El informe muestra `MODIFICADO` | Reemplazarlo por una versión íntegra y volver a verificar |

---

## Estructura UML

La documentación incluye los siguientes modelos:

- Diagrama de casos de uso.
- Diagrama de clases por capas.
- Diagrama de actividades.
- Diagramas de estado.
- Diagramas de secuencia.
- Modelo entidad-relación.
- Diccionario de datos.
- Contratos criptográficos.
- Trazabilidad y no repudio.

---

## Resultados

- Aplicación organizada con una arquitectura por capas.
- Gestión de usuarios, roles y permisos.
- Diario General basado en partida doble.
- Integridad y trazabilidad de las operaciones contables.
- Auditoría independiente e inmutable.
- Informes financieros generados con hash y firma digital.
- Base de datos preparada para datos de prueba y recuperación controlada.

---

## Enlaces

- [Repositorio en GitHub](https://github.com/LeonelMendoza2309/Examen-Semestral-Sistema-Financiero-Transacciones-y-Diario-General-)
- [Video explicativo](https://utpac-my.sharepoint.com/my?id=%2Fpersonal%2Cleonel%5Fmendoza%5Futp%5Fac%5Fpa%2FDocuments%2FGRABACION&viewid=ecff2e0c%2Dc128%2D400c%2D8f26%2De2a0ab322dec)

---

## Conclusiones

El proyecto permitió aplicar los conceptos principales del semestre en un sistema funcional: validaciones, arquitectura por capas, acceso parametrizado a bases de datos, control de sesiones, permisos por módulos, auditoría y criptografía.

Como mejoras futuras se consideran el control independiente de períodos contables, estados específicos para informes alterados, una validación más estricta del rol autorizador y la desactivación explícita de cuentas contables cuando no tengan movimientos.
