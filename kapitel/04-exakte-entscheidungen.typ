#import "/lib/helpers.typ": *
#import "/lib/theorems.typ": *

= Exakte Entscheidung mit Ableitungen

== Von Theorie zur Praxis

- Nachdem wir nun das Problem aus theoretischer Sicht betrachtet haben, Praxis
- Vorheriger Teil hat gezeigt das wir im schlimmsten Fall exponentielle Laufzeiten haben

#import "/lib/helpers.typ": *
#import "/lib/theorems.typ": *

= Exakte Entscheidung mit Ableitungen

== Von Theorie zur Praxis

- Nachdem wir nun das Problem aus theoretischer Sicht betrachtet haben, Praxis
- Vorheriger Teil hat gezeigt das wir im schlimmsten Fall exponentielle Laufzeiten haben

== Brzozowski-Ableitungen

Bisher haben wir nur betrachtet, wie schwer es ist, die Äquivalenz zweier Ausdrücke zu entscheiden, aber noch nicht, wie man algorithmisch prüft, ob ein Wort von einem RA beschrieben wird. Der naheliegende Weg führt über einen Automaten: RA in einen NEA umwandeln, gegebenenfalls determinisieren und das Wort darauf laufen lassen. Im Folgenden stellen wir eine Technik vor, die 1964 von Brzozowski @brzozowski_derivatives_1964 eingeführten _Ableitungen_ regulärer Ausdrücke, die es uns erlauben direkt auf dem Ausdruck arbeiten.

Wir definieren die Ableitung zunächst auf Sprachen.

#definition(name: "Ableitung einer Sprache")[
  Sei $L subset.eq Sigma^*$ eine Sprache und $w in Sigma^*$ ein Wort. Die _Ableitung von $L$ nach $w$_ ist die Sprache
  $ D_w (L) = { v in Sigma^* | w v in L }. $
]<def-ableitung-sprache>

$D_w (L)$ enthält also alle Wörter, die man an $w$ anhängen kann, um ein Wort aus $L$ zu erhalten. Für $L = {a b, a c, b a}$ ist etwa $D_a (L) = {b, c}$, $D_(a b) (L) = {epsilon}$ und $D_c (L) = emptyset$.

Um auf Ausdrücken rechnen zu können, brauchen wir noch eine Hilfsfunktion, die angibt, ob das leere Wort in der Sprache eines Ausdrucks liegt.
#definition(name: "Leeres-Wort-Funktion")[
  Für einen RA $R$ sei
  $ eps(R) = cases(epsilon & "falls" epsilon in L(R), emptyset & "falls" epsilon in.not L(R)) $
]<def-nu>


Der Wert von $eps$ ist also selbst wieder ein RA, und zwar immer $epsilon$ oder $emptyset$.  Berechnen lässt sich $eps$ induktiv über den Aufbau von $R$:
$
  eps(emptyset) &= emptyset, quad eps(epsilon) = epsilon, quad eps(a) = emptyset quad "für" a in Sigma, \
  eps(S + T) &= eps(S) + eps(T), \
  eps(S T) &= eps(S) thin eps(T), \
  eps(S^*) &= epsilon.
$
Bei der Vereinigung genügt es, dass einer der beiden Teilausdrücke $epsilon$ enthält, bei der Konkatenation müssen es beide tun. Ein Sternausdruck enthält wegen $S^0 = epsilon$ immer das leere Wort.

Nun ist die Idee, ein Wort Zeichen für Zeichen zu lesen und den Ausdruck nach jedem Zeichen so umzuformen, dass er genau die noch möglichen Restwörter beschreibt.
Brzozowski hat gezeigt, dass sich die Ableitung eines RA nach einem Zeichen wieder als RA darstellen und rein syntaktisch berechnen lässt @brzozowski_derivatives_1964[Satz 3.1].

#theorem(name: "Ableitungsregeln")[
  Sei $a in Sigma$. Die Ableitung $D_a R$ eines RA $R$ nach $a$ ist induktiv definiert durch
  $
    D_a emptyset &= emptyset, \
    D_a epsilon &= emptyset, \
    D_a a &= epsilon, \
    D_a b &= emptyset quad "für" b in Sigma, b != a, \
    D_a (S + T) &= D_a S + D_a T, \
    D_a (S T) &= (D_a S) T + eps(S) thin D_a T, \
    D_a (S^*) &= (D_a S) S^*.
  $
  Dann ist $D_a R$ ein RA und es gilt $L(D_a R) = D_a (L(R))$.
]<thm-ableitungsregeln>

Die ersten vier Regeln behandeln die atomaren Ausdrücke: Nur der Ausdruck $a$ selbst enthält ein Wort, das mit $a$ beginnt, und nach dem Lesen von $a$ bleibt das leere Wort übrig. Die Regel für $+$ folgt direkt daraus, dass ein Wort mit Präfix $a$ in $L(S) union L(T)$ liegt, wenn es in einer der beiden Sprachen liegt.

Etwas komplizierter sind die Regeln für Konkatenation und Stern. 
Sei $u v in L(S T)$ ein zusammengesetztes Wort mit $u in L(S)$ und $v in L(T)$. Das Wort $a$ kann nun entweder in $u$ stecken und nach dem Lesen von $a$ bleibt der Rest von $u$ und das ganze Wort $v$ erhalten, es liegt also in der Sprache von $(D_a S) T$ oder das Wort $u$ ist leer und das $a$ liegt in $v$. Im zweiten Fall prüfen wir daher $eps(u)$ und würden für ein nicht leeres Wort den Ausdruck $emptyset D_a v = emptyset$ erhalten.

Beim Stern betrachten wir ein Wort aus $L(S^*)$, das mit $a$ beginnt, als Folge $u_1 u_2 dots u_k$ von Wörtern aus $L(S)$. Leere Teilwörter $u_i$ können wir dabei weglassen, sodass das $a$ aus $u_1$ stammt. Nach dem Lesen bleibt ein Rest von $u_1$, also ein Wort aus $L(D_a S)$, gefolgt von beliebig vielen weiteren Wörtern aus $L(S)$, also einem Wort aus $L(S^*)$. Ein eigener $nu$-Summand ist hier nicht nötig. Einen ausführlichen Beweis aller Regeln gibt Brzozowski in @brzozowski_derivatives_1964.

Ableitungen nach Wörtern erhalten wir, indem wir die Regeln Zeichen für Zeichen anwenden @brzozowski_derivatives_1964[Satz 3.2]:
$
  D_epsilon R = R, quad D_(w a) R = D_a (D_w R) quad "für" w in Sigma^*, a in Sigma.
$
Es wird also stets nach dem _ersten_ Zeichen zuerst abgeleitet, $D_(a b) R = D_b (D_a R)$.

Wenden wir die Regeln wörtlich an, wachsen die Ausdrücke schnell durch überflüssige $emptyset$- und $epsilon$-Teile. In den folgenden Beispielen vereinfachen wir die Ergebnisse daher mit den Regeln aus @lem-vereinfachung. Dass das nicht nur der Lesbarkeit dient, sondern für die Endlichkeit des Ableitungsautomaten notwendig ist, sehen wir im nächsten Abschnitt.

#figure(
  caption: [Ableitungen einiger einfacher RA über $Sigma = {a, b}$. Rechts vom $=$ steht das wörtliche Ergebnis der Regeln, rechts vom $equiv$ die Vereinfachung.],
  table(
    columns: (auto, 1fr), inset: 8pt, align: (center + horizon, left + horizon), stroke: .5pt + gray,
    table.header([$R$], [Ableitungen]),
    [$a$], [$D_a R = epsilon$ \ $D_b R = emptyset$],
    [$b a$], [$D_a R = (D_a b) a + eps(b) D_a a = emptyset a + emptyset epsilon equiv emptyset$ \
              $D_b R = (D_b b) a + eps(b) D_b a = epsilon a + emptyset emptyset equiv a$ \
              $D_(b a) R = D_a a = epsilon$],
    [$b a^*$], [$D_a R = emptyset a^* + emptyset (D_a a) a^* equiv emptyset$ \
                $D_b R = epsilon a^* + emptyset (D_b a) a^* equiv a^*$ \
                $D_(b a) R = D_a (a^*) = (D_a a) a^* = epsilon a^* equiv a^*$],
    [$b + a$], [$D_a R = D_a b + D_a a = emptyset + epsilon equiv epsilon$ \
                $D_b R = D_b b + D_b a = epsilon + emptyset equiv epsilon$ \
                $D_(b a) R = D_a epsilon = emptyset$],
    [$b^* a$], [$D_a R = (D_a b) b^* a + eps(b^*) D_a a = emptyset b^* a + epsilon epsilon equiv epsilon$ \
                $D_b R = (D_b b) b^* a + eps(b^*) D_b a = epsilon b^* a + epsilon emptyset equiv b^* a$],
  ),
)<fig-Da-Examples>

Am letzten Beispiel sieht man schön die Rolle von $eps$: Weil $b^*$ das leere Wort enthält, kann das erste $a$ bereits zum hinteren Teil des Ausdrucks gehören. Außerdem gilt $D_b (b^* a) = b^* a$, die Ableitung führt also wieder auf den Ausgangsausdruck zurück. Diese Beobachtung ist der Kern des Ableitungsautomaten im nächsten Abschnitt.

Mit Ableitungen lässt sich nun das Wortproblem direkt auf dem Ausdruck lösen. Nach @def-ableitung-sprache gilt $w in L$ genau dann, wenn $epsilon in D_w (L)$, und mit @thm-ableitungsregeln folgt @brzozowski_derivatives_1964[Satz 4.2]:

#corollary(name: "Wortproblem mit Ableitungen")[
  Für jeden RA $R$ und jedes Wort $w in Sigma^*$ gilt
  $ w in L(R) <==> eps(D_w R) = epsilon. $
]<cor-wortproblem>

#todo[neu schreiben]
Um zu prüfen, ob $w = a_1 dots a_n$ in $L(R)$ liegt, leiten wir also $R$ nacheinander nach $a_1, dots, a_n$ ab und werten auf dem Ergebnis einmal $eps$ aus. Für $R = b^* a$ und $w = b b a$ erhalten wir etwa
$
  D_b R equiv b^* a, quad D_(b b) R equiv b^* a, quad D_(b b a) R equiv epsilon,
$
und wegen $nu(epsilon) = epsilon$ liegt $b b a$ in $L(R)$. Für $w = b a b$ ergibt sich dagegen $D_(b a b) R = D_b epsilon = emptyset$ mit $nu(emptyset) = emptyset$, also $b a b in.not L(R)$. Ergibt eine Ableitung $emptyset$, können wir sogar sofort abbrechen, da wegen $D_a emptyset = emptyset$ jede weitere Ableitung ebenfalls $emptyset$ ist.

Ableitungen lassen sich übrigens genauso für Durchschnitt und Komplement definieren, etwa $D_a (S inter T) = D_a S inter D_a T$ @brzozowski_derivatives_1964[S. 483]. Das war Brzozowskis ursprüngliche Motivation. Da unsere Ausdrücke nach @def-RA nur $+$, $dot$ und $*$ enthalten, benötigen wir das hier nicht.

== Der Ableitungsautomat

Im letzten Beispiel des vorigen Abschnitts führte die Ableitung $D_b (b^* a)$ wieder auf den Ausgangsausdruck zurück. Das liegt daran, dass ein RA nur endlich viele wesentlich verschiedene Ableitungen hat. Fasst man jede dieser Ableitungen als Zustand auf, erhält man einen DEA, ohne vorher einen NEA zu konstruieren und zu determinisieren.

=== Ableitungen und Myhill-Nerode

Vergleichen wir die Ableitungen mit der Myhill-Nerode-Relation aus @def-MN, fällt auf, dass beide dasselbe beschreiben. Zwei Wörter $u, v$ stehen in Relation, wenn
$ u eqL v <==> forall w in Sigma^*: (u w in L <==> v w in L), $
und nach @def-ableitung-sprache gilt $w in D_u (L) <==> u w in L$. Die rechte Seite der Äquivalenz sagt also genau, dass $D_u (L)$ und $D_v (L)$ dieselben Wörter enthalten:

#lemma(name: "Ableitungen und Myhill-Nerode")[
  Für jede Sprache $L subset.eq Sigma^*$ und alle $u, v in Sigma^*$ gilt
  $ u eqL v <==> D_u (L) = D_v (L). $
]<lem-ableitung-mn>

Die Äquivalenzklassen von $eqL$ entsprechen also eins zu eins den verschiedenen Ableitungen von $L$. Da eine reguläre Sprache nur endlich viele Myhill-Nerode-Klassen hat, folgt direkt, dass auch jeder RA $R$ nur endlich viele Ableitungen hat, die sich in ihrer Sprache unterscheiden @brzozowski_derivatives_1964[Satz 4.3 a)]. Ihre Anzahl bezeichnen wir mit $d_R$, sie ist gleich der Anzahl der Zustände des minimalen DEA für $L(R)$. Wählt man aus jeder Klasse äquivalenter Ableitungen einen Vertreter, erhält man die _charakteristischen Ableitungen_ von $R$.

=== Konstruktion

#definition(name: "Ableitungsautomat")[
  Sei $R$ ein RA über $Sigma$ und sei $Q$ eine Menge von Ableitungen von $R$, die zu jedem Wort $w in Sigma^*$ einen zu $D_w R$ gleichwertigen Ausdruck enthält. Der _Ableitungsautomat_ von $R$ ist der DEA $A_R = (Q, Sigma, delta, R, F)$ mit
  - $delta(S, a) = $ der Vertreter von $D_a S$ in $Q$,
  - $F = { S in Q | eps(S) = epsilon }$.
]<def-ableitungsautomat>

Was „gleichwertig“ bedeutet, betrachten wir in @sec-aci genauer. Da es zu jedem Zustand und jedem Zeichen genau einen Folgezustand gibt, ist $A_R$ vollständig und deterministisch.

#figure(
  caption: [Ableitungsautomat für $R = b^* a$ über $Sigma = {a, b}$.],
  image("../Bilder/ableitungsautomat.png")
)<fig-ableitungsautomat-bsp>

Für $R = b^* a$ haben wir in @fig-Da-Examples bereits $D_a R equiv epsilon$ und $D_b R equiv R$ berechnet. Weiter ist $D_a epsilon = D_b epsilon = emptyset$ und $D_a emptyset = D_b emptyset = emptyset$. Es entstehen also drei Zustände, von denen nur $epsilon$ akzeptierend ist (@fig-ableitungsautomat-bsp).

Die Zustände findet man mit einer Breitensuche. Wir beginnen mit $R$ und leiten jeden gefundenen Ausdruck nach jedem Zeichen aus $Sigma$ ab. Naiv entstünde dabei ein Baum, der in Tiefe $k$ bereits $|Sigma|^k$ Knoten hat. Da aber viele Ableitungen auf einen schon bekannten Ausdruck führen, müssen wir nur Knoten weiter expandieren, deren Ausdruck zum ersten Mal auftaucht; alle anderen werden zu einer Kante auf den bereits bekannten Zustand. Insgesamt werden so nur so viele Knoten expandiert, wie es Zustände gibt.

Brzozowski zeigt außerdem, dass die Suche nach Wörtern der Länge höchstens $d_R - 1$ abbricht @brzozowski_derivatives_1964[Satz 4.3 b)]. Findet man nämlich unter allen Wörtern einer Länge $r$ keine neue Ableitung, so ist jede Ableitung $D_s R$ mit $|s| = r$ gleich einer Ableitung $D_t R$ mit $|t| < r$ und wurde bereits durch ein kürzeres Wort erreicht. Dann ist auch $D_(s a) R = D_a (D_s R) = D_a (D_t R) = D_(t a) R$ schon bekannt, und es kommt auch für Länge $r + 1$ und alle größeren Längen nichts Neues hinzu. Solange die Suche läuft, liefert also jede Wortlänge mindestens eine neue Ableitung. Da Länge $0$ bereits $R$ selbst liefert und es nur $d_R$ Ableitungen gibt, ist spätestens bei Länge $d_R - 1$ Schluss.

Ein Vorteil des Verfahrens ist, dass wir den Automaten nicht vollständig berechnen müssen, bevor wir mit anderen Algorithmen darauf arbeiten. Es genügt, ihn jeweils nur so weit zu expandieren, wie er gerade benötigt wird. Davon macht der Algorithmus von Hopcroft und Karp im nächsten Abschnitt Gebrauch.

=== Gleichheit bis auf ACI <sec-aci>

Bisher sind wir davon ausgegangen, dass wir erkennen können, wann zwei Ableitungen dieselbe Sprache beschreiben. Das ist aber genau das Äquivalenzproblem, dessen PSPACE-Vollständigkeit wir im vorigen Kapitel gezeigt haben.

Brzozowski schlägt deshalb einen schwächeren, rein syntaktischen Vergleich vor. Zwei RA heißen _gleich bis auf ACI_, wenn sie sich allein mit den Regeln für Assoziativität, Kommutativität und Idempotenz von $+$ aus @lem-vereinfachung ineinander umformen lassen @brzozowski_derivatives_1964[Def. 5.2]. Das lässt sich leicht prüfen, etwa indem man verschachtelte Summen als Mengen darstellt und diese sortiert. Ausdrücke, die bis auf ACI gleich sind, beschreiben natürlich dieselbe Sprache, die Umkehrung gilt aber nicht.

Ohne diese Regeln wäre der Automat im Allgemeinen nicht einmal endlich. Für $R = a^* a^*$ ergibt sich nach Vereinfachung der $epsilon$-Teile
$
  D_a R &equiv a^* a^* + a^*, \
  D_(a a) R &equiv (a^* a^* + a^*) + a^*, \
  D_(a a a) R &equiv ((a^* a^* + a^*) + a^*) + a^*, quad dots
$
Syntaktisch kommt bei jedem Schritt ein Summand hinzu, mit Assoziativität und Idempotenz bleibt dagegen ab $D_a R$ alles bei $a^* a^* + a^*$.

#theorem(name: "Endlichkeit bis auf ACI")[
  Jeder RA $R$ hat bis auf ACI nur endlich viele verschiedene Ableitungen.
]<thm-endlich-aci>

Den Beweis gibt Brzozowski in @brzozowski_derivatives_1964[Satz 5.2, Anhang II]. Verwenden wir in @def-ableitungsautomat also Gleichheit bis auf ACI als „gleichwertig“, ist die Konstruktion stets endlich und korrekt. In der Praxis wenden wir zusätzlich die übrigen Regeln aus @lem-vereinfachung an, damit die Ausdrücke möglichst klein bleiben.

Der Preis dafür ist, dass der Automat nicht mehr minimal sein muss: Sprachgleiche Ableitungen, die sich nicht bis auf ACI gleichen, werden zu verschiedenen Zuständen. Für $R = a^* + (a a)^*$ über $Sigma = {a}$ ist etwa
$
  D_a R equiv a^* + a (a a)^*, quad D_(a a) R equiv a^* + (a a)^* = R.
$
Beide Ausdrücke beschreiben $a^*$, der minimale DEA hat also einen Zustand, der Ableitungsautomat aber zwei. Für unsere Zwecke ist das unproblematisch, da die Sprache des Automaten trotzdem korrekt ist. Es kann nur zu mehr Zuständen und damit mehr Arbeit führen.



// 
// - Verbindung zu Myhill-Nerode\
//     Ableitung: $D_a(L) = { w | a w in L }$\
//     MN-Relation: $u =_L v <=> forall w : (u w in L <=> v w in L)$\
//     daher: $u =_L v <=>D_u(L) = D_v(L)$
// - Endlichkeits-Satz mod ACI
//     - TH 4.3 aus Brozowski
//     - Folgerung: mein Suchbaum muss höchsten $d_R-1$ tief gehen damit ich alles zustände gefunden haben
// - Ableitungsautomat
//     - Man kann onthefly einen Automaten erzeugen wenn man die Ableitungen nimmt und spart sich eine Umwandlung
//     - ergibt einen DEA
//       - Zustände sind die Ableitungen
//       - für jeden Zustand und Zeichen gibt es genau einen Folgezustand, also vollständig und determ.
//     - brauchen aber Vereinfachungs-Regeln, sonst kann Automat unendlich groß werden

== Hopcroft-Karp auf Ableitungen
// Basis, Union-Find, Zeuge, Bezug Almeida 2009

Wir werden nun einen exakten Test betrachten, mit dem wir die Äquivalenz zweier Automaten feststellen können. 
Der HK-Algorithmus wurde 1971 von Hopcroft und Karp @hopcroft_linear_1971 vorgestellt und arbeitet auf DEA. 
2009 stellten Almeida, Moreira und Reis @almeida_testing_2009 den HKi-Algorithmus eine verfeinerte Variante von HK vor, die sich direkt auf Ableitungsautomaten anwenden lässt. Ein weiterer Unterschied ist das bei HK erst am Ende der Ausführung prüft ob ungleiche Zustände gefunden wurden, HKi macht dies bereits zu Laufzeit und bricht ab wenn ein Widerspruch gefunden wurde ohne zusätzliche Paare zu prüfen. Wir werden daher nur die HKi Variante genauer betrachten. 

// Grundidee
Im Kern nutzt der Algorithmus eine Union-Find-Datenstruktur und durchläuft damit Paare von Zuständen beider Ausdrücke $S, T$ parallel. Man beginnt mit der Annahme, dass die beiden Startzustände $p_0, q_0$ äquivalent sind und vereinigt sie zu einer Menge. Danach bauen wir, wie bereits beschrieben, die Ableitungsautomaten beider Ausdrücke Zeichen für Zeichen auf. Jeder neu entdeckte Zustand bildet zunächst eine eigene Menge.


#todo[stimmt noch nicht ganz hier, p' und q': nochmal drübergehen]
Dabei sei $Sigma$ die Menge der Zeichen, die in $S$ oder $T$ vorkommen; für alle anderen Zeichen sind beide Ableitungen $emptyset$ und liefern keinen Widerspruch. 
Für jedes Paar $(p, q)$, das wir als Nächstes untersuchen, und jedes Zeichen $a in Sigma$ betrachten wir die Folgezustände $p' = D_a (p)$ und $q' = D_a (q)$. 
Liegen sie in verschiedenen Mengen, nehmen wir an, dass sie äquivalent sind, vereinigen ihre Mengen und untersuchen das Paar $(p', q')$ später weiter. 
Finden wir einen Widerspruch, also ein Paar $p_i, q_i$ mit $eps(p_i) != eps(q_i)$, brechen wir die Suche ab.
Durch eine kleine Anpassung ist es zusätzlich möglich einen Zeugen mit auszugeben, wie wir später in @sec-impl-hk genauer betrachten werden.

Auf DEA ist der Algorithmus nahezu linear in der Anzahl der Zustände. 
Da der Ableitungsautomat aber exponentiell groß werden kann, hat er auf RA zwar eine exponentielle Worst-Case-Laufzeit, bricht aber ab, sobald ein Unterschied gefunden ist. 
Damit hat er in der Praxis meist deutlich bessere Laufzeiten, im besten Fall sogar $Omega(1)$.

// Im Detail

Nehmen wir zunächst die Operationen `UNION` zum Vereinigen von zwei Mengen und `FIND` zum finden eines Repräsentanten  als gegeben hin. 


#algo(title: "HKi", parameters: ("S", "T"),
  stroke: .5pt + gray,
  keywords: ("UNION", "PUSH", "FIND", "while", "if", "return", "for"),
  indent-guides: .5pt + gray,
)[
  S = $emptyset$ #comment[aaa] \
  $p_0 = S, q_0 = T$ \
  UNION($p_0$,$q_0$) \
  PUSH(S, $(p_0, q_0)$) \
  \
  while (p,q) = POP(S): #i\
    if $eps(p) != eps(q)$: return False \
    for $a in Sigma $: #i \
      $p'$ = FIND($D_a (p)$) \
      $q'$ = FIND($D_a (q)$) \

      if $p' != q'$: #i \
        UNION($p'$, $q'$) \
        PUSH(S, $(p', q')$) 
        #d #d #d \
  return True
  
  
]




...

- Hoppcroft-Karp Algorithmus
  - ist zunächst ein exakter Test und meistens sehr schnell
  - Ablauf des Algorithmus
    - zunächst der baisc algo
      - initiale Annahme
      - Union-Find Algo
    - dann mit der Verbesserung
      - early return und mit Ableitungen
    - Anpassung für unsere App
      - zeuge mit ausgeben





s