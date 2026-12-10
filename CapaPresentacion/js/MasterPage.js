
$.LoadingOverlaySetup({
    backgroundClass: "lo-bg-glass",
    image: "assets/img/dglogo.svg",
    imageAnimation: "1.5s pulse",  // imageAnimation: "1.5s fadein",
    imageColor: "#ffcc00",
    imageResizeFactor: 1.8, // Multiplica el tamaño solo de la imagen (prueba entre 1.5 y 2.5)
    maxSize: 160,           // Tope máximo base en píxeles
    minSize: 40,            // Tope mínimo para tarjetas pequeñas
    text: "Cargando, por favor espere...",
    textClass: "lo-texto-elegante",
    textResizeFactor: 0.22
});

$(document).ready(function () {
    const userLog = sessionStorage.getItem('usuarioLogueado');

    if (!userLog) {
        window.location.replace('Login.aspx');
        return;
    }

    let usua = null;

    try {
        usua = JSON.parse(userLog);
    } catch (e) {
        sessionStorage.removeItem('usuarioLogueado');
        window.location.replace('Login.aspx');
        return;
    }

    if (!usua || !usua.IdUsuario) {
        sessionStorage.removeItem('usuarioLogueado');
        window.location.replace('Login.aspx');
        return;
    }

    $(".datoEmail").text(usua.Correo || '');
    $("#lblRolMaster").text(usua.NombreRol || '');

    const rolUser = parseInt(usua.IdRol || 0);

    if (rolUser === 1) {
        $(".menu-adminRol").removeClass("d-none");
    } else {
        $(".menu-adminRol").addClass("d-none");
    }
});

// evento para cerrar sesión
$('#salirsis').on('click', function (e) {
    e.preventDefault();

    $.ajax({
        type: "POST",
        url: "Login.aspx/CerrarSesion",
        data: "{}",
        contentType: "application/json; charset=utf-8",
        dataType: "json"
    }).always(function () {
        sessionStorage.removeItem('usuarioLogueado');
        localStorage.removeItem('usuarioLogueado');
        window.location.replace('Login.aspx');
    });
});

// fin