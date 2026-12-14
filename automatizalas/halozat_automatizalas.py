#!/usr/bin/env python3
"""
BoxFlow Kft. – programozott hálózatkonfiguráció (Netmiko)
=========================================================
Feladat:
  1. Minden eszköz futó konfigurációjának automatikus mentése (dátumozott fájlba)
  2. Egységes VLAN-készlet kiküldése a győri (fizikai) switchekre
  3. Gyors ellenőrzés: HSRP, EtherChannel, OSPF szomszédok lekérdezése

Futtatás az IT VLAN-ból (10.1.30.0/24), mert az SSH csak onnan engedélyezett.
Telepítés: pip install netmiko
Használat: python3 halozat_automatizalas.py backup
            python3 halozat_automatizalas.py vlan
            python3 halozat_automatizalas.py check
"""
import sys
import getpass
from datetime import datetime
from pathlib import Path

from netmiko import ConnectHandler

FELHASZNALO = "admin"
ENABLE_JELSZO = ""

ESZKOZOK = {
    "BP-R1": "10.1.254.1",
    "BP-MLS1": "10.1.99.2",
    "BP-MLS2": "10.1.99.3",
    "GY-R1": "10.2.99.2",
    "GY-R2": "10.2.99.3",
    "GY-SW1": "10.2.99.11",
    "GY-SW2": "10.2.99.12",
    "GY-SW3": "10.2.99.13",
    "CS-R1": "10.3.99.1",
}

GYOR_SWITCHEK = ["GY-SW1", "GY-SW2", "GY-SW3"]

GYOR_VLANOK = {
    10: "RAKTAR",
    20: "IRODA",
    30: "WIFI",
    99: "MGMT",
    999: "NATIV",
}

ELLENORZO_PARANCSOK = {
    "router": ["show standby brief", "show ip ospf neighbor", "show ip route ospf"],
    "switch": ["show etherchannel summary", "show spanning-tree summary", "show vlan brief"],
}

def kapcsolat(ip: str, jelszo: str):
    return ConnectHandler(
        device_type="cisco_ios",
        host=ip,
        username=FELHASZNALO,
        password=jelszo,
        secret=ENABLE_JELSZO,
        timeout=15,
    )

def mentes(jelszo: str) -> None:
    mappa = Path("config_mentesek") / datetime.now().strftime("%Y-%m-%d_%H%M")
    mappa.mkdir(parents=True, exist_ok=True)
    for nev, ip in ESZKOZOK.items():
        try:
             with kapcsolat(ip, jelszo) as conn:
                 conn.enable()
                 konfig = conn.send_command("show running-config")
             (mappa / f"{nev}.txt").write_text(konfig, encoding="utf-8")
             print(f"[OK]   {nev:8} mentve")
        except Exception as hiba:
             print(f"[HIBA] {nev:8} {hiba}")
    print(f"Mentések helye: {mappa.resolve()}")

def vlan_kikuldes(jelszo: str) -> None:
    parancsok = []
    for vid, nev in GYOR_VLANOK.items():
        parancsok += [f"vlan {vid}", f" name {nev}"]
    for nev in GYOR_SWITCHEK:
        with kapcsolat(ESZKOZOK[nev], jelszo) as conn:
            conn.enable()
            conn.send_config_set(parancsok)
            conn.save_config()
            print(f"[OK]   {nev}: {len(GYOR_VLANOK)} VLAN beállítva")

def ellenorzes(jelszo: str) -> None:
    for nev, ip in ESZKOZOK.items():
        tipus = "switch" if "SW" in nev else "router"
        with kapcsolat(ip, jelszo) as conn:
            conn.enable()
            print(f"\n===== {nev} =====")
            for parancs in ELLENORZO_PARANCSOK[tipus]:
                print(f"--- {parancs}")
                print(conn.send_command(parancs))

if __name__ == "__main__":
    muveletek = {"backup": mentes, "vlan": vlan_kikuldes, "check": ellenorzes}
    if len(sys.argv) != 2 or sys.argv[1] not in muveletek:
        print(__doc__)
        sys.exit(1)
    ssh_jelszo = getpass.getpass("SSH jelszó (admin): ")
    ENABLE_JELSZO = getpass.getpass("Enable jelszó: ")
    muveletek[sys.argv[1]](ssh_jelszo)
