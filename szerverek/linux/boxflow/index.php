<?php $cim = 'Főoldal'; require __DIR__ . '/inc/header.php'; ?>

<section class="nyito">
  <div>
    <h1>Hol tart a csomagja?</h1>
    <p class="bevezeto">Írja be a fuvarlevélen lévő csomagszámot. A futárok minden átadás után
       frissítik az állapotot, így itt mindig az utolsó lépést látja.</p>
  </div>
  <?php require __DIR__ . '/inc/kereso.php'; ?>
</section>

<section class="ut">
  <h2>Így jut el a csomag</h2>
  <ol>
    <li><strong>Felvétel.</strong> A futár elviszi Öntől, vagy leadja az ügyfélpultunkon.
        A 16 óráig felvett csomag aznap elindul.</li>
    <li><strong>Válogatás.</strong> Este a csepeli raktárban cél szerint szétválogatjuk.</li>
    <li><strong>Kiszállítás.</strong> Budapesten a csepeli, Nyugat-Dunántúlon a győri futárok viszik ki.</li>
    <li><strong>Kézbesítés.</strong> A futár egy órával előtte SMS-t küld.</li>
  </ol>
</section>

<section class="ketto">
  <div>
    <h2>Magánszemélyeknek</h2>
    <p>Csomagfeladás 1 490 Ft-tól, regisztráció nélkül. A díjat a futárnál kártyával is kifizetheti.</p>
    <p><a href="arak.php">Árak megtekintése</a></p>
  </div>
  <div>
    <h2>Cégeknek</h2>
    <p>Napi felvétel fix időpontban, havi számla, saját ügyintéző. Nagyobb mennyiségre egyedi árat adunk.</p>
    <p><a href="kapcsolat.php">Ajánlatot kérek</a></p>
  </div>
</section>

<?php require __DIR__ . '/inc/footer.php'; ?>
