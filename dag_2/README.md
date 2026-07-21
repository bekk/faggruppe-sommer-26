# Del 2 – Infrastruktur som kode med Terraform

I del 1 opprettet du ressurser i Azure ved å kjøre `az`-kommandoer for hånd. I dag gjør vi det samme, men med **Terraform** – et verktøy for å beskrive infrastruktur som kode.

I stedet for å skrive "gjør dette" (imperativt) skriver du "dette skal eksistere" (deklarativt). Terraform finner ut hva som må opprettes, endres eller slettes.

## Hva du skal lage

- En **Container App** som kjører Docker-imaget ditt og er tilgjengelig på internett

Ressursgruppen, Container Registry og Container Apps-miljøet er opprettet på forhånd av arrangøren.

## Forutsetninger

Du trenger det samme som i del 1, pluss Terraform:

```bash
brew install terraform
terraform version   # skal skrive ut en versjon
```

Du trenger også å være logget inn i Azure:

```bash
az login
```

## Oppgaver

Gå gjennom oppgavene i rekkefølge:

1. [Del 1 – Push Docker-image og sett opp Terraform](del_1/README.md)
2. [Del 2 – Deploy Container App](del_2/README.md)
3. [Del 3 – Remote state](del_3/README.md)

## Jobbe med Terraform

All Terraform-kode og alle kommandoer kjøres fra `dag_2/terraform/`:

```bash
cd dag_2/terraform
```

De tre kommandoene du bruker hele veien:

| Kommando | Hva den gjør |
| --- | --- |
| `terraform init` | Laster ned providere (kjøres én gang) |
| `terraform plan` | Viser hva som vil bli opprettet/endret/slettet |
| `terraform apply` | Utfører endringene |
| `terraform destroy` | Sletter alt Terraform har opprettet |

---

## Engangsoppsett for arrangøren

Dette kjøres **én gang** av arrangøren. Deltakerne hopper over dette.

```bash
RG=faggruppe-rg
LOC=swedencentral
ACR=faggruppeacr
ENV=faggruppe-env

az group create --name $RG --location $LOC
az acr create --resource-group $RG --name $ACR --sku Basic --admin-enabled true
az containerapp env create --name $ENV --resource-group $RG --location $LOC
```
