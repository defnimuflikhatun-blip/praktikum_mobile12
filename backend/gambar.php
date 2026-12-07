<?php
header('Access-Control-Allow-Origin: *');
$file = basename($_GET['file'] ?? '');
$path = __DIR__ . '/foto/' . $file;

if ($file !== '' && file_exists($path)) {
    header('Content-Type: image/jpeg');
    readfile($path);
    exit;
}
http_response_code(404);