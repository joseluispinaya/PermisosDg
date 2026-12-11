<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="CapaPresentacion.Default" %>

<!DOCTYPE html>

<html lang="es">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Permisos NNA — Iniciando Sistema</title>
    <link rel="shortcut icon" href="assets/img/favicon.ico" />

    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }

        body {
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            background: radial-gradient(circle at top, #180d42 0%, #0B0521 65%);
            font-family: 'Segoe UI', system-ui, -apple-system, sans-serif;
            color: #f8fafc;
            overflow: hidden;
        }

        .splash-card {
            text-align: center;
            padding: 2.5rem 2rem;
            width: 90%;
            max-width: 400px;
            background: rgba(21, 11, 62, 0.72);
            border: 1px solid rgba(255, 255, 255, 0.1);
            border-top: 4px solid #0d6efd;
            border-radius: 1.25rem;
            box-shadow: 0 1.5rem 3.5rem rgba(0, 0, 0, 0.55);
            backdrop-filter: blur(10px);
            animation: fadeInUp 0.6s ease-out;
        }

        /* Contenedor del logo con anillo giratorio neón */
        .logo-wrapper {
            position: relative;
            width: 118px;
            height: 118px;
            margin: 0 auto 1.5rem;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .logo-ring {
            position: absolute;
            inset: 0;
            border-radius: 50%;
            border: 3px solid rgba(56, 189, 248, 0.15);
            border-top-color: #0d6efd;
            border-right-color: #38bdf8;
            box-shadow: 0 0 20px rgba(13, 110, 253, 0.35);
            animation: spin 1.1s linear infinite;
        }

        .logo-circle {
            width: 96px;
            height: 96px;
            border-radius: 50%;
            background-color: #ffffff;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 10px;
            box-shadow: 0 0.5rem 1.25rem rgba(0, 0, 0, 0.35);
        }

            .logo-circle img {
                width: 100%;
                height: 100%;
                object-fit: contain;
            }

        .app-title {
            font-size: 1.35rem;
            font-weight: 700;
            letter-spacing: 0.4px;
            margin-bottom: 0.25rem;
            color: #ffffff;
        }

        .app-subtitle {
            font-size: 0.82rem;
            color: #94a3b8;
            margin-bottom: 1.75rem;
            line-height: 1.4;
        }

        /* Barra de progreso */
        .progress-track {
            width: 100%;
            height: 6px;
            background: rgba(255, 255, 255, 0.1);
            border-radius: 999px;
            overflow: hidden;
            margin-bottom: 0.85rem;
        }

        .progress-fill {
            height: 100%;
            width: 0%;
            border-radius: 999px;
            background: linear-gradient(90deg, #0d6efd, #38bdf8);
            box-shadow: 0 0 10px rgba(56, 189, 248, 0.6);
            animation: loadProgress 2.4s ease-in-out forwards;
        }

        .status-text {
            font-size: 0.8rem;
            color: #cbd5e1;
            min-height: 1.2em;
            letter-spacing: 0.2px;
        }

        @keyframes spin {
            to {
                transform: rotate(360deg);
            }
        }

        @keyframes loadProgress {
            0% {
                width: 0%;
            }

            45% {
                width: 55%;
            }

            85% {
                width: 88%;
            }

            100% {
                width: 100%;
            }
        }

        @keyframes fadeInUp {
            from {
                opacity: 0;
                transform: translateY(14px);
            }

            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
    </style>
</head>
<body>
    <div class="splash-card">
        <div class="logo-wrapper">
            <div class="logo-ring"></div>
            <div class="logo-circle">
                <img src="assets/img/dg-ag.png" alt="Logo DG&AG" />
            </div>
        </div>

        <h1 class="app-title">Permisos NNA</h1>
        <p class="app-subtitle">
            Dirección de Género y Asuntos Generacionales<br />
            DNA — Riberalta
        </p>

        <div class="progress-track">
            <div class="progress-fill"></div>
        </div>
        <div class="status-text" id="lblEstadoCarga">Iniciando sistema...</div>
    </div>

    <script>
        (function () {
            const lblEstado = document.getElementById('lblEstadoCarga');

            setTimeout(function () {
                lblEstado.textContent = 'Cargando entorno de acceso...';
            }, 900);

            setTimeout(function () {
                lblEstado.textContent = 'Redirigiendo al inicio de sesión...';
            }, 1800);

            setTimeout(function () {
                window.location.replace('Login.aspx');
            }, 2500);
        })();
    </script>
</body>
</html>
