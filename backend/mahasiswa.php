<?php
declare(strict_types=1);
require_once __DIR__ . '/config.php';

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

function jawab(int $kode, mixed $data = null): never {
    http_response_code($kode);
    if ($data !== null) {
        echo json_encode($data, JSON_UNESCAPED_UNICODE);
    }
    exit;
}

function bodyJson(): array {
    $raw = file_get_contents('php://input');
    $data = json_decode($raw, true);
    if (!is_array($data)) jawab(400, ['error' => 'Format JSON tidak valid']);
    return $data;
}

$method = $_SERVER['REQUEST_METHOD'];
$id = isset($_GET['id']) ? (int)$_GET['id'] : null;

try {
    $pdo = database();

    if ($method === 'GET') {
        $rows = $pdo->query('SELECT * FROM mahasiswa ORDER BY id DESC')->fetchAll();
        jawab(200, $rows);
    }

    if ($method === 'POST') {
        $d = bodyJson();
        $stmt = $pdo->prepare('INSERT INTO mahasiswa (nim, nama, prodi, fakultas, angkatan, foto_url) VALUES (?, ?, ?, ?, ?, ?)');
        $stmt->execute([
            trim((string)($d['nim'] ?? '')),
            trim((string)($d['nama'] ?? '')),
            trim((string)($d['prodi'] ?? '')),
            trim((string)($d['fakultas'] ?? '')),
            (int)($d['angkatan'] ?? 2024),
            trim((string)($d['foto_url'] ?? ''))
        ]);
        jawab(201, ['id' => (int)$pdo->lastInsertId()]);
    }

    if ($method === 'PUT') {
        if (!$id) jawab(400, ['error' => 'ID wajib disertakan']);
        $d = bodyJson();
        $stmt = $pdo->prepare('UPDATE mahasiswa SET nim=?, nama=?, prodi=?, fakultas=?, angkatan=?, foto_url=? WHERE id=?');
        $stmt->execute([
            trim((string)($d['nim'] ?? '')),
            trim((string)($d['nama'] ?? '')),
            trim((string)($d['prodi'] ?? '')),
            trim((string)($d['fakultas'] ?? '')),
            (int)($d['angkatan'] ?? 2024),
            trim((string)($d['foto_url'] ?? '')),
            $id
        ]);
        jawab(200, ['status' => 'Berhasil diperbarui']);
    }

    if ($method === 'DELETE') {
        if (!$id) jawab(400, ['error' => 'ID wajib disertakan']);
        $stmt = $pdo->prepare('DELETE FROM mahasiswa WHERE id=?');
        $stmt->execute([$id]);
        if ($stmt->rowCount() === 0) jawab(404, ['error' => 'Data tidak ditemukan']);
        jawab(204);
    }

    jawab(405, ['error' => 'Method tidak didukung']);
} catch (PDOException $e) {
    if (($e->errorInfo[1] ?? null) === 1062) {
        jawab(409, ['error' => 'NIM sudah terdaftar']);
    }
    jawab(500, ['error' => 'Kesalahan database: ' . $e->getMessage()]);
}