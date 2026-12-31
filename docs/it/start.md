# Il primo validatore

🇬🇧 [This page in English](../en/start.md)

## Definire le regole

Deriva una classe da `TValidator<T>` e dichiara le regole nel costruttore:

```pascal
type
  TCustomer = class
  public
    Name: string;
    Age: Integer;
    Email: string;
  end;

  TCustomerValidator = class(TValidator<TCustomer>)
  public
    constructor Create;
  end;

implementation

constructor TCustomerValidator.Create;
begin
  inherited Create;

  RuleFor<string>('Name').NotEmpty.Length(2, 50);
  RuleFor<Integer>('Age').InclusiveBetween(18, 120);
  RuleFor<string>('Email').NotEmpty.EmailAddress(emStrict);
end;
```

`RuleFor<string>('Name')` legge il campo o la proprietà `Name` tramite RTTI:

- il tipo fra parentesi angolari deve corrispondere a quello del membro;
- un **nome** sbagliato solleva un'eccezione appena si crea il validatore;
- un **tipo** sbagliato la solleva alla prima validazione.

## Validare

```pascal
var
  Validator: IValidator<TCustomer>;
  Res: IValidationResult;
  Error: IValidationError;
begin
  Validator := TCustomerValidator.Create;
  Res := Validator.Validate(Customer);

  if not Res.IsValid then
    for Error in Res.Errors do
      Writeln(Error.PropertyName, ': ', Error.ErrorMessage);
end;
```

Con un nome di una lettera, età 0 e un indirizzo e-mail incompleto, il risultato è:

```
Name: Name must be between 2 and 50 characters long
Age: Age must be between 18 and 120 (inclusive)
Email: Email is not a valid email address
```

I messaggi predefiniti sono in inglese; per averli in italiano vedi
[Messaggi e lingue](localization.md#cambiare-lingua).

`Validate` non solleva eccezioni per i dati non validi: restituisce tutti gli errori trovati. Se
preferisci un'eccezione, vedi [`ValidateAndThrow`](severity-and-cascade.md#validateandthrow).

## Chi libera il validatore

Ci sono due modi di lavorare. Non mescolarli sullo stesso oggetto.

- **Variabile interfaccia** (`IValidator<T>`), come sopra: è gestita dal conteggio dei riferimenti,
  **non** chiamare `Free`.
- **Variabile di classe** (`TValidator<T>`): l'oggetto è tuo e devi liberarlo. Così puoi anche
  aggiungere regole senza dichiarare una classe:

```pascal
var V := TValidator<TCustomer>.Create;
try
  V.RuleFor<string>('Name').NotEmpty;
  V.StopOnFirstFailure;
  Res := V.Validate(Customer);
finally
  V.Free;
end;
```

## Valori calcolati

Quando il valore non è un membro della classe, passa una funzione che lo restituisce:

```pascal
RuleFor<string>('FullName',
  function(C: TCustomer): string
  begin
    Result := Trim(C.Name + ' ' + C.Surname);
  end)
  .MaxLength(80);
```

## Entità che possono essere nil

Ridefinisci il metodo protetto `PreValidate`. Viene eseguito prima delle regole; se restituisce
`False`, la validazione si ferma e il risultato viene restituito così com'è:

```pascal
function TCustomerValidator.PreValidate(Entity: TCustomer;
  AResult: IValidationResult): Boolean;
begin
  Result := Entity <> nil;
  if not Result then
    AResult.AddError('Customer', 'Customer cannot be nil');
end;
```

---

← [Installazione](installation.md) | [Indice](README.md) | [Validatori inclusi](built-in-validators.md) →
