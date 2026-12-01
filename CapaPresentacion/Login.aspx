<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="CapaPresentacion.Login" %>

<!DOCTYPE html>

<html lang="es" data-bs-theme="dark" xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <meta name="theme-color" content="#0B0521" />
    <title>Iniciar sesión | Permisos Dg</title>
    <link href="assets/css/bootstrap.min.css" rel="stylesheet" />
    <link href="assets/css/all.min.css" rel="stylesheet" />
    <link href="assets/css/auth.css" rel="stylesheet" />
</head>
<body class="auth-body d-flex align-items-center">
    <main class="container">
        <div class="row justify-content-center">
            <div class="col-12 col-sm-10 col-md-7 col-lg-5 col-xl-4">
                <section class="card auth-card border-0 rounded-4">
                    <div class="card-body">
                        <div class="auth-logo d-flex justify-content-center">
                            <img src="assets/img/dg-ag.png" alt="Logo Dg&amp;Ag" class="auth-logo-img" />
                        </div>

                        <div class="text-center auth-heading">
                            <h1 class="card-title h4 mb-1">Iniciar Sesión</h1>
                            <p class="mb-0">Ingresa tus credenciales para acceder</p>
                        </div>

                        <form id="loginForm" action="Login.aspx" method="post">
                            <div class="auth-field">
                                <label for="correo" class="form-label">Correo electrónico</label>
                                <div class="input-group">
                                    <span class="input-group-text bg-transparent border-end-0 text-body-secondary" aria-hidden="true">
                                        <i class="fa-solid fa-envelope"></i>
                                    </span>
                                    <input type="email" class="form-control border-start-0" id="correo" name="correo"
                                           placeholder="nombre@ejemplo.com" autocomplete="email" required />
                                </div>
                            </div>

                            <div class="auth-field">
                                <label for="contrasena" class="form-label">Contraseña</label>
                                <div class="input-group">
                                    <span class="input-group-text bg-transparent border-end-0 text-body-secondary" aria-hidden="true">
                                        <i class="fa-solid fa-lock"></i>
                                    </span>
                                    <input type="password" class="form-control border-start-0" id="contrasena" name="contrasena"
                                           placeholder="Ingrese su contraseña" autocomplete="current-password" required />
                                    <button type="button" class="btn btn-password-toggle" aria-label="Mostrar contraseña"
                                            aria-controls="contrasena" onclick="alternarContrasena()">
                                        <i class="fa-solid fa-eye" aria-hidden="true"></i>
                                    </button>
                                </div>
                            </div>

                            <div class="d-flex justify-content-between align-items-center auth-options">
                                <div class="form-check">
                                    <input class="form-check-input" type="checkbox" id="recordarme" name="recordarme" />
                                    <label class="form-check-label" for="recordarme">Recordarme</label>
                                </div>
                                <a href="#" class="small">¿Olvidó su contraseña?</a>
                            </div>

                            <button type="submit" class="btn btn-primary w-100">
                                <i class="fa-solid fa-right-to-bracket me-2" aria-hidden="true"></i>
                                Iniciar sesión
                            </button>
                        </form>
                    </div>
                </section>

            </div>
        </div>
    </main>

    <script>
        function alternarContrasena() {
            const campo = document.getElementById('contrasena');
            const boton = document.querySelector('.btn-password-toggle');
            const icono = boton.querySelector('i');
            const mostrar = campo.type === 'password';

            campo.type = mostrar ? 'text' : 'password';
            boton.setAttribute('aria-label', mostrar ? 'Ocultar contraseña' : 'Mostrar contraseña');
            icono.classList.toggle('fa-eye', !mostrar);
            icono.classList.toggle('fa-eye-slash', mostrar);
        }
    </script>
</body>
</html>
