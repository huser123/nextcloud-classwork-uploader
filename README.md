## `README.md`

# Dolgozat Feltöltő Script (Nextcloud)

Ez a kis Bash script arra szolgál, hogy a diákok egyszerűen be tudják adni a vizsgamunkájukat **Nextcloudon keresztül**.  
A script a diák **munkamappáját** tömöríti, a diák nevét és osztályát normalizálja, majd feltölti a csomagot a tanár Nextcloud fiókjába.

## Fő jellemzők

- **Automatikus név-normalizálás**: ékezetek eltávolítása, szóközök helyett aláhúzás.  
- **Időbélyeges fájlnév**: minden beadás külön fájlként megmarad (pl. `13A_Kovacs_Andras_Peter_20250921_101045.tar.gz`).  
- **Egyszerű használat**: a diák csak elindítja a scriptet, beírja a nevét és osztályát.  
- **Nextcloud WebDAV feltöltés**: nem kell böngészőt nyitni, a fájl közvetlenül a megfelelő mappába kerül.  

## Követelmények

- Linux (Debian, Ubuntu, Fedora, stb.)
- Telepített parancsok: `bash`, `curl`, `tar`, `sed`

## Beállítás

A script elején ki kell tölteni a Nextcloud adatokat:

```bash
NC_USER="NC_USER"     # Nextcloud felhasználó
NC_PASS="NC_PASS"     # Nextcloud app-jelszó
BASE_URL="https://NC_URL/remote.php/dav/files/${NC_USER}/vizsga_beadasok"
```

* A jelszóhoz **App password**-ot érdemes használni (Nextcloud → Beállítások → Biztonság → App passwords).
* A `vizsga_beadasok` mappát a Nextcloudban előre létre kell hozni (vagy a script automatikusan létrehozza).

## Használat

1. Másold a `dolgozat.sh` scriptet a diák munkamappájába.
2. Engedélyezd futtathatónak:

   ```bash
   chmod +x dolgozat.sh
   ```
3. Futtasd:

   ```bash
   ./dolgozat.sh
   ```
4. A script bekéri a diák nevét és osztályát:

   ```
   Diák neve: Kovács András Péter
   Osztály (pl. 13A): 13A
   ```
5. A kimenet például így néz ki:

   ```
   📦 Csomag kész: /tmp/13A_Kovacs_Andras_Peter_20250921_101045.tar.gz
   ✅ Feltöltve: https://NC_URL/remote.php/dav/files/NC_USER/vizsga_beadasok/13A/13A_Kovacs_Andras_Peter_20250921_101045.tar.gz
   ```

## Fájlnév struktúra

A feltöltött fájl neve mindig a következő formátumot követi:

```
<OSZTALY>_<Vezeteknev>_<Keresztnevek>_<ÉvHónapNap_ÓraPercMásodperc>.tar.gz
```

Példa:

```
13A_Kovacs_Andras_Peter_20250921_101045.tar.gz
```

## Licenc

GNU License
