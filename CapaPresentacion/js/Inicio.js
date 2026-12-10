
$(document).ready(function () {

    // Configuración global por defecto (afecta a cualquier .LoadingOverlay("show") sin opciones)
    // $.LoadingOverlaySetup({
    //     background: "rgba(11, 5, 33, 0.65)",
    //     image: "assets/img/dglogo.svg",
    //     imageAnimation: "1.5s fadein",
    //     imageColor: "#ffcc00"
    // });

    // ---------------------------------------------------------
    // 1. LOGO SVG + TEXTO DINÁMICO (Cambia el mensaje en vivo)
    // ---------------------------------------------------------
    $('#btnLoadinPer').on('click', function () {
        $("#loadEjem").LoadingOverlay("show", {
            text: "Conectando...",
            textResizeFactor: 0.15
        });

        //$("#loadEjem").LoadingOverlay("show", { text: "Conectando..." });

        setTimeout(() => {
            $("#loadEjem").LoadingOverlay("text", "Cargando datos...");
        }, 1200);

        setTimeout(() => {
            $("#loadEjem").LoadingOverlay("hide");
        }, 3000);
    });

    // ---------------------------------------------------------
    // 2. FONT AWESOME + GLASSMORPHISM (Sin imagen SVG) image: "", // Oculta el SVG global
    // ---------------------------------------------------------
    $('#btnLoadinFa').on('click', function () {
        // $("#loadEjem").LoadingOverlay("show", {
        //     image: "",
        //     backgroundClass: "lo-bg-glass",
        //     fontawesome: "fas fa-shield-alt",
        //     fontawesomeColor: "#38bdf8",
        //     fontawesomeAnimation: "1.2s pulse",
        //     text: "Verificando seguridad...",
        //     textClass: "lo-texto-elegante",
        //     textResizeFactor: 0.25
        // });

        $("#loadEjem").LoadingOverlay("show", {
            image: "",
            fontawesome: "fas fa-shield-alt",
            fontawesomeColor: "#38bdf8",
            fontawesomeAnimation: "1.2s pulse",
            text: "Verificando seguridad...",
            textResizeFactor: 0.15
        });

        setTimeout(() => {
            $("#loadEjem").LoadingOverlay("hide");
        }, 3000);
    });

    // ---------------------------------------------------------
    // 3. BARRA DE PROGRESO EN VIVO (0% a 100%)
    // progressFixedPosition: "top", // Puede ser "top", "bottom" o "" (centrada)
    $('#btnLoadinProgreso').on('click', function () {
        let porcentaje = 0;

        $("#loadEjem").LoadingOverlay("show", {
            image: "",
            fontawesome: "fas fa-file-pdf",
            fontawesomeColor: "#22c55e",
            progress: true,
            progressColor: "#22c55e",
            progressFixedPosition: "bottom",
            progressResizeFactor: 0.12,
            fontawesomeResizeFactor: 0.52,
            text: "Generando reporte: 0%",
            textResizeFactor: 0.15
        });

        const intervalo = setInterval(() => {
            porcentaje += 20;
            $("#loadEjem").LoadingOverlay("progress", porcentaje);
            $("#loadEjem").LoadingOverlay("text", `Generando reporte: ${porcentaje}%`);

            if (porcentaje >= 100) {
                clearInterval(intervalo);
                setTimeout(() => {
                    $("#loadEjem").LoadingOverlay("hide");
                }, 400);
            }
        }, 500);
    });

    // ---------------------------------------------------------
    // 4. SPINNER 100% PERSONALIZADO CON HTML + CSS (custom)
    // customAutoResize: false, // Respeta los 54x54px exactos de tu CSS
    $('#btnLoadinCustom').on('click', function () {
        const spinnerHtml = $("<div>", { class: "lo-neon-ring" });

        $("#loadEjem").LoadingOverlay("show", {
            image: "",
            custom: spinnerHtml,
            customAutoResize: false,
            text: "Procesando solicitud...",
            textResizeFactor: 0.15
        });

        setTimeout(() => {
            $("#loadEjem").LoadingOverlay("hide");
        }, 3000);
    });

    // ---------------------------------------------------------
    // 5. PANTALLA COMPLETA ($.LoadingOverlay sin selector)
    // ---------------------------------------------------------
    $('#btnLoadinPagina').on('click', function () {
        $.LoadingOverlay("show", {
            text: "Guardando cambios en el servidor..."
        });

        setTimeout(() => {
            $.LoadingOverlay("hide");
        }, 2500);
    });

    $('#btnToastInfo').on('click', function () {
        Toast.fire({ icon: "info", title: "Alerta tipo info" });
    });

    $('#btnToastWarning').on('click', function () {
        Toast.fire({ icon: "warning", title: "Alerta tipo warning" });
    });

    $('#btnToastSuccess').on('click', function () {
        Toast.fire({ icon: "success", title: "Alerta tipo success" });
    });

    $('#btnToastQuestion').on('click', function () {
        Toast.fire({ icon: "question", title: "Alerta tipo question" });
    });

    $('#btnToastError').on('click', function () {
        Toast.fire({ icon: "error", title: "Alerta tipo error" });
    });

});

// fin Loading Overlay setup and usage