
$(document).ready(function () {

    let currentStep = 1;
    const totalSteps = $('.wizard-step').length;

    // Estado en memoria (datos hardcodeados iniciales solo para vista previa)
    let listaParticipantes = [
        { IdPersona: 101, NroCi: '7654321', NombreCompleto: 'Mateo Pérez Rojas', IdRolParticipante: 1, RolNombre: 'Menor', FirmoPresencialmente: false },
        { IdPersona: 102, NroCi: '4123456', NombreCompleto: 'Carlos Pérez Mamani', IdRolParticipante: 2, RolNombre: 'Progenitor', FirmoPresencialmente: true },
        { IdPersona: 103, NroCi: '5123789', NombreCompleto: 'María Rojas Vargas', IdRolParticipante: 2, RolNombre: 'Progenitor', FirmoPresencialmente: true }
    ];

    // =========================================================
    // 1. NAVEGACIÓN DEL WIZARD
    // =========================================================
    function updateWizard(step) {
        currentStep = step;

        $('.wizard-step').addClass('d-none');
        $(`.wizard-step[data-step="${currentStep}"]`).removeClass('d-none');

        $('#wizardNav .nav-link').each(function () {
            const linkStep = parseInt($(this).data('step'), 10);
            $(this).removeClass('active completed disabled');

            if (linkStep < currentStep) {
                $(this).addClass('completed');
            } else if (linkStep === currentStep) {
                $(this).addClass('active');
            } else {
                $(this).addClass('disabled');
            }
        });

        $('#btnPrev').prop('disabled', currentStep === 1);

        if (currentStep === totalSteps) {
            $('#btnNext').addClass('d-none');
            $('#btnFinish').removeClass('d-none');
            actualizarResumenFinal();
        } else {
            $('#btnNext').removeClass('d-none');
            $('#btnFinish').addClass('d-none');
        }
    }

    $('#btnNext').on('click', function () {
        if (currentStep < totalSteps) {
            updateWizard(currentStep + 1);
        }
    });

    $('#btnPrev').on('click', function () {
        if (currentStep > 1) {
            updateWizard(currentStep - 1);
        }
    });

    $('#wizardNav .nav-link').on('click', function (e) {
        e.preventDefault();
        if (!$(this).hasClass('disabled')) {
            updateWizard(parseInt($(this).data('step'), 10));
        }
    });

    // =========================================================
    // 2. EVENTOS DINÁMICOS DE LOS PASOS
    // =========================================================
    // Mostrar campo Institución solo en Caso 4 (Delegación)
    $('#cboTipoPermiso').on('change', function () {
        const esDelegacion = $(this).val() === '4';
        $('#divInstitucion').toggleClass('d-none', !esDelegacion);
    });

    // Mostrar/Ocultar sección de Excepciones
    $('#chkTieneExcepcion').on('change', function () {
        $('#divExcepcionContenido').toggleClass('d-none', !$(this).is(':checked'));
    });

    // Mostrar alerta de 2 garantes si selecciona Abandono (ID 5)
    $('#cboTipoExcepcion').on('change', function () {
        $('#alertaGarantes').toggleClass('d-none', $(this).val() !== '5');
    });

    // =========================================================
    // 3. TABLA DE PARTICIPANTES (AGREGAR / ELIMINAR)
    // =========================================================
    function renderizarTablaParticipantes() {
        const tbody = $('#tbParticipantes tbody');
        tbody.empty();

        if (listaParticipantes.length === 0) {
            tbody.append('<tr><td colspan="5" class="text-center py-3">No hay participantes agregados aún.</td></tr>');
        } else {
            listaParticipantes.forEach((p, index) => {
                const badgeRol = p.IdRolParticipante === 1 ? 'bg-info text-dark' :
                    p.IdRolParticipante === 2 ? 'bg-primary' :
                        p.IdRolParticipante === 5 ? 'bg-warning text-dark' : 'bg-secondary';

                const firmaHtml = p.FirmoPresencialmente
                    ? '<span class="badge bg-success"><i class="fas fa-check me-1"></i>Sí</span>'
                    : '<span class="badge bg-secondary">No</span>';

                tbody.append(`
                    <tr>
                        <td>${p.NroCi}</td>
                        <td class="fw-semibold">${p.NombreCompleto}</td>
                        <td><span class="badge ${badgeRol}">${p.RolNombre}</span></td>
                        <td class="text-center">${firmaHtml}</td>
                        <td class="text-center">
                            <button type="button" class="btn btn-sm btn-outline-danger btn-quitar" data-index="${index}">
                                <i class="fas fa-trash-alt"></i>
                            </button>
                        </td>
                    </tr>
                `);
            });
        }

        $('#badgeTotalParticipantes').text(`${listaParticipantes.length} registros`);
    }

    $('#btnAgregarParticipante').on('click', function () {
        const select = $('#cboPersona option:selected');
        const idPersona = parseInt(select.val(), 10);

        if (!idPersona) {
            Swal.fire('Atención', 'Seleccione una persona primero.', 'warning');
            return;
        }

        // Evitar duplicados en la lista
        if (listaParticipantes.some(p => p.IdPersona === idPersona)) {
            Swal.fire('Duplicado', 'Esta persona ya fue agregada al permiso.', 'warning');
            return;
        }

        listaParticipantes.push({
            IdPersona: idPersona,
            NroCi: select.data('ci'),
            NombreCompleto: select.text().split(' (CI:')[0],
            IdRolParticipante: parseInt($('#cboRolParticipante').val(), 10),
            RolNombre: $('#cboRolParticipante option:selected').text(),
            FirmoPresencialmente: $('#chkFirmo').is(':checked')
        });

        renderizarTablaParticipantes();
        $('#cboPersona').val('');
    });

    $(document).on('click', '.btn-quitar', function () {
        const index = $(this).data('index');
        listaParticipantes.splice(index, 1);
        renderizarTablaParticipantes();
    });

    // =========================================================
    // 4. RESUMEN Y ENVÍO FINAL (PAYLOAD LISTO PARA WEBMETHOD)
    // =========================================================
    function actualizarResumenFinal() {
        $('#lblResumenCaso').text($('#cboTipoPermiso option:selected').text());
        $('#lblResumenDestino').text($('#txtDestino').val() || 'Sin definir');
        $('#lblResumenParticipantes').text(listaParticipantes.length);
    }

    $('#btnFinish').on('click', function () {
        // Armamos el objeto exacto que luego recibirá tu [WebMethod] RegistrarPermiso
        const payload = {
            IdTipoPermiso: parseInt($('#cboTipoPermiso').val(), 10),
            Origen: $('#txtOrigen').val().trim(),
            Destino: $('#txtDestino').val().trim(),
            FechaViaje: $('#txtFechaViaje').val(),
            MotivoViaje: $('#txtMotivoViaje').val().trim(),
            InstitucionSolicitante: $('#txtInstitucion').val().trim() || null,
            Observaciones: $('#txtObservaciones').val().trim() || null,
            Participantes: listaParticipantes,
            Excepciones: $('#chkTieneExcepcion').is(':checked') ? [{
                IdTipoExcepcion: parseInt($('#cboTipoExcepcion').val(), 10),
                DetalleRespaldo: $('#txtDetalleRespaldo').val().trim()
            }] : []
        };

        console.log('Payload listo para WebMethod:', payload);
        Swal.fire('Vista Previa', 'Revisa la consola (F12) para ver el JSON listo para enviar a usp_RegistrarPermiso.', 'success');
    });

    // Inicialización
    renderizarTablaParticipantes();
    updateWizard(1);
});

// fin del script de gestión de permisos