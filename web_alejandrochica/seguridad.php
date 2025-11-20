<?php
if (!defined('APP_RUNNING')) {
    die("Acceso no permitido");
}

function limpiarEntrada(&$entrada) {
    foreach ($entrada as $clave => $valor) {
        if (is_array($valor)) {
            limpiarEntrada($valor);
        } else {
            $valor_limpio = trim($valor);
            $valor_limpio = strip_tags($valor_limpio);
            $valor_limpio = htmlspecialchars($valor_limpio, ENT_QUOTES, 'UTF-8');

            $patrones_sql = [
                '/(\%27)|(\')|(\-\-)|(\%23)|(#)/i',
                '/\b(select|insert|update|delete|drop|union)\b/i',
                '/(\%3D)|(=)/i',
                '/(\bOR\b|\bAND\b)[^\w]/i',
            ];

            foreach ($patrones_sql as $patron) {
                if (preg_match($patron, $valor_limpio)) {
                    error_log("Intento de inyección detectado en: $clave Valor: $valor_limpio");
                    header("HTTP/1.1 400 Bad Request");
                    echo "⚠ Entrada bloqueada por seguridad.";
                    exit;
                }
            }

            $entrada[$clave] = $valor_limpio;
        }
    }
}

limpiarEntrada($_GET);
limpiarEntrada($_POST);
limpiarEntrada($_REQUEST);
