#import "/lib/helpers.typ": *
#import "/lib/theorems.typ": *


== Unterschied zu DFA

- EQalenz von zwei DFA ist nicht in PSPACE
  - man kann gleichheit mit mehreren algorithmen zeigen
    - Produkt Automat
    - Beide minimieren und dann vergleichen
      - minimierung ist eindeutig
      - in Polynomial Zeit berechnenba
      
= PSPACE-Vollständigkeit von EQ

Das Problem, zu entscheiden, ob zwei reguläre Ausdrücke $s, t$ dieselbe Sprache beschreiben (EQ), ist PSPACE-vollständig. Wir zeigen dazu im Folgenden zum einen, dass EQ in PSPACE liegt, und zum anderen, dass EQ PSPACE-schwer ist, sich also jedes beliebige Problem aus PSPACE in Polynomialzeit auf EQ reduzieren lässt.

Der Beweis folgt der Darstellung von Kozen @kozen_complexity_2004, die auf Stockmeyer und Meyer @stockmeyer_word_1973 zurückgeht.

== Zugehörigkeit zu PSPACE
Für die Zugehörigkeit zu PSPACE geben wir einen nichtdeterministischen Algorithmus mit polynomialem Platzbedarf an, der *entscheidet*, ob die Sprachen *verschieden* sind. 



Der Algorithmus rät hierzu nichtdeterministisch eine Eingabe $x$, die von genau einem der beiden Ausdrücke akzeptiert wird. Also ein Wort aus der symmetrischen Differenz der beiden Sprachen, das von einem der Automaten akzeptiert wird und vom anderen nicht. Lässt sich ein solches Wort finden, sind die beiden Automaten nicht äquivalent, erkennen also verschiedene Sprachen.

Zunächst wandeln wir $s$ und $t$ in NEAs $M$ und $N$ um. Mit der Konstruktion aus dem Satz von Kleene ist das in linearer Zeit möglich, die Automaten haben also $O(|s|)$ bzw. $O(|t|)$ Zustände (Quelle). Anschließend rät eine NTM $T$ mit polynomial beschränktem Band die Eingabe $x$ Zeichen für Zeichen. Dabei speichert $T$ nicht das bisher geratene Teilwort, sondern nur die Mengen der Zustände von $M$ und $N$, die unter diesem Teilwort erreichbar sind. Die unter dem bisher geratenen Teilwort erreichbaren Zustände bezeichnen wir als markiert. Nummerieren wir die $k$ Zustände eines Automaten, lässt sich jede Markierung als Bitvektor der Länge $k$ kodieren. Hat etwa $M$ vier Zustände, von denen aktuell der zweite und vierte markiert sind, speichert die NTM den Vektor $(0,1,0,1)$. Pro Automat gibt es zwar $2^k$ mögliche Markierungen, die NTM hält aber stets nur eine davon, also $k$ Bits. Insgesamt benötigt sie damit $|M| + |N|$ Bits, was nach der linearen Umwandlung polynomial in $|s| + |t|$ ist.

Die $2^k$ möglichen Markierungen entsprechen genau den Zuständen des Potenzautomaten. Die NTM simuliert diesen also schrittweise, ohne ihn explizit zu konstruieren.

Zu Beginn sind die Startzustände der beiden NFAs sowie alle von dort über ε-Übergänge erreichbaren Zustände markiert. Die NTM rät nun nichtdeterministisch eine Eingabe $x$ Zeichen für Zeichen. Nach jedem geratenen Zeichen $a$ ersetzt sie die aktuelle Markierung jedes Automaten durch die Menge der Zustände, die von einem markierten Zustand mit $a$ und anschließenden ε-Übergängen erreichbar sind. Die alte Markierung wird dabei überschrieben.

Vor dem ersten und nach jedem weiteren Zeichen prüft die NTM, ob in genau einem der beiden Automaten ein akzeptierender Zustand markiert ist. In diesem Fall liegt das bisher geratene Präfix in genau einer der beiden Sprachen, und die NTM akzeptiert.

Da es nur $2^(|M|+|N|)$ verschiedene Paare von Markierungen gibt, existiert ein unterscheidendes Wort, falls überhaupt, auch mit Länge höchstens $2^(|M|+|N|)$. Die NTM führt daher einen Schrittzähler mit $|M| + |N|$ Bits mit und verwirft, sobald er diese Grenze erreicht.

Der angegebene Algorithmus benötigt zwar nur polynomialen Platz, kann im schlimmsten Fall aber exponentiell lange laufen. Das liegt daran, dass das kürzeste Wort, das die beiden Automaten unterscheidet, exponentiell lang in der Größe der Automaten sein kann. Insgesamt benötigt die NTM $O(|M| + |N|)$ Platz, also polynomial viel in $|s| + |t|$.

#figure(image("/Bilder/shortestNonAccepting.png"),
  caption: [NFA über $Sigma = {a}$ mit Zyklen der Längen 2, 3 und 5. Das kürzeste nicht akzeptierte Wort ist $a^30$]
)<fig-shortest-non-accept>

@fig-shortest-non-accept zeigt einen NFA über $Sigma = {a}$ mit drei Zyklen der Längen 2, 3 und 5. In jedem Zyklus ist nur der vom Startzustand am weitesten entfernte Zustand nicht akzeptierend. Ein Wort $a^m$ wird daher genau dann verworfen, wenn $m > 0$ durch 2, 3 und 5 teilbar ist. Der Automat hat 11 Zustände, das kürzeste nicht akzeptierte Wort ist aber $a^30$. Vergleicht man ihn mit einem Automaten für $Sigma^*$, ist $a^30$ also das kürzeste unterscheidende Wort.

Allgemein erhält man mit $n$ Zyklen paarweise teilerfremder Längen $p_1, dots, p_n$ einen Automaten mit $1 + p_1 + dots + p_n$ Zuständen, dessen kürzestes nicht akzeptiertes Wort die Länge $p_1 dot.c p_2 dot.c dots.c p_n$ hat. Wählt man für die $p_i$ die ersten $n$ Primzahlen, wächst die Zustandszahl polynomial in $n$, die Länge des kürzesten nicht akzeptierten Wortes dagegen exponentiell.

// ans ende verschieben?
Damit gilt $overline("EQ") in "NPSPACE"$. Nach dem Satz von Savitch ist $"NPSPACE" = "PSPACE"$, also $overline("EQ") in "PSPACE"$. 
Da PSPACE unter Komplement abgeschlossen ist, folgt $"EQ" in "PSPACE"$.


== PSPACE-Schwere

// Intro
Sei $A in "PSPACE"$ beliebig. Da PSPACE unter Komplement abgeschlossen ist, gibt es eine DTM $N$ mit Platzschranke $n^c$, die $overline(A)$ entscheidet. Wir konstruieren zu jeder Eingabe $x$ mit $|x| = n$ in Polynomialzeit einen RA $S$ der Länge $O(n^c)$ über einem nur von $N$ abhängigen Alphabet $Delta$, sodass $L(S)$ genau die Wörter enthält, die _keine_ gültige akzeptierende Berechnungshistorie von $N$ auf $x$ sind. Dann gilt:

$ x in.not A &<=> N "akzeptiert" x \
  &<=> "es gibt eine akzeptierende Berechnungshistorie" w "von" N "auf" x \
  &<=> exists w in Delta^*: w in.not L(S) \
  &<=> L(S_x) != Delta^* $

Also $x in A <=> (S, Delta^*) in "EQ"$. Die Abbildung $x |-> (S, Delta^*)$ ist damit eine Polynomialzeit-Reduktion $A <=_p "EQ"$. Da $A$ beliebig war, ist EQ PSPACE-schwer.

Die Reduktion zeigt außerdem, dass EQ bereits PSPACE-schwer ist, wenn einer der beiden Ausdrücke fest $Delta^*$ ist.

// Annahmen

Im Folgenden sei $N$ eine deterministische 1-Band-TM mit einseitig unendlichem Band, Bandalphabet $Gamma$, Zustandsmenge $Q$ und Platzschranke $n^c$. O. B. d. A. löscht $N$ ihr Band und fährt den Kopf an den linken Rand, bevor sie in den einzigen akzeptierenden Zustand $q_"acc"$ übergeht. Jede DTM lässt sich so umbauen, ohne dass sich der Platzbedarf mehr als polynomial ändert. Dadurch gibt es genau eine akzeptierende Endkonfiguration, nämlich $(q_"acc", ⊔) ⊔^(n^c - 1)$.

Eine Konfiguration $alpha_i$ von $N$ zum Zeitpunkt $i$ codieren wir als Wort $w_l (q, b) w_r$ der Länge $n^c$. Dabei ist $q$ der aktuelle Zustand, $b$ das Zeichen unter dem Kopf, und $w_l$ bzw. $w_r$ sind der Bandinhalt links bzw. rechts vom Kopf, rechts mit Blanks auf Gesamtlänge $n^c$ aufgefüllt. Das Paar $(q, b) in Q times Gamma$ fassen wir als ein einzelnes Zeichen auf. @fig-tm-ex zeigt ein Beispiel.

#figure(image("/Bilder/tmNexample.png"),
  caption: [Die TM prüft, ob die Eingabe aus einer ungeraden Anzahl von $a$ besteht, und löscht dann ihr Band. Das $x$ markiert den linken Rand. Rechts der zugehörige Verlauf.]
)<fig-tm-ex>

Eine vollständige Berechnungshistorie codieren wir als $\# alpha_0 \# alpha_1 \# dots \# alpha_t \#$ in chronologischer Reihenfolge, beginnend mit der Startkonfiguration. Das Trennsymbol $\#$ kommt in $Gamma$ nicht vor. Insgesamt arbeiten wir also über dem Alphabet $Delta = Gamma union (Q times Gamma) union {\#}$.

Für @fig-tm-ex mit Eingabe $a a a$ ergibt sich die Historie
$ \#(q_0,a)a a⊔\#x(q_1,a)a⊔\#x⊔(q_2,a)⊔\# \
  x⊔⊔(q_1,⊔)\#x⊔(q_3,⊔)⊔\#x(q_3,⊔)⊔⊔\#(q_3,x)⊔⊔⊔\#(q_a,⊔)⊔⊔⊔\# $

// Reduktion

Wir geben nun die Reduktion $f: x |-> (S_x, Delta^*)$ an. Statt der gültigen akzeptierenden Berechnungshistorie beschreiben wir alle Wörter, die _keine_ solche Historie sind. Das hat zwei Gründe: Eine gültige Historie muss alle Bedingungen gleichzeitig erfüllen, wofür reguläre Ausdrücke keinen Schnitt zur Verfügung stellen. Eine ungültige verletzt dagegen mindestens eine Bedingung, und diese Vereinigung lässt sich direkt mit $+$ ausdrücken. Außerdem ist jede Verletzung lokal und damit durch einen kurzen Ausdruck beschreibbar, während die gültige Historie selbst exponentiell lang sein kann. Bildlich gesprochen beschreiben wir also nicht die Nadel im Heuhaufen, sondern das Heu. Ob der Heuhaufen eine Nadel enthält, ist dann genau die Frage, ob $L(S_x) != Delta^*$ gilt.


Der Ausdruck setzt sich aus vier Teilausdrücken $S_x = S_0 + S_1 + S_2 + S_3$ zusammen, die jeweils eine Fehlerart beschreiben. Da alle Wörter mit falscher Form bereits in $L(S_0)$ liegen, dürfen sich $S_1$ bis $S_3$ auf solchen Wörtern beliebig verhalten.

$S_0$ beschreibt alle Wörter, die nicht die Form $\# alpha_0 \# alpha_1 \# dots \# alpha_t \#$ haben, also nicht in $(\# Delta^(n^c))^* \#$ liegen, oder in denen eine Konfiguration kein oder mehr als ein Zeichen aus $Q times Gamma$ enthält.

$S_1$ beschreibt alle Wörter, die nicht mit der Startkonfiguration beginnen. Diese ist eindeutig, da $N$ im Startzustand $q_0$ mit der Eingabe $x$ auf dem Band beginnt. Im Beispiel aus @fig-tm-ex ist das $\#(q_0,a)a a⊔\#$. Ein Wort beginnt genau dann nicht so, wenn es an einer der $n^c + 2$ Positionen abweicht oder zu kurz ist. Das lässt sich als Summe von $O(n^c)$ Termen der Form $Delta^(j-1) (Delta - {b_j}) Delta^*$ schreiben.

$S_2$ beschreibt analog alle Wörter, die nicht mit der akzeptierenden Endkonfiguration enden. Diese ist eindeutig, da $N$ vor dem Akzeptieren ihr Band löscht und den Kopf an den linken Rand fährt. Im Beispiel ist das $\#(q_a,⊔)⊔⊔⊔\#$.

$S_3$ beschreibt schließlich alle Wörter, in denen ein Übergang zwischen zwei aufeinanderfolgenden Konfigurationen nicht der Übergangsfunktion von $N$ entspricht. Da $N$ pro Schritt nur das Zeichen unter dem Kopf ändert und den Kopf um höchstens eine Zelle bewegt, ist das Zeichen an Position $j$ von $alpha_(i+1)$ durch die Zeichen an den Positionen $j-1$, $j$, $j+1$ von $alpha_i$ eindeutig bestimmt. Im Wort liegen diese beiden Stellen genau $n^c + 1$ Zeichen auseinander. Für jede der konstant vielen unzulässigen Kombinationen aus einem Tripel $b_1 b_2 b_3$ und einem Folgezeichen $d$ enthält $S_3$ einen Term $Delta^* b_1 b_2 b_3 Delta^(n^c - 1) d Delta^*$.

Jeder Teilausdruck hat polynomiale Länge in $n$ und lässt sich direkt aus $x$ und der Beschreibung von $N$ in Polynomialzeit erzeugen. Insgesamt gilt

$L(S_x) = {w in Delta^* | w "ist keine gültige akzeptierende Berechnungshistorie von" N "auf" x}$



// - Idee: Ausdruck beschreibt alle Wörter, die KEIN akzeptierender Lauf sind
// - Kodierung von Berechnungsverläufen
//   - Annahmen: DTM, Platz p(n), feste Konfigurationslänge, Δ
//   - Beispiel @fig-tm-ex
// - Konstruktion von $s_x = s_0+ s_1 + s_2 + s_3$
//   - Intuition: Vereinigung = "Raten" der Fehlerstelle
// - Korrektheit: x ∈ L ⟺ L(s_x) ≠ $Δ*$
// - Größe & Polynomialzeit (Tabelle)
// - Komplement-Schritt ⇒ EQ PSPACE-schwer
// - Bemerkung: mit Quadrierung → EXPSPACE (Meyer/Stockmeyer 1972)

// a
// - Beliebige TM $N$ aus PSPACE
// - Reduktion von N auf M wobei M $"EQ"_"RA"$ erkennt
// - Berechnungsverläufe werden Codiert
//   - Hier beispiel von TM zeigen und wie man codiert
// - Was zeigen wir
//   - Wird nicht direkt gezeigt sondern:
//     - ausdruck erkennt alle ungültigen Läufe
//     - und test ist hardcodiert $L(s) = L(Sigma^*)$
//       - wenn das gleich ist sind alle Läufe verwerfend

// - Wie wird der Ausdruck $s$ gebaut
//   - $s_0$ erkennt alle Syntaktischen Fehler
//   - $s_1$ erkennt falschen Start
//   - $s_2$ erkennt falsches Ende
//   - $s_3$ erkennt falsche Übergänge
//   - $s = s_0 + s_1 + s_2 + s_3$
//   - manche Ausdrücke finden selbe Fehler, ist aber kein Problem
//   - hier würde ich gerne irgendwie aufdröseln wie lange das ist und wie stark das wächst
// - Dann muss M nichtdeterminsitisch raten
//   - es gibt hier also zwei Arten von nicht determinimus
//     - TM ist nichtdeterministisch sie rät also wenn es einen akzept. berechnungspfad gäbe den richtigen


== Folgerungen
- Universalität, NFA-Äquivalenz, Inklusion PSPACE-vollständig


== Zweiter teil



