# CKNet Kft. – BoxFlow Kft. vizsgaremek

BMSZC Pataky István Híradásipari és Informatikai Technikum, 2026/2027  
Készítette: **Kozári Levente, Vincze Dániel** (CKNet Kft.)  
Konzulens: Matuszczak Róbert

A BoxFlow Kft. budapesti futárcég, három telephellyel:

| # | Telephely | Címtartomány | Röviden |
|---|-----------|--------------|---------|
| 1 | Budapest – központ | 10.1.0.0/16 | ASA tűzfal két kábellel, 2× L3 kapcsoló (HSRP, PAgP), szerverek |
| 2 | Budapest-Csepel – raktár és kiszállítás | 10.3.0.0/16 | 1 router, statikus routing, futár VLAN ACL-lel elkülönítve |
| 3 | Győr – raktár és kiszállítás | 10.2.0.0/16 | 2 router, 2 internetvonal, OSPF, LACP, WiFi, valós eszközökön is |

A telephelyek között full mesh IPsec VPN van.

Weboldal: **https://vinczedaniel.github.io/CKNet/**

## Tartalom

```
konfiguraciok/
  00_internet/    ISP router
  1_budapest/     BP-R1, BP-FW (ASA), BP-MLS1, BP-MLS2, BP-SW1..SW3
  2_csepel/       CS-R1, CS-SW1..SW3
  3_gyor/         GY-R1, GY-R2, GY-SW1..SW3
automatizalas/
  halozat_automatizalas.py   Python + Netmiko: mentés, VLAN-kiküldés, ellenőrzés
szerverek/
  windows/        win_01..win_05.ps1 – szerepkörök, AD, megosztások, DHCP, DNS, GPO, mentés
  linux/          linux_01_webszerver.sh, linux_02_mentes.sh – Nginx, PHP, MariaDB, HTTPS, mentés
    boxflow/      a csomagkövető weboldal (PHP + MariaDB)
docs/             a weboldal GitHub Pages-en futó változata
CKNet.pkt         Packet Tracer-fájl (8.2.2)
CKNet_topologia.drawio, CKNet_topologia.png   logikai ábra
```

## Telepítés

- A konfigurációk konzolon, globális konfigurációs módban egyben beilleszthetők.
- A 2911-es routereken előtte a security licencet be kell kapcsolni:
  `license boot module c2900 technology-package securityk9`, majd `write` és `reload`.
- Windows Serveren a szkriptek rendszergazdai PowerShellből, sorrendben futnak.
- Ubuntun: `sudo bash linux_01_webszerver.sh`, a `boxflow` mappa a szkript mellett legyen.

## Packet Tracer

- Megnyitás után kb. 1 percet kell várni, amíg a feszítőfa és a VPN felépül. Ha egy gép 169.254-es címet kapott, `ipconfig /renew`.
- Ha az ASA egyik belső kábele kiesik, majd visszajön, és a kapcsolat nem áll vissza, az ASA-n `clear arp` kell.

Mintacsomagszámok a csomagkövetéshez: BF-2026-000123 – BF-2026-000127.
