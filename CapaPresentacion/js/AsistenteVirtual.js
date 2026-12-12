
$(document).ready(function () {

    // Enviar con botón
    $('#btnEnviarChat').on('click', function () {
        enviarMensaje();
    });

    // Enviar con Enter (Shift + Enter permite salto de línea)
    $('#txtMensajeChat').on('keydown', function (e) {
        if (e.key === 'Enter' && !e.shiftKey) {
            e.preventDefault();
            enviarMensaje();
        }
    });

    // Botones de consulta rápida
    $('.btn-consulta-rapida').on('click', function () {
        const pregunta = $(this).data('pregunta');
        $('#txtMensajeChat').val(pregunta);
        enviarMensaje();
    });

    // Limpiar chat
    $('#btnLimpiarChat').on('click', function () {
        $('#chatMensajes').html(`
            <div class="ai-chat-item start">
                <img src="assets/img/ai.png" alt="Bot" class="ai-chat-avatar" />
                <div class="ai-chat-bubble">
                    <div class="ai-chat-name text-primary">Asistente DNA</div>
                    <div>Conversación reiniciada. ¿En qué consulta sobre la <strong>Ley N° 548</strong> o requisitos de viaje puedo ayudarte?</div>
                    <div class="ai-chat-time">${obtenerHoraActual()}</div>
                </div>
            </div>
        `);
    });
});

function enviarMensaje() {
    const $input = $('#txtMensajeChat');
    const texto = $input.val().trim();
    // if (!texto) return;

    if (!texto) {
        Toast.fire({ icon: 'warning', title: 'Debe ingresar una pregunta' });
        $('#txtMensajeChat').focus();
        return;
    }

    // 1. Mostrar mensaje del usuario
    agregarMensajeUsuario(texto);
    $input.val('').focus();

    // 2. Deshabilitar controles mientras el bot "procesa"
    $('#btnEnviarChat').prop('disabled', true);
    const idTyping = mostrarIndicadorEscribiendo();

    $.ajax({
        type: 'POST',
        url: 'AsistenteVirtual.aspx/ConsultarAsistente',
        contentType: 'application/json; charset=utf-8',
        dataType: 'json',
        data: JSON.stringify({ pregunta: texto })
    }).done(function (resp) {
        const res = resp.d || {};
        if (res.Estado && res.Data) {
            const textoSeguro = $('<div>').text(res.Data).html().replace(/\n/g, '<br />');
            agregarMensajeBot(textoSeguro);
        } else {
            agregarMensajeBot(res.Mensaje || 'No se pudo obtener una respuesta en este momento.');
        }
    }).fail(function () {
        agregarMensajeBot('Error de comunicación con el servidor. Por favor, intente nuevamente.');
    }).always(function () {
        $(`#${idTyping}`).remove();
        $('#btnEnviarChat').prop('disabled', false);
        $input.focus();
    });
}

function agregarMensajeUsuario(texto) {
    const textoSeguro = $('<div>').text(texto).html().replace(/\n/g, '<br />');
    const html = `
        <div class="ai-chat-item end">
            <img src="assets/img/user.png" alt="Usuario" class="ai-chat-avatar" />
            <div class="ai-chat-bubble">
                <div>${textoSeguro}</div>
                <div class="ai-chat-time">${obtenerHoraActual()}</div>
            </div>
        </div>
    `;
    $('#chatMensajes').append(html);
    hacerScrollAbajo();
}

function agregarMensajeBot(htmlRespuesta) {
    const html = `
        <div class="ai-chat-item start">
            <img src="assets/img/ai.png" alt="Bot" class="ai-chat-avatar" />
            <div class="ai-chat-bubble">
                <div class="ai-chat-name text-primary">Asistente DNA</div>
                <div>${htmlRespuesta}</div>
                <div class="ai-chat-time">${obtenerHoraActual()}</div>
            </div>
        </div>
    `;
    $('#chatMensajes').append(html);
    hacerScrollAbajo();
}

function mostrarIndicadorEscribiendo() {
    const id = 'typing_' + Date.now();
    const html = `
        <div class="ai-chat-item start" id="${id}">
            <img src="assets/img/ai.png" alt="Bot" class="ai-chat-avatar" />
            <div class="ai-chat-bubble">
                <div class="ai-chat-name text-primary">Asistente DNA</div>
                <div class="ai-typing-dots">
                    <span></span><span></span><span></span>
                </div>
            </div>
        </div>
    `;
    $('#chatMensajes').append(html);
    hacerScrollAbajo();
    return id;
}

function obtenerRespuestaSimulada(pregunta) {
    const p = pregunta.toLowerCase();
    const cierreLegal = `<br /><br /><small class="text-body-secondary"><i class="fas fa-info-circle me-1"></i><em>Recuerde orientar al ciudadano a pasar por las oficinas de la Defensoría de la Niñez y Adolescencia (DNA) para recibir asesoría formal de los asesores legales.</em></small>`;

    if (p.includes('exterior') || p.includes('fuera')) {
        return `<strong>Progenitor en el exterior (Art. 169 - Ley N° 548):</strong><br />
                • Se requiere <strong>poder notarial o autorización consular</strong> tramitada ante el Consulado de Bolivia en el país de residencia.<br />
                • Cédula de identidad vigente del progenitor acompañante y del menor.<br />
                • Certificado de nacimiento original del NNA.${cierreLegal}`;
    }

    if (p.includes('abuelo') || p.includes('tío') || p.includes('tio') || p.includes('tercero')) {
        return `<strong>Viaje con tercera persona (familiar o acompañante):</strong><br />
                • Autorización expresa y presencial de <strong>ambos progenitores</strong> (o del tutor legal con resolución judicial).<br />
                • Cédula de identidad original y fotocopias de ambos padres, del acompañante y del menor.<br />
                • Certificado de nacimiento del menor para verificar filiación.${cierreLegal}`;
    }

    return `<strong>Requisitos generales de permiso de viaje (Ley N° 548):</strong><br />
            1. Presencia del progenitor que autoriza el viaje con su C.I. vigente.<br />
            2. Cédula de identidad y certificado de nacimiento del niño, niña o adolescente.<br />
            3. Datos del destino, fecha de salida y retorno.<br />
            4. Verificar en el sistema que el menor no cuente con <strong>alertas o restricciones activas</strong>.${cierreLegal}`;
}

function hacerScrollAbajo() {
    const $chat = $('#chatMensajes');
    $chat.scrollTop($chat[0].scrollHeight);
}

function obtenerHoraActual() {
    const ahora = new Date();
    return ahora.toLocaleTimeString('es-BO', { hour: '2-digit', minute: '2-digit' });
}

// fin