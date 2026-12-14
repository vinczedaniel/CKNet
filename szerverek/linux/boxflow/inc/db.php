<?php
function db(): PDO {
    static $pdo = null;
    if ($pdo === null) {
        $pdo = new PDO(
            'mysql:host=localhost;dbname=boxflow;charset=utf8mb4',
            'boxflow_web',
            'BoxFlow!Web26',
            [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
             PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC]
        );
    }
    return $pdo;
}

function e(?string $s): string {
    return htmlspecialchars($s ?? '', ENT_QUOTES, 'UTF-8');
}

const ALLAPOT = [
    'felveve'    => 'Felvéve',
    'valogatva'  => 'Raktárban, válogatva',
    'uton'       => 'Kiszállítás alatt',
    'kezbesitve' => 'Kézbesítve',
    'sikertelen' => 'Sikertelen kézbesítés',
];
