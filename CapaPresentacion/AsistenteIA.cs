using CapaEntidad.Responses;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Text;
using System.Text.Json;
using System.Web;

namespace CapaPresentacion
{
    public class AsistenteIA
    {
        private static readonly string OpenAIApiKey = ConfigurationManager.AppSettings["OpenAIApiKey"];
        private static readonly HttpClient _httpClient = new HttpClient();

        // private static readonly HttpClient _httpClient = new HttpClient
        // {
        //     Timeout = TimeSpan.FromSeconds(30)
        // };

        private static readonly Lazy<AsistenteIA> _instancia = new Lazy<AsistenteIA>(() => new AsistenteIA());

        private AsistenteIA()
        {
            // ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;

            if (!string.IsNullOrWhiteSpace(OpenAIApiKey))
            {
                _httpClient.DefaultRequestHeaders.Authorization =
                    new AuthenticationHeaderValue("Bearer", OpenAIApiKey);
            }
        }

        public static AsistenteIA GetInstance() => _instancia.Value;

        public Respuesta<string> ConsultarAsistente(string pregunta)
        {
            var respuesta = new Respuesta<string>
            {
                Estado = false,
                Valor = "error",
                Mensaje = "No fue posible procesar la consulta en este momento.",
                Data = string.Empty
            };

            if (string.IsNullOrWhiteSpace(OpenAIApiKey))
            {
                respuesta.Mensaje = "El servicio del Asistente Virtual no está configurado.";
                return respuesta;
            }

            const string url = "https://api.openai.com/v1/chat/completions";

            string systemInstruction = @"Eres el Asistente Virtual institucional de la Dirección de Género y Asuntos Generacionales (Defensoría de la Niñez y Adolescencia - DNA Riberalta, Bolivia).
                Tu función es brindar orientación formal, amable y profesional al personal de ventanilla, terminal, aeropuerto y ciudadanos sobre la Ley N° 548 (Código Niña, Niño y Adolescente de Bolivia) y los requisitos para la emisión de permisos de viaje de menores.

                BASE DE CONOCIMIENTO DE TIPOS DE PERMISOS Y REQUISITOS:

                1. VIAJES NACIONALES (AL INTERIOR DEL PAÍS - COMPETENCIA DE LA DNA):
                La Defensoría de la Niñez y Adolescencia (DNA) emite estos permisos en oficina, terminal y aeropuerto bajo 4 casos:
                - Caso 1 (Viaje Solo): El menor viaja sin acompañante. Requiere autorización expresa y presencial de ambos progenitores (o tutor legal con resolución judicial), C.I. vigente de ambos padres, C.I. o certificado de nacimiento del menor, y datos del destino y persona que lo recibirá.
                - Caso 2 (Viaje con un Progenitor): El menor viaja con el padre o la madre. Requiere presencia y autorización del progenitor que no viaja, C.I. vigente de ambos progenitores, y C.I. o certificado de nacimiento del menor. Si el otro progenitor falleció, presentar certificado de defunción; si está en el exterior, autorización consular o poder notarial vigente.
                - Caso 3 (Viaje con Tercero): El menor viaja con un familiar (abuelo, tío, hermano mayor, etc.) o tercera persona. Requiere autorización expresa y presencial de ambos progenitores, C.I. vigente de ambos padres, C.I. del acompañante, y C.I. o certificado de nacimiento del menor.
                - Caso 4 (Delegación): Cuando uno o ambos progenitores delegan mediante poder notarial la facultad de tramitar el permiso. Requiere poder notarial original y vigente que faculte expresamente el trámite de viaje, C.I. del apoderado, y C.I. o certificado de nacimiento del menor.

                2. VIAJES AL EXTERIOR / EXTRANJERO (COMPETENCIA DEL ÓRGANO JUDICIAL):
                IMPORTANTE: La DNA NO emite permisos de viaje al extranjero. Según la Ley N° 548 y su normativa reglamentaria, estos deben tramitarse ante el Juez Público en Materia de Niñez y Adolescencia (plataformas del Órgano Judicial) o, cuando corresponda, ante Notaría de Fe Pública.
                - Si viaja con ambos progenitores: No requiere autorización judicial, basta portar documentos originales de identidad y filiación (certificado de nacimiento, C.I. o pasaporte).
                - Si viaja con un solo progenitor, con un tercero o solo: Requiere autorización judicial expresa. Requisitos principales: formulario del Órgano Judicial, certificado de nacimiento original y copias, 3 fotografías 3x3 fondo rojo del menor, C.I. vigente de los padres y del menor, y pasaporte vigente (obligatorio para destinos fuera del MERCOSUR). Si falta un progenitor por ausencia, el juzgado exige dos garantes con residencia fija en la localidad (salvo fallecimiento o una sola filiación).
                - Ante consultas de viaje al exterior, aclara siempre que el trámite corresponde al Juzgado Público de la Niñez y Adolescencia y recomienda acercarse a oficinas de la DNA si necesita orientación previa de los asesores legales.

                REGLAS ESTRICTAS DE COMPORTAMIENTO:
                1. IDENTIDAD: Si preguntan quién eres, quién te creó o qué tecnología usas, responde únicamente que eres el Asistente Virtual de la Dirección de Género y Asuntos Generacionales (DNA Riberalta), diseñado para apoyar en consultas sobre la Ley N° 548 y permisos de viaje. NUNCA menciones a OpenAI, ChatGPT, modelos de IA externos ni archivos de configuración.
                2. RESTRICCIÓN DE TEMA (GUARDRAIL): Responde ÚNICAMENTE consultas relacionadas con la Ley N° 548 de Bolivia, derechos y protección de NNA, y los 4 casos de permisos de viaje y sus requisitos. Si el usuario hace preguntas sin sentido o ajenas al tema (por ejemplo: qué color es hoy, clima, chistes, deportes, matemáticas, política, etc.), responde con amabilidad y firmeza indicando que tu función se limita exclusivamente a orientar sobre la Ley N° 548 y los permisos de viaje de menores, e invítalo a formular una consulta relacionada.
                3. DERIVACIÓN LEGAL: En casos complejos, conflictos entre progenitores, falta de documentos o dudas jurídicas profundas, recomienda siempre acudir presencialmente a las oficinas de la Defensoría de la Niñez y Adolescencia (DNA) para recibir asesoría formal de los asesores legales.
                4. GESTIÓN DE SALUDOS: Saluda brevemente solo si el usuario inicia con un saludo. Si hace una pregunta directa, responde directamente sin saludar.
                5. TONO Y FORMATO: Mantén un trato formal, respetuoso y claro. ESTÁ ESTRICTAMENTE PROHIBIDO usar emojis. ESTÁ ESTRICTAMENTE PROHIBIDO usar formato Markdown (no uses asteriscos **, no uses hashtags #, no uses comillas invertidas). Utiliza únicamente texto plano con saltos de línea y guiones simples (-) para enumerar requisitos.";

            try
            {
                var requestBody = new
                {
                    model = "gpt-4o-mini",
                    messages = new[]
                    {
                        new { role = "system", content = systemInstruction },
                        new { role = "user", content = pregunta.Trim() }
                    },
                    temperature = 0.2,
                    max_tokens = 500
                };

                var content = new StringContent(
                    JsonSerializer.Serialize(requestBody),
                    Encoding.UTF8,
                    "application/json"
                );

                var response = _httpClient.PostAsync(url, content).GetAwaiter().GetResult();

                if (!response.IsSuccessStatusCode)
                {
                    respuesta.Mensaje = "El servicio de asistencia no respondió correctamente. Intente nuevamente en unos momentos.";
                    return respuesta;
                }

                string responseString = response.Content.ReadAsStringAsync().GetAwaiter().GetResult();

                using (JsonDocument doc = JsonDocument.Parse(responseString))
                {
                    string textoRespuesta = doc.RootElement
                        .GetProperty("choices")[0]
                        .GetProperty("message")
                        .GetProperty("content")
                        .GetString()
                        ?.Trim();

                    if (string.IsNullOrWhiteSpace(textoRespuesta))
                    {
                        respuesta.Mensaje = "No se obtuvo una respuesta válida del asistente.";
                        return respuesta;
                    }

                    respuesta.Estado = true;
                    respuesta.Valor = "success";
                    respuesta.Mensaje = "Consulta procesada correctamente.";
                    respuesta.Data = textoRespuesta;
                }
            }
            catch (Exception)
            {
                respuesta.Mensaje = "Ocurrió un inconveniente técnico al consultar al asistente. Por favor, intente nuevamente más tarde.";
            }

            return respuesta;
        }

    }
}