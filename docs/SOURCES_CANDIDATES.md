# Quellenkatalog 2.0 (Kandidaten)

**Stand:** 2026-12-26 · Quellen, die noch nicht geladen sind, nach Thema · Gegenstück: `SOURCES_AVAILABLE.md`

## Summary

152 Quellen: 88 bereit, 39 mit einem offenen Haken, 25 abgeschlossen. Dazu 98 in der Reserve. Offizielle Liste ab Datenbank-Version 1.5.

**Die Regel: Gibt es einen Grund, kommt eine neue Quelle dazu, eine nach der anderen.**

1. Zuerst steht die Frage. Ohne benannte Frage keine neue Quelle.
2. Nachsehen, ob die Antwort schon da ist: in der Datenbank (`SOURCES_AVAILABLE.md`) oder bei den Rohdateien. Als Rohdatei sammelt der Server schon: WGI, WorldRiskIndex, UNESCO UIS, Harmonized Learning Outcomes, Global Innovation Index 2026, GHSL (Städte), OpenAlex, Einkommensgruppen der Weltbank. Auf dem Mac liegt außerdem, noch nicht so geladen (Stand 23.12.2026, ergänzt 26.12., Pfade unter `data/raw/`):
   - Je Länderpaar: Handel nach Ware 1995–2024 (BACI, `baci/`), gemeinsame Mitgliedschaft in Organisationen bis 2014 (IGO, `igo/v3/dyadic_formatv3.zip`), Bündnisse 1815–2018 mit Art des Vertrags (ATOP, `_ungenutzt/atop/5.1/`, Datei `atop5_1dy.csv`; in der Datenbank steht nur die Zahl und Art je Land), Visaregeln je Pass und Ziel vom Januar 2025 (`henley/`).
   - Je Länderpaar aus den Server-Sammlungen: gemeinsame Forschung (OpenAlex, `openalex/`, Teil `3_kooperation`), Studierende nach Herkunftsland (UNESCO UIS, `unesco_uis/`, Datei `OPRI.zip`), Handel aus der Comtrade-Schnittstelle als Ergänzung zu BACI (`comtrade_api/`).
   - Je Land: die ganze WDI-Datei der Weltbank mit 1.498 Reihen (`wb_wdi/`). Vor einer neuen Weltbank-Quelle dort nachsehen.
   - Je Partei: frühere Namen, Umbenennungen, Bündnisse und Zusammenschlüsse von 1.412 Parteien in 67 Ländern (MARPOR, `_ungenutzt/marpor/2025a/`). Ergänzt `politics.political_parties`, alle sechs Fokusländer dabei.
3. Im passenden Thema eine Quelle nehmen, die „Bereit“ ist. Passt keine, dann eine aus „Erst prüfen“, und dort zuerst den Haken klären.
4. Diese eine Quelle laden und prüfen (`PIPELINE_STANDARD.md`), bis sie in der Datenbank steht. Erst danach kommt die nächste.
5. Die Zeile hier streichen, die Quelle steht dann in `SOURCES_AVAILABLE.md`.

Eine neue Entdeckung bekommt eine Zeile in der Reserve, ohne Recherche.

| Thema | Bereit | Erst prüfen | Abgeschlossen | Davon Kleber |
|---|---|---|---|---|
| Geld und Handel | 18 | 4 | 1 | 12 |
| Investment | 5 | 12 | 0 | 17 |
| Macht und Staat | 16 | 7 | 1 | 11 |
| Natur und Rohstoffe | 14 | 8 | 3 | 10 |
| Menschen und Gesellschaft | 8 | 1 | 4 | 3 |
| Frauen und Rechte | 10 | 0 | 2 | 0 |
| Kultur und Werte | 5 | 1 | 4 | 2 |
| Technik und Wissen | 6 | 0 | 1 | 4 |
| Bildung | 4 | 0 | 1 | 0 |
| Gesundheit | 1 | 1 | 1 | 0 |
| Geschichte | 1 | 5 | 7 | 9 |
| Zusammen | 88 | 39 | 25 | 68 |

**So liest man die Tabellen**

- Kleber: verbindet Länder, Firmen oder Personen miteinander. Alles andere ist ein Wert je Land.
- Fokus: 6/6 heißt Werte für DEU, COL, PER, ARG, BOL und MEX. „mind.“ heißt, dass nicht alle sechs nachgesehen wurden.
- Status: Bereit (läuft weiter, eigene Auswertung erlaubt, echte Werte gelesen), Erst prüfen (ein Haken ist offen, er steht in der Zeile), Abgeschlossen (es kommt nichts Neues mehr).
- Rechte: Frei (auswerten, zeigen, weitergeben, mit Quellenangabe), Ohne Gewinnzweck (dasselbe, nicht kommerziell), Nur eigene Auswertung (eigene Zahlen und Grafiken ja, Rohdaten nicht weitergeben und nicht ins Repo), Offen (erst klären). Das ist eine Lesart der Anbietertexte, keine Rechtsberatung. Der Link führt zur Fundstelle.

## Geld und Handel

Schon in der Datenbank: Weltbank, WID, Penn World Table, Comtrade, ILO, Maddison, KOF.

| Quelle | Inhalt | Stand | Fokus | Rechte | Status | Haken und Hinweis | Daten |
|---|---|---|---|---|---|---|---|
| [**Chinas Kredite und Zuschüsse weltweit** (AidData)](https://www.aiddata.org/data/chinas-global-loans-and-grants-dataset-1-0) | Kleber: China, Projekt, Empfänger, Land | 2000–2023, Fassung Nov. 2025 | 6/6 | Frei | Bereit | Neue Fassung statt der alten bis 2021, jetzt mit Deutschland (270 Einträge). | [Abruf](https://docs.aiddata.org/ad4/datasets/AidDatas_CLG_Global_Dataset_v1.0.zip) |
| [**Dienstleistungshandel je Länderpaar** (WTO, OECD)](https://www.wto.org/english/res_e/statis_e/trade_datasets_e.htm) | Kleber: Land, Land | 2005–2025 | 6/6 | [Ohne Gewinnzweck](https://www.wto.org/english/info_e/copyrights_permissions_e.htm) | Bereit | Ergänzt den Warenhandel in der DB. WTO bei Veröffentlichung informieren. | [Abruf](https://www.wto.org/english/res_e/statis_e/daily_update_e/OECD-WTO_BATIS_data_BPM6-1.zip) |
| [**Direktinvestitionen** (IWF, früher CDIS)](https://data.imf.org/en/Datasets/DIP) | Kleber: Investorland, Zielland | laufend, jährlich | 6/6 | [Ohne Gewinnzweck](https://www.imf.org/en/about/copyright-and-terms/index.md) | Bereit | Massenabruf per Programm nur mit Erlaubnis des IWF. Peru meldete zuletzt 2013. | [Abruf](https://api.imf.org/external/sdmx/3.0/structure/dataflow/IMF.STA/DIP) |
| [**Firmen, Besitzer und Nummern** (Wikidata)](https://www.wikidata.org/) | Kleber: Firma, Besitzer, Mutterfirma, Kennnummern anderer Quellen | täglich | mind. 2/6 (DEU, PER gesehen) | [Frei](https://www.wikidata.org/wiki/Wikidata:Licensing) | Bereit | Brücke zwischen Nummern: 54.188 Einträge mit Firmennummer (LEI). Besitzer lückenhaft, in Peru bei 15 von 404 Minen. Nur über Nummern verknüpfen, nie über ähnliche Namen. | [Abruf](https://query.wikidata.org/) |
| [**Firmenmütter und Töchter** (GLEIF)](https://registry.opendata.aws/lei/) | Kleber: Tochterfirma, Mutterfirma, beide Länder | täglich | 6/6 | [Frei](https://www.gleif.org/en/meta/lei-data-terms-of-use) | Bereit | Nur Firmen mit LEI-Nummer: DEU 261.514, BOL 53. | – |
| [**Handelsabkommen** (DESTA)](https://www.designoftradeagreements.org/downloads/) | Kleber: Land, Land, Vertrag | 1948–2025, Fassung 2.3 | 6/6 | [Nur eigene Auswertung](https://www.designoftradeagreements.org/downloads/) | Bereit | Abkommen über die Nummer entdoppeln. | [Abruf](https://www.designoftradeagreements.org/media/filer_public/6a/45/6a454835-eef1-44c4-8af2-5557a9552167/desta_list_of_treaties_02_03_dyads.csv) |
| [**Schulden nach Gläubigerland** (Weltbank)](https://datacatalog.worldbank.org/search/dataset/0038015) | Kleber: Land, Gläubigerland | Nov. 2026, jährlich | offen (DEU nur als Gläubiger, übrige nicht einzeln geprüft) | [Frei](https://datacatalog.worldbank.org/search/dataset/0038015) | Bereit | – | – |
| [**Weltbank-Aufträge**](https://financesone.worldbank.org/contract-awards-in-investment-project-financing-since-fy-2020/DS00005) | Kleber: Kreditland, Firma, Firmenland | Okt. 2026 | mind. 2/6 (PER, BOL gesehen) | [Frei](https://financesone.worldbank.org) | Bereit | Zählt das Land, in dem die Firma registriert ist. | – |
| [**Global Findex, Zugang zu Konten** (Weltbank)](https://datacatalog.worldbank.org/search/dataset/0039935) | Konto, Kredit, Handy-Geld | 2024, etwa alle 3 Jahre | 6/6 | [Frei](https://datacatalog.worldbank.org/search/dataset/0039935) | Bereit | Kontobesitz bis 2024 liegt schon auf dem Mac (WDI-Datei, `FX.OWN.TOTL.ZS`). | [Abruf](https://www.worldbank.org/en/publication/globalfindex/download-data) |
| [**Kosten von Überweisungen** (Weltbank)](https://datacatalog.worldbank.org/search/dataset/0037898/remittance-prices-worldwide) | Gebühr je Empfängerland in Prozent | 2025, halbjährlich | 4/6 (COL, PER, BOL, MEX) | [Frei](https://datacatalog.worldbank.org/search/dataset/0037898/remittance-prices-worldwide) | Bereit | Werte bis 2023 liegen schon auf dem Mac (WDI-Datei, `SI.RMT.COST.IB.ZS`). | [Abruf](https://unstats.un.org/SDGAPI/v1/sdg/Series/Data?seriesCode=SI_RMT_COST&pageSize=5000) |
| [**Staatsfinanzen** (IWF, World Economic Outlook)](https://data.imf.org/en/datasets/IMF.RES:WEO) | Schulden, Einnahmen und Ausgaben des Staates in Prozent des BIP | Okt. 2026, halbjährlich | 6/6 | [Ohne Gewinnzweck](https://www.imf.org/en/about/copyright-and-terms/index.md) | Bereit | Gesamtstaat, auch Argentinien. Jahre ab 2026 sind Prognosen. Massenabruf nur mit Erlaubnis des IWF. | [Abruf](https://api.imf.org/external/sdmx/2.1/data/IMF.RES,WEO/BOL.GGXWDG_NGDP.A?startPeriod=2005) |
| [**Staatspleiten** (Bank of Canada)](https://www.bankofcanada.ca/2025/10/staff-analytical-note-2025-24/) | Zahlungsausfälle je Land | 2024, jährlich | 5/6 (ohne DEU) | [Frei](https://www.bankofcanada.ca/terms/) | Bereit | Passt zu den Schulden nach Gläubigerland. | [Abruf](https://www.bankofcanada.ca/valet/observations/group/DEBT_2025/csv) |
| [**Stundenlohn nach Beruf und Geschlecht** (ILO)](https://unstats.un.org/sdgs/metadata/files/Metadata-08-05-01.pdf) | Lohn je Land | bis 2025 | 6/6 | [Frei](https://www.ilo.org/rights-and-permissions) | Bereit | – | [Abruf](https://unstats.un.org/SDGAPI/v1/sdg/Series/Data?seriesCode=SL_EMP_EARN&pageSize=10000) |
| [**Suchmaschinen-Marktanteil** (StatCounter)](https://gs.statcounter.com/search-engine-market-share) | Anteil von Google und anderen je Land | Nov. 2026, monatlich | mind. 2/6 (DEU, BOL gesehen) | [Frei](https://gs.statcounter.com/faq) | Bereit | Gemessen an Seitenaufrufen, nicht an Umsatz. CC BY-SA 3.0. | – |
| [**SWIID** (Ungleichheit)](https://fsolt.org/swiid/) | Gini, vergleichbar gemacht | bis 2025, Fassung April 2026 | 6/6 | [Frei](https://dataverse.harvard.edu/api/datasets/:persistentId/?persistentId=doi:10.7910/DVN/LM4OWF) | Bereit | Zweite Messung neben WID in der DB. | [Abruf](https://dataverse.harvard.edu/api/access/datafile/13657070) |
| [**Umverteilung durch Steuern** (CEQ)](https://unstats.un.org/sdgs/metadata/files/Metadata-10-04-02.pdf) | Gini vorher und nachher | bis 2025 | 6/6 | [Frei](https://www.sdg6data.org/en/about/terms-of-use) | Bereit | Rechte gelten nur über die SDG-Schnittstelle der UN. | [Abruf](https://unstats.un.org/SDGAPI/v1/sdg/Series/Data?seriesCode=SI_DST_FISP&pageSize=50000) |
| [**WTO-Mitglieder und Beitrittsjahr**](https://www.wto.org/english/thewto_e/whatis_e/tif_e/org6_e.htm) | Wer dabei ist und seit wann | bis 2024 | 6/6 | [Ohne Gewinnzweck](https://www.wto.org/english/info_e/copyrights_permissions_e.htm) | Bereit | WTO bei Veröffentlichung informieren. | [Abruf](https://www.wto.org/library/news/news_vars_e.js) |
| [**Zollfreie Einfuhren** (ITC)](https://unstats.un.org/sdgs/metadata/files/Metadata-10-0a-01.pdf) | Anteil der Zolllinien ohne Zoll für ärmere Länder | 2024, jährlich | 6/6 | [Frei](https://www.sdg6data.org/en/about/terms-of-use) | Bereit | Rechte gelten nur über die SDG-Schnittstelle der UN. | [Abruf](https://unstats.un.org/SDGAPI/v1/sdg/Series/Data?seriesCode=TM_TRF_ZERO&pageSize=10000) |
| [**Nummernbrücken zwischen Firmenlisten** (GLEIF)](https://www.gleif.org/en/lei-data/lei-mapping) | Kleber: Firmennummer (LEI), Wertpapiernummer (ISIN), Bankcode, OpenCorporates, GEM | täglich bis monatlich | offen | Offen | Erst prüfen | Haken: Für diese Dateien ist keine Lizenz genannt. Gelesen ist nur die Datei zu GEM (6.947 Firmen). | – |
| [**Schiffsverbindungen je Länderpaar** (UNCTAD)](https://unctadstat.unctad.org/insights/theme/56) | Kleber: Land, Land | 1. Quartal 2026, vierteljährlich | offen | [Frei](https://unctadstat.unctad.org/EN/About.html) | Erst prüfen | Haken: Werte für die Fokusländer noch nicht gelesen. Misst, wie gut zwei Länder per Containerschiff verbunden sind. | – |
| [**WTO-Streitfälle**](https://dsdb.wto.org/Home.aspx) | Kleber: Kläger, Beklagter | laufend | offen | [Ohne Gewinnzweck](https://www.wto.org/english/info_e/copyrights_permissions_e.htm) | Erst prüfen | Haken: Download noch nicht geöffnet. | – |
| [**Überweisungen je Länderpaar** (CGD)](https://www.cgdev.org/node/3136422) | Kleber: Sendeland, Empfängerland | für 2024, Fassung Okt. 2026 | 6/6 | [Nur eigene Auswertung](https://www.cgdev.org/node/3136422) | Erst prüfen | Haken: Unklar, ob die Tabelle fortgeführt wird. Modell, keine Messung: nie gegen Migration rechnen. | – |
| [**Macrohistory** (reiche Länder)](https://www.macrohistory.net/database/) | Wirtschaft seit 1870 | 1870–2020 | 1/6 (DEU) | [Ohne Gewinnzweck](https://www.macrohistory.net/database/) | Abgeschlossen | 18 reiche Länder. | [Abruf](https://www.macrohistory.net/app/download/9834512569/JSTdatasetR6.xlsx?t=1763503850) |

## Investment

Schon in der Datenbank: Weltbank (Direktinvestitionen als Summe je Land).

| Quelle | Inhalt | Stand | Fokus | Rechte | Status | Haken und Hinweis | Daten |
|---|---|---|---|---|---|---|---|
| [**Aktien des norwegischen Staatsfonds** (NBIM)](https://www.nbim.no/en/investments/all-investments/) | Kleber: Staatsfonds, Firma, Land, Anteil | 30.06.2026, halbjährlich | 4/6 (ohne ARG, BOL) | [Nur eigene Auswertung](https://www.nbim.no/en/disclaimer/) | Bereit | Kein automatisches Abholen. | – |
| [**Bestände der US-Fonds** (SEC N-PORT)](https://www.sec.gov/data-research/sec-markets-data/form-n-port-data-sets) | Kleber: Fonds, Firma, Land der Firma | Q3 2026, je Quartal | 5/6 (ohne BOL) | [Frei](https://www.sec.gov/about/webmaster-frequently-asked-questions) | Bereit | Die Rohdatei liegt schon auf dem Mac. Download nur von Hand. Land heißt Rechtssitz. | – |
| [**Start-up-Investoren weltweit** (Fundraising Fox)](https://huggingface.co/datasets/fundraisingfox/venture-capital) | Kleber: Investor, Sitzland, Art | Nov. 2026, monatlich | 6/6 | [Frei](https://huggingface.co/datasets/fundraisingfox/venture-capital) | Bereit | 18.056 Investoren, 14 % ohne Land. Die Runden nennen weder Investor noch Land. | – |
| [**Start-up-Runden in Europa** (Tech.eu)](https://funding.tech.eu/methodology) | Kleber: Start-up, Investor, Betrag, Land | laufend | 1/6 (DEU) | [Frei](https://funding.tech.eu/methodology) | Bereit | Das Land des Investors fehlt, das ergänzt Fundraising Fox. | – |
| [**Wertpapiere je Länderpaar** (IWF, früher CPIS)](https://data.imf.org/en/datasets/IMF.STA:PIP) | Kleber: Geberland, Zielland | 2025, jährlich | 6/6 | [Ohne Gewinnzweck](https://www.imf.org/en/about/copyright-and-terms/index.md) | Bereit | Zählt den Sitz des Fonds, Luxemburg und Cayman sind aufgebläht. Massenabruf nur mit Erlaubnis. | – |
| [**Aktionäre brasilianischer Börsenfirmen** (CVM)](https://dados.cvm.gov.br/dataset/cia_aberta-doc-fre) | Kleber: Firma, Aktionär, Anteil | 21.12.2026, wöchentlich | 0/6 | [Frei](https://dados.cvm.gov.br/dataset/cia_aberta-doc-fre) | Erst prüfen | Haken: Datei noch nicht geöffnet. Nur Brasilien. Lizenz ODbL. | – |
| [**Ausländische Anleger in Indien** (SEBI)](https://www.sebi.gov.in/statistics/fpi-investment/asset-under-custody/fpi-auc-country-wise-top10.html) | Kleber: Herkunftsland, Indien | 2026 | 0/6 | Offen | Erst prüfen | Haken: Seite noch nicht gelesen. Nur die zehn größten Herkunftsländer. | – |
| [**Beteiligungen der Weltbank-Tochter** (IFC)](https://financesone.worldbank.org/ifc-investment-services-projects/DS00499) | Kleber: Geldgeber, Firma oder Fonds, Land | Okt. 2026 | offen | [Frei](https://financesone.worldbank.org) | Erst prüfen | Haken: Datei noch nicht geöffnet. 7.154 Projekte weltweit, auch Start-up-Fonds in Lateinamerika. | – |
| [**Britische Entwicklungsbank** (BII)](https://www.bii.co.uk/en/data-guidance/) | Kleber: Großbritannien, Firma oder Fonds, Land | 2026, je Quartal | offen | [Frei](https://www.bii.co.uk/en/data-guidance/) | Erst prüfen | Haken: Datei noch nicht gefunden. Vor allem Afrika und Südasien. | – |
| [**Europäische Entwicklungsbanken** (EDFI)](https://edfi.eu/european-dfis-launch-data-dashboard/) | Kleber: Bank, Projekt, Land | 2026 | offen | Offen | Erst prüfen | Haken: Download und Regeln offen. 15 Banken, über 60.000 Zeilen. | – |
| [**Finanzierte Start-ups in Afrika** (Disrupt Africa)](https://disruptafrica.gumroad.com/l/kjrnr) | Kleber: Start-up, Land, Investoren | 2025, jährlich | 0/6 | Offen | Erst prüfen | Haken: Lizenz nicht genannt, Bezug über einen Shop. 178 Start-ups. | – |
| [**Firmeneigentümer in Großbritannien** (Companies House)](https://download.companieshouse.gov.uk/en_pscdata.html) | Kleber: Firma, Eigentümer, Land | offen | 0/6 | Offen | Erst prüfen | Haken: Seite noch nicht gelesen. Enthält Namen von Privatpersonen. | – |
| [**Großanleger an US-Börsen** (SEC 13F)](https://www.sec.gov/data-research/sec-markets-data/form-13f-data-sets?output=1) | Kleber: Verwalter, Firma | Nov. 2026, je Quartal | offen | [Frei](https://www.sec.gov/about/webmaster-frequently-asked-questions) | Erst prüfen | Haken: Datei noch nicht geöffnet, Download nur von Hand. Nur in den USA gehandelte Aktien. | – |
| [**Private Infrastruktur** (Weltbank PPI)](https://ppi.worldbank.org/en/ppidata) | Kleber: Projekt, Geldgeber, Land | offen | offen | Offen | Erst prüfen | Haken: Seite noch nicht gelesen. | – |
| [**Privatplatzierungen in den USA** (SEC Form D)](https://www.sec.gov/dera/data/form-d) | Kleber: Firma, Betrag, Verantwortliche | Q3 2026, je Quartal | offen | [Frei](https://www.sec.gov/about/webmaster-frequently-asked-questions) | Erst prüfen | Haken: Datei noch nicht geöffnet, Download nur von Hand. Auch Start-ups, seit 2008. | – |
| [**Projekte der Interamerikanischen Entwicklungsbank** (IDB)](https://data.iadb.org/dataset/idb-projects-dataset) | Kleber: Geldgeber, Projekt, Land | offen | offen | Offen | Erst prüfen | Haken: Seite noch nicht gelesen. | – |
| [**Vermögen ohne Steueroasen** (Global Capital Allocation)](https://globalcapitalallocation.com/data) | Kleber: Geberland, Zielland, umgerechnet | offen | offen | [Ohne Gewinnzweck](https://globalcapitalallocation.com/data) | Erst prüfen | Haken: Download noch nicht geöffnet. Rechnet Luxemburg und Cayman heraus. Nur Forschung und Lehre. | – |

## Macht und Staat

Schon in der Datenbank: V-Dem, Polity5, Freedom House, ACLED, UCDP, UNODC (Morde, Haft), GI-TOC, SIPRI (Militärausgaben), Transparency International, Fragile States Index, RSF, Manifesto, Verfassungen (CCP), Putsche (Cline), UN-Stimmen und Idealpunkte, ATOP, IGO, DASID, Diplometrics.

| Quelle | Inhalt | Stand | Fokus | Rechte | Status | Haken und Hinweis | Daten |
|---|---|---|---|---|---|---|---|
| [**Amtsträger-Familien** (Wikidata)](https://data.opensanctions.org/datasets/latest/wikidata/index.json) | Kleber: Person, Verwandte, Amt | täglich | mind. 2/6 (DEU 30 Paare, BOL 2) | [Frei](https://www.wikidata.org/wiki/Wikidata:Licensing) | Bereit | Gilt nur direkt bei Wikidata, die Fassung von OpenSanctions ist ohne Gewinnzweck. Nur für Einzelfälle, keine Ranglisten. | – |
| [**Chinas Häfen im Ausland** (AidData)](https://www.aiddata.org/data/chinese-financed-ports-overseas-and-related-terminals-dataset-2-0) | Kleber: Geldgeber, Hafen, Besitzer, Mine | 2000–2025, Fassung März 2026 | 3/6 (COL, PER, MEX) | Nur eigene Auswertung | Bereit | Mit Besitzern und Minen in der Nähe. | [Abruf](https://docs.aiddata.org/ad4/datasets/AidData_CPORTS_Dataset_v2.0.zip) |
| [**EU-Lobbyregister** (LobbyFacts)](https://lobbyfacts.eu) | Kleber: Firma, Heimatland, EU-Kommission | Dez. 2026 | offen | [Nur eigene Auswertung](https://lobbyfacts.eu) | Bereit | Selbstauskunft, einzelne Beträge sind unglaubwürdig. | – |
| [**Investorenklagen** (UNCTAD)](https://investmentpolicy.unctad.org/investment-dispute-settlement) | Kleber: Firma, Heimatland, verklagter Staat | Ende 2025, jährlich | mind. 3/6 (DEU, PER, BOL gesehen) | [Nur eigene Auswertung](https://investmentpolicy.unctad.org/pages/1048/terms-and-conditions-of-use) | Bereit | Zitieren als „UNCTAD, Investment Dispute Settlement Navigator“. | – |
| [**Kindesentführung: wer wen anerkennt** (HCCH)](https://www.hcch.net/en/instruments/conventions/status-table/acceptances/?mid=1344) | Kleber: Staat, anerkannter Staat | Statusliste | 6/6 | [Ohne Gewinnzweck](https://www.hcch.net/en/disclaimer/) | Bereit | – | – |
| [**Staatsmedien weltweit** (State Media Monitor)](https://zenodo.org/records/23863495) | Kleber: Medium, Land, Grad der Staatskontrolle | Nov. 2026, jährlich | 6/6 | [Frei](https://zenodo.org/records/23863495) | Bereit | Private Medienkonzerne fehlen. | – |
| [**Truppen im Ausland**](https://zenodo.org/records/23163529) | Kleber: Entsender, Gastland | bis 2022, Fassung Okt. 2026 | 6/6 | [Frei](https://zenodo.org/records/23163529) | Bereit | „The Military Balance“ immer mitzitieren. | – |
| [**US-Lobbyregister** (FARA)](https://efile.fara.gov) | Kleber: Land oder Firma, US-Lobbyfirma | Dez. 2026 | 6/6 | [Frei](https://catalog.data.gov/dataset/foreign-agent-registration-act-efile-system) | Bereit | Gilt nur für Washington. | – |
| [**Alltagsbestechung** (UNODC)](https://unstats.un.org/sdgs/metadata/files/Metadata-16-05-01.pdf) | Anteil, der Beamten Geld zahlen musste oder gefragt wurde | 2024, jährlich | 6/6 | [Frei](https://www.sdg6data.org/en/about/terms-of-use) | Bereit | Rechte gelten nur über die SDG-Schnittstelle der UN. | [Abruf](https://unstats.un.org/SDGAPI/v1/sdg/Series/Data?seriesCode=IU_COR_BRIB&pageSize=50000) |
| [**AmericasBarometer** (LAPOP)](https://www.vanderbilt.edu/cgd/data-access/) | Umfrage zu Bestechung und Vertrauen, nur Amerika | Runde 2025/26 | mind. 1/6 (MEX gesehen, 21 Länder in Amerika) | [Nur eigene Auswertung](https://www.vanderbilt.edu/cgd/data-access/) | Bereit | – | – |
| [**Drogenbeschlagnahmungen** (UNODC)](https://dmp.unodc.org/downloadIDS) | Fund, Ort, Menge, Transportweg | 2011 bis Juni 2026 | 5/6 (ohne ARG) | [Frei](https://dmp.unodc.org/downloadIDS) | Bereit | Nennt nur den Fundort, kein Herkunftsland. In der Datei ab 2023 enden COL, PER und BOL 2024, MEX hat nur 2025. | – |
| [**Internetabschaltungen** (Access Now)](https://www.accessnow.org/keepiton-data-spreadsheet) | Abschaltung, Ort, Anlass, wer sie anordnete | 2016–2025, jährlich | 0/6 | [Nur eigene Auswertung](https://www.accessnow.org/access-nows-website-terms-of-use/) | Bereit | 100 Länder, keins aus dem Fokus. Die Tabelle nennt keine Lizenz. | – |
| [**Putsche** (Powell und Thyne)](https://jonathanmpowell.com/coups/) | Putschversuche mit Datum und Ergebnis | bis August 2026 | 4/6 (COL, PER, ARG, BOL) | [Nur eigene Auswertung](https://jonathanmpowell.com/coups/) | Bereit | Zweite Zählung neben Cline in der DB. Keine Zeile heißt nicht: kein Putsch. | [Abruf](https://jonathanmpowell.com/wp-content/uploads/2026/08/pt_20260829.csv) |
| [**Staatliche Gewalt** (Political Terror Scale)](https://www.politicalterrorscale.org/Data/Files/PTS-Codebook-V240.pdf) | Staatliche Gewalt, Stufe 1 bis 5 | 1976–2025, jährlich | 6/6 | [Nur eigene Auswertung](https://www.politicalterrorscale.org/Data/Download.html) | Bereit | – | [Abruf](https://www.politicalterrorscale.org/Data/Files/PTS-2026.csv) |
| [**Untersuchungshaft** (UNODC)](https://unstats.un.org/sdgs/metadata/files/Metadata-16-03-02.pdf) | Gefangene ohne Urteil, Anteil | 2024, jährlich | 6/6 | [Frei](https://www.sdg6data.org/en/about/terms-of-use) | Bereit | Rechte gelten nur über die SDG-Schnittstelle der UN. | [Abruf](https://unstats.un.org/SDGAPI/v1/sdg/Series/Data?seriesCode=VC_PRS_UNSNT&pageSize=50000) |
| [**Wahlbeteiligung** (IDEA)](https://www.idea.int/data-tools/data/voter-turnout-database/) | Prozent je Wahl | laufend, je Wahl | mind. 3/6 (COL, PER, BOL gesehen, 202 Länder) | [Ohne Gewinnzweck](https://www.idea.int/data-tools/data/voter-turnout-database/) | Bereit | – | – |
| [**Gestohlenes Vermögen** (StAR, Weltbank)](https://star.worldbank.org/asset-recovery-watch-database/database-search) | Kleber: Herkunft, Versteckland, Amtsträger | 2025 | mind. 3/6 (DEU, PER, BOL gesehen) | [Nur eigene Auswertung](https://www.worldbank.org/ext/en/legal/terms-conditions/reproduction-and-use) | Erst prüfen | Haken: Unklar, ob noch gepflegt. Nur Einzelfälle. | – |
| [**Medienkonzentration** (GMICP)](https://dashboard.gmicp.org/) | Kleber: Firma, Medienmarkt, Land | bis 2025, je Land verschieden | 3/6 (DEU, MEX, ARG) | Offen | Erst prüfen | Haken: Keine Nutzungsregel genannt. Rund 38 Länder. | – |
| [**Waffenlieferungen** (SIPRI)](https://armstransfers.sipri.org/) | Kleber: Lieferland, Empfänger | 1950–2025, jährlich | mind. 4/6 (DEU, COL, PER, ARG; BOL und MEX offen) | [Nur eigene Auswertung](https://www.sipri.org/about/terms-and-conditions) | Erst prüfen | Haken: Download noch nicht getestet. Grafiken sind erlaubt, Rohdaten nur unter 10 %. | – |
| [**Getötete Journalisten** (CPJ)](https://cpj.org/data/killed/) | Person, Land, Täter | laufend, seit 1992 | offen | [Nur eigene Auswertung](https://cpj.org/data/killed/index/) | Erst prüfen | Haken: Download noch nicht getestet. | – |
| [**Reden vor der UN-Vollversammlung**](https://doi.org/10.7910/DVN/0TJX8Y) | Land, Redetext | 1946–2025, Fassung 14 | offen | [Frei](https://dataverse.harvard.edu/api/datasets/:persistentId/?persistentId=doi:10.7910/DVN/0TJX8Y) | Erst prüfen | Haken: Download verlangt einen Eintrag ins Gästebuch. Passt zu den UN-Stimmen in der DB. | [Abruf](https://dataverse.harvard.edu/api/datasets/:persistentId/?persistentId=doi:10.7910/DVN/0TJX8Y) |
| [**Staatschefs und ihre Amtszeiten** (Archigos)](https://rochester.edu/college/faculty/hgoemans/data.htm) | Person, Amtszeit | 1875–2025, Fassung 5.0 | 6/6 | [Nur eigene Auswertung](https://rochester.edu/college/faculty/hgoemans/data.htm) | Erst prüfen | Haken: Laden ließ sich nur die alte Fassung bis 2004. | [Abruf](https://rochester.edu/college/faculty/hgoemans/Archigos_2.9-Public.dta) |
| [**Wahlergebnisse nach Wahlkreis** (CLEA)](https://electiondataarchive.org/?p=344) | Stimmen und Sitze je Partei und Wahlkreis | Okt. 2025, Wahlen bis 2024 | 6/6 | [Ohne Gewinnzweck](https://electiondataarchive.org/about/licensing/) | Erst prüfen | Haken: COL endet 2014, ARG 2019, PER und BOL 2020. Bei BOL 2020 standen im Senat früher Zahlen von 2019. Müsste je Land summiert werden. Weitergabe unter gleicher Lizenz. | [Abruf](https://electiondataarchive.org/data-and-documentation/clea-lower-chamber-elections-archive/countries-and-elections/) |
| [**Demokratie ja/nein** (Boix u. a.)](https://sites.google.com/site/mkmtwo/data) | Demokratie oder nicht, je Jahr | 1800–2020 | 6/6 | [Offen](https://raw.githubusercontent.com/xmarquez/democracyData/master/DESCRIPTION) | Abgeschlossen | V-Dem und Polity sind schon da. | – |

## Natur und Rohstoffe

Schon in der Datenbank: OWID CO₂, FAO (Landnutzung), Energy Institute, EIA, Ember, GBIF, Open-Meteo.

| Quelle | Inhalt | Stand | Fokus | Rechte | Status | Haken und Hinweis | Daten |
|---|---|---|---|---|---|---|---|
| [**Fischerei nach Flagge** (Global Fishing Watch)](https://zenodo.org/records/14982712) | Kleber: Flagge, Meeresgebiet | bis 2024, Fassung 2025 | mind. 2/6 (DEU, PER gesehen; BOL ist Binnenland) | [Ohne Gewinnzweck](https://zenodo.org/records/14982712) | Bereit | – | – |
| [**Landkäufe weltweit** (Land Matrix)](https://landmatrix.org/) | Kleber: Zielland, Firma, Investorland | Dez. 2026 | 6/6 (DEU nur als Investor) | [Frei](https://landmatrix.org/data-policy/) | Bereit | – | – |
| [**Rohstoffzahlungen an Staaten** (EITI)](https://eiti-database.eiti.org/) | Kleber: Rohstofffirma, Behörde, Zahlung | Nov. 2026 | mind. 1/6 (DEU gesehen; PER und BOL fehlten in der Kopie) | [Frei](https://eiti.org/open-data) | Bereit | Gelesen ist nur eine Kopie bis 2020. Neue Jahre von Hand im Browser exportieren. | – |
| [**Erneuerbare Leistung je Kopf** (IRENA)](https://unstats.un.org/sdgs/metadata/files/Metadata-07-0b-01.pdf) | Watt je Kopf | 2024, jährlich | 6/6 | [Frei](https://www.sdg6data.org/en/about/terms-of-use) | Bereit | Rechte gelten nur über die SDG-Schnittstelle der UN. | [Abruf](https://unstats.un.org/SDGAPI/v1/sdg/Series/Data?seriesCode=EG_EGY_RNEW&pageSize=20000) |
| [**Fördermengen von Rohstoffen** (USGS)](https://www.usgs.gov/data/mineral-commodity-summaries-2026-data-release) | Fördermenge je Rohstoff und Land, über 90 Rohstoffe | 2025, jährlich | mind. 4/6 (PER, BOL, ARG, MEX gesehen) | [Frei](https://www.usgs.gov/data/mineral-commodity-summaries-2026-data-release) | Bereit | Gegenstück zum Handel in der DB. Nennt je Rohstoff nur die größten Förderländer. Jede Ausgabe hat zwei Jahre, das letzte ist geschätzt. | [Abruf](https://pubs.usgs.gov/periodicals/mcs2026/mcs2026-gold.pdf) |
| [**Geschützte Süßwassergebiete** (KBA)](https://unstats.un.org/sdgs/metadata/files/Metadata-15-01-02.pdf) | Geschützter Anteil wichtiger Süßwassergebiete | 2025, jährlich | 6/6 | [Frei](https://www.sdg6data.org/en/about/terms-of-use) | Bereit | Rechte gelten nur über die SDG-Schnittstelle der UN. | [Abruf](https://unstats.un.org/SDGAPI/v1/sdg/Series/Data?seriesCode=ER_PTD_FRHWTR&pageSize=50000) |
| [**Viehbestand** (FAOSTAT)](https://data.fao.org/catalog/iso/d24a448b-3b62-4c09-8c1d-4a39bb599876) | Tiere je Land | 2024, jährlich | mind. 3/6 (DEU, ARG, BOL gesehen) | [Frei](https://data.fao.org/catalog/iso/d24a448b-3b62-4c09-8c1d-4a39bb599876) | Bereit | – | [Abruf](https://ourworldindata.org/grapher/cattle-livestock-count-heads) |
| [**Waldverlust** (Global Forest Watch)](https://datahub.io/core/tree-cover-loss) | Hektar je Land und Jahr | 2025, jährlich | mind. 2/6 (COL, BOL gesehen) | [Frei](https://datahub.io/core/tree-cover-loss) | Bereit | CC BY 4.0 steht bei DataHub, beim Anbieter nicht bestätigt. | – |
| [**Wasserqualität** (UNEP)](https://unstats.un.org/sdgs/metadata/files/Metadata-06-03-02.pdf) | Anteil der Gewässer in gutem Zustand | 2023, alle 3 Jahre | 6/6 | [Frei](https://www.sdg6data.org/en/about/terms-of-use) | Bereit | Rechte gelten nur über die SDG-Schnittstelle der UN. | [Abruf](https://unstats.un.org/SDGAPI/v1/sdg/Series/Data?seriesCode=EN_H2O_WBAMBQ&pageSize=50000) |
| [**Wasserwirtschaft** (UNEP)](https://unstats.un.org/sdgs/metadata/files/Metadata-06-05-01.pdf) | Umsetzung der Wasserplanung in Prozent | 2023, alle 3 Jahre | 6/6 | [Frei](https://www.sdg6data.org/en/about/terms-of-use) | Bereit | Rechte gelten nur über die SDG-Schnittstelle der UN. | [Abruf](https://unstats.un.org/SDGAPI/v1/sdg/Series/Data?seriesCode=ER_H2O_IWRMD&pageSize=50000) |
| [**Weltbank-Klimaportal** (CCKP)](https://registry.opendata.aws/wbg-cckp/) | Temperatur und Regen je Land | bis 2025, Fassung Juni 2026 | 6/6 (weltweites Raster) | [Frei](https://registry.opendata.aws/wbg-cckp/) | Bereit | Kann Open-Meteo mit nur 48 Ländern ersetzen. | – |
| [**Zertifizierter Wald** (FAO)](https://unstats.un.org/sdgs/metadata/files/Metadata-15-02-01.pdf) | Waldfläche mit Zertifikat | bis 2024 | 6/6 | [Frei](https://www.sdg6data.org/en/about/terms-of-use) | Bereit | Rechte gelten nur über die SDG-Schnittstelle der UN. | [Abruf](https://unstats.un.org/SDGAPI/v1/sdg/Series/Data?seriesCode=AG_LND_FRSTCERT&pageSize=10000) |
| [**Entwaldung durch Waren** (DeDuCE)](https://zenodo.org/records/25410316) | Kleber: Erzeugerland, Ware, Verbraucherland, Hektar Wald | 2005–2024, Fassung Dez. 2026 | 6/6 | [Frei](https://zenodo.org/records/25410316) | Bereit | Modell, keine Messung. Land- und Forstwirtschaft, kein Bergbau. | [Abruf](https://zenodo.org/api/records/25410316) |
| [**Eingewanderte Arten** (FirstRecords)](https://zenodo.org/records/18759840) | Jahr der ersten Sichtung einer fremden Art je Land | Fassung 4.0, Feb. 2026 | 6/6 | [Frei](https://zenodo.org/records/18759840) | Bereit | In Lateinamerika dünn: Bolivien 20 Einträge, Deutschland 2.276. Dort endet es zwischen 2010 und 2013. | [Abruf](https://zenodo.org/api/records/18759840) |
| [**Eigentümer von Kraftwerken, Minen, Pipelines** (GEM)](https://globalenergymonitor.org/projects/global-energy-ownership-tracker) | Kleber: Anlage, Eigentümer, Anteil, Land | Nov. 2026 | offen | [Frei](https://www.opensanctions.org/datasets/gem_energy_ownership) | Erst prüfen | Haken: Datei noch nicht geöffnet. Bündelt auch die Besitzer der Kohle- und Erzminen. CC BY 4.0 steht bei OpenSanctions, bei GEM nicht bestätigt. | – |
| [**Eisenerzminen** (GEM)](https://globalenergymonitor.org/projects/global-iron-ore-mines-tracker) | Kleber: Mine, Besitzer, Land | Sept. 2026 | mind. 5/6 (COL, PER, ARG, BOL, MEX; DEU offen) | [Frei](https://globalenergymonitor.org/creative-commons-license) | Erst prüfen | Haken: Minenliste mit Besitzern noch nicht geöffnet. Gelesen ist die Ländertabelle: Kapazität, nicht Förderung. | [Abruf](https://docs.google.com/spreadsheets/d/1IiwDY4s4zlTDkHBUGQyfzyniUeN6vz0EOUyTU70PyFw/edit?gid=0#gid=0) |
| [**Handel mit geschützten Arten** (CITES)](https://trade.cites.org/) | Kleber: Ausfuhr-, Einfuhrland, Art | ab 1975, Fassung 2026.1 | 6/6 | [Frei](https://trade.cites.org/cites_trade_guidelines/en-CITES_Trade_Database_Guide.pdf) | Erst prüfen | Haken: Download beim Anbieter ist im Test gescheitert. Eine [freie Kopie](https://zenodo.org/records/5129274) bis 2020 ist gelesen, darin auch Chinas Pandas je Zielland. Ohne CITES-Logo verwenden. | [Abruf](https://trade.cites.org/cites_trade/download_db) |
| [**Kohleminen** (GEM)](https://globalenergymonitor.org/projects/global-coal-mine-tracker/) | Kleber: Mine, Besitzer, Land | Aug. 2026 | mind. 5/6 (DEU, COL, PER, ARG, MEX; BOL offen) | [Frei](https://api.globalenergymonitor.org/catalog/metadata) | Erst prüfen | Haken: Minenliste mit Besitzern noch nicht geöffnet. Gelesen ist die Ländertabelle zur Förderung. | [Abruf](https://docs.google.com/spreadsheets/d/16LpUIA4PpV-2a7qOHpOy9-BBSxgJ9KVOrin2ggp6B1U/edit?usp=sharing) |
| [**Rohstoffverträge** (ResourceContracts)](https://resourcecontracts.org/) | Kleber: Staat, Firma, Rohstoff | offen | mind. 2/6 (PER, BOL; DEU fehlt) | [Frei](https://resourcecontracts.org/) | Erst prüfen | Haken: Unklar, ob noch gepflegt. Weitergabe unter gleicher Lizenz. | – |
| [**Arten, die es nur in einem Land gibt** (Weltbank)](https://datacatalog.worldbank.org/search/dataset/0066034/global_biodiversity_data) | Endemische und bedrohte Arten je Land | 2024 | offen | [Frei](https://datacatalog.worldbank.org/search/dataset/0066034/global_biodiversity_data) | Erst prüfen | Haken: Länderdatei (13 KB) noch nicht geöffnet. Aus GBIF berechnet, gleicht die Meldeverzerrung nur zum Teil aus. | – |
| [**Getötete Umweltschützer** (Global Witness)](https://globalwitness.org/en/campaigns/land-and-environmental-defenders/in-numbers-lethal-attacks-against-defenders-since-2012/) | Fälle je Land, Jahr und Branche | 2012–2025, jährlich | offen | [Ohne Gewinnzweck](https://globalwitness.org/en/campaigns/land-and-environmental-defenders/in-numbers-lethal-attacks-against-defenders-since-2012/) | Erst prüfen | Haken: Datei noch nicht geöffnet. | – |
| [**Hilfsgelder für Artenvielfalt** (OECD)](https://ourworldindata.org/grapher/total-oda-for-biodiversity-by-recipient) | Entwicklungshilfe für Artenvielfalt je Empfängerland | 2002–2024 | offen | [Offen](https://ourworldindata.org/grapher/total-oda-for-biodiversity-by-recipient) | Erst prüfen | Haken: Datei nicht geöffnet, Rechte offen. Das Geberland fehlt hier, ob die OECD es je Länderpaar anbietet, ist nicht nachgesehen. | – |
| [**Feste Länderfakten** (CIA World Factbook)](https://github.com/factbook/factbook.json) | Kleber: Land, Nachbarland, Grenzlänge. Dazu Küstenlänge, höchster Punkt, mittlere Höhe, gemeinsame Flüsse und Seen | letzte Fassung Anfang 2026 | 6/6 | [Frei](https://raw.githubusercontent.com/factbook/factbook.json/master/LICENSE.md) | Abgeschlossen | Die CIA hat das Factbook am 04.02.2026 eingestellt, gelesen ist eine Kopie. Ersetzt die stillgelegte Küstenlänge von SAMAYO (CI-191). Hauptstadt, Koordinaten, Fläche und Binnenstaat haben in `countries` schon eine Spalte. Eigene Ländercodes: `gm` ist Deutschland. Küstenlängen hängen von der Messweise ab. | [Abruf](https://raw.githubusercontent.com/factbook/factbook.json/master/europe/gm.json) |
| [**Waldverlust durch Minen**](https://zenodo.org/records/7307210) | Waldverlust je Mine, Rohstoff, Land und Jahr | 2001–2019 | 6/6 | [Frei](https://zenodo.org/records/7307210) | Abgeschlossen | Passt zum Thema Gold: Peru 691 km², aber fast alles ohne genannten Rohstoff. Weitergabe unter gleicher Lizenz (ODbL). | [Abruf](https://zenodo.org/api/records/7307210) |
| [**Zurückgenommener Naturschutz** (PADDDtracker)](https://zenodo.org/records/4974336) | Schutzgebiet, Land, Jahr, Grund (Bergbau, Öl, Straßen) | 1892–2021 | 4/6 (COL, PER, BOL, MEX) | [Frei](https://zenodo.org/records/4974336) | Abgeschlossen | Ungleich erfasst: Kolumbien 259 Fälle, davon 101 wegen Bergbau, Bolivien 2. Im Fokus endet es 2015. Keine Einträge heißt nicht keine Fälle. | [Abruf](https://zenodo.org/api/records/4974336) |

## Menschen und Gesellschaft

Schon in der Datenbank: UNHCR (Wert je Land), Weltbank, Henley.

| Quelle | Inhalt | Stand | Fokus | Rechte | Status | Haken und Hinweis | Daten |
|---|---|---|---|---|---|---|---|
| [**Migration und Flucht je Länderpaar** (UN, UNHCR)](https://www.un.org/development/desa/pd/content/international-migrant-stock) | Kleber: Herkunft, Aufnahmeland | 2024 und 2026 | mind. 3/6 (DEU, PER, BOL gesehen) | [Frei](https://www.unhcr.org/terms-use-datasets) | Bereit | In der DB steht nur der Wert je Land. Deutschland nennt 2024 nur 27 Herkunftsländer einzeln. | – |
| [**Schengen-Visa und Visaregeln**](https://home-affairs.ec.europa.eu/policies/schengen/visa-policy/short-stay-visas-issued-schengen-countries_en) | Kleber: Konsulat oder Pass, Zielland | 2025 und Feb. 2026 | mind. 3/6 (DEU, PER, BOL gesehen) | [Nur eigene Auswertung](https://commission.europa.eu/legal-notice_en) | Bereit | Frei sind nur die Schengen-Zahlen der EU, es gibt sie nur für Länder mit Konsulat. Die Visaregeln sind von passportindex.org ausgelesen, eine Erlaubnis ist nicht genannt. Der Stand vom Januar 2025 liegt schon auf dem Mac. | [Abruf](https://github.com/imorte/passport-index-data) |
| [**Geburtsregistrierung** (UNICEF)](https://data.unicef.org/resources/dataset/percentage-children-age-5-whose-births-registered-sex-place-residence-household-wealth-quintile/) | Anteil registrierter Kinder | bis 2025 | 6/6 | [Frei](https://data.unicef.org/resources/dataset/percentage-children-age-5-whose-births-registered-sex-place-residence-household-wealth-quintile/) | Bereit | – | [Abruf](https://sdmx.data.unicef.org/ws/public/sdmxapi/rest/data/UNICEF,PT,1.0/.PT_CHLD_Y0T4_REG?format=csv) |
| [**Gewalt in der Erziehung** (UNICEF)](https://data.unicef.org/resources/dataset/violent-discipline/) | Kinder, die in der Erziehung Gewalt erleben, Anteil | bis 2025 | 3/6 (ARG, BOL, MEX) | [Frei](https://data.unicef.org/resources/dataset/violent-discipline/) | Bereit | – | [Abruf](https://sdmx.data.unicef.org/ws/public/sdmxapi/rest/data/UNICEF,PT,1.0/.PT_CHLD_1-14_PS-PSY-V_CGVR?format=csv) |
| [**Kinder mit Behinderung** (UNICEF)](https://data.unicef.org/resources/dataset/child-functioning/) | Kinder mit Einschränkungen, Anteil | bis 2024 | 2/6 (ARG, MEX) | [Frei](https://data.unicef.org/resources/dataset/child-functioning/) | Bereit | – | [Abruf](https://sdmx.data.unicef.org/ws/public/sdmxapi/rest/data/UNICEF,FUNCTIONAL_DIFF,1.0/all?format=csv) |
| [**Soziale Absicherung** (ILO)](https://unstats.un.org/sdgs/metadata/files/Metadata-01-03-01a.pdf) | Anteil der Menschen mit mindestens einer Sozialleistung | 2015 bis 2025, unregelmäßig | 6/6 | [Frei](https://www.sdg6data.org/en/about/terms-of-use) | Bereit | Rechte gelten nur über die SDG-Schnittstelle der UN. Je Land nur einzelne Jahre. | [Abruf](https://unstats.un.org/SDGAPI/v1/sdg/Series/Data?seriesCode=SI_COV_BENFTS&pageSize=10000) |
| [**Unbezahlte Hausarbeit** (UN)](https://unstats.un.org/sdgs/metadata/files/Metadata-05-04-01.pdf) | Zeit je Geschlecht | bis 2026 | 6/6 | [Frei](https://www.sdg6data.org/en/about/terms-of-use) | Bereit | Rechte gelten nur über die SDG-Schnittstelle der UN. | [Abruf](https://unstats.un.org/SDGAPI/v1/sdg/Series/Data?seriesCode=SL_DOM_TSPD&pageSize=50000) |
| [**Zensus in den letzten zehn Jahren** (UN)](https://unstats.un.org/sdgs/metadata/files/Metadata-17-19-02a.pdf) | Wer hat gezählt, wer nicht | bis 2024 | 6/6 | [Frei](https://www.sdg6data.org/en/about/terms-of-use) | Bereit | Rechte gelten nur über die SDG-Schnittstelle der UN. | [Abruf](https://unstats.un.org/SDGAPI/v1/sdg/Series/Data?seriesCode=SG_REG_CENSUSN&pageSize=50000) |
| [**Migration je Länderpaar 1960–2000** (Weltbank)](https://datacatalog.worldbank.org/search/dataset/0039577/global-bilateral-migration-database) | Kleber: Herkunft, Aufnahmeland | 1960–2000, alle 10 Jahre | offen | [Frei](https://datacatalog.worldbank.org/search/dataset/0039577/global-bilateral-migration-database) | Erst prüfen | Haken: Datei noch nicht geöffnet. Könnte die UN-Reihe (ab 1990) nach hinten verlängern. | – |
| [**Zensus Bolivien 2024, indigene Zugehörigkeit**](https://www.ine.gob.bo/index.php/estadisticas-sociales/autoidentificacion/) | nur Bolivien | 2024 | 1/6 (BOL) | [Ohne Gewinnzweck](https://cpv2024.ine.gob.bo/index.php/aviso-legal-y-terminos-de-uso/) | Abgeschlossen | – | [Abruf](https://nimbus.ine.gob.bo/index.php/s/jPdGBH8J9eDkngi/download) |
| [**Zensus Kolumbien 2018, Indigene**](https://systema59.dane.gov.co/redcol/CNPV2018/PERSONAS_DEMOGRAFICO_Cuadros%20CNPV_2018_archivos/sheet034.htm) | nur Kolumbien | 2018 | 1/6 (COL) | [Nur eigene Auswertung](https://www.dane.gov.co/index.php/servicios-al-ciudadano/tramites/ayudas-de-navegabilidad/politica-de-uso) | Abgeschlossen | – | – |
| [**Zensus Mexiko 2020, Indigene**](https://www.inegi.org.mx/programas/ccpv/2020/) | nur Mexiko | 2020 | 1/6 (MEX) | [Frei](https://inegi.org.mx/inegi/terminos.html) | Abgeschlossen | – | [Abruf](https://www.inegi.org.mx/contenidos/saladeprensa/aproposito/2022/EAP_Pueblosind22.pdf) |
| [**Zensus Peru 2017, Ethnie**](https://www.inei.gob.pe/media/MenuRecursivo/publicaciones_digitales/Est/Lib1965/libro.pdf#page=66) | nur Peru | 2017 | 1/6 (PER) | [Frei](https://www.inei.gob.pe/media/MenuRecursivo/publicaciones_digitales/Est/Lib1965/libro.pdf#page=66) | Abgeschlossen | Das gilt nur für die Werte im Bericht. | – |

## Frauen und Rechte

Schon in der Datenbank: WEF Gender Gap, UNDP.

| Quelle | Inhalt | Stand | Fokus | Rechte | Status | Haken und Hinweis | Daten |
|---|---|---|---|---|---|---|---|
| [**DHS** (häusliche Gewalt, Verhütung)](https://api.dhsprogram.com/) | Befragungen in ärmeren Ländern | bis 2025, laufend | 4/6 (COL, PER, BOL, MEX) | [Nur eigene Auswertung](https://api.dhsprogram.com/html/terms.cfm) | Bereit | – | [Abruf](https://api.dhsprogram.com/rest/dhs/data?indicatorIds=DV_SPV1_W_POS,DV_SPVL_W_POS&breakdown=national&perpage=5000&f=csv) |
| [**Frauenquoten** (IDEA)](https://www.idea.int/data-tools/data/gender-quotas-database) | Quotenregel je Land | Dez. 2026 | 6/6 | [Ohne Gewinnzweck](https://www.idea.int/terms-and-conditions) | Bereit | Kein Download, Liste von Hand. | [Abruf](https://www.idea.int/data-tools/data/gender-quotas-database/countries) |
| [**Genitalverstümmelung** (UNICEF)](https://data.unicef.org/resources/dataset/fgm/) | Anteil betroffener Frauen | bis 2024, Fassung März 2025 | 0/6 | [Frei](https://data.unicef.org/resources/dataset/fgm/) | Bereit | 31 Länder, keins aus dem Fokus. | [Abruf](https://sdmx.data.unicef.org/ws/public/sdmxapi/rest/data/UNICEF,PT_FGM,1.0/all?format=csv) |
| [**Kinderehen** (UNICEF)](https://data.unicef.org/resources/dataset/child-marriage/) | Anteil früh Verheirateter | Fassung April 2025 | 5/6 (ohne DEU) | [Frei](https://data.unicef.org/resources/dataset/child-marriage/) | Bereit | Reihe enthält Projektionen bis 2030. | [Abruf](https://sdmx.data.unicef.org/ws/public/sdmxapi/rest/data/UNICEF,PT_CM,1.0/all?format=csv) |
| [**LGBTI-Politik** (Velasco)](https://doi.org/10.17605/OSF.IO/WTA9P) | Rechtslage je Land und Jahr | 1991–2025 | 6/6 | [Frei](https://osf.io/download/3kpdm/) | Bereit | – | [Abruf](https://osf.io/download/zp78k/) |
| [**Sexuelle Gewalt in der Kindheit** (UNICEF)](https://data.unicef.org/resources/dataset/sexual-violence-in-childhood/) | Betroffene, Anteil je Geschlecht | bis 2024 | 3/6 (COL, BOL, MEX) | [Frei](https://data.unicef.org/resources/dataset/sexual-violence-in-childhood/) | Bereit | – | [Abruf](https://sdmx.data.unicef.org/ws/public/sdmxapi/rest/data/UNICEF,PT,1.0/.PT_F_18-29_SX-V_AGE-18+PT_M_18-29_SX-V_AGE-18?format=csv) |
| [**SIGI, soziale Normen und Gesetze** (OECD)](https://data-explorer.oecd.org/vis?df%5Bag%5D=OECD.DEV.NPG&df%5Bds%5D=dsDisseminateFinalDMZ&df%5Bid%5D=DSD_GID%40DF_GID_2023&df%5Bvs%5D=&dq=......&lc=en&pd=%2C&pg=0&snb=1&to%5BTIME_PERIOD%5D=false&vw=tb) | Benachteiligung durch Normen | 2023, unregelmäßig | 6/6 | [Frei](https://www.oecd.org/en/about/terms-conditions.html) | Bereit | – | [Abruf](https://sdmx.oecd.org/public/rest/data/OECD.DEV.NPG,DSD_GID@DF_GID_2023,/.RAPFR_LND_LAW+RAPFR_LND_PCT_1.....?format=csvfilewithlabels) |
| [**Verhütung: gedeckter Bedarf** (UN DESA)](https://unstats.un.org/sdgs/metadata/files/Metadata-03-07-01.pdf) | Frauen, die moderne Verhütung bekommen, wenn sie wollen | 2023, alle 2 Jahre | 5/6 (ohne DEU) | [Frei](https://www.sdg6data.org/en/about/terms-of-use) | Bereit | Rechte gelten nur über die SDG-Schnittstelle der UN. | [Abruf](https://unstats.un.org/SDGAPI/v1/sdg/Series/Data?seriesCode=SH_FPL_MTMM&pageSize=20000) |
| [**Women, Business and the Law** (Weltbank)](https://wbl.worldbank.org/en/data/download-data) | Gesetze zu Frauen und Arbeit | 2026, jährlich | 6/6 | [Frei](https://datacatalog.worldbank.org/search/dataset/0038489/women-business-and-the-law) | Bereit | – | [Abruf](https://wbl.worldbank.org/content/dam/sites/wbl/documents/2026/WBL26_FINAL_ALL.xlsx) |
| [**Women, Peace and Security Index** (Georgetown)](https://giwps.georgetown.edu/the-index/) | Lage der Frauen als Index | 2025, alle 2 Jahre | 6/6 | [Nur eigene Auswertung](https://giwps.georgetown.edu/wp-content/uploads/2025/10/WPS-Index-2025-Report.pdf) | Bereit | Bericht CC BY-NC 4.0, die Datei selbst nennt keine Lizenz. | [Abruf](https://giwps.georgetown.edu/wp-content/uploads/2025/10/WPS-Index-2025-Data.xlsx) |
| [**Abtreibungsgesetze weltweit**](https://reproductiverights.org/maps/worlds-abortion-laws/) | Rechtslage je Land | ein Stand, 2023 | 6/6 | [Offen](https://reproductiverights.org/maps/worlds-abortion-laws/) | Abgeschlossen | – | [Abruf](https://reproductiverights.org/wp-content/uploads/2025/10/WALM_2023-v3-Updated_12-20-23.pdf) |
| [**Gesetze zu LGBTI** (ILGA)](https://ilga.org/news/laws-on-us-2024-lgbti-human-rights/) | Rechtslage je Land | Bericht 2024 | 6/6 | [Frei](https://ilga.org/faq/) | Abgeschlossen | Das gilt für den Bericht, CC BY-SA 4.0. | [Abruf](https://ilga.org/wp-content/uploads/2024/05/Laws_On_Us_2024.pdf) |

## Kultur und Werte

Schon in der Datenbank: World Values Survey, World Happiness Report, Edelman, CAF, Pew (Religionen), UNESCO (Welterbe, Kulturerbe), IMDb, Glottolog, Samayo, Hofstede.

| Quelle | Inhalt | Stand | Fokus | Rechte | Status | Haken und Hinweis | Daten |
|---|---|---|---|---|---|---|---|
| [**Museumssammlungen** (Smithsonian, Met)](https://smithsonian-open-access.s3-us-west-2.amazonaws.com/metadata/edan/index.txt) | Kleber: Herkunft des Objekts, Museum, Sammler | Dez. 2026 | offen | Frei | Bereit | Nur Smithsonian gelesen, die übrigen Museen nicht. | – |
| [**Afrobarometer, Runde 10**](https://www.afrobarometer.org/survey-resource/merged-round-10-data-38-countries-2025/) | Meinungen in Afrika | 2025, etwa alle 2 Jahre | 0/6 | [Nur eigene Auswertung](https://www.afrobarometer.org/data/data-usage-and-access-policy/) | Bereit | 38 Länder, nur Afrika. | [Abruf](https://www.afrobarometer.org/wp-content/uploads/2026/10/AB_R10.Merge-Dataset_25Feb26.38ctry.release.sav.zip) |
| [**Einschränkung der Religion** (Pew)](https://www.pewresearch.org/religion/2026/06/15/religious-restrictions-2023-methodology/) | Druck von Staat und Gesellschaft auf Religion | bis 2023, Fassung Juni 2026 | 6/6 | [Nur eigene Auswertung](https://www.pewresearch.org/about/terms-and-conditions/) | Bereit | – | [Abruf](https://www.pewresearch.org/wp-content/uploads/sites/20/2026/06/pr_26.06.15_restrictions_appendix-e.pdf) |
| [**Radiosender je Land** (Radio Browser)](https://www.radio-browser.info/) | Zahl der Sender | täglich | 6/6 | [Frei](https://www.radio-browser.info/) | Bereit | – | [Abruf](https://de1.api.radio-browser.info/json/countries?hidebroken=true) |
| [**Fußball-Länderspiele seit 1872**](https://github.com/martj42/international_results) | Kleber: Mannschaft, Gegner, Austragungsland | 1872 bis Nov. 2026, laufend | 6/6 | [Frei](https://raw.githubusercontent.com/martj42/international_results/master/LICENSE) | Bereit | 50.093 Spiele, nur Männer. Privat gepflegt, keine amtliche Quelle. Alte Staaten brauchen eine Zuordnung. | [Abruf](https://raw.githubusercontent.com/martj42/international_results/master/results.csv) |
| [**Geraubte Kulturgüter** (UNIDROIT 1995)](https://www.unidroit.org/instruments/cultural-property/1995-convention/status/) | Vertragsstaaten und Erklärungen | Statusliste, Jan. 2025 | 5/6 (ohne DEU) | [Offen](https://www.unidroit.org/instruments/cultural-property/1995-convention/status/) | Erst prüfen | Haken: Keine Nutzungsregel genannt. Zeigt nur Vertragsstaaten, keine Objekte. | – |
| [**Asian Barometer, Welle 5**](https://asianbarometer.org/content?nid=56) | Meinungen in Asien | 2018–2021 | 0/6 | [Offen](https://asianbarometer.org/content?nid=56) | Abgeschlossen | Zugang nur auf Antrag. | – |
| [**European Values Study**](https://europeanvaluesstudy.eu/full-release-of-the-evs-2017-integrated-datasets/) | Werte, nur Europa | 2017–2020 | 1/6 (DEU) | [Offen](https://europeanvaluesstudy.eu/full-release-of-the-evs-2017-integrated-datasets/) | Abgeschlossen | 36 Länder in Europa. | – |
| [**Global Preference Survey**](https://gps.econ.uni-bonn.de/about) | Vertrauen, Geduld, Risiko | 2012 | 6/6 | [Ohne Gewinnzweck](https://gps.econ.uni-bonn.de/downloads) | Abgeschlossen | – | [Abruf](https://gps.econ.uni-bonn.de/rankings) |
| [**Religion and State 3**](https://ras.thearda.com/ras-downloads) | Verhältnis Staat und Religion | 1990–2014 | 6/6 | [Nur eigene Auswertung](https://thearda.com/data-archive?fid=RAS3COMP&tab=3) | Abgeschlossen | – | [Abruf](https://osf.io/download/tsjzu) |

## Technik und Wissen

Schon in der Datenbank: Nobelpreise, Weltbank (Internet, Mobilfunk, Luft- und Schienenverkehr).

| Quelle | Inhalt | Stand | Fokus | Rechte | Status | Haken und Hinweis | Daten |
|---|---|---|---|---|---|---|---|
| [**Artenfunde je Länderpaar** (GBIF)](https://www.gbif.org/) | Kleber: Fundland, veröffentlichendes Land | täglich | mind. 2/6 (DEU, PER gesehen) | [Ohne Gewinnzweck](https://www.gbif.org/terms) | Bereit | GBIF ist in der DB, neu ist das Länderpaar. Lizenz je Datensatz verschieden, etwa 14 % ohne Gewinnzweck (Stichprobe). Der ganze Bestand (275 GB) lässt sich je Land, Jahr und Art verdichten, dafür sind rund 11 GB zu lesen. | – |
| [**Forscherumzüge zwischen Ländern**](https://zenodo.org/records/20487917) | Kleber: Herkunft, Zielland | bis 2022, Fassung Mai 2026 | 6/6 | [Frei](https://zenodo.org/records/20487917) | Bereit | – | – |
| [**Wikipedia-Aufrufe je Land**](https://doc.wikimedia.org/generated-data-platform/aqs/analytics-api/concepts/country-data.html) | Kleber: Land und gelesener Artikel | laufend, monatlich | 6/6 | [Frei](https://doc.wikimedia.org/generated-data-platform/aqs/analytics-api/documentation/access-policy.html) | Bereit | – | [Abruf](https://wikimedia.org/api/rest_v1/metrics/pageviews/top-by-country/en.wikipedia/all-access/2026/11) |
| [**Flugverkehr** (ICAO)](https://unstats.un.org/sdgs/metadata/files/Metadata-09-01-02.pdf) | Personenkilometer | 2024, jährlich | 6/6 | [Frei](https://www.sdg6data.org/en/about/terms-of-use) | Bereit | Passagierzahlen hat die DB schon. Rechte gelten nur über die SDG-Schnittstelle der UN. | [Abruf](https://unstats.un.org/SDGAPI/v1/sdg/Series/Data?seriesCode=IS_RDP_PFVOL&pageSize=50000) |
| [**GitHub-Entwickler je Land**](https://github.com/github/innovationgraph) | Zahl der Entwicklerkonten | 2026, je Quartal | 6/6 | [Frei](https://raw.githubusercontent.com/github/innovationgraph/main/LICENSE.md) | Bereit | – | [Abruf](https://raw.githubusercontent.com/github/innovationgraph/main/data/developers.csv) |
| [**Internetnutzung nach Geschlecht** (ITU)](https://unstats.un.org/sdgs/metadata/files/Metadata-17-08-01.pdf) | Nutzer, Anteil je Geschlecht | bis 2025 | 6/6 | [Ohne Gewinnzweck](https://datahub.itu.int/about/) | Bereit | Den Gesamtwert hat die DB schon, neu ist nur das Geschlecht. | [Abruf](https://unstats.un.org/SDGAPI/v1/sdg/Series/Data?seriesCode=IT_USE_ii99&pageSize=20000) |
| [**Säugetier-Erstfunde**](https://zenodo.org/records/20244723) | Kleber: Fundland, Sammlungsland | 1990–2025, einmalig 2026 | 5/6 (ohne DEU als Fundland) | [Frei](https://zenodo.org/records/20244723) | Abgeschlossen | – | – |

## Bildung

Schon in der Datenbank: UNDP (Schuljahre), Weltbank (Alphabetisierung).

| Quelle | Inhalt | Stand | Fokus | Rechte | Status | Haken und Hinweis | Daten |
|---|---|---|---|---|---|---|---|
| [**ICCS** (politische Bildung)](https://www.iea.nl/data-tools/repository/iccs) | Wissen über Staat und Bürger | 2022, unregelmäßig | 3/6 (COL, PER, MEX) | [Nur eigene Auswertung](https://www.iea.nl/sites/default/files/2019-05/Disclaimer%20and%20License%20Agreement.pdf) | Bereit | IEA erlaubt nur nicht kommerzielle Bildung und Forschung. | – |
| [**PIAAC** (Fähigkeiten Erwachsener)](https://www.oecd.org/en/data/datasets/piaac-2nd-cycle-database.html) | Lesen und Rechnen im Alltag | 2023, unregelmäßig | 3/6 (DEU, PER, MEX) | [Frei](https://www.oecd.org/en/about/terms-conditions.html) | Bereit | – | [Abruf](https://stat.link/eb8dxq) |
| [**PIRLS** (Lesen)](https://www.iea.nl/data-tools/repository/pirls) | Leseleistung je Land | 2021, alle 5 Jahre | 3/6 (DEU, COL, ARG) | [Nur eigene Auswertung](https://www.iea.nl/sites/default/files/2019-05/Disclaimer%20and%20License%20Agreement.pdf) | Bereit | IEA erlaubt nur nicht kommerzielle Bildung und Forschung. | – |
| [**TIMSS** (Mathe, Naturwissenschaft)](https://www.iea.nl/data-tools/repository/timss) | Schülerleistung je Land | 2023, alle 4 Jahre | mind. 2/6 (DEU, COL; ARG und MEX offen) | [Nur eigene Auswertung](https://www.iea.nl/sites/default/files/2019-05/Disclaimer%20and%20License%20Agreement.pdf) | Bereit | IEA erlaubt nur nicht kommerzielle Bildung und Forschung. | – |
| [**STEP** (Fähigkeiten, Haushalte)](https://microdata.worldbank.org/collections/step) | Fähigkeiten in ärmeren Ländern | 2011–2016 | 2/6 (COL, BOL) | [Nur eigene Auswertung](https://microdata.worldbank.org/terms-of-use) | Abgeschlossen | Weitergabe nur mit Erlaubnis. | – |

## Gesundheit

Schon in der Datenbank: WHO, Weltbank, UNDP, FAO (Ernährung), Welthungerindex.

| Quelle | Inhalt | Stand | Fokus | Rechte | Status | Haken und Hinweis | Daten |
|---|---|---|---|---|---|---|---|
| [**Geburten mit Fachpersonal** (UNICEF, WHO)](https://data.unicef.org/resources/dataset/delivery-care/) | Geburten mit Hebamme oder Arzt, Anteil | bis 2025 | 6/6 | [Frei](https://data.unicef.org/resources/dataset/delivery-care/) | Bereit | – | [Abruf](https://sdmx.data.unicef.org/ws/public/sdmxapi/rest/data/UNICEF,MNCH,1.0/.MNCH_SAB?format=csv) |
| [**Drogenkonsum, auch Cannabis** (UNODC)](https://data.unodc.org/datareport/druguse) | Anteil der 15- bis 64-Jährigen, die im letzten Jahr konsumiert haben | Juni 2026, jährlich | offen | Offen | Erst prüfen | Haken: Länderwerte und Nutzungsrechte noch nicht gelesen. Umfragen aus verschiedenen Jahren, Länder nur grob vergleichbar. | – |
| [**Bluthochdruck** (NCD-RisC)](https://www.ncdrisc.org/blood-pressure-raised-map.html) | Menschen mit Bluthochdruck, Anteil | 1975–2015 | 6/6 | [Offen](https://www.ncdrisc.org/blood-pressure-raised-map.html) | Abgeschlossen | – | [Abruf](https://www.ncdrisc.org/json/bp-az/mini-country-raisedbp-prevalence.json) |

## Geschichte

Schon in der Datenbank: Maddison, COW, EPR, COLDAT.

| Quelle | Inhalt | Stand | Fokus | Rechte | Status | Haken und Hinweis | Daten |
|---|---|---|---|---|---|---|---|
| [**Berühmte Menschen: Geburts- und Sterbeort** (Pantheon)](https://pantheon.world/data/datasets) | Kleber: Geburtsland, Sterbeland | Fassung 2025 | 6/6 | [Frei](https://pantheon.world/en/data/permissions) | Bereit | 126.582 Personen, davon 48.661 mit beiden Ländern. Nach heutigen Grenzen. Zeigt Ruhm auf Wikipedia, nicht Wanderung insgesamt. Weitergabe unter gleicher Lizenz. | [Abruf](https://storage.googleapis.com/pantheon-public-data/person_2025_update.csv.bz2) |
| [**Alte Reiche und Staaten** (Cliopatria)](https://zenodo.org/records/13363121) | Welches Reich herrschte wann wo, als Karte | 3400 v. Chr. bis 2024 | 6/6 | [Frei](https://zenodo.org/records/13363121) | Erst prüfen | Haken: Stichprobe mit sechs Städten fand Fehler, zum Beispiel Potosí 1824–1829 bei Großkolumbien. Vor Nutzung je Land prüfen. | [Abruf](https://zenodo.org/api/records/13363121) |
| [**Botschaften seit 1817** (COW)](https://correlatesofwar.org/?p=226) | Kleber: Entsendeland, Gastland | 1817–2005, meist alle 5 Jahre | offen | [Offen](https://correlatesofwar.org/?p=226) | Erst prüfen | Haken: Datei noch nicht geöffnet. Rechte nicht genannt. | – |
| [**Gebietsansprüche** (ICOW)](https://paulhensel.org/icowterr.html) | Kleber: Land, Land, umstrittenes Gebiet | 1816–2001 | offen | [Nur eigene Auswertung](https://paulhensel.org/icowterr.html) | Erst prüfen | Haken: Datei noch nicht geöffnet. Ob Boliviens Zugang zum Meer drin ist, ist offen. | – |
| [**Handel seit 1827** (TRADHIST, CEPII)](https://cepii.fr/CEPII/en/bdd_modele/bdd_modele_item.asp?id=32) | Kleber: Ausfuhrland, Einfuhrland | 1827–2014 | offen | [Frei](https://cepii.fr/CEPII/en/bdd_modele/bdd_modele_item.asp?id=32) | Erst prüfen | Haken: Datei noch nicht geöffnet. Schließt die Lücke zwischen RICardo (bis 1938) und BACI (ab 1995). | – |
| [**Silber der Kolonialzeit** (HGIS de las Indias)](https://dataverse.yale.edu/dataverse/indias-hgis) | Silber je königlicher Kasse, dazu Zwangsarbeit für Potosí und Huancavelica | 1545–1808 | offen | [Offen](https://dataverse.yale.edu/dataverse/indias-hgis) | Erst prüfen | Haken: Nur die Übersicht gelesen, Server war am 24.12. nicht erreichbar, Rechte offen. Passt zu Peru, Bolivien und Gold. | – |
| [**Handel 1787–1938** (RICardo)](https://github.com/medialab/ricardo_data) | Kleber: Land oder Kolonie, Handelspartner | 1787–1938 | 6/6 | [Frei](https://raw.githubusercontent.com/medialab/ricardo_data/master/README.md) | Abgeschlossen | Wird noch gepflegt. Weitergabe unter gleicher Lizenz. | – |
| [**Sklavenschiffe über den Atlantik**](https://legacy.slavevoyages.org/blog/downloads-trans-atlantic) | Kleber: Abfahrt, Ziel, Flagge | Fassung 2020 | offen | [Ohne Gewinnzweck](https://legacy-aws.slavevoyages.org/blog/legal) | Abgeschlossen | Die Fakten sind gemeinfrei, geschätzte Werte nur ohne Gewinnzweck. | [Abruf](https://legacy.slavevoyages.org/documents/download/tastdb-exp-2020.sav) |
| [**World Treaty Index**](https://zenodo.org/records/5159745) | Kleber: Staat, Staat, Vertragsthema | 1900 bis etwa 2003 | mind. 3/6 (DEU, PER, BOL gesehen) | [Nur eigene Auswertung](https://zenodo.org/records/5159745) | Abgeschlossen | Wer die Rechte hält, ist nicht geklärt. | – |
| [**Historische Grenzen** (CShapes 2.0)](https://icr.ethz.ch/data/cshapes/) | Grenzverlauf je Jahr | 1886–2019 | offen | [Ohne Gewinnzweck](https://icr.ethz.ch/data/cshapes/) | Abgeschlossen | Nur der Anfang der Datei gelesen. | [Abruf](https://icr.ethz.ch/data/cshapes/CShapes-2.0.csv) |
| [**Staatenliste** (Gleditsch/Ward)](https://raw.githubusercontent.com/andybega/states/master/man/gwstates.Rd) | Beginn und Ende von Staaten | 1816–2011 | 6/6 | [Nur eigene Auswertung](https://raw.githubusercontent.com/andybega/states/master/DESCRIPTION) | Abgeschlossen | Hilfstabelle für alte Staaten. | [Abruf](https://raw.githubusercontent.com/andybega/states/master/data/gwstates.rda) |
| [**Herkunft der Nutzpflanzen** (Khoury u. a.)](https://zenodo.org/records/5006466) | Kleber: Land, Ursprungsregion der Pflanzen in Anbau und Ernährung | 1961–2011 | 6/6 | [Frei](https://zenodo.org/records/5006466) | Abgeschlossen | Verbindet mit Regionen, nicht mit einzelnen Ländern. | [Abruf](https://zenodo.org/api/records/5006466) |
| [**Lehnwörter** (WOLD)](https://zenodo.org/records/5139859) | Kleber: Sprache, Sprache, aus der das Wort kommt | 2009, Fassung 2021 | ohne Länder | [Frei](https://zenodo.org/records/5139859) | Abgeschlossen | Nur 41 Sprachen, heutiges Deutsch und Spanisch fehlen als Empfänger. Land nur über Glottolog. | [Abruf](https://zenodo.org/api/records/5139859) |

## Reserve

Brauchbar, aber gerade nicht gebraucht.

| Thema | Quelle | Warum nur Reserve |
|---|---|---|
| Geld und Handel | **Atlas of Economic Complexity** | Aus Comtrade berechnet. Hilft, falls Lücken bei Comtrade bleiben. |
| Geld und Handel | **Bankenkonzentration** (Weltbank GFDD) | Marktanteil der größten Banken, endet 2021. |
| Geld und Handel | **Briefkastenfirmen** (ICIJ Offshore Leaks) | 814.344 Firmen mit Beteiligten, Daten bis 2020, frei. Für eine konkrete Frage zu einem Namen. Ein Eintrag beweist kein Fehlverhalten. |
| Geld und Handel | **Mindestlohn** (ILO) | Gesetzlicher Mindestlohn je Monat. Länder und letztes Jahr noch nicht nachgesehen. |
| Geld und Handel | **OECD Produktmarktregulierung** (PMR) | Wie stark Staaten Wettbewerb bremsen, 1998 bis 2024, rund 47 Länder, CC BY 4.0. Mexiko und Argentinien ja, Kolumbien und Peru nicht in der Liste. |
| Geld und Handel | **SEDLAC** | Haushaltsdaten Lateinamerika, Tiefe zur Weltbank-Armut. |
| Geld und Handel | **Töchter der US-Konzerne** (SEC, aufbereitet von PUDL) | Mutter, Tochter und Land, 1993–2023, frei. Anteil nur bei jeder zehnten Zeile, mit Lesefehlern. GLEIF zuerst. |
| Geld und Handel | **UN Tourism** (Ankünfte, Beschäftigte) | Bis 2024 frei ladbar, aber Herkunft nur nach Weltregion. Peru und Bolivien enden 2022. |
| Geld und Handel | **Weltbank B-READY, Marktwettbewerb** | Kolumbien, Peru und Mexiko seit 2024, Deutschland, Argentinien und Bolivien erst mit Ausgabe 2026. Dann neu ansehen. |
| Geld und Handel | **WIID Ungleichheit** | Dritte Quelle neben WID und SWIID. |
| Macht und Staat | **BTI Bertelsmann** | Überschneidet sich mit V-Dem und WGI. Gut als zweite Meinung. |
| Macht und Staat | **Database of Political Institutions** (IDB) | Sitze und Stimmen der größten Parteien je Land, 1975 bis 2023. Einfacher als Wahlkreisdaten, aber ohne kleine Parteien. |
| Macht und Staat | **GDELT** | Riesige Datenmenge, hoher Aufwand. |
| Macht und Staat | **Global Terrorism Database** | Endet 2019. Besser als der Index, weil Einzelereignisse. |
| Macht und Staat | **Global Terrorism Index** | UCDP und ACLED decken Gewalt ab. |
| Macht und Staat | **Igarapé Homicide Monitor** | Morde je Stadt in Lateinamerika. Pflege offen. |
| Macht und Staat | **Media Pluralism Monitor** | Nur EU und Kandidaten. |
| Macht und Staat | **OONI Netzsperren** | Misst weltweit gesperrte Webseiten, täglich. Riesige Rohmessungen, hoher Aufwand. |
| Macht und Staat | **Putsche seit 1946** ([Center for Systemic Peace](https://systemicpeace.org/inscrdata.html)) | Je Land und Jahr, 1946–2021, alle sechs Fokusländer (Deutschland vor 1990 als Ost und West). Dritte Zählung neben Cline und Powell/Thyne, zählt auch geplante und behauptete Putsche. Nicht weitergeben ohne Erlaubnis. Datei liegt auf dem Mac (`data/raw/_ungenutzt/csp_coups/2021/`). |
| Macht und Staat | **ParlGov** | Nur EU und OECD, MARPOR ist da. |
| Macht und Staat | **OpenSanctions** (Sanktionen und Politiker) | 3.964.165 Einträge, täglich, alle sechs Länder. Nur ohne Gewinnzweck. Stark für Personen in öffentlichen Rollen. |
| Macht und Staat | **Paths to Power** (Minister-Herkunft) | Politiker und ihr Studienland, 141 Länder. Endet 2021, bei ärmeren Ländern fehlt viel. |
| Macht und Staat | **UNODC Koka Bolivien** | Ein Land, Methodenbruch 2024. Stark für eine Bolivien-Geschichte. |
| Macht und Staat | **V-Party** | Endet 2019. Gut für Populismus. |
| Macht und Staat | **Wahrheitskommissionen** | Rund 50 Fälle, von Hand. Gut für Geschichte. |
| Macht und Staat | **WhoGov** (Regierungsmitglieder) | Minister je Land und Jahr seit 1966, 177 Länder. Keine Wahlergebnisse, Lizenz nicht gefunden. |
| Macht und Staat | **World Prison Brief** | Haftzahlen kommen schon von UNODC. Nur für Lücken. |
| Natur und Rohstoffe | **DesInventar** | Lateinamerika, regional. Einzelne Katastrophen. |
| Natur und Rohstoffe | **ERA5 / Copernicus** | Rasterkarte, Open-Meteo und das Weltbank-Klimaportal nutzen sie schon. |
| Natur und Rohstoffe | **Falchi Lichtverschmutzung** | Rasterkarte, ein Stand. |
| Natur und Rohstoffe | **INFORM Risk Index** | Ähnlich dem WorldRiskIndex, der schon abgeholt wird. |
| Natur und Rohstoffe | **IUCN Rote Liste** | Token nötig, Lizenz eng. Erst nach dem neuen GBIF. |
| Natur und Rohstoffe | **Köppen-Geiger Klimazonen** | Rasterkarte. Gut als feste Ländereigenschaft. |
| Natur und Rohstoffe | **MapBiomas Bolivia und RAISG** | Landnutzung im Amazonasraum. Für eine Bolivien-Geschichte. |
| Natur und Rohstoffe | **Meteostat** | Einzelne Wetterstationen. |
| Natur und Rohstoffe | **Minen weltweit** (ICMM) | 7.270 Minen und Hütten mit Ort und Rohstoff, Nov. 2026, frei. Kein Besitzer. |
| Natur und Rohstoffe | **NASA Black Marble** (Nachtlicht) | Rasterkarte. Spannend als Gegenprobe zum BIP. |
| Natur und Rohstoffe | **NOAA IBTrACS Wirbelstürme** | Bahnen statt Länderwerte. |
| Natur und Rohstoffe | **SENAMHI Wetter Bolivien** | Nur PDF und Excel. |
| Natur und Rohstoffe | **USGS Erdbeben** | Einzelbeben, Land muss zugeordnet werden. |
| Natur und Rohstoffe | **WAHIS Tierseuchen** | Nur Web-Export. |
| Natur und Rohstoffe | **WDPA Schutzgebiete** | Flächenanteile sind über die Weltbank in der DB. |
| Natur und Rohstoffe | **WorldClim und CHELSA** | Rasterkarte, CCKP zuerst. |
| Natur und Rohstoffe | **AVONET** (Vogelmerkmale) | Maße und Lebensweise aller Vogelarten. Ohne Land, passt über den Artnamen zu GBIF. |
| Natur und Rohstoffe | **Flamingos und Lithium** (Atacama) | Zählungen und Wasserentnahme 1985–2018, nur Chile. Für eine Lithium-Geschichte. Seit 1997 zeigen die Rohzahlen keinen klaren Trend, 1989–1996 fehlen. |
| Natur und Rohstoffe | **GloBI** (wer frisst wen) | Beziehungen zwischen Arten, frei (CC0), 2,4 GB. Kein Länderwert. |
| Natur und Rohstoffe | **iNaturalist Open Data** | Freie Tierfotos mit Fundort, Abzug 37 GB. Für ein Natur-Abteil, nicht für Ländervergleiche. |
| Natur und Rohstoffe | **IUU Fishing Risk Index** | Risiko illegaler Fischerei, 152 Küstenländer, 2019 bis 2025. Keine Lizenz genannt. |
| Natur und Rohstoffe | **Living Planet Database** | Tierbestände über die Zeit. Download nur mit Namen, E-Mail und Zweck. |
| Natur und Rohstoffe | **Naturverlust im Agrarhandel** | Länderpaare 2000–2020, aber nur 49 Volkswirtschaften, im Fokus nur Deutschland und Mexiko. |
| Menschen und Gesellschaft | **Generations and Gender Survey** | Einzelbefragungen in wenigen Ländern, Registrierung. |
| Menschen und Gesellschaft | **IOM DTM Vertreibung** | Nur Krisenländer, Bewegung innerhalb von Ländern. |
| Menschen und Gesellschaft | **OECD Family Database** | Nur OECD-Länder. |
| Menschen und Gesellschaft | **R4V Venezuela** | Venezolaner je Aufnahmeland, nur ein Herkunftsland. |
| Menschen und Gesellschaft | **WorldPop** | Rasterkarte, braucht eigene Auswertung. |
| Frauen und Rechte | **CEPAL Femizide** | 2005 bis 2024. Laut CEPAL zwischen Ländern nicht immer vergleichbar. |
| Frauen und Rechte | **Equaldex** | Von Nutzern gepflegt. ILGA und Velasco stehen schon im Katalog. |
| Frauen und Rechte | **Williams Institute, Akzeptanz LGBTQ** | Endet 2020. |
| Frauen und Rechte | **WomanStats** | 176 Länder, Registrierung. |
| Kultur und Werte | **ARDA** | Archiv mit 1.400 Dateien, kein einzelner Datensatz. |
| Kultur und Werte | **CLDR** | Welche Sprache in welchem Land, brauchbar als Ergänzung zu Glottolog. |
| Kultur und Werte | **D-PLACE** | Über 1.400 Gesellschaften, vorindustriell. Selten genutzt, aber nicht je Land. |
| Kultur und Werte | **Database of Religious History** | Historisch, Einträge von Fachleuten. |
| Kultur und Werte | **Discogs** | Veröffentlichungen nach Land, zweite Wahl nach MusicBrainz. |
| Kultur und Werte | **Eurobarometer** | Nur EU, seit 1970. |
| Kultur und Werte | **European Social Survey** | Nur Europa, Registrierung. |
| Kultur und Werte | **FIFA-Rangliste** | Nur Männer, inoffizielle Abzüge. |
| Kultur und Werte | **Global Jukebox** | Musikstile je Kultur, nicht je Land. |
| Kultur und Werte | **GLOBE Project** | 62 Länder, ein Zeitpunkt, Hofstede ist schon da. |
| Kultur und Werte | **Index Translationum** (Übersetzungen) | Sprache zu Sprache, echter Kleber, aber 2008 eingefroren. |
| Kultur und Werte | **Latinobarómetro** | Ähnelt LAPOP, bis 2024. Weitergabe verboten. |
| Kultur und Werte | **MusicBrainz** | Musik nach Land, großer Datenbankabzug. |
| Kultur und Werte | **Native Land Digital** | Gebiete ohne amtliche Grenzen, Hinweis Pflicht. |
| Kultur und Werte | **PHOIBLE** | Laute je Sprache, sehr speziell. |
| Kultur und Werte | **Reuters Digital News Report** | Umfrage zu Nachrichten und Vertrauen, jährlich, nur PDF. Ausgabe 2025: 48 Länder und Märkte, ohne Bolivien. Die Berichte 2012 bis 2025 liegen auf dem Mac (`data/raw/_ungenutzt/reuters/2012-2025/`), die [Ausgabe 2026](https://reutersinstitute.politics.ox.ac.uk/digital-news-report/2026/dnr-executive-summary) fehlt dort. |
| Kultur und Werte | **UNESCO Creative Cities** | Rund 350 Städte, klein. |
| Kultur und Werte | **WALS Sprachmerkmale** | Je Sprache, Glottolog ist da. |
| Technik und Wissen | **Eurostat Schiene** | Nur EU. |
| Gesundheit | **EUDA Drogen in Europa** | Nur EU, Norwegen, Türkei. |
| Gesundheit | **FAO/WHO GIFT** | Einzelne Ernährungsstudien. |
| Gesundheit | **IHME Global Burden of Disease** | Todesursachen weltweit. Nur nicht kommerziell, keine Weitergabe. |
| Gesundheit | **UNAIDS AIDSinfo** | HIV-Kernwerte sind über die Weltbank in der DB. Nur für Tiefe. |
| Gesundheit | **WHO Mental Health Atlas** | Alle drei Jahre, nur PDF. |
| Geschichte | **Chronicling America** | US-Zeitungen, nur für eine einzelne Geschichte. |
| Geschichte | **Clio-Infra** | Historische Reihen bis 500 Jahre zurück, nicht laufend. |
| Geschichte | **Seshat** | Antike bis heute, lückenhaft, hoher Aufwand. |
| Geschichte | **Alte DNA** (AADR) | Fundorte alter Menschen, nach Land und Zeit. In Kolumbien und Bolivien je nur 21. |
| Geschichte | **Cultura** (Wikidata-Personen) | 13 Millionen Personen, an Cliopatria gekoppelt. Sehr groß, Pantheon zuerst. |
| Geschichte | **Digital Benin** | Wo die Benin-Bronzen heute liegen. Kein Datensatz zum Laden gefunden. |
| Geschichte | **Epidemien seit 1500** (Marani u. a.) | 549 Einträge, frei. Peru, Bolivien und Kolumbien haben je einen. |
| Geschichte | **Erfindungen nach Ort** (Hotham) | Aus Wikipedia und Wikidata, von einer Person zusammengestellt. |
| Geschichte | **Global Macro Database** | Wirtschaft und Staatspleiten teils seit 1086. Nur für Forschung, Lehre und gemeinnützige Organisationen, für dich nur auf Anfrage. |
| Geschichte | **Global Sanctions Data Base** | Sanktionen je Länderpaar 1950–2025. Nur über ein Formular. |
| Geschichte | **International Military Intervention** | Eingriffe je Länderpaar 1946–2005, Zugang bei ICPSR nicht geprüft. |
| Geschichte | **Schiffslogbücher** (CLIWOC) | Fahrten 1750–1850. Vor allem britische und niederländische, dazu spanische Schiffe. |
| Geschichte | **Sprachfamilien je Land** (Hotham) | Aus Glottolog gezählt, das schon in der Datenbank ist. |
| Geschichte | **Stadestér** (Städte seit 3000 v. Chr.) | Einwohner von rund 41.000 Städten, frei. Viele Werte sind geschätzt. |
| Geschichte | **Woher Musiker kommen** (Hotham) | Geburtsorte aus Wikidata. MusicBrainz und Pantheon zuerst. |

## Zum Zitieren, nicht zum Laden

| Quelle | Wofür | Warum nicht laden |
|---|---|---|
| [Media Ownership Monitor](https://www.mom-gmr.org/en/) | Wem private Medien gehören, 29 Länder mit je einer Studie: Kolumbien 2015, Peru 2016, Mexiko 2017/18, Argentinien 2018/19, Deutschland 2024 | Kein Download gefunden, je Land ein Zeitpunkt, CC BY-ND |
| [Freedom on the Net](https://freedomhouse.org/article/new-report-authoritarian-internet-controls-drive-16th-consecutive-year-decline-global) | Berichte zur Netzfreiheit, 38 Länder, darunter Mexiko und Argentinien, Ausgabe 2026 | Zahlen dafür besser aus V-Dem |
| [EurOMo](https://media-ownership.eu/) | Medienbesitzer in der EU, Ausgaben 2023 und 2025 | Nur EU, Download und Lizenz nicht gefunden |
| [ETC Group, Top 10 2026](https://www.etcgroup.org/sites/www.etcgroup.org/files/files/top_10_2026_en.pdf) | Konzernmacht bei Saatgut, Pestiziden, Landmaschinen, Weltmarkt 2024 | Nur PDF, keine Lizenz genannt |
| [Descubre VC](https://www.descubre.vc/en/rounds/2026) | Start-up-Runden in Lateinamerika mit Investoren, 2026 bisher 353 Runden: Mexiko 38, Argentinien 37, Kolumbien 33, Peru 4, Bolivien keine | Datenbank darf nicht kopiert werden, kurze Zitate mit Link sind erlaubt |

## Abgehakt, nicht erneut suchen

- Schon in der Datenbank oder gleichwertig ersetzt: WHO GISAH und GHED, JMP Wasser und Sanitär, Kindersterblichkeit (UNIGME), Impfquoten (WUENIC), Übergewicht und Diabetes (NCD-RisC), Logistics Performance Index, die Weltbank-Sammlungen HNP, HCI und ESG, Schienendaten der Weltbank, COW-Allianzen, Hafenanbindung je Land (Weltbank, bis 2021), Handel je Länderpaar beim IWF (DOTS), Inglehart-Welzel-Karte.
- Schon an anderer Stelle in Arbeit: OECD PISA, Weltbank Gender Statistics und EdStats (eigene Recherche), UNESCO UIS, GHSL, OpenAlex und die Einkommensgruppen der Weltbank (sammelt der Server).
- Verworfen: Olympische Spiele (Entscheidung vom 13.12.), ND-GAIN Klimarisiko (ähnlich dem WorldRiskIndex, den der Server sammelt).
- Portale und Werkzeuge, keine einzelne Quelle: Quality of Government (Sammelwerk, immer beim Urheber laden), Schnittstellen von IWF, OECD, Eurostat, BIS und UN-SDG, DBnomics, Data Commons, HDX, Gapminder, CEPALSTAT, OpenStreetMap, GeoNames, Natural Earth, geoBoundaries, Catalogue of Life, GDACS, ReliefWeb, Google Trends, Europeana, Fahrplandatenbanken, Stadtportale, datos.gob.bo.
- Kostenpflichtig oder nur mit Hochschulzugang: Gallup World Poll, Ethnologue, eHRAF, OpenCorporates, Similarweb, data.ai, WAN-IFRA, ProQuest, UITP, UIC.
- Nutzung untersagt: EM-DAT (abgeleitete Datenbanken verboten, die Lücke bei Katastrophen bleibt), Pariser Abkommen in der UN Treaty Collection, FCPA Clearinghouse.
- Eingefroren: IWF-Auflagen (endet 2019), Konfuzius-Institute bei AidData (endet 2021), TRADHIST (endet 2014), COW-Kriege einzeln (enden 2007, Bürgerkriege 2014; Konflikte ab 1946 kommen von UCDP).
- Kein Vergleich zwischen Ländern: Trase Soja, DICL, Bahnportale einzelner Länder, Google Open Buildings, eBird und iNaturalist, Gutendex, Open Library, HathiTrust, Smithsonian Folkways, Endangered Languages Project, AILLA, IWGIA, Open Food Facts, USDA FoodData, Slow Food, TasteAtlas, DataReportal, Oxford Internet Institute, Joshua Project, Box Office.

## Provenance and rules

- Zusammengeführt am 23.12.2026 aus drei Listen: der alten Fassung dieser Datei (Stand 10.11.), 82 Quellen-Steckbriefen aus der ChatGPT-Recherche und der Recherche nach Verbindungsquellen vom 23.12. Am selben Abend kamen die Quellenwünsche aus dem Backlog dazu (sechs Quellen, drei in der Reserve).
- Am 26.12.2026 kamen die vier Rohdaten-Ordner dazu, die beim Aufräumen bleiben (CI-136): Reuters und Putsche seit 1946 in der Reserve, ATOP und MARPOR oben unter Punkt 2, weil beide Quellen schon geladen sind.
- Die alte Fassung enthielt auch Portale, Hinweise zu Schnittstellen, Python-Pakete und Bahnfakten zu Bolivien. Das alles steht weiter in der Git-Historie dieser Datei.
- „Echte Werte gelesen“ heißt: Claude oder ChatGPT hat mindestens einen Wert in der Datei, in der Schnittstelle oder auf der Seite des Anbieters gesehen. Vor dem Laden gelten trotzdem alle Prüfungen aus `PIPELINE_STANDARD.md`.
- Geladene Quellen stehen hier nicht. `python3 scripts/check_sources.py` prüft Aufbau, Eindeutigkeit und diese Trennung.
