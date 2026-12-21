# olist-Analyse: End-to-End von Rohdaten zum Report

End-to-End Data Analytics-Projekt auf dem frei zugänglichen **Brazilian Olist E-Commerce Dataset** (rund 100.000 Bestellungen im Zeitraum 09/2016-09/2018). Die Rohdaten werden in eine **Azure SQL Database** geladen und mittels **dbt (data build tool)** zu einem Star-Schema aufbereitet (inkl. Tests und Dokumentation). Das Schema wird in einem (dreiseitigen) **Power-BI-Report** ausgewertet. Für das gesamte Projekt fielen keine Kosten an.

![Überblick über die Dashboards]

## **Inhaltsverzeichnis**


1. [Fragestellungen und Motivation](#1-fragestellungen-und-motivation)
2. [Ergebnisübersicht]
3. [Datenbasis]
4. [Architektur und verwendete Technologien]
5. [Pipeline im Detail]
6. [Tests, Dokumentation und CI]
7. [Power BI]
8. [Entscheidungen, Annahmen und Grenzen]
9. [Ausblick]

### **1. Fragestellungen und Motivation**

1. **Zwei Leitfragen**
    1. Wo und wann treten Lieferverzögerungen auf, wie entwickeln sich diese im Zeitverlauf und inwiefern ist ein Zusammenhang zur Kundenzufriedenheit zu erfassen.
    2. Wie entwickelt sich der Umsatz im Zeitverlauf und wie setzt sich dieser aus den Produktkategorien, Regionen der Käufer bzw. Verkäufer zusammen.
2. **Motivation**
    1. Eine vollständige End-to-End Datenkette (von Rohdaten über Ingestion, Transformation, Test/Dokumentation bis Visualisierung) im Bereich Data Analysis/Business Intelligence umsetzen, um ein Referenzprojekt für Recruiter zu haben.
    2. Dies möglichst Kostengünstig und transparent umsetzen.

  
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

**Wie die Dateien im relationalen Modell zusammenhängen ist durch folgende Abbildung beschrieben:**

![Relationales Modell der Daten](img/Olist-Datenzusammenhang.png)

> **Zu beachten:** Im Repository liegen keine Rohdaten (da diese frei zugänglich sind), sondern ausschließlich die staging bzw. marts Daten.