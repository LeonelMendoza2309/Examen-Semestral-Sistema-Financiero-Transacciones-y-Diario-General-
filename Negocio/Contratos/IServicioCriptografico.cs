namespace Negocio
{
    //-- Contrato (programacion por interfaces): lo implementan el hash de contraseñas y la firma digital
    public interface IServicioCriptografico
    {
        //-- convierte un texto en bytes protegidos (un hash o una firma, segun el servicio)
        byte[] Procesar(string texto);

        //-- revisa si el texto coincide con lo que se guardo antes
        bool Verificar(string texto, byte[] guardado);
    }
}