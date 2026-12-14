<?php
$cim = 'Csomagkövetés';
require __DIR__ . '/inc/header.php';

$csomag = null;
$esemenyek = [];
$hiba = '';
$beirt = trim($_GET['kod'] ?? '');

if ($beirt !== '') {
    $tiszta = strtoupper(preg_replace('/[^0-9A-Za-z]/', '', $beirt));
    if (preg_match('/^BF(\d{4})(\d{6})$/', $tiszta, $m)) {
        $kod = "BF-{$m[1]}-{$m[2]}";
        try {
            $q = db()->prepare('SELECT * FROM csomagok WHERE kod = ?');
            $q->execute([$kod]);
            $csomag = $q->fetch() ?: null;
            if ($csomag) {
                $q = db()->prepare('SELECT idopont, hely, leiras FROM esemenyek
                                    WHERE kod = ? ORDER BY idopont DESC');
                $q->execute([$kod]);
                $esemenyek = $q->fetchAll();
            } else {
                $hiba = "A(z) {$kod} számú csomagot nem találjuk. Ellenőrizze a számot a fuvarlevélen.";
            }
        } catch (PDOException $ex) {
            $hiba = 'A csomagkövetés most nem érhető el. Próbálja újra pár perc múlva.';
        }
    } else {
        $hiba = 'A csomagszám így néz ki: BF-2026-000123.';
    }
}
?>

<h1>Csomagkövetés</h1>
<?php require __DIR__ . '/inc/kereso.php'; ?>

<?php if ($hiba): ?>
  <p class="figyelem" role="alert"><?= e($hiba) ?></p>
<?php endif; ?>

<?php if ($csomag): ?>
<section class="eredmeny" aria-live="polite">
  <div class="eredmeny-fej">
    <p class="kod"><?= e($csomag['kod']) ?></p>
    <p class="allapot allapot-<?= e($csomag['allapot']) ?>"><?= e(ALLAPOT[$csomag['allapot']]) ?></p>
  </div>
  <dl class="adatok">
    <div><dt>Honnan</dt><dd><?= e($csomag['felado']) ?></dd></div>
    <div><dt>Hová</dt><dd><?= e($csomag['cel']) ?></dd></div>
    <div><dt>Méret</dt><dd><?= e($csomag['meret']) ?></dd></div>
    <div><dt><?= $csomag['allapot'] === 'kezbesitve' ? 'Kézbesítve' : 'Várható kézbesítés' ?></dt>
         <dd><?= $csomag['varhato'] ? e(str_replace('-', '. ', $csomag['varhato'])) . '.' : '–' ?></dd></div>
  </dl>

  <h2>Mi történt vele eddig</h2>
  <ol class="esemenyek">
    <?php foreach ($esemenyek as $ev): ?>
      <li>
        <time datetime="<?= e($ev['idopont']) ?>"><?= e(date('m. d. H:i', strtotime($ev['idopont']))) ?></time>
        <span class="hely"><?= e($ev['hely']) ?></span>
        <span><?= e($ev['leiras']) ?></span>
      </li>
    <?php endforeach; ?>
  </ol>
</section>
<?php elseif ($beirt === ''): ?>
  <p class="halvany">Kipróbálható mintaszámok: BF-2026-000123 – BF-2026-000127.</p>
<?php endif; ?>

<?php require __DIR__ . '/inc/footer.php'; ?>
