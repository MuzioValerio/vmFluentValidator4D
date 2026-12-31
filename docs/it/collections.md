# Oggetti nidificati e collezioni

🇬🇧 [This page in English](../en/collections.md)

## Oggetti nidificati

Scrivi un validatore per la classe figlia:

```pascal
type
  TAddressValidator = class(TValidator<TAddress>)
  public
    constructor Create;
  end;

implementation

constructor TAddressValidator.Create;
begin
  inherited Create;
  RuleFor<string>('City').NotEmpty;
  RuleFor<string>('PostCode').NotEmpty;
end;
```

e collegalo alla regola del padre con `SetValidator`:

```pascal
RuleFor<TAddress>('Address')
  .NotNull
  .SetValidator(TAddressValidator.Create);
```

Gli errori del figlio riportano anche il nome della proprietà del padre:

```
Address.PostCode: PostCode must not be empty
```

Se l'oggetto è `nil`, il validatore figlio viene saltato senza errori. Aggiungi `NotNull`, come
sopra, quando l'oggetto è obbligatorio.

## Collezioni

`RuleForEach` applica le regole a ogni elemento di una lista:

```pascal
RuleForEach<TOrder>('Orders',
  function(C: TCustomer): TEnumerable<TOrder>
  begin
    Result := C.Orders;
  end)
  .SetValidator(TOrderValidator.Create);
```

Gli errori riportano la posizione, a partire da 0:

```
Orders[1].Code: Code must not be empty
```

Per gli elementi semplici, scrivi i validatori direttamente nella catena:

```pascal
RuleForEach<string>('Phones',
  function(C: TCustomer): TEnumerable<string>
  begin
    Result := C.Phones;
  end)
  .NotEmpty
  .MaxLength(20);
```

- La funzione deve restituire un `TEnumerable<T>`, come `TList<T>` o `TObjectList<T>`. Gli array non
  sono supportati.
- Una lista vuota o `nil` non produce errori. Per richiedere almeno un elemento, aggiungi una regola
  con [`NotEmptyCollection`](built-in-validators.md#presenza).
- `StopOnFirstFailure` ferma i controlli sull'elemento corrente, non sull'intera lista.

---

← [Validatori personalizzati](custom-validators.md) | [Indice](README.md) | [Includere regole](including-rules.md) →
