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
Nun zeigen wir das ein beliebiges Problem $N in$ _PSPACE_ auf _EQ_ reduzierbar ist.
Wir konstruieren zu einer Eingabe $x$ mit $|x|=n$ einen _RA_ $S$ der Länge $O(n^c)$ über einem nur von $N$ abhängigen Alphabet $Delta$, sodass $L(S)$ genau die Wörter enthält, die ungültige Berechnungshistorien von $N(x)$ sind.

Akzeptiert $N$ die Eingabe $x$, existiert eine akzeptierende Berechnungshistorie, die nicht in $L(S)$ liegt, also $L(S) != Delta^*$. \


$x in L(N) &<=> N(x) "akzeptiert" \
&<=> "es gibt einen akzeptierenden Berechnungspfad" w "für" N(x) \
&<=> exists w in Delta^*: w in.not L(S) \
&<=> L(S) != Delta^*$

Akzeptiert $N$ die Eingabe nicht, ist kein Wort eine gültige akzeptierende Berechnungshistorie, also $L(S) = Delta^*$. Somit gilt $x in.not L(N) <=> (S_x, Delta^*) in$ EQ.

Da $N$ beliebig ist, ist EQ PSPACE-Schwer.
Die Reduktion zeigt ausserdem, dass _EQ_ schon PSPACE-schwer ist, wenn einer der Ausdrücke fest $Delta^*$ ist.

// Annahmen

Im folgenden gehen wir davon aus das N eine 1-Band DTM mit polynomielem Platzbedarf ist, die nach erreichen eines Akzeptierenden Zustands ihres Programmes ihr Band komplett löscht und den Kopf in die Startposition bringt.

Den Zustand $a_i$ von N zu einem bestimmten Zeitpunkt $i$ codieren wir als Wort über dem Alphabet $Delta$ in der Form $w_l (q, w_a) w_r$, wobei $q$ der aktuelle Zustand ist und $w_a$ das Zeichen unter dem Kopf (wobei $(q,w_a) in Q times Sigma$ ein einzelnes Zeichen ist) und $w_l, w_r$ das Band Links bzw. Rechts vom Kopf bezeichnet, wie beispielhaft in @fig-tm-ex zu sehen ist.

#figure( image("/Bilder/tmNexample.png"),
caption: [Die TM erkennt ob die Eingabe eine ungerade Anzahl an $a$ besteht und löscht dann ihr Band. Rechts sieht man den dazugehörigen Verlauf.]
)<fig-tm-ex>


Einen kompletten Berechnungsverlauf codieren wir beginnend bei der Startkonfiguration, in chronologischer Reihenfolge mit $\# a_0\# a_1 \# ... \# a_t \#$, wobei $\#$ ein spezielles Trennsymbol ist, das nicht im Arbeitsalphabet der Maschine vorkommt.

Ein Berechnungsverlauf für @fig-tm-ex sieht dann wie folgt aus: $ \#(q_0,a)a a⊔\#x(q_1,a)a⊔\#x⊔(q_2,a)⊔\# \ x⊔⊔(q_1,⊔)\#x⊔(q_3,⊔)⊔\#x(q_3,⊔)⊔⊔\#(q_3,x)⊔⊔⊔\#(q_a,⊔)⊔⊔⊔\# $

// Reduktion
Nun geben wir die Reduktion $f: N(x) -> R A$ an. Da es allgemein sehr schwierig ist, einen korrekten Verlauf mit einem RA zu erkennen, ohne den korrekten Verlauf zu kennen, wollen wir stattdessen einen Ausdruck erhalten, der alle unzulässigen Läufe erkennt. Regeln mit denen wir ungültige Läufe erkennen, lassen sich relativ einfach direkt aus dem Programm von N ableiten.

Der resultierende Ausdruck besteht aus mehreren Teilausdrücken $S = S_0 + S_1 + S_2 + S_3$, die verschiedene Fehlertypen erkennen. Teilausdruck $S_0$ erkennt syntaktische Fehler, wie Verläufe die nicht mit $\#$ beginnen oder enden, bei denen eine Konfiguration im Verlauf zu kurz oder zu lang ist, 


- Idee: Ausdruck beschreibt alle Wörter, die KEIN akzeptierender Lauf sind
- Kodierung von Berechnungsverläufen
  - Annahmen: DTM, Platz p(n), feste Konfigurationslänge, Δ
  - Beispiel @fig-tm-ex
- Konstruktion von $s_x = s_0+ s_1 + s_2 + s_3$
  - Intuition: Vereinigung = "Raten" der Fehlerstelle
- Korrektheit: x ∈ L ⟺ L(s_x) ≠ $Δ*$
- Größe & Polynomialzeit (Tabelle)
- Komplement-Schritt ⇒ EQ PSPACE-schwer
- Bemerkung: mit Quadrierung → EXPSPACE (Meyer/Stockmeyer 1972)

a
- Beliebige TM $N$ aus PSPACE
- Reduktion von N auf M wobei M $"EQ"_"RA"$ erkennt
- Berechnungsverläufe werden Codiert
  - Hier beispiel von TM zeigen und wie man codiert
- Was zeigen wir
  - Wird nicht direkt gezeigt sondern:
    - ausdruck erkennt alle ungültigen Läufe
    - und test ist hardcodiert $L(s) = L(Sigma^*)$
      - wenn das gleich ist sind alle Läufe verwerfend

- Wie wird der Ausdruck $s$ gebaut
  - $s_0$ erkennt alle Syntaktischen Fehler
  - $s_1$ erkennt falschen Start
  - $s_2$ erkennt falsches Ende
  - $s_3$ erkennt falsche Übergänge
  - $s = s_0 + s_1 + s_2 + s_3$
  - manche Ausdrücke finden selbe Fehler, ist aber kein Problem
  - hier würde ich gerne irgendwie aufdröseln wie lange das ist und wie stark das wächst
- Dann muss M nichtdeterminsitisch raten
  - es gibt hier also zwei Arten von nicht determinimus
    - TM ist nichtdeterministisch sie rät also wenn es einen akzept. berechnungspfad gäbe den richtigen


== Folgerungen
- Universalität, NFA-Äquivalenz, Inklusion PSPACE-vollständig


== Zweiter teil



