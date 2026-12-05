
$(document).ready(function () {

    flatpickr("#txtFechaViaje", {
        dateFormat: "d/m/Y",
        defaultDate: "today",
        allowInput: false,
        locale: "es"
    });

    let currentStep = 1;
    const totalSteps = $('.wizard-step').length;

    // Estado en memoria (hardcodeado para vista previa)
    let listaParticipantes = [
        { IdPersona: 101, NroCi: '7654321', NombreCompleto: 'Mateo Pérez Rojas', IdRolParticipante: 1, RolNombre: 'Menor', IdMenorAsociado: null, FirmoPresencialmente: false },
        { IdPersona: 102, NroCi: '4123456', NombreCompleto: 'Carlos Pérez Mamani', IdRolParticipante: 2, RolNombre: 'Progenitor', IdMenorAsociado: null, FirmoPresencialmente: true },
        { IdPersona: 103, NroCi: '5123789', NombreCompleto: 'María Rojas Vargas', IdRolParticipante: 2, RolNombre: 'Progenitor', IdMenorAsociado: null, FirmoPresencialmente: true }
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
        if (!validarPasoActual(currentStep)) return;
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
    // 2. VALIDACIONES POR PASO (EN FRONTEND)
    // =========================================================
    function validarPasoActual(step) {
        if (step === 1) {
            if ($('#txtMotivoViaje').val().trim() === '') {
                alertaBasica('Atención', 'Debe ingresar el motivo del viaje.', 'warning');
                return false;
            }
            if ($('#txtDestino').val().trim() === '') {
                alertaBasica('Atención', 'Debe ingresar el destino del viaje.', 'warning');
                return false;
            }
            if ($('#txtFechaViaje').val().trim() === '') {
                alertaBasica('Atención', 'Debe seleccionar la fecha de viaje.', 'warning');
                return false;
            }
            if ($('#cboTipoPermiso').val() === '4' && $('#txtInstitucion').val().trim() === '') {
                alertaBasica('Atención', 'Para delegaciones debe ingresar la institución solicitante.', 'warning');
                return false;
            }
        }

        if (step === 2) {
            const tieneMenor = listaParticipantes.some(p => p.IdRolParticipante === 1);
            if (!tieneMenor) {
                alertaBasica('Atención', 'Debe agregar al menos un Menor (NNA) al permiso.', 'warning');
                return false;
            }
        }

        if (step === 3 && $('#chkTieneExcepcion').is(':checked')) {
            const idExcepcion = parseInt($('#cboTipoExcepcion').val(), 10);
            const detalle = $('#txtDetalleRespaldo').val().trim();

            if (detalle === '') {
                alertaBasica('Atención', 'Debe ingresar el detalle o número del documento de respaldo.', 'warning');
                return false;
            }
            if (idExcepcion === 5) {
                const garantesFirmados = listaParticipantes.filter(p => p.IdRolParticipante === 5 && p.FirmoPresencialmente).length;
                if (garantesFirmados < 2) {
                    alertaBasica('Garantes requeridos', 'Por abandono de progenitor debe registrar al menos 2 Garantes con firma presencial en el Paso 2.', 'warning');
                    return false;
                }
            }
        }

        return true;
    }

    // =========================================================
    // 3. EVENTOS DINÁMICOS DE LOS PASOS
    // =========================================================
    $('#cboTipoPermiso').on('change', function () {
        const esDelegacion = $(this).val() === '4';
        $('#divInstitucion').toggleClass('d-none', !esDelegacion);
        if (!esDelegacion) $('#txtInstitucion').val('');
    });

    $('#chkTieneExcepcion').on('change', function () {
        const activo = $(this).is(':checked');
        $('#divExcepcionContenido').toggleClass('d-none', !activo);
        if (!activo) {
            $('#txtDetalleRespaldo').val('');
            $('#alertaGarantes').addClass('d-none');
        }
    });

    $('#cboTipoExcepcion').on('change', function () {
        $('#alertaGarantes').toggleClass('d-none', $(this).val() !== '5');
    });

    // =========================================================
    // 4. TABLA DE PARTICIPANTES (AGREGAR / ELIMINAR)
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
            alertaBasica('Atención', 'Seleccione una persona primero.', 'warning');
            return;
        }

        if (listaParticipantes.some(p => p.IdPersona === idPersona)) {
            alertaBasica('Duplicado', 'Esta persona ya fue agregada al permiso.', 'warning');
            return;
        }

        listaParticipantes.push({
            IdPersona: idPersona,
            NroCi: select.data('ci'),
            NombreCompleto: select.text().split(' (CI:')[0],
            IdRolParticipante: parseInt($('#cboRolParticipante').val(), 10),
            RolNombre: $('#cboRolParticipante option:selected').text(),
            IdMenorAsociado: null,
            FirmoPresencialmente: $('#chkFirmo').is(':checked')
        });

        renderizarTablaParticipantes();
        $('#cboPersona').val('').trigger('change');
    });

    $(document).on('click', '.btn-quitar', function () {
        const index = $(this).data('index');
        listaParticipantes.splice(index, 1);
        renderizarTablaParticipantes();
    });

    // =========================================================
    // 5. OBTENER CHECKLIST DE DOCUMENTOS (typ_PermisoDocumento)
    // =========================================================
    function obtenerDocumentosVerificados() {
        const documentos = [];

        $('#tbRequisitos tbody tr').each(function () {
            const idRequisito = parseInt($(this).data('idrequisito'), 10);
            if (!idRequisito) return;

            const chkOriginal = $(this).find('.chk-original');
            const chkFotocopia = $(this).find('.chk-fotocopia');

            documentos.push({
                IdRequisito: idRequisito,
                IdPersona: null, // Opcional en BD
                OriginalVerificado: chkOriginal.length > 0 ? chkOriginal.is(':checked') : false,
                FotocopiasEntregadas: chkFotocopia.length > 0 ? chkFotocopia.is(':checked') : false
            });
        });

        return documentos;
    }

    // =========================================================
    // 6. RESUMEN Y ARMADO DEL PAYLOAD EXACTO PARA WEBMETHOD
    // =========================================================
    function actualizarResumenFinal() {
        $('#lblResumenCaso').text($('#cboTipoPermiso option:selected').text());
        $('#lblResumenDestino').text($('#txtDestino').val() || 'Sin definir');
        $('#lblResumenParticipantes').text(listaParticipantes.length);
    }

    $('#btnFinish').on('click', function () {
        // Estructura exacta para: RegistrarPermiso(DtoPermisoRegistro request)
        const request = {
            // Cabecera (Permisos)
            IdTipoPermiso: parseInt($('#cboTipoPermiso').val(), 10),
            Origen: 'Riberalta',
            Destino: $('#txtDestino').val().trim(),
            FechaViaje: $('#txtFechaViaje').val().trim(), // Formato dd/MM/yyyy (Flatpickr)
            MotivoViaje: $('#txtMotivoViaje').val().trim(),
            InstitucionSolicitante: $('#txtInstitucion').val().trim() || null,
            Observaciones: $('#txtObservaciones').val().trim() || null,

            // TVP 1: dbo.typ_PermisoParticipante
            Participantes: listaParticipantes.map(p => ({
                IdPersona: p.IdPersona,
                IdRolParticipante: p.IdRolParticipante,
                IdMenorAsociado: p.IdMenorAsociado,
                FirmoPresencialmente: p.FirmoPresencialmente
            })),

            // TVP 2: dbo.typ_PermisoDocumento
            Documentos: obtenerDocumentosVerificados(),

            // TVP 3: dbo.typ_PermisoExcepcion
            Excepciones: $('#chkTieneExcepcion').is(':checked') ? [{
                IdTipoExcepcion: parseInt($('#cboTipoExcepcion').val(), 10),
                DetalleRespaldo: $('#txtDetalleRespaldo').val().trim()
            }] : []
        };

        // En el $.ajax de WebForms se envía envuelto con el nombre del parámetro del WebMethod:
        const payloadAjax = { request: request };

        console.log('Payload exacto para Permisos.aspx/RegistrarPermiso:', JSON.stringify(payloadAjax, null, 2));
        alertaBasica('Vista Previa Lista', 'Abre la consola (F12) para verificar el JSON con Cabecera + 3 TVPs.', 'success');
    });

    // Inicialización
    renderizarTablaParticipantes();
    updateWizard(1);
});

// fin del script de gestión de permisos