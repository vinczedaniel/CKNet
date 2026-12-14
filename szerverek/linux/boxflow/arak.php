<?php $cim = 'Árak'; require __DIR__ . '/inc/header.php'; ?>

<h1>Árak</h1>
<p class="bevezeto">Bruttó árak egy csomagra, a méret és a súly közül a nagyobb számít.</p>

<table class="tabla">
  <thead>
    <tr><th>Méret</th><th>Legfeljebb</th><th>Legnagyobb méret</th><th class="szam">Ár</th></tr>
  </thead>
  <tbody>
    <tr><td><b>S</b> – kis doboz</td><td>2 kg</td><td>40 × 30 × 20 cm</td><td class="szam">1 490 Ft</td></tr>
    <tr><td><b>M</b> – közepes doboz</td><td>5 kg</td><td>60 × 40 × 30 cm</td><td class="szam">1 990 Ft</td></tr>
    <tr><td><b>L</b> – nagy doboz</td><td>10 kg</td><td>80 × 50 × 40 cm</td><td class="szam">2 690 Ft</td></tr>
    <tr><td><b>XL</b> – extra nagy</td><td>30 kg</td><td>120 × 60 × 60 cm</td><td class="szam">4 290 Ft</td></tr>
  </tbody>
</table>

<h2>Kiegészítők</h2>
<table class="tabla">
  <tbody>
    <tr><td>Szombati kézbesítés</td><td class="szam">390 Ft</td></tr>
    <tr><td>Utánvét kezelése</td><td class="szam">390 Ft</td></tr>
    <tr><td>Értékbiztosítás 500 000 Ft-ig</td><td class="szam">az érték 1%-a, legalább 490 Ft</td></tr>
  </tbody>
</table>

<p class="halvany">Céges ügyfeleknek havi mennyiség alapján egyedi árat adunk: <a href="kapcsolat.php">ajánlatkérés</a>.</p>

<?php require __DIR__ . '/inc/footer.php'; ?>
