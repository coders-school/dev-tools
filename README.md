# strace: mniej rozmów z jądrem

Program `orders` czyta zamówienia z `orders.csv` i stawkę VAT z `config.txt`.
Na ekran wypisuje każde zamówienie z ceną brutto i podsumowanie, a do `app.log` dopisuje, co zrobił.

Działa poprawnie, ale bardzo często prosi jądro o pomoc. Sprawdź:

```bash
cmake -S . -B build
cmake --build build
strace -c ./build/orders > /dev/null
```

Zadanie dostarcz na gałąź [strace](https://github.com/coders-school/dev-tools/tree/strace).

___

## Zadanie

Popraw `main.cpp` tak, żeby program wypisywał dokładnie to samo co teraz, a robił dużo mniej wywołań systemowych.

| Wywołanie | Teraz | Limit |
|---|---|---|
| `openat` | ok. 2000 | 12 |
| `read` | ok. 1000 | 30 |
| `write` | ok. 2000 | 30 |

Liczymy wywołania całego programu, także te przy starcie, gdy system ładuje biblioteki.
Wyjście programu jest wtedy przekierowane do pliku, tak jak w przykładzie niżej.

Warunki:

- Wyjście na ekran i zawartość `app.log` muszą być identyczne jak w oryginalnym programie, znak po znaku.
- `app.log` jest dopisywany. Wpisy z poprzednich uruchomień muszą zostać.
- Program dalej czyta `orders.csv` i `config.txt`. CI za każdym razem losuje nowe zamówienia i stawkę VAT, ale oryginał i Twoja wersja dostają te same dane, więc wyniki muszą się zgadzać co do grosza.

___

## Jak sprawdzić u siebie

```bash
strace -f -o trace.txt -e trace=openat,read,write ./build/orders > out.txt
grep -cE '^[0-9]+ +openat\(' trace.txt
grep -cE '^[0-9]+ +read\(' trace.txt
grep -cE '^[0-9]+ +write\(' trace.txt
```

Możesz też uruchomić to samo, co CI:

```bash
g++ -std=c++17 .github/scripts/original.cpp -o original
.github/scripts/check.sh original build/orders
```

Gdy coś nie zgadza się z limitem, zajrzyj do `trace.txt`. Zobaczysz, które wywołanie się powtarza i z jakimi argumentami.

___

## W opisie pull requesta

Napisz:

- ile było wywołań `openat`, `read` i `write` przed zmianami i po nich,
- co w kodzie powodowało każde z nich.
