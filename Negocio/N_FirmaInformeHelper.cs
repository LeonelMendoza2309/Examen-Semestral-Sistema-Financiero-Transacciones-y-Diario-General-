using System;
using System.Configuration;
using System.IO;
using System.Security.Cryptography;
using System.Security.Cryptography.X509Certificates;
using System.Text;

namespace Negocio
{
    public static class FirmaInformeHelper
    {
        //-- Configura en Web.config (<appSettings>):
        //-- <add key="CertificadoFirmaRuta" value="C:\Seguridad\firma_financiera.pfx" />
        //-- <add key="CertificadoFirmaClave" value="TuClaveSegura" />
        public static X509Certificate2 ObtenerCertificado()
        {
            string ruta = ConfigurationManager.AppSettings["CertificadoFirmaRuta"];
            string clave = ConfigurationManager.AppSettings["CertificadoFirmaClave"];

            if (!string.IsNullOrWhiteSpace(ruta) && File.Exists(ruta))
            {
                return new X509Certificate2(
                    ruta,
                    clave ?? "",
                    X509KeyStorageFlags.MachineKeySet | X509KeyStorageFlags.EphemeralKeySet
                );
            }

            //-- Respaldo de desarrollo si aún no configuras un .pfx externo:
            //-- crea una clave RSA temporal en memoria para pruebas locales
            throw new InvalidOperationException(
                "No se encontró el certificado de firma en 'CertificadoFirmaRuta'. Configúralo en Web.config antes de autorizar informes."
            );
        }

        public static byte[] FirmarHashHex(string hashHex, out string huellaCertificado)
        {
            if (string.IsNullOrWhiteSpace(hashHex))
                throw new ArgumentException("El hash del informe no puede estar vacío.", nameof(hashHex));

            byte[] datosAFirmar = Encoding.UTF8.GetBytes(hashHex.Trim().ToLowerInvariant());

            using (X509Certificate2 cert = ObtenerCertificado())
            {
                huellaCertificado = CalcularHuellaSha256(cert.RawData);

                using (RSA rsa = cert.GetRSAPrivateKey())
                {
                    if (rsa == null)
                        throw new InvalidOperationException("El certificado no contiene clave privada RSA.");

                    return rsa.SignData(datosAFirmar, HashAlgorithmName.SHA256, RSASignaturePadding.Pkcs1);
                }
            }
        }

        public static bool VerificarFirma(string contenidoJson, string hashGuardado, byte[] firma)
        {
            if (string.IsNullOrWhiteSpace(contenidoJson) || string.IsNullOrWhiteSpace(hashGuardado) || firma == null || firma.Length == 0)
                return false;

            //-- 1. Verificar que el contenido actual coincida con el hash guardado
            string hashActual = N_Informe.CalcularSha512Hex(contenidoJson);
            if (!string.Equals(hashActual, hashGuardado, StringComparison.OrdinalIgnoreCase))
                return false;

            //-- 2. Verificar la firma criptográfica con la clave pública del certificado
            byte[] datosFirmados = Encoding.UTF8.GetBytes(hashGuardado.Trim().ToLowerInvariant());

            using (X509Certificate2 cert = ObtenerCertificado())
            using (RSA rsa = cert.GetRSAPublicKey())
            {
                if (rsa == null) return false;
                return rsa.VerifyData(datosFirmados, firma, HashAlgorithmName.SHA256, RSASignaturePadding.Pkcs1);
            }
        }

        private static string CalcularHuellaSha256(byte[] rawData)
        {
            using (SHA256 sha = SHA256.Create())
            {
                byte[] hash = sha.ComputeHash(rawData);
                StringBuilder sb = new StringBuilder(hash.Length * 2);
                foreach (byte b in hash)
                    sb.Append(b.ToString("x2"));
                return sb.ToString(); //-- 64 caracteres hex (encaja en VARCHAR(64))
            }
        }
    }
}