# olist-Analyse: End-to-End von Rohdaten zum Report

End-to-End Data Analytics-Projekt auf dem frei zugänglichen **Brazilian Olist E-Commerce Dataset** (rund 100.000 Bestellungen im Zeitraum 09/2016-09/2018). Die Rohdaten werden in eine **Azure SQL Database** geladen und mittels **dbt (data build tool)** zu einem Star-Schema aufbereitet (inkl. Tests und Dokumentation). Das Schema wird in einem (dreiseitigen) **Power-BI-Report** ausgewertet. Für das gesamte Projekt fielen keine Kosten an.

## **Inhaltsverzeichnis**

- [olist-Analyse: End-to-End von Rohdaten zum Report](#olist-analyse-end-to-end-von-rohdaten-zum-report)
  - [**Inhaltsverzeichnis**](#inhaltsverzeichnis)
    - [**1. Fragestellungen und Motivation**](#1-fragestellungen-und-motivation)
    - [**2. Ergebnisübersicht**](#2-ergebnisübersicht)
    - [**3. Datenbasis**](#3-datenbasis)
    - [**4. Verwendete Technologien und Vorgehen**](#4-verwendete-technologien-und-vorgehen)
    - [**5. Der ELT-Prozess**](#5-der-elt-prozess)
      - [**5.1 Ingestion (Extract und Load)**](#51-ingestion-extract-und-load)
    - [**5.2 Staging (Transform 1/2)**](#52-staging-transform-12)
    - [**5.3 Sternschema (Transform 2/2)**](#53-sternschema-transform-22)
  - [**6. Tests, Dokumentation und CI**](#6-tests-dokumentation-und-ci)
    - [**6.1 Tests**](#61-tests)
    - [**6.2 Dokumentation und CI**](#62-dokumentation-und-ci)
  - [**7. Power BI**](#7-power-bi)
    - [**7.1 Das Datenmodell**](#71-das-datenmodell)
    - [**7.2 Kennzeichen/Measure**](#72-kennzeichenmeasure)
    - [**7.3 Die Dashboards**](#73-die-dashboards)
  - [**8. Entscheidungen und Grenzen**](#8-entscheidungen-und-grenzen)
    - [**8.1 Bewusste Entscheidungen**](#81-bewusste-entscheidungen)
    - [**8.2 Grenzen**](#82-grenzen)
  - [**9. Ausblick**](#9-ausblick)
  - [**10. Kontakt**](#10-kontakt)

### **1. Fragestellungen und Motivation**

1. **Zwei Leitfragen**
    1. Wo und wann treten Lieferverzögerungen auf, wie entwickeln sich diese im Zeitverlauf und inwiefern ist ein Zusammenhang zur Kundenzufriedenheit zu erfassen.
    2. Wie entwickelt sich der Umsatz im Zeitverlauf und wie setzt sich dieser aus den Produktkategorien, Regionen der Käufer bzw. Verkäufer zusammen.
2. **Motivation**
    1. Eine vollständige End-to-End Datenkette (von Rohdaten über Ingestion, Transformation, Test/Dokumentation bis Visualisierung) im Bereich Data Analysis/Business Intelligence umsetzen, um ein Referenzprojekt für Recruiter zu haben. Dies möglichst Kostengünstig und transparent umsetzen.

### **2. Ergebnisübersicht**

| Kennzahl | Wert |
|---|---|
| Warenwert (Umsatz, ohne Versand) | R$ 13,49 Mio. |
| Bestellungen | 98.199 |
| Ø Bestellwert | R$ 137,42 |
| Ø Bewertung | 4,1 von 5 |
| Pünktlichkeitsquote | 93,2 % (6.534 verspätete Bestellungen) |
| Ø Lieferdauer | 12,4 Tage |
| Anteil schlechter Bewertungen (1 bis 2 Sterne) | 13,9 % |
| Kunden / Wiederkäufer (2+ Bestellungen) | 96.096 / 3,1 % |
| Verkaufte Artikel / aktive Verkäufer | 112.101 / 3.095 |

**Weitere Erkenntnisse**

1. Verspätete Lieferungen gehen mit sinkender Kundenbewertung einher. Während die Durchschnittliche Bewertung bei 4,1 und damit unter dem Wert für pünktliche Lieferungen (4,3) liegt, sorgt eine Lieferverzögerung von 1 bis 3 Tagen zu einer Bewertung von 3,3. Bei 4 bis 7 Tagen an Verzögerung halbiert sich die Bewertung fast auf 2,1. Insgesamt sind 13,9% aller Bewertungen als schlecht (maximal 2 von 5) zu bewerten.
2. Die Verspätungsquote ist weder zeitlich noch regional gleichmäßig um einen Grundwert verteilt. Zeitlich bilden sich Spitzen im April und November 2017 sowie März und Mai 2018. Die Spitze im November 2017 kann durch Black Friday erklärt werden, da dies auch der umsatzstärkste Monat war. Die höchsten Verspätungsquoten traten in Ceará (CE), Bahia (BA), Rio de Janeiro (RJ), Espírito Santo (ES), Pernambuco (PE) auf.
3. Kundenbindung (gemessen an der Wiederkaufrate) ist mit 3,1% als sehr gering zu bezeichnen (hier wären konkrete Marketingmaßnahmen denkbar).
4. Auf Kundenseite wird der Umsatz überwiegend aus São Paulo (SP),RJ und Minas Gerais (MG) generiert. Auf Verkäuferseite dominiert SP mit [WERT], alle restlichen Bundesstaaten erzielen (weit) weniger als R$2 Mio. Umsatz.
5. Die Produktkategorien health beauty, watches gifts und bed bath table erzielen jeweils mehr als eine Million R$ Umsatz. Während die Kundenbewertungen über die meisten Kategorien hinweg ein relativ homogenes Niveau (ca. 4,0) aufweisen, zeigt sich  bei office furniture eine niedrigere Zufriedenheit (3,6).
6. Als Hauptzahlart dominieren Kreditkartenzahlungen (ca. 75.000 Bestellungen), gefolgt von "boleto",einem "Kauf auf Vorkasse" Konzept (ca. 20.000 Bestellungen).

> **Zu beachten:** sei, dass die Auswertungen Zusammenhänge in den Daten aufzeigen. Sie stellen keine (statistisch) gesicherten Ursache-Wirkungs-Beziehungen dar und vernachlässigen nicht erhobene Daten wie Erwartungshaltung oder (einzelne) Produktmängel.
 
### **3. Datenbasis**

Quelle: *Brazilian E-Commerce Public Dataset by Olist* ([Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)).
Lizenz: CC BY-NC-SA 4.0 (Nicht kommerziell, Namensnennung, Weitergabe unter gleichen Bedingungen.)
Enthält anonymisierte E-Commerce Daten des digitalen Olist Marktplatzes aus dem Zeitraum September 2016 bis September 2018, wobei die Randmonate eine dünne Datenbasis aufweisen (siehe hierzu [Entscheidungen, Annahmen und Grenzen]). Währung ist der **brasialianische Real (R$)**.

**Die einzelne Dateien sind im folgenden kurz beschrieben:**
| Datei | Inhalt | Zeilen |
|---|---|---|
| `olist_orders_dataset` | Bestellungen mit Status und Zeitstempeln | 99.441 |
| `olist_order_items_dataset` | Bestellpositionen (Produkt, Verkäufer, Preis, Fracht) | 112.650 |
| `olist_order_payments_dataset` | Zahlungen (Art, Raten, Betrag) | 103.886 |
| `olist_order_reviews_dataset` | Kundenbewertungen | 99.224 |
| `olist_customers_dataset` | Kunden mit Ort | 99.441 |
| `olist_products_dataset` | Produktstammdaten | 32.951 |
| `olist_sellers_dataset` | Verkäufer mit Ort | 3.095 |
| `product_category_name_translation` | Kategorien Portugiesisch zu Englisch | 71 |
| `olist_geolocation_dataset` | Geokoordinaten pro Postleitzahl | ca. 1 Mio., **nicht geladen** |

**Wie die Tabellen im relationalen Modell zusammenhängen ist durch folgende Abbildung beschrieben:**

![Relationales Modell der Daten](img/Olist-Datenzusammenhang.png)

> **Zu beachten:** Im Repository liegen keine Rohdaten (da diese frei zugänglich sind), sondern ausschließlich die staging bzw. marts Daten.

### **4. Verwendete Technologien und Vorgehen**

1. **Die folgende Tabelle erläutert, welche Technologien für das Projekt genutzt wurden und begründet diese kurz.**

| Technologie | Auswahl | Begründung |
|---|---|---|
| Cloud-Datenbank | **Azure SQL Database** | (Free Offer, serverless, Auto-Pause) Keine Kosten, weitverbreitet und keine Kreditkarte nötig (Studentenabo). BigQuery wurde (mangels Kreditkarte) nicht verwendet. Die Snowflake-Trialversion ist zeitlich begrenzt. |
| ELT vs. ETL | **ELT**, Rohschicht komplett als Text | Das Laden kann anhand der Ausgangsdaten nicht an fehlerhaften Werten scheitern. Typen und Bereinigung stehen nachvollziehbar in dbt (`try_cast`). |
| Transformation | **dbt Core** mit `dbt-sqlserver` |  Kostenlos inkl. Tests, Lineage und Dokumentation. |
| Datenmodell | **Sternschema** | Der Standard, nachvollziehbare Beziehungen. |
| BI | **Power BI Desktop**, **Import-Modus** | Um die virtuellen Kerne der Azure-DB nicht unnötig zu verbrauchen, wird importiert, statt DirectQuery zu nutzen. |
| CI | **GitHub Actions**, nur `dbt parse` | Es sind keine Zugangsdaten in GitHub nötig, und das Gratis-Kontingent der Datenbank bleibt unberührt. |
| Ingestion | **Python** (pandas, SQLAlchemy, pyodbc) | Kostenlos, lokal und im Repository nachvollziehbar. |

1. **Das Vorgehen zur Projektumsetzung wird durch das folgende Abbildung verdeutlicht.**

![Vorgehen](img/Vorgehen.png)

> **Zu beachten:** MS Azure SQL ist zwar eine zeilenorientierte Datenbank statt einem Spaltenorientiertem Data Warehouse, aber dies wäre für den Projekt- und Datenumfang over the top gewesen. Anpassungen an ein Data Warehouse sind möglich.

### **5. Der ELT-Prozess**

Im Folgenden wird die Pipeline des vorangeganenen Punktes genauer erläutert.

#### **5.1 Ingestion (Extract und Load)**

- `ingestion/load_raw.py` liest die acht relevanten CSV-Rohdaten ein schreibt sie in das vorgegebene raw-Schema.
- Alles Attribute werden als NVARCHAR (Text) mit der Länge des längsten vorkommenden Werts in die Cloud-Datenbank geladen. Die Zugangsdaten sind als Umgebungsvariablen angelegt. 
- Alle Tabellen werden in jedem Durchlauf überschrieben.

### **5.2 Staging (Transform 1/2)**

Mittels den in `models/staging` aufgeführten Abfragen werden die geladenen Daten transformiert. Jede Transformation wird zur Sicherheit mit try_cast realisiert, während fehlerhafte Werte zu NULL. Die folgende Tabelle gibt eine kurze Beschreibung, was im konkreten getan wird.

| View | Transformation |
|---|---|
| `stg_customers.sql` | PLZ auf 5 Stellen aufgefüllt (führende Nullen), Spalten umbenannt |
| `stg_order_items.sql` | Preis und Fracht zu decimal(10,2), Positionsnummer zu Integers |
| `stg_order_payments.sql` | Raten und Betrag typisiert |
| `stg_order_reviews.sql` | Bewertung zu Ganzzahl, Zeitstempel zu datetime2 |
| `stg_orders.sql` | Zeitstempel zu datetime2, sprechende Namen (purchased_at, delivered_at, usw.) |
| `stg_product_category_translation.sql` | Kategorienamen umbenannt |
| `stg_products.sql` | Korrektur von "lenght" zu "length", Maße als Ganzzahl |
| `stg_sellers.sql` | Postleitzahl aufgefüllt, Spalten umbenannt |

### **5.3 Sternschema (Transform 2/2)**

Mittels den in `models/marts` aufgeführten Abfragen werden die  entwickelten Views nun zu den benötigten Fakten- und Dimensionstabellen für das Sternschema transformiert. Ebenso gibt die folgende Tabelle eine kurze Beschreibung, was im konkreten getan wird.

| Mart | Granularität | Transformation |
|---|---|---|
| `dim_customers.sql` | ein Käufer | Olist vergibt pro Bestellung eine neue customer_id. Nur auf Personenebene lassen sich Wiederkäufer zählen. Ort der letzten Bestellung, Anzahl Bestellungen, Datum der ersten Bestellung. |
| `dim_date.sql` | ein Tag | 1.096 Tage vom 2016-01-01 bis 2018-12-31, per SQL erzeugt. Schlüssel im Format yyyymmdd. |
| `dim_products.sql` | ein Produkt | Englische Kategorie über Übersetzungstabelle. Fehlende Kategorien werden zu unknown. Unterstriche aus Produktkategorienamen entfernt. Volumen als Zusatzspalte. |
| `dim_sellers.sql` | ein Verkäufer | Ort des Verkäufers. |
| `fct_order_items.sql` | eine Bestellposition | Produkt, Verkäufer, Preis, Fracht. |
| `fct_orders.sql` | eine Bestellung | Lieferkennzahlen, Verspätungsflags und -stufen, aggregierte Positionen und Zahlungen, aktuellste Bewertung. |

**Weiteres zu fct_orders:**

1. **Lieferzeiten:** in ganzzahligen Kalendertagen.
2. **is_late:** als binäres Flag, wenn Lieferung nach voraussichtlichem Termin liegt.
3. **delivery_status:** Pünktlich (bis zum voraussichtlichem Termin), 1-3 Tage zu spät, 4-7 Tage zu spät, 8≤ Tage zu spät, nicht geliefert.
4. **Bewertung:** Bestellungen können mehrere Bewertungen haben, es wird stets die aktuellste verwendet

> **Zu beachten:** Es ist eine Berücksichtigung von zwei Faktentabellen notwendig, da Bestellungen unterschiedliche Granularitäten aufweisen. Die Faktentabelle `models/marts/fct_orders.sql` enthält Informationen zu den konkreten Bestellungen selbst (z.B. Rechnungsbetrag und Zahlungsmethode). `models/marts/fct_order_items.sql` enthält hingegen Informationen zu Bestellpositionen, wie Produktkategorie der Artikel.

## **6. Tests, Dokumentation und CI**

### **6.1 Tests**

Das Projekt hat insgesamt 46 dbt-Tests, davon 29 für das Staging und 17 für die Erstellung der marts-Tabellen:

- Eindeutigkeiten und not_null für Schlüsselattribute
- Beziehungen zwischen allen Tabellen
- Erlaubte Werte für Bestellstatus, Zahlart und Bewertung
- Singular-Tests für zusammengesetze Schlüssel

**Ergebnisse:**

| Lauf | Ergebnis |
|---|---|
| Staging-Tests | 27 bestanden, 2 Warnungen, 0 Fehler (29 Tests) |
| Marts (`dbt build`) | 6 Modelle und 17 Tests, alle bestanden (23 von 23) |

**Zwei bekannte Warnungen:**

Zwei Tests geben eine Warnung aus. Die Ursache liegt in der Qualität der Datenbasis. Folgend wird die Behandlung dessen dargestellt:

- Die review_id ist nicht Eindeutig pro Bestellung: es wird nur die neuste Bewertung wird verwendet.
- Es gibt Produkte ohne Kategorie: wurden der neuen Kategorie "unknown" zugeordnet.
- Es gibt Produktkategorien ohne englische Übersetzung: Verwendung des portugiesischen.
- Stornierte, nicht verfügbare oder mit null Position bestückte Bestellungen: wurden aus der Ermittlung des Umsatzes und der Bestellzahl exkludiert

### **6.2 Dokumentation und CI**

-**Dokumentation:** mittels `dbt docs generate --static`
wird eine HTML-Seite zur Dokumentation. Sie ist auf [GitHub-Pages](https://leopoldhenninghathaway.github.io/olist-Analyse/#!/test/test.olist.assert_fct_order_items_unique_key) zugänglich und zeigt den Lineage-Graph (vgl. unten) des Datenflusses von den Rohdaten über das Staging zu den marts. Ebenso sind dort die Transformationsabfragen und entstehenden Views/Tabellen zu sehen.

-**Continous Integration:** Bei jedem Push/Pull wird durch GitHub Actions `dbt parse` ausgelöst. Dieses prüft die Syntax, Abhängigkeiten und Verweise ohne Azure-Datenbankverbindung, da diese jedes mal die virtuellen Kerne verbrauchen würden.

![Lineage-Graph der Daten](img/Lineage-Graph.png)

## **7. Power BI**

### **7.1 Das Datenmodell**

Die sechs Tabekllen werden mittels Import-Modus aus der Cloud in Power BI geladen. Es werden fünf Beziehungen, jeweils viele-zu-eins mit einfacher Filterrichtung, aufgebaut.
 
| Von (viele) | Nach (eins) |
|---|---|
| `fct_orders[customer_key]` | `dim_customers[customer_key]` |
| `fct_orders[purchase_date_key]` | `dim_date[date_key]` |
| `fct_order_items[order_id]` | `fct_orders[order_id]` |
| `fct_order_items[product_key]` | `dim_products[product_key]` |
| `fct_order_items[seller_key]` | `dim_sellers[seller_key]` |

Die folgende Abbildung zeigt das in Power BI aufgebaute Starschema.

![Starschema](img/Star_Schema.png)

Direkte Beziehungen von der fct_order_items Tabelle zu den Dimensionstabellen für die Käufer und Daten wurden entfernt, da zwei Faktentabellen zu mehrdeutigen Filtermöglichkeiten führen. Über den Zusammenhang von fct_orders und fct_order_items werden Filterungen wiederum ermöglicht.

### **7.2 Kennzeichen/Measure**

Alle definierten Measuren befinden sich in der Tabelle _Kennzahlen. Die meisten hängen an der fct_order_items Tabelle um feingranulare Filterungen wie bspw. nach Verkäuferdaten durchführen zu können. Die folgende Tabelle gibt alle definierten Kennzahlen inkl. ihrer Definition an.

| Kennzahl | Definition |
|---|---|
| **Umsatz (Warenwert)** | Summe der Artikelpreise ohne Versand, ohne Status *canceled* und *unavailable*. Umsatz entsprich dem Handelsvolumen der Verkäufer. |
| **Bestellungen** | Anzahl unterschiedlicher Bestellungen mit mindestens einer Position, ohne stornierte und nicht verfügbare |
| **Durchschnittlicher Bestellwert** | Umsatz geteilt durch Bestellungen |
| **Verspätet** | Lieferdatum liegt nach dem geschätzten Lieferdatum |
| **Verspätungsquote** | Verspätete Bestellungen geteilt durch gelieferte Bestellungen |
| **Pünktlichkeitsquote** | 1-Verspätungsquote |
| **Durchschnittliche Lieferdauer** | Tage zwischen Kauf und Lieferung, über Positionen gemittelt |
| **Durchschnittliche Bewertung** | Mittel der Bewertungen |
| **Anteil schlechte Bewertungen** | Bestellungen mit maximal 2 Sternen geteilt durch Bestellungen mit Bewertung |
| **Kunden** | Unterschiedliche Personen mit Bestellung |
| **Wiederkaufrate** | Anteil der Personen mit insgesamt mindestens zwei Bestellungen |
| **Aktive Verkäufer** | Unterschiedliche Verkäufer mit verkauften Positionen |

Jegliche Divisionen wurden mit `DIVIDE` durchgeführt, um Divisionen durch 0 zu ermöglichen.

### **7.3 Die Dashboards**

**Gestaltungsgrundlagen:**

- Von oben nach unten/links nach rechts: Kennzahlen, Trends, Details.
- Hauptfarbe(n): Blau als Hauptfarbe, Rot für Kontraste.
- Titel: nennen Aussage und Währungseinheit.
- Feste Skala für die Bewertungen, um Abfall und Vergleich nicht zu verfälschen.
- Top-N-Filter: Top 10/15/25 wo sie aufgrund des Informationsgehalts sinnvoll wirken.
- Jahresfilter als Kacheln, um einzelne Jahre auszuwerten.
- Jedes Dashboard soll eine Frage beantworten.

**Seite 1: Genereller Überblick.** *Wie läuft das Geschäft?*

- Fünf Kennzahlen: Umsatz, Bestellungen, durchschnittlicher Bestellwert, durchschnittliche Bewertung, Pünktlichkeitsquote.
- Liniendiagramm: Umsatz pro Monat (R$) mit Spitze am Black-Friday 2017.
- Top-10-Bundesstaaten nach Umsatz (aus Kundenseite) bzw.Top-10-Produktategorien nach Umsatz.

![Überblick](img/Überblick.png)

**Seite 2: Lieferung & Kundenzufriedenheit.** *Wie hängt Pünktlichkeit mit Bewertungen zusammen?*

- Fünf Karten: Pünktlichkeitsquote, Durchschnittliche Lieferdauer, verspätete Bestellungen, durchschnittliche Bewertung, Anteil schlechter Bewertungen.
- Säulendiagramm: durchschnittliche Bewertung nach Liefer(verzögerungs)status. Feste Skala von 0 bis 5.
- Liniendiagramm: Verspätungsquote pro Monat ab Januar 2017. Hier wurde 2016 bewusst exkludiert, da hier mutmaßlich das Geschäft anlief bzw. dort sehr hohe Werte um die 90% waren, weshalb die Y-Achse komplett verzerrt wäre.
- Balkendiagramm: Verspätungsquote nach Bundesstaat (mit mindestens 1.000 Bestellungen)

![Lieferung und Kundenzufriedenheit](img/Lieferung_und_Kundenzufriedenheit.png)

**Seite 3: Produkte, Verkäufer & Kunden.** *Was wird von wem, an wen, verkauft?*

- Vier Karten: Kunden, Wiederkaufrate, verkaufte Artikel, aktive Verkäufer.
- Tabelle: Top-25-Produktkategorien im Vergleich nach Umsatz, Bestellungen, durchschnittliche Bewertung und Verspätungsquoten (Bedingte Formation nach Umsatz und Bewertung).
- Bestellungen nach Hauptzahlart und Top-10-Verkäuferstandorte nach Umsatz.

![Produkte Verkäufer undKunden](img/Produkte_Verkäufer_und _Kunden.png)

## **8. Entscheidungen und Grenzen**

### **8.1 Bewusste Entscheidungen**

-**Randmonate bleiben sichtbar.** In 2016 gab es nur wenige Bestellungen, während der Datensatz ab September 2018 abbricht. Der Absturz im Umsatzdiagramm ist ein Datenartefakt und kein Umsatzeinbruch. Die Monate wurden bewusst nicht exkludiert.
-**Liniendiagramm auf Seite 2 ohne 2016.** Die Verspätungsquote steigt in den Monaten mit wenigen Bestellungen stark und würde die Skalierung der Y-Achse bestimmen. Das Liniendiagramm beginnt deshalb im Januar 2017.
-**Umsatz** ist der Warenwert der Verkäufer ohne Versand und Stornos.
-**Die durchschnittliche Lieferdauer** wird über Positionen gemittelt. Bei Bestellungen mit mehreren Artikeln zählt diese etwas mehr.
-**Wiederkaufrate** bezieht sich generell auf erneute Bestellungen, nicht auf einen (definierbaren) Zeitraum.

### **8.2 Grenzen**

-**Zusammenhang statt Ursache** Die Ergebnisse zu Verspätungen und Bewertungen sind Beobachtungen und keine Ursache-Wirkungs-Nachweise.
-**Kein Power-BI-Service:**Mit dem Hochschulaccount ist eine Veröffentlichung nicht möglich, weshalb die Dashboards als PDF exportiert werden.
-**Begrenzte Infrastruktur:** Die Cloud-Datenbank läuft auf einem Hochschulacccount, welcher an begrenzte Rechen- und Laufzeit geknüpft. Dokumentation, Readme und Exporte sind dauerhafte Nachweise.
-**Power BI Desktop nur auf Windows:** der Autor arbeitet auf einem MacBook Air M2, auf welchem auch der ELT-Prozess vollzogen wurde. Mittels UTM-Virtual-Machine wurde Windows 11 für ARM emuliert. Dank der Cloud-Datenbank war der Datentransfer einfach umzusetzen.

## **9. Ausblick**

Mögliche und geplante Erweiterungen (Reihenfolge ungleich Priorität):

- **Kohorten- und Wiederkaufanalyse:** Wie viele Kunden eines Erstkaufs kehren zurück? dbt-Modell und Heatmap.
- **Clusteranalyse:** Gruppenfindung ähnlichen Kunden und Verkäufern.
- **Prognose von Lieferverspätungen:** Klassifikationsmodell mit Attributen, die zum Kaufzeitpunkt bekannt sind (Entfernung Kunde-Verkäufer, Produkt, Wochentag).
- **Imputation:** der fehlenden Produktkategorien.
- **Weitere Dashboard-Seiten:** Vertiefte Auswertungsdimensionen, wie Umsatz und Versand nach Region und Produktkategorien (kombiniert), Verkäufer-Performance

## **10. Kontakt**

Autor: Leon Gerlach, M. Sc. (Wirtschaftsinformatik, Schwerpunkt Datenanalyse)

- E-Mail: lgweimar@gmail.com