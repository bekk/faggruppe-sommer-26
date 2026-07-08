# Min Bekk-side 🟢⬛

En liten Vite + React + TypeScript-nettside i Bekk sine farger, pakket i en
Docker-container og klar for **Azure Container Apps**.

Denne guiden viser hvordan **hver deltaker** kan:

1. endre koden så det står sitt eget navn på siden,
2. bygge et Docker-image,
3. pushe imaget til Azure Container Registry (ACR),
4. lage sin egen Container App, og
5. åpne sin helt egen URL i skyen.

> Bekk-fargene er hentet rett fra bekk.no: mørk `#1F1F1F`, signatur-lime
> `#D4FF26`, lys `#F8F8F8` og varm sand `#E1D1C1`. De ligger som CSS-variabler i
> `src/index.css` om du vil justere dem.

---

## Forutsetninger

Vi bruker Mac. Installer **alle** disse med Homebrew:

```bash
brew install node azure-cli colima docker docker-buildx
```

| Formel | Hva det er | Hvorfor |
| --- | --- | --- |
| `node` | Node.js + npm | Bygge/kjøre appen lokalt (`npm run dev`, `npm run build`) |
| `azure-cli` | `az`-kommandoen | ACR-bygg, push og Container App |
| `colima` | Linux-VM som kjører Docker-daemonen | Docker på Mac trenger en Linux-VM (drar inn `lima` automatisk) |
| `docker` | Docker CLI (klienten) | `docker build`, `docker push`, `docker run` |
| `docker-buildx` | buildx-plugin | `--platform linux/amd64` og multi-arch (Spor A) |

> ⚠️ **Bruk Colima – ikke Docker Desktop.** Vi kjører daemonen via `colima`.
> Ikke installer Docker Desktop (`brew install --cask docker`) – det gir et annet
> daemon-oppsett og kan kollidere med colima-konteksten. Har du allerede Docker
> Desktop, la det ligge avslått og sørg for at `docker context` peker på `colima`.

Start Docker-daemonen (én gang per omstart av maskinen):

```bash
colima start
```

Du trenger også tilgang til Azure-abonnementet **faggruppe-sky-sommer26**. Logg
inn i Azure (åpner nettleser) og legg til container-apps-utvidelsen:

```bash
az login
az extension add --name containerapp --upgrade
```

---

## 🛠️ Engangsoppsett (gjøres ÉN gang av arrangøren)

Alle deltakere deler én ressursgruppe, ett container-registry og ett
Container Apps-miljø. Denne delen kjøres bare én gang – deltakerne hopper rett
til [deltaker-stegene](#-deltaker-stegene-gjøres-av-hver-enkelt).

```bash
# Felles navn – del disse med deltakerne
RG=faggruppe-rg
LOC=swedencentral          # nær Norge og god kapasitet. Får du AKSCapacityHeavyUsage,
                           # prøv northeurope eller norwayeast (samme LOC for alle deltakere)
ACR=faggruppeacr           # MÅ være globalt unikt, kun små bokstaver/tall
ENV=faggruppe-env

# Ressursgruppe
az group create --name $RG --location $LOC

# Container Registry (admin slås på så deltakerne enkelt kan pushe/pulle)
az acr create --resource-group $RG --name $ACR --sku Basic --admin-enabled true

# Container Apps-miljø
az containerapp env create --name $ENV --resource-group $RG --location $LOC
```

Del disse tre verdiene med deltakerne: **`RG`**, **`ACR`** og **`ENV`**.

---

## 🚀 Deltaker-stegene (gjøres av hver enkelt)

Sett dine variabler. `NAVN` må være **unikt** (bruk fornavnet ditt med små
bokstaver) – det brukes både som image-navn og app-navn.

```bash
# Fyll inn – de tre første får du av arrangøren
RG=faggruppe-rg
ACR=faggruppeacr
ENV=faggruppe-env

# Ditt eget, unike navn (kun små bokstaver/tall/bindestrek)
NAVN=ola
```

### Steg 1 – Skriv navnet ditt i koden

Åpne `src/App.tsx` og bytt ut verdien i `DITT_NAVN` helt øverst:

```ts
// 👇 Bytt ut med DITT eget navn
const DITT_NAVN = 'Ola Nordmann'
```

Vil du se resultatet lokalt først?

```bash
npm install
npm run dev        # åpne http://localhost:5173
```

### Steg 2 – Bygg Docker-imaget

> ### 🧭 OS vs. arkitektur (les dette!)
> Containeren er **alltid Linux** – base-imagene er Linux, og Docker på Mac
> kjører i en Linux-VM. At du utvikler på Mac gjør *ikke* imaget «Mac-basert».
>
> Det som betyr noe er **CPU-arkitektur**: Apple Silicon (M1/M2/M3) er `arm64`,
> mens Azure Container Apps kjører `amd64`. Bygger du uten `--platform` på en
> M-Mac, får du et arm64-image som feiler i Azure med `exec format error`.
> Derfor bygger vi eksplisitt for `linux/amd64` under.

Velg **ett** av sporene under. Begge gir et `linux/amd64`-image.

**Spor A – bygg lokalt med buildx (det vi gjør på denne workshopen).**
Moderne `docker build` *er* buildx, så du trenger bare `--platform` for å tvinge
riktig arkitektur (kjører via QEMU-emulering på Mac):

```bash
docker buildx build --platform linux/amd64 -t $ACR.azurecr.io/$NAVN:latest .
```

Bygg et image for din egen maskin og kjør det – siden svarer på http://localhost:8080:

```bash
docker buildx build -t $NAVN:local --load .
docker run --rm -p 8080:8080 $NAVN:local
```

**Spor B – bygg i skyen (alternativ, maskin-agnostisk).**

**IKKE GJØR DEN, BARE FOR Å VISE**

`az acr build` bygger imaget i Azure (alltid riktig `amd64`) og pusher det i
samme slengen. Da slipper du lokal Docker helt, og **Steg 3 er allerede gjort**
– hopp rett til Steg 4.

```bash
az acr build --registry $ACR --image $NAVN:latest .
```

### Steg 3 – Push imaget til ACR

_(Kun for Spor A / lokal bygg. Brukte du Spor B / `az acr build`, er dette allerede gjort.)_

```bash
az acr login --name $ACR
docker push $ACR.azurecr.io/$NAVN:latest
```

> 💡 **Ett image som funker overalt (multi-arch):** vil du ha ett image som
> kjører native både lokalt (arm64) og i Azure (amd64), bygg for begge og push
> direkte. Multi-plattform krever en `docker-container`-builder:
>
> ```bash
> docker buildx create --use --name multiarch   # kjøres én gang
> az acr login --name $ACR
> docker buildx build --platform linux/amd64,linux/arm64 \
>   -t $ACR.azurecr.io/$NAVN:latest --push .
> ```

### Steg 4 – Lag din egen Container App

```bash
az containerapp create \
  --name bekk-$NAVN \
  --resource-group $RG \
  --environment $ENV \
  --image $ACR.azurecr.io/$NAVN:latest \
  --registry-server $ACR.azurecr.io \
  --ingress external \
  --target-port 8080 \
  --query properties.configuration.ingress.fqdn -o tsv
```

- `--ingress external` gjør siden tilgjengelig på internett.
- `--target-port 8080` peker på porten nginx lytter på inne i containeren.

### Steg 5 – Se nettsiden din 🎉

Kommandoen i steg 4 skriver ut en adresse (FQDN), for eksempel:

```
bekk-ola.victoriousfield-abc123.swedencentral.azurecontainerapps.io
```

Åpne `https://<den-adressen>` i nettleseren – der er din egen Bekk-side!

Fant du ikke URL-en igjen? Hent den når som helst med:

```bash
az containerapp show --name bekk-$NAVN --resource-group $RG \
  --query properties.configuration.ingress.fqdn -o tsv
```

---

## 🔁 Oppdatere siden senere

Endret du koden? Bygg og push ny versjon (Spor A – lokalt), og rull ut:

```bash
# Bygg + push (Spor A – lokalt med buildx)
docker buildx build --platform linux/amd64 -t $ACR.azurecr.io/$NAVN:latest --push .
# ...eller i skyen (Spor B): az acr build --registry $ACR --image $NAVN:latest .

# Rull ut den nye versjonen
az containerapp update --name bekk-$NAVN --resource-group $RG \
  --image $ACR.azurecr.io/$NAVN:latest
```

## 🧹 Opprydding

Sletter du container-appen din:

```bash
az containerapp delete --name bekk-$NAVN --resource-group $RG --yes
```

Arrangøren kan fjerne **alt** (registry, miljø og alle apper) til slutt:

```bash
az group delete --name faggruppe-rg --yes --no-wait
```

---

## Prosjektstruktur

```
Dockerfile        Multi-stage build: Node bygger → nginx serverer (port 8080)
nginx.conf        Statisk servering + SPA-fallback + caching
.dockerignore     Holder node_modules/dist ute av build-konteksten
src/App.tsx       Nettsiden – her endrer du DITT_NAVN
src/App.css       Stiler for siden
src/index.css     Bekk-fargepaletten som CSS-variabler
```

---

## 🌐 Bonus: peke ditt eget domene på siden

`azurecontainerapps.io`-adressen funker fint, men du kan legge ditt eget domene
oppå – f.eks. `min.dittnavn.no`. Azure gir deg gratis, automatisk fornyet
TLS-sertifikat (HTTPS) på kjøpet.

Hent først de tre verdiene du trenger:

```bash
# 1. Container App-adressen (målet for CNAME)
az containerapp show -n bekk-$NAVN -g $RG \
  --query properties.configuration.ingress.fqdn -o tsv

# 2. Verifiserings-ID (bevis på at du eier domenet)
az containerapp show -n bekk-$NAVN -g $RG \
  --query properties.customDomainVerificationId -o tsv

# 3. Statisk IP for miljøet (kun nødvendig for apex/rot-domene)
az containerapp env show -n $ENV -g $RG --query properties.staticIp -o tsv
```

**Eier du et `.no`-domene?** `.no` administreres av Norid, men selve
DNS-oppsettet gjør du hos registraren din (Domeneshop, One.com, Domainname.no
o.l.) – akkurat samme framgangsmåte som ethvert annet domene. Gå til DNS-panelet
og legg inn:

- **Underdomene** (anbefalt, f.eks. `min.dittnavn.no`):
  - `CNAME`  `min`  →  `bekk-…​.swedencentral.azurecontainerapps.io` (verdi 1)
  - `TXT`  `asuid.min`  →  verifiserings-ID-en (verdi 2)
- **Rot-domenet** (`dittnavn.no`): DNS tillater ikke CNAME på apex, så bruk:
  - `A`  `@`  →  den statiske IP-en (verdi 3)
  - `TXT`  `asuid`  →  verifiserings-ID-en (verdi 2)

Når DNS-oppslaget har spredd seg (kan ta minutter til et par timer), bind
domenet til appen med et gratis managed-sertifikat:

```bash
az containerapp hostname bind \
  --hostname min.dittnavn.no \
  --name bekk-$NAVN --resource-group $RG \
  --environment $ENV --validation-method CNAME
```

Etterpå svarer siden din på `https://min.dittnavn.no`. 🎉
