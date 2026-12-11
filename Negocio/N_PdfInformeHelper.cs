using System;
using System.Collections;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Security.Cryptography;
using System.Security.Cryptography.X509Certificates;
using System.Web.Script.Serialization;
using Entidades;
using iTextSharp.text;
using iTextSharp.text.pdf;
using iTextSharp.text.pdf.security;

namespace Negocio
{
    //-- crea el PDF de un informe autorizado y le pone la firma digital con el certificado .pfx
    public static class PdfInformeHelper
    {
        private static readonly Font fuenteTitulo = FontFactory.GetFont(FontFactory.HELVETICA_BOLD, 15);
        private static readonly Font fuenteNegrita = FontFactory.GetFont(FontFactory.HELVETICA_BOLD, 9);
        private static readonly Font fuenteNormal = FontFactory.GetFont(FontFactory.HELVETICA, 9);
        private static readonly Font fuentePequena = FontFactory.GetFont(FontFactory.COURIER, 7);

        public static byte[] GenerarFirmado(E_Informe informe)
        {
            byte[] pdfSinFirma = CrearPdf(informe);
            return Firmar(pdfSinFirma, informe);
        }

        //---------------------------------------------------------------
        //-- revisa un PDF que sube el usuario. true = es el mismo que firmo el sistema
        public static bool Verificar(byte[] pdf, out string mensaje)
        {
            using (PdfReader lector = new PdfReader(pdf))
            using (X509Certificate2 cert = FirmaInformeHelper.ObtenerCertificado())
            {
                AcroFields campos = lector.AcroFields;
                List<string> firmas = campos.GetSignatureNames();

                if (firmas.Count != 1 || firmas[0] != "FirmaGerente")
                {
                    mensaje = "NO VÁLIDO: el PDF no tiene la firma del sistema.";
                    return false;
                }

                //-- a) nadie agrego ni cambio nada despues de firmar
                if (!campos.SignatureCoversWholeDocument(firmas[0]))
                {
                    mensaje = "NO VÁLIDO: se le agregaron cambios después de firmarlo.";
                    return false;
                }

                //-- b) el contenido es exactamente el que se firmo
                PdfPKCS7 firma = campos.VerifySignature(firmas[0]);
                if (!firma.Verify())
                {
                    mensaje = "NO VÁLIDO: el archivo fue modificado o está dañado.";
                    return false;
                }

                //-- c) se firmo con NUESTRO certificado (otro certificado tambien crea firmas "correctas")
                string firmante = Convert.ToBase64String(firma.SigningCertificate.GetEncoded());
                if (firmante != Convert.ToBase64String(cert.RawData))
                {
                    mensaje = "NO VÁLIDO: lo firmaron con un certificado que no es el del sistema.";
                    return false;
                }

                mensaje = "PDF VÁLIDO: no fue modificado y lo firmó el sistema.";
                return true;
            }
        }

        //---------------------------------------------------------------
        //-- 1. contenido del PDF (sale del JSON guardado, no se recalcula)
        private static byte[] CrearPdf(E_Informe informe)
        {
            var datos = new JavaScriptSerializer { MaxJsonLength = int.MaxValue }
                .Deserialize<Dictionary<string, object>>(informe.ContenidoJson);

            using (MemoryStream salida = new MemoryStream())
            {
                Document doc = new Document(PageSize.LETTER, 36, 36, 40, 40);
                PdfWriter writer = PdfWriter.GetInstance(doc, salida);
                doc.Open();

                doc.Add(new Paragraph("Sistema Financiero", fuenteNegrita));
                doc.Add(new Paragraph(informe.Tipo + " #" + informe.Id, fuenteTitulo));
                doc.Add(new Paragraph("Del " + informe.FechaDesde.ToString("yyyy-MM-dd") +
                    " al " + informe.FechaHasta.ToString("yyyy-MM-dd"), fuenteNormal));
                doc.Add(new Paragraph("Generado por " + informe.NombreGenerador + " el " +
                    informe.FechaGeneracion.ToString("yyyy-MM-dd HH:mm"), fuenteNormal));
                doc.Add(new Paragraph("Autorizado por " + informe.NombreAutorizador + " el " +
                    (informe.FechaAutorizacion.HasValue ? informe.FechaAutorizacion.Value.ToString("yyyy-MM-dd HH:mm") : ""), fuenteNormal));

                if (informe.Tipo == "Diario general")
                    AgregarDiario(doc, datos);
                else
                    AgregarCuentas(doc, datos, informe.Tipo);

                doc.Add(new Paragraph("SHA-512 del contenido:", fuenteNegrita) { SpacingBefore = 14 });
                doc.Add(new Paragraph(informe.HashContenido, fuentePequena));

                //-- se deja libre la parte de abajo para el cuadro de la firma
                if (writer.GetVerticalPosition(false) < 140)
                {
                    doc.NewPage();
                    doc.Add(new Paragraph("Firma digital del informe #" + informe.Id, fuenteNegrita));
                }

                doc.Close();
                return salida.ToArray();
            }
        }

        private static void AgregarDiario(Document doc, Dictionary<string, object> datos)
        {
            PdfPTable tabla = CrearTabla(new float[] { 11, 9, 24, 32, 12, 12 },
                "Fecha", "Asiento", "Descripción", "Cuenta", "Debe", "Haber");

            foreach (Dictionary<string, object> fila in Filas(datos))
            {
                tabla.AddCell(Celda(Texto(fila, "Fecha")));
                tabla.AddCell(Celda(Texto(fila, "Id")));
                tabla.AddCell(Celda(Texto(fila, "Descripcion")));
                tabla.AddCell(Celda(Texto(fila, "CodigoCuenta") + " " + Texto(fila, "NombreCuenta")));
                tabla.AddCell(CeldaMonto(fila, "Debe"));
                tabla.AddCell(CeldaMonto(fila, "Haber"));
            }
            doc.Add(tabla);

            AgregarTotal(doc, "Total Debe", datos, "TotalDebe");
            AgregarTotal(doc, "Total Haber", datos, "TotalHaber");
        }

        //-- sirve para el Estado de resultados y el Balance general
        private static void AgregarCuentas(Document doc, Dictionary<string, object> datos, string tipo)
        {
            PdfPTable tabla = CrearTabla(new float[] { 18, 62, 20 }, "Código", "Cuenta", "Saldo");

            foreach (Dictionary<string, object> fila in Filas(datos))
            {
                tabla.AddCell(Celda(Texto(fila, "CodigoCuenta")));
                tabla.AddCell(Celda(Texto(fila, "NombreCuenta")));
                tabla.AddCell(CeldaMonto(fila, "Saldo"));
            }
            doc.Add(tabla);

            if (tipo == "Balance general")
            {
                AgregarTotal(doc, "Activo", datos, "Activo");
                AgregarTotal(doc, "Pasivo", datos, "Pasivo");
                AgregarTotal(doc, "Patrimonio", datos, "Patrimonio");
                AgregarTotal(doc, "Resultado del ejercicio", datos, "Utilidad");

                bool cuadrado = datos.ContainsKey("Cuadrado") && Convert.ToBoolean(datos["Cuadrado"]);
                doc.Add(new Paragraph(cuadrado
                    ? "Cuadrado: Activo = Pasivo + Patrimonio"
                    : "NO cuadra: Activo es distinto de Pasivo + Patrimonio", fuenteNegrita) { Alignment = Element.ALIGN_RIGHT });
            }
            else
            {
                AgregarTotal(doc, "Ingresos", datos, "Ingresos");
                AgregarTotal(doc, "Costos", datos, "Costos");
                AgregarTotal(doc, "Gastos", datos, "Gastos");
                AgregarTotal(doc, "Otros", datos, "Otros");
                AgregarTotal(doc, "Utilidad neta", datos, "Utilidad");
            }
        }

        //---------------------------------------------------------------
        //-- 2. firma digital dentro del PDF
        private static byte[] Firmar(byte[] pdfSinFirma, E_Informe informe)
        {
            using (X509Certificate2 cert = FirmaInformeHelper.ObtenerCertificado())
            using (RSA rsa = cert.GetRSAPrivateKey())
            using (PdfReader lector = new PdfReader(pdfSinFirma))
            using (MemoryStream salida = new MemoryStream())
            {
                if (rsa == null)
                    throw new InvalidOperationException("El certificado no contiene clave privada RSA.");

                PdfStamper stamper = PdfStamper.CreateSignature(lector, salida, '\0');

                PdfSignatureAppearance apariencia = stamper.SignatureAppearance;
                apariencia.Reason = "Informe financiero autorizado";
                apariencia.CertificationLevel = PdfSignatureAppearance.CERTIFIED_NO_CHANGES_ALLOWED;
                apariencia.Layer2Font = fuenteNormal;
                apariencia.Layer2Text = "Firmado digitalmente\n" +
                    "Autorizado por: " + informe.NombreAutorizador + "\n" +
                    "Certificado: " + cert.GetNameInfo(X509NameType.SimpleName, false) + "\n" +
                    "Fecha de firma: " + DateTime.Now.ToString("yyyy-MM-dd HH:mm");
                apariencia.SetVisibleSignature(new Rectangle(36, 40, 306, 120), lector.NumberOfPages, "FirmaGerente");

                var cadena = new List<Org.BouncyCastle.X509.X509Certificate>
                {
                    new Org.BouncyCastle.X509.X509CertificateParser().ReadCertificate(cert.RawData)
                };

                MakeSignature.SignDetached(apariencia, new FirmaRsa(rsa), cadena,
                    null, null, null, 0, CryptoStandard.CMS);

                return salida.ToArray();
            }
        }

        //-- le dice a iTextSharp como firmar usando la clave privada del .pfx
        private class FirmaRsa : IExternalSignature
        {
            private readonly RSA rsa;

            public FirmaRsa(RSA rsa) { this.rsa = rsa; }

            public string GetHashAlgorithm() { return "SHA-512"; }

            public string GetEncryptionAlgorithm() { return "RSA"; }

            public byte[] Sign(byte[] message)
            {
                return rsa.SignData(message, HashAlgorithmName.SHA512, RSASignaturePadding.Pkcs1);
            }
        }

        //---------------------------------------------------------------
        //-- ayudas para armar las tablas
        private static PdfPTable CrearTabla(float[] anchos, params string[] encabezados)
        {
            PdfPTable tabla = new PdfPTable(anchos) { WidthPercentage = 100, SpacingBefore = 12, HeaderRows = 1 };
            foreach (string titulo in encabezados)
                tabla.AddCell(new PdfPCell(new Phrase(titulo, fuenteNegrita)) { BackgroundColor = new BaseColor(225, 230, 238), Padding = 4 });
            return tabla;
        }

        private static PdfPCell Celda(string texto)
        {
            return new PdfPCell(new Phrase(texto, fuenteNormal)) { Padding = 3 };
        }

        private static PdfPCell CeldaMonto(Dictionary<string, object> fila, string campo)
        {
            PdfPCell celda = Celda(Monto(fila, campo));
            celda.HorizontalAlignment = Element.ALIGN_RIGHT;
            return celda;
        }

        private static void AgregarTotal(Document doc, string titulo, Dictionary<string, object> datos, string campo)
        {
            doc.Add(new Paragraph(titulo + ": " + Monto(datos, campo), fuenteNegrita) { Alignment = Element.ALIGN_RIGHT });
        }

        private static IEnumerable Filas(Dictionary<string, object> datos)
        {
            return (IEnumerable)datos["Movimientos"];
        }

        private static string Texto(Dictionary<string, object> fila, string campo)
        {
            return fila.ContainsKey(campo) && fila[campo] != null ? fila[campo].ToString() : "";
        }

        private static string Monto(Dictionary<string, object> fila, string campo)
        {
            decimal valor = fila.ContainsKey(campo) ? Convert.ToDecimal(fila[campo], CultureInfo.InvariantCulture) : 0m;
            return valor.ToString("N2", CultureInfo.InvariantCulture);
        }
    }
}
