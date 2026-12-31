# Installazione

🇬🇧 [This page in English](../en/installation.md)

vmFluentValidator richiede solo la RTL di Delphi. La versione minima dichiarata è Delphi 10.4 Sydney;
quelle provate davvero sono elencate nel [README principale](../../README.it.md#versioni-di-delphi).

## Dai sorgenti (consigliato)

1. Scarica o clona il repository.
2. Aggiungi queste due cartelle al *search path* del progetto
   (**Project > Options > Delphi Compiler > Search path**):

   ```
   <repo>\src
   <repo>\src\Validators
   ```

3. Aggiungi le unit alla clausola `uses`:

```pascal
uses
  FluentValidator, FluentValidator.Intf, FluentValidator.Validators;
```

| Unit | A che cosa serve |
|---|---|
| `FluentValidator` | `TValidator<T>`, `EValidationException`, `TValidationError` |
| `FluentValidator.Intf` | interfacce, `TRuleSets`, `svWarning`, `cmStop`, `emStrict` |
| `FluentValidator.Validators` | tutti i validatori inclusi e i messaggi in italiano |
| `FluentValidator.Messages` | solo per cambiare lingua o leggere le chiavi dei messaggi |

## Come package runtime (facoltativo)

Apri `Packages\vmFluentValidator.dproj` e scegli **Build**. Ottieni un package solo runtime: non c'è
nulla da installare nella IDE. Il nome del file termina con la versione del compilatore, per esempio
`vmFluentValidator370.bpl` con Delphi 13.

---

[Indice](README.md) | [Il primo validatore](start.md) →
