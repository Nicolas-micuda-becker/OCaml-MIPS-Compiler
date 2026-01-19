# Compilateur Mini-langage vers MIPS

Compilateur OCaml qui traduit un mini-langage impératif vers assembleur MIPS.

## Fonctionnalités

- **Variables** : `let x = 5;`
- **Assignation** : `x = 10;`
- **Conditionnelles** : `if (condition) { Bloc } else { Bloc }`
- **Boucles** : `while (condition) { ... }`
- **Fonctions utilisateur** : `def func(a, b) { return a + b; }`
- **Opérations arithmétiques** : `+`, `-`, `*`, `/`, `%`
- **Opérations logiques** : `&`, `|`, `!`
- **I/O** : `puti(x)`, `puts("text")`, `geti()`
- **Récursivité**

## Installation

### Prérequis

```bash
# SPIM (simulateur MIPS)
sudo apt install spim
```

## Compilation

```bash
dune build
```

## Tester le compilateur

### 1. Test simple (affichage d'une constante)

```bash
./main.exe tests/test_simple.txt > test_simple.s
spim
load "test_simple.s"
run
```

**Résultat attendu :** `42`

### 2. Test fonction à 2 paramètres

```bash
./main.exe tests/test_func.txt > test_func.s
spim
load "test_func.s"
run
```

**Résultat attendu :** `8` (myadd(3, 5))

### 3. Test fonction appelant une fonction

```bash
./main.exe tests/test_simple_func.txt > test_simple_func.s
spim
load "test_simple_func.s"
run
```

**Résultat attendu :** `14` (double(7))

### 4. Test if/else

```bash
./main.exe tests/test_if.txt > test_if.s
spim
load "test_if.s"
run
```

**Résultat attendu :** `42`

### 5. Test boucle while

```bash
./main.exe tests/test_loop.txt > test_loop.s
spim
load "test_loop.s"
run
```

**Résultat attendu :** `321` (compte à rebours de 3 à 1)

### 6. Test lecture stdin

```bash
./main.exe tests/test_stdin.txt > test_stdin.s
spim
load "test_stdin.s"
run
42
```

**Résultat attendu :** `84` (42 × 2)

### 7. Test lecture multiple stdin

```bash
./main.exe tests/test_stdin3.txt > test_stdin3.s
spim -f test_stdin.s
15
25
```

**Résultat attendu :** `40` (15 + 25)

### 8. Test complet (fonctions multiples + stdin)

```bash
./main.exe tests/test_final.txt > test_final.s
spim -f test_final.s
10
```

**Résultat attendu :**

```
Somme(5,3,7) = 15
Produit(5,3) = 15
Entrez un nombre:
Double = 20
```

## Structure du projet

```
.
├── ast.ml           # Définition de l'AST (Syntax, IR1, IR2)
├── lexer.mll        # Analyseur lexical
├── parser.mly       # Analyseur syntaxique
├── semantics.ml     # Analyse sémantique (Syntax → IR1)
├── simplifier.ml    # Simplification (IR1 → IR2)
├── compiler.ml      # Génération de code MIPS (IR2 → MIPS)
├── mips.ml          # Définition du langage MIPS
├── baselib.ml       # Fonctions natives (builtin)
├── main.ml          # Point d'entrée
└── tests/           # Fichiers de test
```

## Syntaxe du langage

```javascript
def fonction(param1, param2) {
  let x = param1 + param2;
  if (x > 10) {
    return x * 2;
  } else {
    return x;
  }
}

def main() {
  let result = fonction(3, 5);
  puti(result);
}
```

## Auteur

Nicolas MICUDA - Projet de compilation L3
