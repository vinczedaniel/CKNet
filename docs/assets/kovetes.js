const CSOMAGOK = {
 "BF-2026-000123": {
  "kod": "BF-2026-000123",
  "felado": "Budapest",
  "cel": "Budapest",
  "meret": "M",
  "allapot": "uton",
  "varhato": "2026-12-11",
  "esemenyek": [
   {
    "idopont": "2026-12-11 07:40",
    "hely": "Budapest-Csepel",
    "leiras": "A futár elindult a csomaggal."
   },
   {
    "idopont": "2026-12-10 19:05",
    "hely": "Budapest-Csepel",
    "leiras": "Válogatva, a holnapi kiszállításra beosztva."
   },
   {
    "idopont": "2026-12-10 14:10",
    "hely": "Budapest-Csepel",
    "leiras": "Beérkezett a csepeli raktárba."
   },
   {
    "idopont": "2026-12-10 08:55",
    "hely": "Budapest",
    "leiras": "A futár átvette a csomagot a feladótól."
   }
  ]
 },
 "BF-2026-000124": {
  "kod": "BF-2026-000124",
  "felado": "Győr",
  "cel": "Budapest",
  "meret": "S",
  "allapot": "kezbesitve",
  "varhato": "2026-12-10",
  "esemenyek": [
   {
    "idopont": "2026-12-10 13:42",
    "hely": "Budapest",
    "leiras": "Kézbesítve. Átvette: Tóth Péter."
   },
   {
    "idopont": "2026-12-10 06:15",
    "hely": "Budapest-Csepel",
    "leiras": "Beérkezett a csepeli raktárba."
   },
   {
    "idopont": "2026-12-09 17:30",
    "hely": "Győr",
    "leiras": "Beérkezett a győri raktárba, Budapestre indul."
   },
   {
    "idopont": "2026-12-09 10:20",
    "hely": "Győr",
    "leiras": "A futár átvette a csomagot a feladótól."
   }
  ]
 },
 "BF-2026-000125": {
  "kod": "BF-2026-000125",
  "felado": "Budapest",
  "cel": "Győr",
  "meret": "L",
  "allapot": "valogatva",
  "varhato": "2026-12-12",
  "esemenyek": [
   {
    "idopont": "2026-12-11 18:20",
    "hely": "Budapest-Csepel",
    "leiras": "Válogatva, a győri járatra rakva."
   },
   {
    "idopont": "2026-12-11 11:05",
    "hely": "Budapest",
    "leiras": "A futár átvette a csomagot a feladótól."
   }
  ]
 },
 "BF-2026-000126": {
  "kod": "BF-2026-000126",
  "felado": "Budapest",
  "cel": "Budapest",
  "meret": "S",
  "allapot": "kezbesitve",
  "varhato": "2026-12-09",
  "esemenyek": [
   {
    "idopont": "2026-12-09 11:12",
    "hely": "Budapest",
    "leiras": "Kézbesítve. Átvette: a portaszolgálat."
   },
   {
    "idopont": "2026-12-08 16:00",
    "hely": "Budapest-Csepel",
    "leiras": "Beérkezett a csepeli raktárba."
   },
   {
    "idopont": "2026-12-08 09:30",
    "hely": "Budapest",
    "leiras": "A futár átvette a csomagot a feladótól."
   }
  ]
 },
 "BF-2026-000127": {
  "kod": "BF-2026-000127",
  "felado": "Győr",
  "cel": "Győr",
  "meret": "XL",
  "allapot": "felveve",
  "varhato": "2026-12-12",
  "esemenyek": [
   {
    "idopont": "2026-12-11 15:45",
    "hely": "Győr",
    "leiras": "A futár átvette a csomagot a feladótól."
   }
  ]
 }
};
const ALLAPOT = {felveve: 'Felvéve', valogatva: 'Raktárban, válogatva', uton: 'Kiszállítás alatt', kezbesitve: 'Kézbesítve', sikertelen: 'Sikertelen kézbesítés'};

function esc(s) {
  return String(s).replace(/[&<>"']/g, c => ({'&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'}[c]));
}

function datum(d) {
  const [ev, ho, nap] = d.split('-');
  return `${ev}. ${ho}. ${nap}.`;
}

function ido(s) {
  const [d, t] = s.split(' ');
  const [, ho, nap] = d.split('-');
  return `${ho}. ${nap}. ${t}`;
}

const beirt = (new URLSearchParams(location.search).get('kod') || '').trim();
const hova = document.getElementById('eredmeny');

if (beirt) {
  document.getElementById('kod').value = beirt;
  document.getElementById('minta').remove();
  const tiszta = beirt.replace(/[^0-9A-Za-z]/g, '').toUpperCase();
  const m = tiszta.match(/^BF(\d{4})(\d{6})$/);
  if (!m) {
    hova.innerHTML = '<p class="figyelem" role="alert">A csomagszám így néz ki: BF-2026-000123.</p>';
  } else {
    const kod = `BF-${m[1]}-${m[2]}`;
    const cs = CSOMAGOK[kod];
    if (!cs) {
      hova.innerHTML = `<p class="figyelem" role="alert">A(z) ${kod} számú csomagot nem találjuk. Ellenőrizze a számot a fuvarlevélen.</p>`;
    } else {
      const sorok = cs.esemenyek.map(e =>
        `<li><time datetime="${esc(e.idopont)}">${ido(e.idopont)}</time><span class="hely">${esc(e.hely)}</span><span>${esc(e.leiras)}</span></li>`).join('');
      hova.innerHTML = `
<section class="eredmeny" aria-live="polite">
  <div class="eredmeny-fej">
    <p class="kod">${cs.kod}</p>
    <p class="allapot allapot-${cs.allapot}">${ALLAPOT[cs.allapot]}</p>
  </div>
  <dl class="adatok">
    <div><dt>Honnan</dt><dd>${esc(cs.felado)}</dd></div>
    <div><dt>Hová</dt><dd>${esc(cs.cel)}</dd></div>
    <div><dt>Méret</dt><dd>${cs.meret}</dd></div>
    <div><dt>${cs.allapot === 'kezbesitve' ? 'Kézbesítve' : 'Várható kézbesítés'}</dt><dd>${cs.varhato ? datum(cs.varhato) : '–'}</dd></div>
  </dl>
  <h2>Mi történt vele eddig</h2>
  <ol class="esemenyek">${sorok}</ol>
</section>`;
    }
  }
}
