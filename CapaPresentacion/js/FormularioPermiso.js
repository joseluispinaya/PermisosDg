
const { jsPDF } = window.jspdf;

let v_IdPermiso = 0;
let esModoNuevo = false;
let datosCompleto = null;
let qrBase64Global = "";

$(document).ready(function () {
    const urlParams = new URLSearchParams(window.location.search);
    const idPermisoUrl = urlParams.get('idPermiso');
    const esNuevoParam = urlParams.get('esNuevo');

    if (!idPermisoUrl || isNaN(parseInt(idPermisoUrl, 10)) || parseInt(idPermisoUrl, 10) <= 0) {
        Toast.fire({ icon: "error", title: "Falta parámetro válido para generar el Formulario." });
        setTimeout(function () {
            window.location.href = 'Permisos.aspx';
        }, 2200);
        return;
    }

    v_IdPermiso = parseInt(idPermisoUrl, 10);
    esModoNuevo = (esNuevoParam === 'true');
    cargarInformacion();
});

// =========================================================
// 1. CARGAR DATOS DESDE EL WEBMETHOD
// =========================================================
function cargarInformacion() {
    $.LoadingOverlay("show");

    $.ajax({
        type: "POST",
        url: "FormularioPermiso.aspx/ObtenerPermisoCompleto",
        data: JSON.stringify({ idPermiso: v_IdPermiso }),
        contentType: "application/json; charset=utf-8",
        dataType: "json",
        success: function (response) {
            $.LoadingOverlay("hide");
            const res = response.d;

            if (res && res.Estado && res.Data && res.Data.Cabecera) {
                datosCompleto = res.Data;
                renderizarVistaPrevia(datosCompleto);
            } else {
                Toast.fire({ icon: "error", title: res ? res.Mensaje : "No se encontró el permiso." });
                setTimeout(function () {
                    window.location.href = 'Permisos.aspx';
                }, 2200);
            }
        },
        error: function (xhr) {
            $.LoadingOverlay("hide");
            console.error(xhr.responseText);
            Toast.fire({ icon: "error", title: "Error de comunicación con el servidor." });
        }
    });
}

// =========================================================
// 2. LLENAR VISTA PREVIA HTML Y GENERAR QR
// =========================================================
function renderizarVistaPrevia(data) {
    const cab = data.Cabecera;

    // Cabecera y estado
    $('#lblTipoPermiso').text(cab.TipoPermiso);
    $('#lblCodigoCorrelativo').text(cab.CodigoCorrelativo);

    const badgeEstado = $('#lblEstadoPermiso');
    badgeEstado.text(cab.EstadoPermiso).removeClass('text-bg-success text-bg-secondary text-bg-danger');
    if (cab.IdEstadoEfectivo === 1) badgeEstado.addClass('text-bg-success');
    else if (cab.IdEstadoEfectivo === 2) badgeEstado.addClass('text-bg-secondary');
    else badgeEstado.addClass('text-bg-danger');

    // Datos del viaje
    $('#lblOrigen').text(cab.Origen);
    $('#lblDestino').text(cab.Destino);
    $('#lblFechaViaje').text(cab.FechaViajeStr);
    $('#lblFechaEmision').text(cab.FechaEmisionLocal);
    $('#lblFechaVencimiento').text(cab.FechaVencimientoLocal);
    $('#lblUsuarioEmisor').text(cab.UsuarioEmisor);
    $('#lblMotivoViaje').text(cab.MotivoViaje);

    if (cab.InstitucionSolicitante && cab.InstitucionSolicitante.trim() !== "") {
        $('#lblInstitucion').text(cab.InstitucionSolicitante);
        $('#divPreviewInstitucion').removeClass('d-none');
    }

    if (cab.Observaciones && cab.Observaciones.trim() !== "") {
        $('#lblObservaciones').text(cab.Observaciones);
        $('#divPreviewObservaciones').removeClass('d-none');
    }

    // Generar QR (URL de verificación futura usando el dominio actual)
    const urlQr = `${window.location.origin}/VerificacionPermiso.aspx?codigo=${encodeURIComponent(cab.CodigoCorrelativo)}`;
    const qr = new QRious({
        value: urlQr,
        size: 220,
        level: 'M'
    });
    qrBase64Global = qr.toDataURL('image/png');
    $('#imgQrPreview').attr('src', qrBase64Global);

    // Tabla de Participantes
    const tbodyPart = $('#tbPreviewParticipantes tbody');
    tbodyPart.empty();

    if (data.Participantes && data.Participantes.length > 0) {
        data.Participantes.forEach(p => {
            const badgeRol = p.IdRolParticipante === 1 ? 'text-bg-info' :
                p.IdRolParticipante === 2 ? 'text-bg-primary' :
                    p.IdRolParticipante === 5 ? 'text-bg-warning' : 'text-bg-secondary';

            const firmaHtml = p.FirmoPresencialmente
                ? '<span class="badge text-bg-success"><i class="fas fa-check me-1"></i>Sí</span>'
                : '<span class="badge text-bg-secondary">No</span>';

            tbodyPart.append(`
                <tr>
                    <td>${p.NroCi}</td>
                    <td class="fw-semibold">${p.NombreCompleto}</td>
                    <td>${p.Edad}</td>
                    <td><span class="badge ${badgeRol}">${p.RolEnPermiso}</span></td>
                    <td class="text-center">${firmaHtml}</td>
                </tr>
            `);
        });
    } else {
        tbodyPart.append('<tr><td colspan="5" class="text-center text-body-secondary">Sin participantes.</td></tr>');
    }

    // Tabla de Requisitos Verificados
    const tbodyDocs = $('#tbPreviewDocumentos tbody');
    tbodyDocs.empty();

    if (data.Documentos && data.Documentos.length > 0) {
        data.Documentos.forEach(d => {
            const origIcon = d.OriginalVerificado
                ? '<i class="fas fa-check-circle text-success"></i>'
                : '<span class="text-body-secondary">-</span>';
            const copIcon = d.FotocopiasEntregadas
                ? '<i class="fas fa-check-circle text-success"></i>'
                : '<span class="text-body-secondary">-</span>';

            tbodyDocs.append(`
                <tr>
                    <td>${d.NombreRequisito}</td>
                    <td class="text-center">${origIcon}</td>
                    <td class="text-center">${copIcon}</td>
                </tr>
            `);
        });
    } else {
        tbodyDocs.append('<tr><td colspan="3" class="text-center text-body-secondary">Sin requisitos registrados.</td></tr>');
    }

    // Excepciones
    const divExc = $('#divPreviewExcepciones');
    if (data.Excepciones && data.Excepciones.length > 0) {
        let htmlExc = '';
        data.Excepciones.forEach(e => {
            htmlExc += `
                <div class="mb-2">
                    <span class="badge text-bg-warning mb-1">${e.TipoExcepcion}</span>
                    <div class="fw-semibold">${e.DetalleRespaldo}</div>
                </div>
            `;
        });
        divExc.html(htmlExc);
    } else {
        divExc.html('<span class="text-body-secondary">Sin excepciones registradas.</span>');
    }
}

// =========================================================
// 3. HELPER PARA CONVERTIR EL LOGO HTML A BASE64
// =========================================================
function obtenerLogoBase64() {
    const img = document.getElementById('imgLogoInstitucional');
    if (!img || !img.complete || img.naturalWidth === 0) return null;

    const canvas = document.createElement('canvas');
    canvas.width = img.naturalWidth;
    canvas.height = img.naturalHeight;
    const ctx = canvas.getContext('2d');
    ctx.drawImage(img, 0, 0);
    return canvas.toDataURL('image/png');
}

// =========================================================
// 4. GENERACIÓN DEL PDF OFICIAL (jsPDF + AutoTable + QR)
// =========================================================
$("#btnReporte").on("click", function () {
    if (!datosCompleto || !datosCompleto.Cabecera) {
        Toast.fire({ icon: "warning", title: "Aún no se cargaron los datos del permiso." });
        return;
    }

    // LÓGICA CONDICIONAL
    if (esModoNuevo) {
        // Toast.fire({ icon: 'info', title: 'Generar Nuevo Permiso' });
        reportePermiso();
    } else {
        const codigo = $("#lblCodigoCorrelativo").text().trim() || "Sin código";
        const tipoPermiso = $("#lblTipoPermiso").text().trim() || "Sin tipo de permiso";

        Swal.fire({
            title: `¿Reimprimir permiso ${codigo}?`,
            html: `<p class="small mb-2">Tipo de permiso: <strong>${tipoPermiso}</strong></p>`,
            icon: 'warning',
            input: 'textarea',
            inputLabel: 'Motivo de la reimpresión (Obligatorio)',
            inputPlaceholder: 'Ej: Documento extraviado',
            showCancelButton: true,
            confirmButtonColor: '#dc3545',
            cancelButtonColor: '#6c757d',
            confirmButtonText: '<i class="fas fa-print me-1"></i>Sí, Reimprimir',
            cancelButtonText: 'Cancelar',
            inputValidator: (value) => {
                if (!value || value.trim().length < 5) {
                    return 'Debe ingresar un motivo válido (mínimo 5 caracteres).';
                }
            }
        }).then((result) => {
            if (result.isConfirmed) {
                registrarImpresionPermiso(result.value.trim());
            }
        });
    }
    //console.log("reporte generado");
    //reportePermiso();
});

function registrarImpresionPermiso(motivo) {

    $.ajax({
        type: "POST",
        url: "FormularioPermiso.aspx/RegistrarImpresionPermiso",
        data: JSON.stringify({
            idPermiso: v_IdPermiso,
            motivo: motivo
        }),
        contentType: "application/json; charset=utf-8",
        dataType: "json",
        success: function (response) {
            const res = response.d;

            if (res && res.Estado) {
                reportePermiso();
                // alertaBasica('Permiso Reimpreso', res.Mensaje, 'success');
            } else {
                alertaBasica('Atención', res ? res.Mensaje : 'No fue posible reimprimir el permiso.', res ? res.Valor : 'warning');
            }
        },
        error: function (xhr, ajaxOptions, thrownError) {
            console.error(xhr.status + " \n" + xhr.responseText, "\n" + thrownError);
            alertaBasica('Error', 'Ocurrió un error de comunicación con el servidor.', 'error');
        }
    });
}

function reportePermiso() {
    const doc = new jsPDF({ orientation: "portrait", unit: "mm", format: "a4" });
    const pageWidth = doc.internal.pageSize.width;
    const pageHeight = doc.internal.pageSize.height;
    const cab = datosCompleto.Cabecera;

    // --- 1. ENCABEZADO INSTITUCIONAL ---
    const logoBase64 = obtenerLogoBase64();
    if (logoBase64) {
        doc.addImage(logoBase64, 'PNG', 14, 10, 24, 24);
    }

    if (qrBase64Global) {
        doc.addImage(qrBase64Global, 'PNG', pageWidth - 38, 10, 24, 24);
    }

    doc.setFont("helvetica", "bold");
    doc.setFontSize(11);
    doc.setTextColor(15, 23, 42);
    doc.text("GOBIERNO AUTÓNOMO MUNICIPAL DE RIBERALTA", pageWidth / 2, 15, { align: "center" });

    doc.setFontSize(9.5);
    doc.text("DIRECCIÓN DE GÉNERO Y ASUNTOS GENERACIONALES", pageWidth / 2, 20, { align: "center" });

    doc.setFont("helvetica", "normal");
    doc.setFontSize(8.5);
    doc.text("DEFENSORÍA DE LA NIÑEZ Y ADOLESCENCIA", pageWidth / 2, 25, { align: "center" });

    doc.setFont("helvetica", "bold");
    doc.setFontSize(11);
    doc.setTextColor(13, 110, 253);
    doc.text("AUTORIZACIÓN DE VIAJE PARA NIÑAS, NIÑOS Y ADOLESCENTES", pageWidth / 2, 32, { align: "center" });

    // Línea divisoria
    doc.setDrawColor(13, 110, 253);
    doc.setLineWidth(0.5);
    doc.line(14, 36, pageWidth - 14, 36);

    // --- 2. BLOQUE DE CÓDIGO Y DATOS DEL VIAJE ---
    let y = 42;
    doc.setTextColor(30, 41, 59);
    doc.setFontSize(9);

    doc.setFont("helvetica", "bold");
    doc.text(`CÓDIGO: ${cab.CodigoCorrelativo}`, 14, y);
    doc.text(`MODALIDAD: ${cab.TipoPermiso.toUpperCase()}`, pageWidth - 14, y, { align: "right" });

    y += 5;
    const filasViaje = [
        ["Origen:", cab.Origen, "Destino:", cab.Destino],
        ["Fecha de Viaje:", cab.FechaViajeStr, "Estado:", cab.EstadoPermiso],
        ["Fecha Emisión:", cab.FechaEmisionLocal, "Válido Hasta (90d):", cab.FechaVencimientoLocal],
        ["Motivo del Viaje:", cab.MotivoViaje, "Técnico Emisor:", cab.UsuarioEmisor]
    ];

    if (cab.InstitucionSolicitante) {
        filasViaje.push(["Institución:", cab.InstitucionSolicitante, "", ""]);
    }
    if (cab.Observaciones) {
        filasViaje.push(["Observaciones:", cab.Observaciones, "", ""]);
    }

    doc.autoTable({
        startY: y,
        body: filasViaje,
        theme: "grid",
        styles: { fontSize: 8.5, cellPadding: 2, textColor: [30, 41, 59] },
        columnStyles: {
            0: { fontStyle: "bold", fillColor: [241, 245, 249], cellWidth: 32 },
            1: { cellWidth: 60 },
            2: { fontStyle: "bold", fillColor: [241, 245, 249], cellWidth: 34 },
            3: { cellWidth: 56 }
        },
        margin: { left: 14, right: 14 }
    });

    y = doc.lastAutoTable.finalY + 6;

    // --- 3. TABLA DE PARTICIPANTES ---
    doc.setFont("helvetica", "bold");
    doc.setFontSize(9.5);
    doc.setTextColor(13, 110, 253);
    doc.text("1. DATOS DE LOS PARTICIPANTES", 14, y);

    const bodyParticipantes = datosCompleto.Participantes.map(p => [
        p.NroCi,
        p.NombreCompleto,
        p.Edad,
        p.RolEnPermiso,
        p.FirmoPresencialmente ? "Sí" : "No"
    ]);

    doc.autoTable({
        startY: y + 2,
        head: [["C.I.", "Nombre Completo", "Edad", "Rol en Permiso", "Firma Presencial"]],
        body: bodyParticipantes,
        theme: "striped",
        headStyles: { fillColor: [15, 23, 42], textColor: 255, fontSize: 8.5 },
        styles: { fontSize: 8.5, cellPadding: 2 },
        columnStyles: {
            0: { cellWidth: 26 },
            2: { cellWidth: 22 },
            3: { cellWidth: 34 },
            4: { halign: "center", cellWidth: 28 }
        },
        margin: { left: 14, right: 14 }
    });

    y = doc.lastAutoTable.finalY + 6;

    // --- 4. TABLA DE REQUISITOS VERIFICADOS ---
    doc.setFont("helvetica", "bold");
    doc.setFontSize(9.5);
    doc.setTextColor(13, 110, 253);
    doc.text("2. VERIFICACIÓN DE REQUISITOS DOCUMENTALES", 14, y);

    const bodyDocumentos = datosCompleto.Documentos.map(d => [
        d.NombreRequisito,
        d.OriginalVerificado ? "Verificado" : "N/A",
        d.FotocopiasEntregadas ? "Entregado" : "N/A"
    ]);

    doc.autoTable({
        startY: y + 2,
        head: [["Requisito", "Original", "Fotocopias"]],
        body: bodyDocumentos,
        theme: "grid",
        headStyles: { fillColor: [51, 65, 85], textColor: 255, fontSize: 8.5 },
        styles: { fontSize: 8, cellPadding: 1.8 },
        columnStyles: {
            1: { halign: "center", cellWidth: 28 },
            2: { halign: "center", cellWidth: 28 }
        },
        margin: { left: 14, right: 14 }
    });

    y = doc.lastAutoTable.finalY + 6;

    // --- 5. EXCEPCIONES (SI EXISTEN) ---
    if (datosCompleto.Excepciones && datosCompleto.Excepciones.length > 0) {
        doc.setFont("helvetica", "bold");
        doc.setFontSize(9.5);
        doc.setTextColor(180, 83, 9);
        doc.text("3. EXCEPCIONES / RESPALDO LEGAL", 14, y);

        const bodyExcepciones = datosCompleto.Excepciones.map(e => [e.TipoExcepcion, e.DetalleRespaldo]);

        doc.autoTable({
            startY: y + 2,
            head: [["Tipo de Excepción", "Detalle / Documento de Respaldo"]],
            body: bodyExcepciones,
            theme: "grid",
            headStyles: { fillColor: [180, 83, 9], textColor: 255, fontSize: 8.5 },
            styles: { fontSize: 8, cellPadding: 2 },
            margin: { left: 14, right: 14 }
        });

        y = doc.lastAutoTable.finalY + 6;
    }

    // --- 6. BLOQUE DE FIRMAS ---
    const firmantes = datosCompleto.Participantes.filter(p => p.FirmoPresencialmente);
    let yFirmas = Math.max(y + 18, pageHeight - 52);

    // Si no alcanza espacio en la hoja actual, agregamos una nueva
    if (yFirmas > pageHeight - 35) {
        doc.addPage();
        yFirmas = 40;
    }

    doc.setDrawColor(100, 116, 139);
    doc.setLineWidth(0.3);
    doc.setTextColor(30, 41, 59);
    doc.setFontSize(8);

    // Dibujamos hasta 2 firmantes a la izquierda/centro y el técnico a la derecha
    const colAncho = (pageWidth - 28) / 3;

    if (firmantes[0]) {
        const x1 = 14 + (colAncho / 2);
        doc.line(18, yFirmas, 14 + colAncho - 4, yFirmas);
        doc.setFont("helvetica", "bold");
        doc.text(firmantes[0].NombreCompleto, x1, yFirmas + 4, { align: "center" });
        doc.setFont("helvetica", "normal");
        doc.text(`${firmantes[0].RolEnPermiso} - CI: ${firmantes[0].NroCi}`, x1, yFirmas + 8, { align: "center" });
    }

    if (firmantes[1]) {
        const x2 = 14 + colAncho + (colAncho / 2);
        doc.line(14 + colAncho + 4, yFirmas, 14 + (colAncho * 2) - 4, yFirmas);
        doc.setFont("helvetica", "bold");
        doc.text(firmantes[1].NombreCompleto, x2, yFirmas + 4, { align: "center" });
        doc.setFont("helvetica", "normal");
        doc.text(`${firmantes[1].RolEnPermiso} - CI: ${firmantes[1].NroCi}`, x2, yFirmas + 8, { align: "center" });
    }

    // Firma del Técnico Emisor (siempre a la derecha)
    const x3 = 14 + (colAncho * 2) + (colAncho / 2);
    doc.line(14 + (colAncho * 2) + 4, yFirmas, pageWidth - 18, yFirmas);
    doc.setFont("helvetica", "bold");
    doc.text(cab.UsuarioEmisor, x3, yFirmas + 4, { align: "center" });
    doc.setFont("helvetica", "normal");
    doc.text(`Técnico DNA - CI: ${cab.CiUsuarioEmisor}`, x3, yFirmas + 8, { align: "center" });

    // --- 7. PIE DE PÁGINA ---
    doc.setFontSize(7.5);
    doc.setTextColor(100, 116, 139);
    doc.text(
        `Documento válido por 90 días a partir de su emisión (${cab.FechaEmisionLocal} hasta ${cab.FechaVencimientoLocal}). Verifique su autenticidad escaneando el código QR.`,
        pageWidth / 2,
        pageHeight - 10,
        { align: "center" }
    );

    // Descargar el PDF (si prefieres abrirlo en otra pestaña usa: window.open(doc.output('bloburl'), '_blank');)
    //doc.save(`Permiso_${cab.CodigoCorrelativo}.pdf`);

    const pdfUrl = doc.output('bloburl');
    window.open(pdfUrl, '_blank');
}

// fin del script de generación de PDF del permiso de viaje