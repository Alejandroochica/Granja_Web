<?php
// Ruta al archivo de contador
$archivo_contador = 'contador.txt';

// Verificar si el archivo existe
if (file_exists($archivo_contador)) {
    // Leer el contador actual
    $contador = (int)file_get_contents($archivo_contador);
} else {
    // Si no existe, iniciar el contador en 0
    $contador = 0;
}

// Incrementar el contador
$contador++;

// Guardar el nuevo contador en el archivo
file_put_contents($archivo_contador, $contador);

// Mostrar el número de visitas
echo '<h1>Visitas al sitio</h1>';
echo '<p>Esta página ha sido visitada ' . $contador . ' veces.</p>';
?>
