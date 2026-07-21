# Del 1 – Push Docker-image og sett opp Terraform

I denne delen pusher du Docker-imaget ditt til det felles Container Registry, og gjør Terraform klar til bruk.

---

## Steg 1 – Fyll inn terraform.tfvars

Åpne `dag_2/terraform/terraform.tfvars` og fyll inn ditt navn:

```hcl
navn = "<ditt fornavn med små bokstaver>"
```

> Navnet brukes som navn på Container App-en og må kun inneholde små bokstaver og tall.

---

## Steg 2 – Push Docker-imaget

Bygg imaget lokalt eller i Azure og push det til det felles registeret. 
På det første faggruppemøtet gjorde dere det samme, så løsningen er tilsvarende.
En potensiell løsning er også vist under, men prøv gjerne først selv.

<details>
<summary>Løsning</summary>

```bash
# Kjør fra dag_1/ (der Dockerfile ligger)
cd dag_1

NAVN=<ditt navn>
az acr build --registry faggruppeacr --image $NAVN:latest .
```

`az acr build` laster opp koden til Azure, bygger imaget der og pusher det til registeret – ingen lokal Docker nødvendig.

</details>

Verifiser at imaget ligger i registeret:

```bash
az acr repository list --name faggruppeacr -o table
```

---

## Steg 3 – Initialiser Terraform

```bash
cd dag_2/terraform
terraform init
```

`terraform init` laster ned **provideren** – i dette tilfellet `hashicorp/azurerm` – som er Terraform sitt bibliotek for å snakke med Azure. Det er litt som `npm install`, men for infrastruktur. Kjøres bare én gang.

Du skal se: `Terraform has been successfully initialized!`

---

## Steg 4 – Se hva Terraform vil gjøre

```bash
terraform plan
```

`terraform plan` er en tørrkjøring. Terraform leser `.tf`-filene dine, sammenligner med hva som faktisk finnes i Azure, og viser deg hva som må opprettes – uten å gjøre noe. `+` betyr "vil bli opprettet".
Det er alltid lurt å kjøre `terraform plan` før du kjører `terraform apply`, for å se hva som vil skje.
---

Gå videre til [Del 2 – Deploy Container App](../del_2/README.md).
