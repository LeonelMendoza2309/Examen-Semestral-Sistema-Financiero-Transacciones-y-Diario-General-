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

- [Descripción](#descripción)
- [Alcance](#alcance)
- [Arquitectura](#arquitectura)
- [Tecnologías](#tecnologías)
- [Requisitos](#requisitos)
- [Instalación y ejecución](#instalación-y-ejecución)
- [Base de datos](#base-de-datos)
- [Certificado digital (.pfx)](#certificado-digital-pfx)
- [Informes, firma y PDF](#informes-firma-y-pdf)
- [Funcionalidades](#funcionalidades)
- [Seguridad](#seguridad)
- [Uso del sistema](#uso-del-sistema)
- [Pruebas realizadas](#pruebas-realizadas)
- [Documentación UML](#documentación-uml)
- [Imágenes](#imagenes)
- [Conclusiones](#conclusiones)
- [Equipo](#equipo)

---

## Descripción

Aplicación web financiera desarrollada como proyecto del examen semestral de **Herramientas de Programación Aplicadas III**.

El sistema permite administrar usuarios y permisos, mantener el catálogo de cuentas contables, registrar transacciones en el **Diario General** y generar informes financieros con trazabilidad. Los informes los autoriza y firma digitalmente el Gerente Financiero, y se pueden descargar en **PDF firmado** y verificar después.

> El enfoque principal es aplicar la partida doble, la arquitectura por capas, el control de acceso, la auditoría y la integridad criptográfica en una solución integrada.

**Tipo de arquitectura:** aplicación web cliente-servidor con arquitectura en capas (Presentación, Negocio y Datos), una capa transversal de Entidades y una base de datos MySQL.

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
- Descarga del informe en PDF con firma digital incorporada.
- Verificación de un PDF para comprobar que no fue modificado.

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

El proyecto utiliza una arquitectura por capas separadas por responsabilidades. La capa de Presentación **nunca** accede directamente a la base de datos: todo pasa por Negocio.

```mermaid
flowchart TD
    U[Usuario] --> P[Presentación ASP.NET Web Forms]
    P --> N[Negocio]
    N --> D[Datos]
    D --> DB[(MySQL)]

    N --> E[Entidades]
    N --> C[Servicios criptográficos]
    C --> H[SHA-512 del informe]
    C --> R[Firma RSA con el .pfx]
    C --> PDF[PDF firmado con iTextSharp]
```

### Organización lógica

```text
PresentacionWeb
  ├── Pages/ (Login, Inicio, Usuarios, Roles, CatalogoCuentas,
  │           DiarioGeneral, Informes, Autorizacion, Auditoria)
  ├── PaginaBase.cs (revisa sesión y permiso de cada página)
  └── Web.config / ConnectionStrings.config / Secretos.config

Entidades
  ├── E_Usuario / E_Rol
  ├── E_Cuenta
  ├── E_Transaccion / E_DetalleTransaccion
  ├── E_Informe
  └── E_Auditoria

Negocio
  ├── Clases N_* (reglas y validaciones de cada módulo)
  ├── N_Informe (generar, autorizar, verificar, descargar PDF)
  ├── N_FirmaInformeHelper (abre el .pfx, firma y comprueba)
  ├── N_PdfInformeHelper (crea, firma y verifica el PDF)
  ├── Servicios/ServicioHash + Contratos/IServicioCriptografico
  └── Utilidades/ (Seguridad, Sesion, Validador, ManejadorErrores, CatalogoModulos)

Datos
  ├── Conexion
  └── Clases D_*

BaseDeDatos
  ├── script_sistema_financiero.sql
  └── actualizar_permisos.sql
```

---

## Tecnologías

| Componente | Tecnología |
|---|---|
| Lenguaje | C# |
| Plataforma web | ASP.NET Web Forms |
| Framework | .NET Framework 4.7.2 |
| Interfaz | Web Forms, Bootstrap |
| Base de datos | MySQL 8 o compatible |
| Conectividad | `MySql.Data` 8.0.33 (`MySqlConnection`) |
| PDF y firma de PDF | `iTextSharp` 5.5.13.3 |
| Servidor | IIS Express o IIS |
| IDE | Visual Studio 2022 o superior |
| Criptografía | PBKDF2-SHA256, SHA-512, RSA-SHA256 y RSA-SHA512 (firma del PDF) |
| Control de versiones | Git y GitHub |

> **Licencia de iTextSharp:** se distribuye bajo AGPL o licencia comercial. Se usa aquí con fines académicos; si el sistema se publica o distribuye hay que respetar esas condiciones.

> **Versiones de los paquetes:** el proyecto se probó con `MySql.Data` 8.0.33 e `iTextSharp` 5.5.13.3. No los actualices desde NuGet: versiones más nuevas pueden dejar de funcionar.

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
| Entorno de desarrollo | Visual Studio 2022 o superior con la carga de trabajo **Desarrollo de ASP.NET y web** |
| Framework | .NET Framework 4.7.2 |
| Tipo de aplicación | ASP.NET Web Forms |
| Servidor web | IIS Express o IIS |
| Base de datos | MySQL 8 o compatible |
| Internet | Necesario la primera vez, para restaurar los paquetes NuGet |

---

## Instalación y ejecución

### 1. Clonar el repositorio

```bash
git clone https://github.com/LeonelMendoza2309/Examen-Semestral-Sistema-Financiero-Transacciones-y-Diario-General-.git
cd Examen-Semestral-Sistema-Financiero-Transacciones-y-Diario-General-
```

### 2. Crear la base de datos

Crear la base de datos `sistema_financiero` y ejecutar:

```text
BaseDeDatos/script_sistema_financiero.sql
```

Si se entrega también un respaldo con datos (`respaldo_con_datos.sql`), se ejecuta **solo uno de los dos**, nunca ambos.

El script crea las tablas, relaciones, procedimientos almacenados, triggers, datos iniciales y registros de prueba.

### 3. Configurar la conexión

Copiar `PresentacionWeb/ConnectionStrings.example.config` como `PresentacionWeb/ConnectionStrings.config` y editarlo:

```xml
<connectionStrings>
  <add name="SistemaFinanciero"
       connectionString="server=localhost;database=sistema_financiero;user id=USUARIO;password=CONTRASEÑA;SslMode=Disabled;"
       providerName="MySql.Data.MySqlClient" />
</connectionStrings>
```

### 4. Crear y configurar el certificado digital

Sigue la sección [Certificado digital (.pfx)](#certificado-digital-pfx). En resumen:

1. Crear el `.pfx` en `C:\Seguridad\firma_financiera.pfx`.
2. Copiar `PresentacionWeb/Secretos.example.config` como `PresentacionWeb/Secretos.config` y escribir ahí la contraseña del certificado.

### 5. Abrir y ejecutar

1. Abrir `SistemaFinanciero.slnx` con Visual Studio.
2. Clic derecho en la solución, **Restaurar paquetes NuGet**.
3. Dejar `PresentacionWeb` como proyecto de inicio.
4. **Recompilar solución** y ejecutar con IIS Express.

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
| `informes` | Informes, hash, firma digital y huella del certificado |
| `audit_logs` | Trazabilidad de las operaciones |

### Usuarios de prueba

Las contraseñas iniciales de los usuarios de prueba son `123456`. Las contraseñas nuevas deben tener **mínimo 8 caracteres**.

| Usuario (correo) | Rol |
|---|---|
| `admin@sistemafinanciero.com` | Administrador |
| `contador@sistemafinanciero.com` | Contador |
| `gerente@sistemafinanciero.com` | Gerente Financiero |

---

## Certificado digital (.pfx)

### ¿Qué es y para qué sirve?

El archivo **`.pfx`** es un certificado digital. Guarda un par de claves **RSA** relacionadas matemáticamente, protegido con una contraseña:

| Clave | Característica | Uso |
|---|---|---|
| **Privada** | Secreta, nunca se comparte | **Firmar** el informe |
| **Pública** | Se puede compartir | **Comprobar** que la firma es auténtica |

Una firma digital permite demostrar dos cosas: que el contenido **no cambió** (integridad) y que lo firmó **quien tiene la clave privada** (autenticidad).

> Firmar **no es cifrar**. El contenido del informe se puede leer; la firma solo permite detectar si fue alterado.

```mermaid
flowchart LR
    subgraph Firmar
      A[Informe] --> B[Hash SHA-512]
      B --> C[Clave PRIVADA]
      C --> D[Firma]
    end
    subgraph Comprobar
      E[Informe guardado] --> F[Hash SHA-512 nuevo]
      D --> G[Clave PÚBLICA]
      F --> H{¿Coinciden?}
      G --> H
      H -->|Sí| I[ÍNTEGRO]
      H -->|No| J[ALTERADO]
    end
```

### Cómo crear el certificado

Abrir **PowerShell** y ejecutar:

```powershell
New-Item -ItemType Directory -Force C:\Seguridad

$clave = Read-Host "Contraseña del certificado" -AsSecureString
$cert = New-SelfSignedCertificate -Subject "CN=Gerente Financiero" `
        -CertStoreLocation Cert:\CurrentUser\My `
        -KeyAlgorithm RSA -KeyLength 2048 `
        -KeyExportPolicy Exportable -NotAfter (Get-Date).AddYears(2)
Export-PfxCertificate -Cert $cert -FilePath C:\Seguridad\firma_financiera.pfx -Password $clave
```

Esto genera un certificado **autofirmado** de 2 años en `C:\Seguridad\firma_financiera.pfx`.

### Cómo se configura en el sistema

| Dato | Dónde va | ¿Se sube a GitHub? |
|---|---|---|
| Ruta del `.pfx` | `PresentacionWeb/Web.config` (`CertificadoFirmaRuta`) | Sí, no es secreta |
| Contraseña del `.pfx` | `PresentacionWeb/Secretos.config` (`CertificadoFirmaClave`) | **No** |
| El archivo `.pfx` | `C:\Seguridad\` (fuera del proyecto) | **No** |

`Secretos.config` se crea a partir de `Secretos.example.config`:

```xml
<appSettings>
  <add key="CertificadoFirmaClave" value="LA_CONTRASEÑA_DE_TU_PFX"/>
</appSettings>
```

### Dónde se usa en el código

| Paso | Archivo | Método |
|---|---|---|
| Abrir el `.pfx` | `Negocio/N_FirmaInformeHelper.cs` | `ObtenerCertificado()` |
| Firmar el hash del informe | `Negocio/N_FirmaInformeHelper.cs` | `FirmarHashHex()` |
| Comprobar la firma | `Negocio/N_FirmaInformeHelper.cs` | `VerificarFirma()` |
| Firmar el PDF | `Negocio/N_PdfInformeHelper.cs` | `GenerarFirmado()` |
| Verificar un PDF | `Negocio/N_PdfInformeHelper.cs` | `Verificar()` |

### Problemas con el certificado

| Problema | Causa probable |
|---|---|
| "No se pudo firmar el informe" | Falta `Secretos.config` o la contraseña no es la del `.pfx` |
| Los informes salen `ALTERADO` | Se cambió el `.pfx`: los informes firmados con el anterior ya no se pueden comprobar |
| Adobe dice que la identidad del firmante es desconocida | Es normal: el certificado es autofirmado y Adobe no conoce a quien lo emitió |
| Se perdió el `.pfx` | No se pueden comprobar los informes firmados con él. Guardar una copia segura |

> El `.pfx` contiene la **clave privada**. Quien lo tenga junto con su contraseña puede firmar como el sistema.

---

## Informes, firma y PDF

```mermaid
flowchart LR
    A[Contador genera el informe] --> B[JSON + SHA-512 · Pendiente]
    B --> C[Gerente autoriza]
    C --> D[Se firma el hash con el .pfx · Autorizado]
    D --> E[Descargar PDF firmado]
    E --> F[Verificar PDF]
```

1. **Generar:** el Contador elige el tipo (Diario General, Estado de Resultados o Balance General) y el período. El resultado se guarda como JSON con su **SHA-512** y estado `Pendiente`.
2. **Autorizar:** solo el Gerente Financiero puede autorizar, y **no** un informe que él mismo generó. Se recalcula el hash, se firma con la clave privada y el informe pasa a `Autorizado`.
3. **Descargar PDF firmado:** solo para informes autorizados que pasan la verificación. El PDF lleva la firma digital incorporada (iTextSharp) y queda marcado como "no se permiten cambios".
4. **Verificar PDF:** se sube un PDF y el sistema revisa tres cosas.

| Comprobación del PDF | Qué detecta |
|---|---|
| La firma cubre todo el documento | Contenido agregado después de firmar |
| La firma coincide con el contenido | Bytes modificados o archivo dañado |
| El certificado es el del sistema | Un PDF cambiado y firmado de nuevo con otro certificado |

### Algoritmos usados

| Algoritmo | Dónde | Para qué |
|---|---|---|
| SHA-512 | Contenido JSON del informe | Detectar cambios |
| RSA con SHA-256 | Firma del hash del informe | Autenticidad |
| SHA-256 | Huella del certificado | Saber con cuál certificado se firmó |
| RSA con SHA-512 | Firma dentro del PDF | Detectar cambios en el archivo |
| PBKDF2 con SHA-256 | Contraseñas | Almacenarlas sin guardar el texto |

---

## Funcionalidades

### Usuarios y acceso

- Inicio de sesión con el **correo electrónico**.
- El correo es obligatorio y debe terminar en `@sistemafinanciero.com`.
- Contraseñas procesadas con **PBKDF2-SHA256**, sal aleatoria de 16 bytes y 200 000 repeticiones.
- Las contraseñas nuevas requieren mínimo 8 caracteres.
- Bloqueo del correo por 5 minutos tras 5 intentos fallidos.
- Sesiones con los roles y módulos permitidos.
- Registro, consulta, actualización, activación y desactivación de usuarios.
- Gestión de roles, permisos y control de acceso.

### Catálogo de cuentas

- Registro de código, nombre, clase y naturaleza.
- Validación de códigos duplicados.
- Consulta y actualización de cuentas.
- Se muestra el nombre de quien registró cada cuenta.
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

- Generación del Estado de Resultados, el Balance General y el Diario General.
- Cálculo de hash SHA-512.
- Estado inicial `Pendiente`.
- Firma digital mediante certificado `.pfx`, RSA y SHA-256.
- Estado `Autorizado` después de la firma.
- Verificación de integridad antes y después de la autorización.
- Si la firma no se puede comprobar, el informe **no** se marca como íntegro.
- Descarga del informe en PDF firmado y verificación de PDF.

### Auditoría

- Registro independiente de operaciones.
- Consulta por tabla, acción y fechas.
- Conservación de usuario, fecha, IP y datos anteriores y nuevos en JSON.
- Protección de los registros contra actualización y eliminación.

---

## Seguridad

- Contraseñas con PBKDF2-SHA256, sal y repeticiones. Los usuarios de prueba traen SHA-512 simple y se convierten en su primer inicio de sesión.
- Mensaje de error igual si el correo no existe o la clave es incorrecta.
- Consultas parametrizadas y procedimientos almacenados para reducir riesgos de inyección SQL.
- Salida codificada para reducir riesgos de XSS.
- Control de acceso por usuario, rol y módulo, revisado en la capa de Negocio.
- Separación de funciones: quien genera un informe no lo autoriza.
- Cookies HttpOnly y SameSite, ViewState cifrado y ligado a la sesión, páginas internas sin caché, `X-Frame-Options: DENY`.
- Validación centralizada de entradas.
- Registro controlado de excepciones, sin mostrar detalles internos al usuario.
- Firma RSA de los informes y firma incorporada en el PDF.
- Protección de registros históricos y de auditoría mediante triggers.
- Secretos fuera del repositorio (`Secretos.config`, `ConnectionStrings.config` y `.pfx` en el `.gitignore`).

### Limitaciones conocidas

- Se firma con **un solo certificado del sistema**, no con uno personal de cada gerente.
- El certificado es autofirmado, no emitido por una entidad certificadora.
- Un informe `Pendiente` solo está protegido por el hash; la firma llega al autorizar.
- La firma cubre el contenido del informe, no los datos de quién y cuándo lo autorizó.
- Para publicar el sistema: usar HTTPS, poner `debug="false"` en `Web.config` y conectarse con un usuario de MySQL con pocos privilegios.

## Rendimiento (objetivos de diseño)

- Consultas menores a 3 segundos con hasta 10 000 transacciones.
- Generación de un informe firmado en menos de 10 segundos.
- Diseño previsto para 20 usuarios concurrentes.
- Índices en fecha, cuenta y estado.

---

## Uso del sistema

1. Iniciar sesión con el correo de un usuario registrado.
2. Utilizar únicamente los módulos asignados al rol.
3. Mantener actualizado el catálogo de cuentas.
4. Registrar asientos con el Debe y el Haber equilibrados.
5. Consultar o anular transacciones cuando sea necesario.
6. Generar el Estado de Resultados o el Balance General para un período válido.
7. Permitir que el Gerente Financiero revise, autorice y firme el informe.
8. Descargar el **PDF firmado** desde Informes.
9. Verificar el informe o el PDF antes de utilizarlo.

### Problemas frecuentes

| Problema | Solución |
|---|---|
| No se puede conectar a MySQL | Verificar el servidor, la base de datos y las credenciales de `ConnectionStrings.config` |
| "Ocurrió un error inesperado" al iniciar sesión | Revisar `PresentacionWeb/App_Data/Logs/errores.log` |
| Usuario o contraseña incorrectos | Confirmar que se usa el **correo** y que el usuario está activo. Tras 5 fallos se bloquea 5 minutos |
| El asiento no cuadra | Igualar la suma del Debe con la suma del Haber |
| Cuenta duplicada | Cambiar el código o consultar la cuenta existente |
| La transacción ya está anulada | Verificar su estado antes de realizar otra anulación |
| El certificado no carga | Confirmar la ruta, la contraseña en `Secretos.config` y la validez del `.pfx` |
| El informe muestra `ALTERADO` | El contenido cambió o la firma no se pudo comprobar. Revisar el certificado y generar uno nuevo |
| No se puede descargar el PDF | El informe debe estar `Autorizado` e íntegro |
| Visual Studio dice "no se encontró" en los proyectos | Extraer el zip completo antes de abrir la solución |
| Visual Studio bloquea el proyecto descargado | Clic derecho en el zip, Propiedades, **Desbloquear** |

---

## Pruebas realizadas

| Prueba | Resultado esperado |
|---|---|
| Asiento con Debe distinto de Haber | Se rechaza |
| Asiento con una sola línea | Se rechaza |
| Línea con Debe y Haber a la vez | Se rechaza |
| 5 contraseñas incorrectas seguidas | El correo se bloquea 5 minutos |
| Usuario con correo de otro dominio | Se rechaza |
| El Contador intenta autorizar un informe | Se rechaza |
| El Gerente intenta autorizar un informe que él generó | Se rechaza |
| Descargar PDF de un informe `Pendiente` | Se rechaza |
| Verificar el PDF descargado | `PDF VÁLIDO` |
| Cambiar un byte del PDF y verificarlo | `NO VÁLIDO` |
| Cambiar de certificado y verificar | `NO VÁLIDO` |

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
- Descarga de informes en PDF con firma incorporada y verificación de PDF.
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

*(Pendiente: agregar capturas del PDF firmado, de "Verificar PDF" con resultado válido y no válido, y del panel de firmas de Adobe.)*


## Conclusiones

El proyecto permitió aplicar los conceptos principales del semestre en un sistema funcional: validaciones, arquitectura por capas, acceso parametrizado a bases de datos, control de sesiones, permisos por módulos, auditoría y criptografía.

Como mejoras futuras se consideran el control independiente de períodos contables, un certificado propio para cada gerente, la firma de los datos de autorización junto con el informe, estados específicos para informes alterados y la desactivación explícita de cuentas contables cuando no tengan movimientos.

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
