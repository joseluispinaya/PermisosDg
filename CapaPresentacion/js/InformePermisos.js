
const { jsPDF } = window.jspdf;

let datosReporte = null;
let rangoConsultado = { inicio: "", fin: "" };
let usuarioActual = { nombre: "Funcionario DNA", rol: "Técnico DNA", ci: "" };

$(document).ready(function () {
    cargarDatosRemitente();

    flatpickr("#txtFechaInicio", {
        dateFormat: "d/m/Y",
        defaultDate: "today",
        allowInput: false,
        locale: "es"
    });

    flatpickr("#txtFechaFin", {
        dateFormat: "d/m/Y",
        defaultDate: "today",
        allowInput: false,
        locale: "es"
    });

    $('#btnConsultar').on('click', function () {
        consultarPermisos();
    });

    $('#btnLimpiar').on('click', function () {
        $('#txtTituloInforme').val('');
        $('#txtDirigidoA').val('');
        $('#txtCargoDirigido').val('');
    });

    $('#btnGenerarPdf').on('click', function () {
        generarInformePdf();
    });
});

// =========================================================
// 1. OBTENER DATOS DEL FUNCIONARIO DESDE sessionStorage
// =========================================================
function cargarDatosRemitente() {
    try {
        const raw = sessionStorage.getItem("usuarioLogueado");
        if (raw) {
            const u = JSON.parse(raw);
            usuarioActual = {
                nombre: `${u.Nombres || ""} ${u.Apellidos || ""}`.trim() || "Funcionario DNA",
                rol: u.NombreRol || "Técnico DNA",
                ci: u.NroCi || ""
            };
        }
    } catch (e) {
        console.warn("No se pudo leer usuarioLogueado desde sessionStorage:", e);
    }

    $("#lblRemitenteNombre").text(usuarioActual.nombre);
    $("#lblRemitenteRol").text(usuarioActual.rol);
}

// =========================================================
// 2. CONSULTAR PERMISOS EMITIDOS EN EL RANGO DE FECHAS
// =========================================================
function consultarPermisos() {
    const fechaInicio = $('#txtFechaInicio').val().trim();
    const fechaFin = $('#txtFechaFin').val().trim();

    if (!fechaInicio || !fechaFin) {
        alertaBasica('Atención', 'Debe seleccionar la fecha de inicio y la fecha fin.', 'warning');
        return;
    }

    $("#cargandoResumen").LoadingOverlay("show");
    $('#btnGenerarPdf').prop('disabled', true);

    $.ajax({
        type: "POST",
        url: "InformePermisos.aspx/ReportePermisosPorFuncionario",
        data: JSON.stringify({ fechaInicio: fechaInicio, fechaFin: fechaFin }),
        contentType: "application/json; charset=utf-8",
        dataType: "json",
        success: function (response) {
            $("#cargandoResumen").LoadingOverlay("hide");
            const res = response.d;

            if (res && res.Estado && res.Data) {
                datosReporte = res.Data;
                rangoConsultado = { inicio: fechaInicio, fin: fechaFin };
                renderizarResumen(datosReporte);
                $('#btnGenerarPdf').prop('disabled', false);
            } else {
                datosReporte = null;
                alertaBasica('Atención', res ? res.Mensaje : 'No fue posible obtener los datos.', res ? res.Valor : 'warning');
            }
        },
        error: function (xhr, ajaxOptions, thrownError) {
            $("#cargandoResumen").LoadingOverlay("hide");
            console.error(xhr.status + " \n" + xhr.responseText, "\n" + thrownError);
            alertaBasica('Error', 'Error de comunicación con el servidor.', 'error');
        }
    });
}

function renderizarResumen(lista) {
    const tbody = $('#tbResumenTipos tbody');
    const totalGeneral = lista.length > 0 ? lista[0].TotalEmitidos : 0;

    $('#lblTotalEmitidos').text(totalGeneral);

    if (lista.length === 0) {
        tbody.html('<tr><td colspan="2" class="text-center text-body-secondary py-2">Sin datos para mostrar.</td></tr>');
        return;
    }

    let filasHTML = '';
    $.each(lista, function (i, item) {
        filasHTML += `
            <tr class="border-bottom">
                <td class="py-2">${item.TipoPermiso}</td>
                <td class="py-2 text-end fw-bold text-primary">${item.TotalPorTipo}</td>
            </tr>
        `;
    });

    tbody.html(filasHTML);
}

// =========================================================
// 3. HELPERS PARA IMÁGENES Y FECHA FORMAL
// =========================================================
function obtenerImagenBase64(idElemento) {
    const img = document.getElementById(idElemento);
    if (!img || !img.complete || img.naturalWidth === 0) return null;

    const canvas = document.createElement('canvas');
    canvas.width = img.naturalWidth;
    canvas.height = img.naturalHeight;
    const ctx = canvas.getContext('2d');
    ctx.drawImage(img, 0, 0);
    return canvas.toDataURL('image/png');
}

function obtenerFechaFormalHoy() {
    const meses = [
        "enero", "febrero", "marzo", "abril", "mayo", "junio",
        "julio", "agosto", "septiembre", "octubre", "noviembre", "diciembre"
    ];
    const hoy = new Date();
    return `Riberalta, ${hoy.getDate()} de ${meses[hoy.getMonth()]} de ${hoy.getFullYear()}`;
}

// =========================================================
// 4. GENERAR INFORME FORMAL EN PDF (jsPDF + AutoTable)
// =========================================================
function generarInformePdf() {
    if (!datosReporte || datosReporte.length === 0) {
        alertaBasica('Atención', 'Primero debe consultar un rango de fechas.', 'warning');
        return;
    }

    const titulo = $('#txtTituloInforme').val().trim();
    const dirigidoA = $('#txtDirigidoA').val().trim();
    const cargoDirigido = $('#txtCargoDirigido').val().trim();

    if (!titulo || !dirigidoA || !cargoDirigido) {
        alertaBasica('Campos obligatorios', 'Complete el Título del Informe, A quién va dirigido y su Cargo.', 'warning');
        return;
    }

    const doc = new jsPDF({ orientation: "portrait", unit: "mm", format: "a4" });
    const pageWidth = doc.internal.pageSize.width;
    const pageHeight = doc.internal.pageSize.height;
    const marginX = 20;
    const contentWidth = pageWidth - (marginX * 2);

    // --- 1. ENCABEZADO INSTITUCIONAL ---
    const logoDgag = obtenerImagenBase64('imgLogoDgag');
    const logoGamr = obtenerImagenBase64('imgLogoGamr');

    if (logoDgag) doc.addImage(logoDgag, 'PNG', marginX, 10, 22, 22);
    if (logoGamr) doc.addImage(logoGamr, 'PNG', pageWidth - marginX - 22, 10, 22, 22);

    doc.setFont("helvetica", "bold");
    doc.setFontSize(11);
    doc.setTextColor(15, 23, 42);
    doc.text("GOBIERNO AUTÓNOMO MUNICIPAL DE RIBERALTA", pageWidth / 2, 16, { align: "center" });

    doc.setFontSize(9.5);
    doc.text("DIRECCIÓN DE GÉNERO Y ASUNTOS GENERACIONALES", pageWidth / 2, 21.5, { align: "center" });

    doc.setFont("helvetica", "normal");
    doc.setFontSize(8.5);
    doc.text("DEFENSORÍA DE LA NIÑEZ Y ADOLESCENCIA", pageWidth / 2, 26.5, { align: "center" });

    doc.setDrawColor(13, 110, 253);
    doc.setLineWidth(0.6);
    doc.line(marginX, 35, pageWidth - marginX, 35);

    // --- 2. TÍTULO DEL INFORME ---
    let y = 44;
    doc.setFont("helvetica", "bold");
    doc.setFontSize(12);
    doc.setTextColor(13, 110, 253);
    const tituloLineas = doc.splitTextToSize(titulo.toUpperCase(), contentWidth);
    doc.text(tituloLineas, pageWidth / 2, y, { align: "center" });
    y += (tituloLineas.length * 5.5) + 6;

    // --- 3. BLOQUE FORMAL (A / DE / FECHA / PERÍODO) ---
    doc.setFontSize(10);
    doc.setTextColor(30, 41, 59);

    const colLabelX = marginX;
    const colValueX = marginX + 26;

    // A:
    doc.setFont("helvetica", "bold");
    doc.text("A:", colLabelX, y);
    doc.setFont("helvetica", "normal");
    doc.text(dirigidoA, colValueX, y);
    y += 5;
    doc.setFont("helvetica", "bold");
    doc.setFontSize(9);
    doc.setTextColor(71, 85, 105);
    doc.text(cargoDirigido, colValueX, y);
    y += 8;

    // DE:
    doc.setFontSize(10);
    doc.setTextColor(30, 41, 59);
    doc.setFont("helvetica", "bold");
    doc.text("DE:", colLabelX, y);
    doc.setFont("helvetica", "normal");
    doc.text(usuarioActual.nombre, colValueX, y);
    y += 5;
    doc.setFont("helvetica", "bold");
    doc.setFontSize(9);
    doc.setTextColor(71, 85, 105);
    doc.text(usuarioActual.rol, colValueX, y);
    y += 8;

    // PERÍODO:
    doc.setFontSize(10);
    doc.setTextColor(30, 41, 59);
    doc.setFont("helvetica", "bold");
    doc.text("PERÍODO:", colLabelX, y);
    doc.setFont("helvetica", "normal");
    doc.text(`Del ${rangoConsultado.inicio} al ${rangoConsultado.fin}`, colValueX, y);
    y += 7;

    // FECHA DE EMISIÓN DEL INFORME:
    doc.setFont("helvetica", "bold");
    doc.text("FECHA:", colLabelX, y);
    doc.setFont("helvetica", "normal");
    doc.text(obtenerFechaFormalHoy(), colValueX, y);
    y += 5;

    doc.setDrawColor(203, 213, 225);
    doc.setLineWidth(0.3);
    doc.line(marginX, y, pageWidth - marginX, y);
    y += 8;

    // --- 4. CUERPO DEL INFORME ---
    const totalGeneral = datosReporte[0].TotalEmitidos;

    doc.setFont("helvetica", "normal");
    doc.setFontSize(10);
    doc.setTextColor(30, 41, 59);

    const parrafoIntro =
        `De mi mayor consideración:\n\n` +
        `Mediante la presente, tengo a bien elevar a su conocimiento el informe detallado de las autorizaciones ` +
        `de viaje para Niñas, Niños y Adolescentes (NNA) emitidas por mi persona en el marco de las funciones ` +
        `de la Defensoría de la Niñez y Adolescencia de Riberalta, correspondiente al período comprendido del ` +
        `${rangoConsultado.inicio} al ${rangoConsultado.fin}.\n\n` +
        `Durante el período señalado se emitió un total de ${totalGeneral} permiso(s) de viaje válidos ` +
        `(excluyendo documentos anulados), distribuidos por modalidad conforme al siguiente detalle:`;

    const lineasIntro = doc.splitTextToSize(parrafoIntro, contentWidth);
    doc.text(lineasIntro, marginX, y, { align: "justify", maxWidth: contentWidth });
    y += (lineasIntro.length * 5) + 6;

    // --- 5. TABLA DE DESGLOSE POR TIPO DE PERMISO ---
    const filasTabla = datosReporte.map((item, idx) => [
        idx + 1,
        item.TipoPermiso,
        item.TotalPorTipo
    ]);

    filasTabla.push([
        { content: "TOTAL GENERAL DE PERMISOS EMITIDOS", colSpan: 2, styles: { fontStyle: "bold", halign: "right", fillColor: [241, 245, 249] } },
        { content: totalGeneral.toString(), styles: { fontStyle: "bold", halign: "center", fillColor: [241, 245, 249], textColor: [13, 110, 253] } }
    ]);

    doc.autoTable({
        startY: y,
        head: [["N°", "Tipo / Modalidad de Permiso", "Cantidad Emitida"]],
        body: filasTabla,
        theme: "grid",
        headStyles: { fillColor: [15, 23, 42], textColor: 255, fontSize: 9.5, halign: "center" },
        styles: { fontSize: 9.5, cellPadding: 3, textColor: [30, 41, 59] },
        columnStyles: {
            0: { halign: "center", cellWidth: 14 },
            1: { halign: "left" },
            2: { halign: "center", cellWidth: 38, fontStyle: "bold" }
        },
        margin: { left: marginX, right: marginX }
    });

    y = doc.lastAutoTable.finalY + 10;

    // --- 6. PÁRRAFO DE CIERRE ---
    const parrafoCierre =
        `Es cuanto informo para fines consiguientes de control, seguimiento y archivo institucional. ` +
        `Sin otro particular, me despido con las consideraciones más distinguidas.`;

    const lineasCierre = doc.splitTextToSize(parrafoCierre, contentWidth);
    doc.text(lineasCierre, marginX, y, { align: "justify", maxWidth: contentWidth });
    y += (lineasCierre.length * 5) + 28;

    // --- 7. BLOQUE DE FIRMA ---
    if (y > pageHeight - 30) {
        doc.addPage();
        y = 50;
    }

    doc.setDrawColor(71, 85, 105);
    doc.setLineWidth(0.35);
    doc.line((pageWidth / 2) - 38, y, (pageWidth / 2) + 38, y);

    doc.setFont("helvetica", "bold");
    doc.setFontSize(9.5);
    doc.setTextColor(15, 23, 42);
    doc.text(usuarioActual.nombre, pageWidth / 2, y + 5, { align: "center" });

    doc.setFont("helvetica", "normal");
    doc.setFontSize(8.5);
    doc.setTextColor(71, 85, 105);
    doc.text(usuarioActual.rol, pageWidth / 2, y + 9.5, { align: "center" });

    if (usuarioActual.ci) {
        doc.text(`C.I.: ${usuarioActual.ci}`, pageWidth / 2, y + 13.5, { align: "center" });
    }

    // --- 8. PIE DE PÁGINA ---
    doc.setFontSize(7.5);
    doc.setTextColor(148, 163, 184);
    doc.text(
        `Generado por el Sistema de Gestión de Permisos de Viaje DNA Riberalta — ${obtenerFechaFormalHoy()}`,
        pageWidth / 2,
        pageHeight - 10,
        { align: "center" }
    );

    const nombreArchivo = `Informe_Permisos_${rangoConsultado.inicio.replace(/\//g, '-')}_al_${rangoConsultado.fin.replace(/\//g, '-')}.pdf`;
    doc.save(nombreArchivo);
}

// fin generarInformePermisosPDF