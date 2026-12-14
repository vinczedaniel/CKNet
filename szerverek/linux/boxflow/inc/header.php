<?php
require_once __DIR__ . '/db.php';
$menu = [
    'index.php'          => 'Főoldal',
    'kovetes.php'        => 'Csomagkövetés',
    'szolgaltatasok.php' => 'Szolgáltatások',
    'arak.php'           => 'Árak',
    'telephelyek.php'    => 'Telephelyek',
    'kapcsolat.php'      => 'Kapcsolat',
];
$aktiv = basename($_SERVER['SCRIPT_NAME']);
?><!DOCTYPE html>
<html lang="hu">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title><?= e($cim ?? 'BoxFlow') ?> – BoxFlow</title>
<link rel="stylesheet" href="assets/style.css">
</head>
<body>
<header class="fejlec">
  <div class="keret fejlec-sor">
    <a class="logo" href="index.php">BoxFlow</a>
    <nav aria-label="Fő menü">
      <?php foreach ($menu as $fajl => $nev): ?>
        <a href="<?= $fajl ?>"<?= $fajl === $aktiv ? ' aria-current="page"' : '' ?>><?= $nev ?></a>
      <?php endforeach; ?>
    </nav>
  </div>
</header>
<main class="keret">
