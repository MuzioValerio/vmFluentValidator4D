# Condizioni

🇬🇧 [This page in English](../en/conditions.md)

`When` esegue i validatori che lo seguono solo se una condizione è vera. La funzione riceve l'intera
entità:

```pascal
RuleFor<string>('VatNumber')
  .When(
    function(C: TCustomer): Boolean
    begin
      Result := C.IsCompany;
    end)
  .NotEmpty
  .Length(11, 11);
```

`Unless` è il contrario:

```pascal
RuleFor<string>('Surname')
  .Unless(
    function(C: TCustomer): Boolean
    begin
      Result := C.IsCompany;
    end)
  .NotEmpty;
```

## L'ordine conta

- **La condizione va prima dei validatori che controlla.** In `.NotEmpty.When(...)` la condizione non
  ha effetto su `NotEmpty`. In .NET è diverso.
- **Resta attiva fino alla condizione successiva o alla fine della catena.** Un secondo `When` o
  `Unless` sostituisce il primo per i validatori che lo seguono; i due non si sommano. Per aggiungere una regola senza condizione, scrivi un
  altro `RuleFor` sullo stesso membro:

```pascal
RuleFor<string>('VatNumber').MaxLength(11);   // gira sempre

RuleFor<string>('VatNumber')
  .When(
    function(C: TCustomer): Boolean
    begin
      Result := C.IsCompany;
    end)
  .NotEmpty;                                  // solo per le aziende
```

## Oggetti nidificati e collezioni

- La condizione controlla anche `SetValidator`: quando è falsa, il validatore figlio non gira. Nelle
  versioni 1.0 e 1.1 il figlio girava sempre.
- In un [`RuleForEach`](collections.md) la condizione riceve l'entità padre, non il singolo elemento.

## Condizioni note alla creazione del validatore

Se la scelta non dipende dall'entità, basta un normale `if` nel costruttore:

```pascal
if RequireAddress then
  RuleFor<TAddress>('Address').NotNull;
```

Per scegliere fra gruppi di regole al momento di validare, vedi [RuleSet](rulesets.md).

---

← [Validatori inclusi](built-in-validators.md) | [Indice](README.md) | [Validatori personalizzati](custom-validators.md) →
