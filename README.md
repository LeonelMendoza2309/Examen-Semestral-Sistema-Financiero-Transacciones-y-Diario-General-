<div align="center">

# Sistema Financiero

### Transacciones y Diario General

**Examen Semestral · Herramientas de Programación Aplicadas III**

[![C#](https://img.shields.io/badge/C%23-512BD4?style=for-the-badge&logo=csharp&logoColor=white)](https://learn.microsoft.com/dotnet/csharp/)
[![ASP.NET](https://img.shields.io/badge/ASP.NET_WebForms-512BD4?style=for-the-badge&logo=dotnet&logoColor=white)](https://dotnet.microsoft.com/apps/aspnet)
[![.NET Framework](https://img.shields.io/badge/.NET_Framework-4.7.2-512BD4?style=for-the-badge&logo=dotnet&logoColor=white)](https://dotnet.microsoft.com/download/dotnet-framework/net472)
[![MySQL](https://img.shields.io/badge/MySQL-4479A1?style=for-the-badge&logo=mysql&logoColor=white)](https://www.mysql.com/)

**Universidad Tecnológica de Panamá**  
Facultad de Ingeniería de Sistemas Computacionales  
Licenciatura en Ingeniería en Sistemas y Computación

</div>

---
# Enlace Al video (En caso de falla dentro del documento) 

- [Video explicativo](https://utpac-my.sharepoint.com/:f:/r/personal/leonel_mendoza_utp_ac_pa/_layouts/15/onedrive.aspx?id=%2Fpersonal%2Fleonel%5Fmendoza%5Futp%5Fac%5Fpa%2FDocuments%2FGRABACION&share=cgo9Ujq1WYVnR6KJGfcROKsdEgUDUSp8tqBIXNwp6J6HlhbkIg)

---

## Índice

- [Enlaces](#enlaces)
- [Descripción](#descripción)
- [Arquitectura](#arquitectura)
- [Tecnologías](#tecnologías) 
- [Instalación](#instalación-y-ejecución)
- [Base de datos](#base-de-datos)
- [Seguridad](#seguridad)
- [Equipo](#equipo)


---

## Descripción

Aplicación web financiera desarrollada como proyecto del examen semestral de **Herramientas de Programación Aplicadas III**.

El sistema permite administrar usuarios y permisos, mantener el catálogo de cuentas contables, registrar transacciones en el **Diario General** y generar informes financieros con trazabilidad y autorización mediante firma digital.

> El enfoque principal es aplicar la partida doble, la arquitectura por capas, el control de acceso, la auditoría y la integridad criptográfica en una solución integrada.

---

## Alcance

<details>
<summary><strong>Incluye</strong></summary>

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

</details>

<details>
<summary><strong>No incluye</strong></summary>

- Cuentas por pagar y cobrar.
- Nómina.
- Tesorería.
- Conciliación bancaria automática.
- Cierre independiente de períodos contables.

</details>

---

## Arquitectura

El proyecto utiliza una arquitectura por capas separadas por responsabilidades.

```mermaid
flowchart TD
    U[Usuario] --> P[Presentación ASP.NET Web Forms]
    P --> N[Negocio]
    N --> D[Datos]
    D --> DB[(MySQL)]

    N --> E[Entidades]
    N --> C[Servicios criptográficos]
    C --> H[SHA-512]
    C --> R[RSA-SHA256]
```

### Organización lógica

```text
Presentación
  ├── ASP.NET Web Forms
  └── Controles visuales

Entidades
  ├── E_Usuario / E_Rol
  ├── E_Cuenta
  ├── E_Transaccion / E_DetalleTransaccion
  ├── E_Informe
  └── E_Auditoria

Negocio
  ├── Clases N_* y validadores
  ├── Sesion y ManejadorErrores
  ├── ServicioHash
  └── ServicioFirmaDigital

Datos
  ├── Conexion
  └── Clases D_* 

Configuración
  ├── Web.config
  ├── ConnectionStrings.config
  └── App_Data/Certificates/
```

---

## Tecnologías

| Componente | Tecnología |
|---|---|
| Lenguaje | C# |
| Plataforma web | ASP.NET Web Forms |
| Framework | .NET Framework 4.7.2 |
| Interfaz | Web Forms y controles visuales |
| Base de datos | MySQL 8 o compatible |
| Conectividad | `MySqlConnection` |
| Servidor | IIS Express o IIS |
| IDE | Visual Studio 2022 o superior |
| Criptografía | SHA-512 y RSA-SHA256 |
| Control de versiones | Git y GitHub |

---

## Requisitos

### Hardware

| Componente | Mínimo | Recomendado |
|---|---:|---:|
| Procesador | 2 núcleos | 4 núcleos |
| Memoria RAM | 2 GB | 4 GB |
| Almacenamiento | 5 GB libres | 20 GB SSD |
| Red | Conexión local o LAN | 100 Mbps |

### Software

| Software | Versión |
|---|---|
| Sistema operativo | Windows 10 u 11 |
| Entorno de desarrollo | Visual Studio 2022 o superior |
| Framework | .NET Framework 4.7.2 |
| Tipo de aplicación | ASP.NET Web Forms |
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

1. Instalar MySQL Server o usar una instancia compatible.
2. Abrir `SistemaFinanciero.slnx` con Visual Studio 2022.
3. Restaurar o verificar las dependencias de la solución.
4. Compilar el proyecto.
5. Ejecutar mediante IIS Express.

### 3. Crear la base de datos

Crear la base de datos `sistema_financiero` y ejecutar:

```text
BaseDeDatos/script_sistema_financiero.sql
```

El script crea las tablas, relaciones, procedimientos almacenados, datos iniciales y registros de prueba.

### 4. Configurar la conexión

Modificar `PresentacionWeb/ConnectionStrings.config`:

```xml
<connectionStrings>
  <add name="SistemaFinanciero"
       connectionString="server=localhost;database=sistema_financiero;user id=USUARIO;password=CONTRASEÑA;"
       providerName="MySql.Data.MySqlClient" />
</connectionStrings>
```

> **Importante:** no publicar contraseñas reales ni certificados privados en el repositorio.

### 5. Configurar el certificado digital

1. Colocar el certificado `.pfx` en `PresentacionWeb/App_Data/Certificates/`.
2. Registrar la ruta y contraseña del certificado en `PresentacionWeb/Web.config`.
3. Utilizar únicamente certificados autorizados para el entorno.

---

## Base de datos

La base de datos utiliza tablas InnoDB, claves primarias y foráneas, y codificación `utf8mb4`.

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

### Usuarios de prueba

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
- Gestión de roles, permisos y control de acceso.

### Catálogo de cuentas

- Registro de código, nombre, clase y naturaleza.
- Validación de códigos duplicados.
- Consulta y actualización de cuentas.
- Activación y desactivación en lugar de eliminación cuando existen movimientos.

### Diario General

- Registro de fecha, descripción y detalles del asiento.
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
- Protección de los registros contra actualización y eliminación.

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

## Rendimiento

- Consultas menores a 3 segundos con hasta 10 000 transacciones.
- Generación de un informe firmado en menos de 10 segundos.
- Diseño previsto para 20 usuarios concurrentes.
- Índices en fecha, cuenta y estado.

---

## Uso del sistema

1. Iniciar sesión con un usuario registrado.
2. Utilizar únicamente los módulos asignados al rol.
3. Mantener actualizado el catálogo de cuentas.
4. Registrar asientos con el Debe y el Haber equilibrados.
5. Consultar o anular transacciones cuando sea necesario.
6. Generar el Estado de Resultados o el Balance General para un período válido.
7. Permitir que el Gerente Financiero revise y firme el informe.
8. Verificar el informe antes de utilizarlo.

### Problemas frecuentes

| Problema | Solución |
|---|---|
| No se puede conectar a MySQL | Verificar el servidor, la base de datos y las credenciales |
| Usuario o contraseña incorrectos | Confirmar que el usuario existe y está activo |
| El asiento no cuadra | Igualar la suma del Debe con la suma del Haber |
| Cuenta duplicada | Cambiar el código o consultar la cuenta existente |
| La transacción ya está anulada | Verificar su estado antes de realizar otra anulación |
| El certificado no carga | Confirmar la ruta, contraseña y validez del archivo `.pfx` |
| El informe muestra `MODIFICADO` | Reemplazarlo por una versión íntegra y volver a verificar |

---

## Documentación UML

La documentación incluye:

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

## Imagenes

loguin
<img width="1867" height="829" alt="image" src="https://github.com/user-attachments/assets/63607441-d5e7-4a20-a10b-3d79fce23597" />

Menu principal
<img width="1897" height="829" alt="image" src="https://github.com/user-attachments/assets/6039c674-c605-4fd1-a271-4f513431d2be" />

Usuarios
<img width="1854" height="801" alt="image" src="https://github.com/user-attachments/assets/a1c9eaac-6166-4e8b-8f44-15af4a3ed1c8" />

Roles
<img width="1861" height="695" alt="image" src="https://github.com/user-attachments/assets/3c8e53df-e5b1-4b7f-a168-b7db75a7fa67" />

catalogo de cuentas
<img width="1887" height="488" alt="image" src="https://github.com/user-attachments/assets/056df87e-364b-4698-a72f-99b6bc365e9f" />
<img width="1840" height="784" alt="image" src="https://github.com/user-attachments/assets/dafe417c-ecf8-41c4-9b4d-3f7023389294" />

Diario
<img width="1871" height="776" alt="image" src="https://github.com/user-attachments/assets/cac90d35-d34a-4420-bc8b-83471c59d5f1" />
<img width="1871" height="762" alt="image" src="https://github.com/user-attachments/assets/08834699-a3f1-47d1-861a-ba3d8fb59c3a" />

Informe
<img width="1870" height="712" alt="image" src="https://github.com/user-attachments/assets/292b72e4-549f-4352-85d6-e19d3744f442" />

autorizacion
<img width="1884" height="630" alt="image" src="https://github.com/user-attachments/assets/b40bdb58-713a-460b-b380-97782114d589" />

auditoria
<img width="1875" height="745" alt="image" src="https://github.com/user-attachments/assets/a7e024b7-a8ae-4c3c-9105-2b7cce51ea1c" />


## Conclusiones

El proyecto permitió aplicar los conceptos principales del semestre en un sistema funcional: validaciones, arquitectura por capas, acceso parametrizado a bases de datos, control de sesiones, permisos por módulos, auditoría y criptografía.

Como mejoras futuras se consideran el control independiente de períodos contables, estados específicos para informes alterados, una validación más estricta del rol autorizador y la desactivación explícita de cuentas contables cuando no tengan movimientos.

---

## Equipo

| Integrante | Cédula |
|---|---|
| Kankibe González | 10-716-96 |
| Leonel Mendoza | 8-1027-139 |
| Luiscarlos Jiménez | 8-959-1089 |
| Alejandro González | 6-726-1036 |

**Grupo:** `1IL133`  
**Profesora:** Irina Fong  
**Año:** 2026  
**Semestre:** Segundo semestre

---


