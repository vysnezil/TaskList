# TaskList DevOps
Tento readme popisuje, ako bolo riešené DevOps v rámci zadanie pre predmet Orchestračné nástroje pre kontajnery.

## Prehľad
Riešenie sa nachádza v tomto repozitári spolu s aplikáciou. 

## 1. Kontajnerizácia
- použitý Dockerfile, (štandardne používaný spôsob), nachádza sa v zložkách aplikácie (frontend/ a backend/)
- oba súbory sú veľmi podobné keďže sa v oboch prípadoch jedná o node aplikáciu
- distribúcia alpine => malá jednoduchá, vhodná pre kontajnery
- obsahujú štandardné OCI labely s popisom
- inštrukcie utriedené tak aby sa čo naviac využil caching layerov
- healthchecky => skúšanie pravideľne /healthz endpointu 

### image spĺňajú podmienky zadania:
- base image vychádza z fixnej verzie: `node:22.23.5-alpine3.24`
- potrebné závislosti inštalované v kontajneri pri builde image-u
- image obsahuje iba to čo potrebuje, build závislosti sa po builde vyčistia (npm clean)
- deklarovaný port
- po spustení kontajnera sa aplikácia spustí
- neobsahuje konfiguráciu ani údaje

### bonus:
- tag pre verziu -> nastavený pri builde
- kontajner beží ako užívateľ node
- .dockerignore so štandardnými súbormi (veľkosť sa nezmenila, lebo sa do kontajnera kopíruje iba to čo treba)

### overenie funkčnosti:
docker-compose.yml súbor
- vybuildí image
- používa oficiálny mongo image pre databázu
- všetky secrety cez env premenné (alebo .env)

### container registry:
- využitý ghcr namiesto docker hubu, výhody:
- všetko je pokope na githube, image sú označené cez anotácie (labely po novom nestačia) a tak sa priradia k repozitáru 
- netreba riešiť secrety v CI pipeline, lebo beží v github runneri a ten ich má
- netreba vytárať účet na docker hub
- osobná preferencia

## 2. Helm
zložka charts
- každý chart vlastná podzložka
- backend a frontend podobné
- popisy premenných v README.md v každom charte
- jednoduchý NOTES.txt pre výstup
- dodržané kubernetes konvencie a labely (definované v _helpers.tpl)
- deployment => definovaný image, porty, env premenné, healthchecky
- service => backend (ClusterIP), frontend nastaviteľné (default NodePort)
- mongo chart:
  - oficiálny mongo image verzie 7
  - clusterIP s pevným portom
  - uložisko emptydir
- mongodb secret je generovaný v mongo charte, v helpers zabezpečené aby sa znova využil existujúci, backend má vo values nastavené, ktorý secret má prečítať
- instance name je názov podu

### bonus:
- parametre validované schémou `values.schema.json`
- nastavené resources
- liveness a readyness probe (backend má iba /healthz, využité aj namiesto /readyz)

## 3. CI/CD
### CI
- použitý github actions (.github/workflows/ci.yml)
- výhody: 
  - beží priamo v githube (všetko pokope)
  - kontroly pri mergi alebo pull requeste
  - veľa hotových typov taskov
  - predinštalované nástroje v runneri (docker, helm, git)
  - zelená fajočka pri commitoch (alebo červený krížik)
  - osobná preferencia

kroky:
- vytvorenie premennej hodnoty verzia použitím sémantického verziovania:
 - git tag (napr. v1.4.0) => verzia je presne 1.4.0.
 - bez tagu => vezme sa posledný tag, posledné číslo sa zvýši o 1 a pridá sa -dev, počet commitov a hash commitu: v1.4.0 => 1.4.1-dev.57.g1226dd2
- kontrola helm lint => či sú charty bez chýb
- build a publish image-ov pre frontend a backend s danou verziou do ghcr
- publish helm chartov s danou verziou do ghcr (frontend, backend, mongo)
- (secret priamo zabudovaný v github runneri)

### CD
prvá časť: cd.yml v github actions
- nasadenie terraformu na vytvorenie alebo aktualizáciu dev a prod prostredia (viac info v kapitole terraform)
- spúšťaná automaticky po každom CI rune na main a dev branchi
- podľa toho, ktorá brancha => také prostredie sa nasadí (sú tam definované podmienky)
- workflow terraform.yml v samostatnom súbore, aby sa predišlo duplicite pri dev a prod prostrediach
- secrety riešené pomocou github environment secretov a variablov

kroky:
- nastavenie public kľúča z hodnoty premennej do súboru
- terraform init
- terraform check a validate => kontrola syntaxe
- terraform plan
- terraform apply => samotné nasadenie
- na konci sa do github summary vypíšu outputy terraformu (ip adresa inštancie)

druhá časť: flux priamo v nasadenej ec2 inštancí (clusteri)
- cd pipeline priamo nenasadzuje aplikáciu do vytvorenej inštancie, do novej inštancie sa nainštaluje flux a nasadí sa sync.yaml podľa prostredia, (`deploy/flux/`), tam sa zaregistruje repozitár z ktorého sa majú pozorovať zmeny a ako často
- v prod prostredí sa nasadia verzie definované v `deploy/app/releases.yaml`, je to GitOps prístup t.j. každé nasadenie je v gite, dá sa rollbackovať nasadzovať konkrétne verzie atď.
- v dev prostredí to funguje podobne avšak tu sa nasadzuje vždy najnovšia verzia vydaná CI z dev branche, (nie úplné GitOps keďže v gite niesú zaznamenané deploye)
- v oboch prípadoch sa taktiež sledujú zmeny z ghcr s chartami (tak vie že je nová verzia)
- v prípade prod netreba ani aby pipelina bežala pri nasadzovaní staršej verzie, stačí že sa do main branche dostane nový releases.yaml s danou verziou, flux to zistí (GitOps)
- výhody tohto prístupu: GitOps na produkcií, CD nemusí pristupovať k inštancií aby sa vykonal deploy, 

bonus:
- CI sa spúšta automaticky na push alebo pull request na dev a main branchi
- GitOps na produkčnom prostredí (popísané vyšie)
- CI vytvára verziu z git tagu
- extra: main brancha je protected, zmeny sa do nej môžu dostať jedine pull requestom

## 4. Cloud
- zložka `terraform/`
- 2 prostredia: dev a prod, rovnaký terraform modul (tasklist)
- štandardné rozdelenie na súbory: `main.tf, outputs.tf, variables.tf, versions.tf` (odporúčané terraformom)

tasklist modul:
- vpc vytvorené pomocou modulu vpc (odporúčané v zadaní), zjednodušenie
- aws_security_group na blokovanie iných portov ako ssh (22) a aplikačný (nastaviteľný) a prístup z konkrétnej adresy (mojej verejnej)
- aws_key_pair na nastavenie ssh kľúča na prístup (môj)
- data aws_ami nájdenie správneho os image-u
- aws_instance ec2 inštancia s nastaviteľnými parametrami
- nastavenie veľkosti disku
- instalácia nástrojov automatizovane cez  `user_data`, prečíta sa z template súboru `startup.sh.tftpl` ako bash script, je to ale templete lebo sa tam doplňujú parametre porty, prostredie, repozitár
- minikube sa aj sám spustí, aj s nastavenými portami, (aby bol aplikačný port prístupný z vonka)
- parametre (variables):
  - majú default hodnoty okrem `allow_ip`
  - môj výber: 
  - region: `eu-north-1`, lebo aws mi vytvorilo môj default projekt na tomto regióne a s iným boli problémy (rôzne permission denied)
  - instance_type: `c7i-flex.large` lebo funguje aj na always free účte, podobný ako `t3.medium` ale drahší
- výstupy: verejná adresa inštancie

environments:
- dev a prod rovnaké terraformy, (ten istý modul) s inými nastaveniami
- rozdelené do zvlásť súborov a priečinkov na jednoduchšiu konfiguráciu a prípadnú zmenu v prostrediach (napríklad ak by sme chceli rôzne prostredia nasadzovať inak)

state:
- každý terraform state sa ukladá v s3 buckete, ktorý je vytváraný vlastným terraformom v zložke `state` (ten má lokálny stav)
- raz sa inicializuje ručne, a potom sú už terraform stavy spravované z bucketu

bonus EKS: 
- terraform z zložke `eks`
- oddelený od predošlého terraformu
- využitie eks modulu
- používa sa priamo flux ako resource helm_release a z neho sa deployuje rovnaké prostredie ako na prod
- 2 zóny: `eu-north-1a, eu-north-1b`
- 1 až 2 nody, inštancie typu t3.small
- service LoadBalancer
- public kubernetes endpoint
- nieje spúšťaný automaticky
- stav má taktiež v rovnakom buckete ako ostatné terraformy
- jednoduchý, skôr na experimentovanie
- nasadenie trvá, TRVÁ, asi tak 20 minút na vytvorenie clustera, (podobne aj destroy)