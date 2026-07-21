# Del 2 – Deploy Container App

Nå som imaget ligger i registeret skal du opprette en **Container App** med Terraform.

---

## Steg 1 – Forstå koden

Åpne `dag_2/terraform/container_app.tf`. Der ser du to typer blokker:

- **`data`-blokker** henter informasjon om ressurser som allerede finnes i Azure (registeret og Container Apps-miljøet), uten å opprette noe nytt.
Den "eksporterer" også verdier som kan brukes av andre blokker.
- **`resource`-blokken** beskriver Container App-en du vil opprette.

Finn dokumentasjonen for `azurerm_container_app` i [Terraform Registry](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs) og se hvilke felter som finnes.

---

## Steg 2 – Deploy
Før man får til å deploye mangler det to argument for `azurerm_container_app`-ressursen.
Les i dokumentasjonen ovenfor og forsøk å finne ut hvilke verdier som skal settes, eller spør om du ikke skjønner bæret :)

```bash
cd dag_2/terraform
terraform plan
```
Prøv å tolk og forstå litt hva som skjer fra dette steget.

```bash
cd dag_2/terraform
terraform apply
```
Terraform spør `Do you want to perform these actions?` – svar `yes`.

Når det er ferdig skriver Terraform ut en URL:

```
app_url = "https://bekk-navn.victoriousfield-abc123.swedencentral.azurecontainerapps.io"
```

Oppe! 🎉

Dersom du er komfortabel med Docker images kan du hoppe til del 3. 
Om ikke ønsker vi at vi forsøker å endre på konfigurasjonen til din container app til å bruke et annet image.
Dette kan gjerne være et du finner på internett, eller kanskje noe du har laget selv. Spør om hjelp dersom du står fast!

---

## Opprydding
Dette trengs ikke og gjøres. Du kan gjerne forsøke kommandoen (den spør om du vil gjennomføre).

```bash
terraform destroy
```

`terraform destroy` sletter alt Terraform har opprettet – Container App-en forsvinner. Ressursgruppen, registeret og Container Apps-miljøet ble ikke opprettet av deg og forblir urørt.

Dette er en av de store fordelene med IaC: du trenger ikke huske hva du opprettet. Terraform vet det.
