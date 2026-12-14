<?php
$cim = 'Kapcsolat';
require __DIR__ . '/inc/header.php';

$hibak = [];
$kesz = false;
$adat = ['nev' => '', 'email' => '', 'csomagkod' => '', 'uzenet' => ''];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    foreach ($adat as $k => $_) {
        $adat[$k] = trim($_POST[$k] ?? '');
    }
    if ($adat['nev'] === '')                                  $hibak['nev'] = 'Adja meg a nevét.';
    if (!filter_var($adat['email'], FILTER_VALIDATE_EMAIL))   $hibak['email'] = 'Ez nem érvényes e-mail-cím.';
    if (mb_strlen($adat['uzenet']) < 10)                      $hibak['uzenet'] = 'Írjon legalább egy mondatot.';

    if (!$hibak) {
        try {
            $q = db()->prepare('INSERT INTO uzenetek (nev, email, csomagkod, uzenet) VALUES (?, ?, ?, ?)');
            $q->execute([$adat['nev'], $adat['email'], $adat['csomagkod'] ?: null, $adat['uzenet']]);
            $kesz = true;
        } catch (PDOException $ex) {
            $hibak['mentes'] = 'Az üzenetet most nem tudtuk elmenteni. Hívjon minket telefonon.';
        }
    }
}
?>

<h1>Kapcsolat</h1>

<div class="ketto">
  <section>
    <p class="bevezeto">Ha elveszett vagy sérült a csomag, írja meg a csomagszámot is,
       így gyorsabban utánanézünk. Egy munkanapon belül válaszolunk.</p>
    <dl class="adatok egyoszlop">
      <div><dt>Telefon</dt><dd><a href="tel:+3615550140">+36 1 555 0140</a><br>hétköznap 8 és 18 óra között</dd></div>
      <div><dt>E-mail</dt><dd><a href="mailto:ugyfelszolgalat@boxflow.hu">ugyfelszolgalat@boxflow.hu</a></dd></div>
      <div><dt>Céges ajánlat</dt><dd><a href="mailto:ertekesites@boxflow.hu">ertekesites@boxflow.hu</a></dd></div>
    </dl>
  </section>

  <section>
    <?php if ($kesz): ?>
      <p class="siker" role="status">Megkaptuk az üzenetét, egy munkanapon belül válaszolunk
        a(z) <?= e($adat['email']) ?> címre.</p>
    <?php else: ?>
      <?php if (isset($hibak['mentes'])): ?><p class="figyelem" role="alert"><?= e($hibak['mentes']) ?></p><?php endif; ?>
      <form class="urlap" method="post" novalidate>
        <label>Név
          <input name="nev" value="<?= e($adat['nev']) ?>" autocomplete="name" required>
          <?php if (isset($hibak['nev'])): ?><span class="hiba"><?= e($hibak['nev']) ?></span><?php endif; ?>
        </label>
        <label>E-mail
          <input name="email" type="email" value="<?= e($adat['email']) ?>" autocomplete="email" required>
          <?php if (isset($hibak['email'])): ?><span class="hiba"><?= e($hibak['email']) ?></span><?php endif; ?>
        </label>
        <label>Csomagszám <span class="halvany">(ha van)</span>
          <input name="csomagkod" value="<?= e($adat['csomagkod']) ?>" class="kod-kicsi" placeholder="BF-2026-000123">
        </label>
        <label>Üzenet
          <textarea name="uzenet" rows="6" required><?= e($adat['uzenet']) ?></textarea>
          <?php if (isset($hibak['uzenet'])): ?><span class="hiba"><?= e($hibak['uzenet']) ?></span><?php endif; ?>
        </label>
        <button type="submit">Üzenet küldése</button>
      </form>
    <?php endif; ?>
  </section>
</div>

<?php require __DIR__ . '/inc/footer.php'; ?>
