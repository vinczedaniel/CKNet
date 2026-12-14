<form class="cimke" action="kovetes.php" method="get">
  <div class="cimke-fej">
    <span>BoxFlow</span>
    <span>csomagszám</span>
  </div>
  <label for="kod" class="rejtett">Csomagszám</label>
  <input id="kod" name="kod" class="kod-mezo" value="<?= e($_GET['kod'] ?? '') ?>"
         placeholder="BF-2026-000123" autocomplete="off" spellcheck="false"
         pattern="[Bb][Ff]-?\d{4}-?\d{6}" required>
  <div class="cimke-lab">
    <span class="vonalkod" aria-hidden="true"></span>
    <button type="submit">Keresés</button>
  </div>
</form>
