# Validatori personalizzati

🇬🇧 [This page in English](../en/custom-validators.md)

## `Must`

`Must` riceve una funzione, che prende il valore e restituisce `True` se è valido, e il messaggio
d'errore:

```pascal
RuleFor<string>('Name')
  .Must(
    function(Value: string): Boolean
    begin
      Result := (Value = '') or not CharInSet(Value[1], ['0'..'9']);
    end,
    '{PropertyName} must not start with a digit');
```

Se il messaggio è vuoto viene usato quello predefinito.

## Riusare un controllo

Scrivi una funzione che restituisce il predicato:

```pascal
function NoSpaces: TPredicate<string>;

implementation

function NoSpaces: TPredicate<string>;
begin
  Result :=
    function(Value: string): Boolean
    begin
      Result := not Value.Contains(' ');
    end;
end;
```

e usala in tutte le regole che vuoi:

```pascal
RuleFor<string>('VatNumber').Must(NoSpaces(), '{PropertyName} must not contain spaces');
```

## Controlli fra più campi

`RuleForObject` passa a `Must` l'intera entità. Il parametro è il nome da riportare nell'errore:

```pascal
RuleForObject('ContractEnd')
  .Must(
    function(C: TCustomer): Boolean
    begin
      Result := C.ContractEnd >= C.ContractStart;
    end,
    '{PropertyName} must not be before the contract start');
```

## Una classe validatore

Per un controllo con una propria chiave di messaggio e le sue traduzioni, deriva una classe da
`TBaseValidator`:

```pascal
type
  TEvenNumberValidator = class(TBaseValidator)
  protected
    function GetMessageKey: string; override;
  public
    function IsValid(const Value: TValue): Boolean; override;
  end;

implementation

function TEvenNumberValidator.IsValid(const Value: TValue): Boolean;
begin
  Result := Value.IsOrdinal and (Value.AsOrdinal mod 2 = 0);
end;

function TEvenNumberValidator.GetMessageKey: string;
begin
  Result := 'EvenNumber';
end;
```

Per chiamarla dalla catena come i validatori inclusi, va aggiunta alla libreria stessa. I passi sono
nel [README principale](../../README.it.md#scrivere-un-validatore-proprio). Nel codice di
un'applicazione, di solito basta `Must`.

---

← [Condizioni](conditions.md) | [Indice](README.md) | [Oggetti nidificati e collezioni](collections.md) →
