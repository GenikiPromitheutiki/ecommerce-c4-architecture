# GenPro E-commerce: C4 model

Model-as-code (Structurizr DSL) of the e-commerce / ERP / Skroutz estate, one workspace per migration stage.

## Layout

```
common/model.dsl        shared people, systems, containers (included in every stage)
common/styles.dsl       shared styling
stages/00-as-is         transcribed from Confluence "E-commerce Infrastructure"
stages/01-v2-draft      transcribed from Confluence "E-commerce v.2"
docs/adr/               decision records (template in 0000-template.md)
```

Each stage defines its own relationships and deployment, so differences between stages are exactly the diff between the two `workspace.dsl` files.

## Render

Structurizr Lite (Docker), pointing at one stage folder:

```powershell
docker run -it --rm -p 8080:8080 -v "${PWD}\stages\00-as-is:/usr/local/structurizr" structurizr/lite
```

Note: the `!include ../../common/...` paths reach outside the mounted folder. Mount the repo root and name the file, or use the Structurizr CLI instead:

```powershell
docker run --rm -v "${PWD}:/work" structurizr/cli validate -workspace /work/stages/00-as-is/workspace.dsl
docker run --rm -v "${PWD}:/work" structurizr/cli export -workspace /work/stages/00-as-is/workspace.dsl -format mermaid -output /work/out
```

## Planned stages

| Stage | Goal | Status |
|---|---|---|
| 00 as-is | Verified current state | transcribed, needs verification |
| 01 v2 draft | Bridge to cloud, bridge as the only hub | transcribed |
| 02 stabilise | Observability, idempotent sync, retries, dead-letter handling | drafted (see stages/02-stabilize/README.md) |
| 03 decouple | Integration layer / broker between Magento, ERP, Skroutz | todo |
| 04 platform | Containers, managed DB / cache / search, IaC, CI/CD | todo |
| 05 cloud-native target | Autoscaling, event-driven, zero-downtime deploys | todo |

## Open questions (needed to turn the transcription into a verified model)

As-is:
1. How does the bridge talk to the ERP: direct DB link, SoftOne web services, files? One direction or both, per entity (items, prices, stock, customers, orders)?
2. How does the bridge talk to Magento: Magento REST/SOAP, direct DB writes, CSV import? Schedule: cron, event, manual?
3. What is the bridge built with, and who maintains it? Is the Local Db a staging copy, a mapping store, or the source of truth for anything?
4. How does Magento talk to Skroutz: XML feed (URL pulled by Skroutz), Skroutz API, an extension? How do Skroutz orders reach Magento and then the ERP?
5. What are the admin's direct links (to Magento, Skroutz, the client app) used for day to day? Which are manual?
6. Hosting at Papaki: shared, VPS or dedicated? Backups, staging environment, deploy process?
7. What fails today (stale stock, duplicate or lost orders, feed errors) and how often? This sets the order of the stages.

v.2 draft:
1. Is AWS vs Google Cloud still open?
2. What is the second "Local Db" next to SoftOne Cloud (top of the v.2 diagram)?
3. Does the admin work through a new bridge UI, or still in Magento and the Skroutz portal?
4. Does Magento stay at Papaki in v.2?
