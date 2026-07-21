# Del 3 – Remote state

Til nå har Terraform lagret state lokalt på maskinen din i `terraform.tfstate`. Det fungerer fint alene, men i et team er det et problem: to personer med hver sin lokale state-fil vet ikke om hverandres endringer, og risikerer å overskrive hverandre.

**Remote state** betyr at state-filen lagres sentralt – i dette tilfellet i Azure Blob Storage. Terraform låser filen automatisk mens noen kjører `apply`, så to ikke kan endre samtidig.

---

## Steg 1 – Legg til backend-konfigurasjon

Legg til følgende blokk øverst inne i `terraform {}`-blokken i `dag_2/terraform/providers.tf`:

```hcl
backend "azurerm" {
  resource_group_name  = "faggruppe-rg"
  storage_account_name = "faggruppetfstate"
  container_name       = "tfstate"
  key                  = "NAVN.tfstate"
}
```

> **Viktig:** Bytt ut `NAVN` i `key` med ditt eget navn. `key` er filnavnet til din state-fil i storage-containeren, og må være unikt – bruker to samme navn overskriver de hverandres state.

> **Merk:** `backend`-blokken støtter ikke variabler eller interpolering (`var.navn` virker ikke her). Navnet må skrives inn manuelt.

---

## Steg 2 – Migrer lokal state til Azure

```bash
cd dag_2/terraform
terraform init -migrate-state
```

Terraform oppdager at backend har endret seg og spør:

```
Do you want to copy existing state to the new backend? yes
```

Svar `yes`. Terraform kopierer den lokale state-filen opp til Azure Blob Storage.

---

## Steg 3 – Verifiser

Bekreft at state-filen ligger i Azure:

```bash
az storage blob list \
  --account-name faggruppetfstate \
  --container-name tfstate \
  --auth-mode login \
  -o table
```

Du skal se en fil som heter `ola.tfstate` (eller det navnet du valgte).

Kjør gjerne `terraform plan` etterpå – Terraform leser nå state fra Azure og skal si `No changes`.

---

## Hva skjer ved låsing?

Hvis noen allerede kjører `terraform apply` mot samme state-fil, vil du se:

```
Error: Error acquiring the state lock
```

Terraform venter ikke – det feiler med en gang og forteller hvem som holder låsen. Dette forhindrer samtidige endringer som kan korruptere state.
