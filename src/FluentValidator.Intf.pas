{-----------------------------------------------------------------------------
 Project: FluentValidator
 Unit Name: FluentValidator.Intf
 Copyright (C) 2025-2026 Muzio Valerio
 Author:    Muzio Valerio
 Date:      25-giu-2026

 Licensed under the Apache License, Version 2.0 (the "License");
 you may not use this file except in compliance with the License.
 You may obtain a copy of the License at

     http://www.apache.org/licenses/LICENSE-2.0

 Unless required by applicable law or agreed to in writing, software
 distributed under the License is distributed on an "AS IS" BASIS,
 WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 See the License for the specific language governing permissions and
 limitations under the License.

 Info:
 Purpose:
 History:
-----------------------------------------------------------------------------}

unit FluentValidator.Intf;

interface

uses
  System.SysUtils, System.Generics.Collections, System.Rtti, System.TypInfo;

type
  // Forward declarations
  IRuleBuilderOptions<T, TProp> = interface;
  IValidationRule = interface;
  IValidationResult = interface;
  IValidationError = interface;
  IValidator<T> = interface;

  // Modalita' di cascata: se una regola con piu' validatori sulla stessa
  // proprieta' debba fermarsi al primo errore (cmStop) o raccoglierli tutti
  // (cmContinue). Equivalente di CascadeMode di FluentValidation .NET.
  TCascadeMode = (cmContinue, cmStop);

  // Gravita' di un errore di validazione. svError = bloccante (default),
  // svWarning = avviso non bloccante. Utile p.es. per distinguere gli errori
  // che bloccano l'invio SDI dai semplici avvisi. Come in FluentValidation
  // .NET, la presenza di errori (di qualunque gravita') rende comunque
  // IsValid = False: sta al consumatore filtrare i soli svError.
  TValidationSeverity = (svError, svWarning);

  // Modalita' di validazione email:
  //  - emSimple: controllo permissivo (c'e' una '@' non ai bordi e un '.' dopo),
  //    equivalente al default AspNetCoreCompatible di FluentValidation .NET;
  //  - emStrict: controllo strutturale severo di parte locale e dominio.
  TEmailMode = (emSimple, emStrict);

  // Nomi speciali dei RuleSet e regole di confronto. I nomi non distinguono
  // maiuscole e minuscole; una stringa puo' contenerne piu' d'uno, separati da
  // virgola o punto e virgola ('Inserimento,Aggiornamento').
  TRuleSets = record
  public const
    // Le regole dichiarate fuori da ogni RuleSet.
    Default = 'default';
    // Tutte le regole, dentro e fuori i RuleSet.
    All = '*';
  public
    // Separa i nomi multipli, toglie gli spazi ai bordi e scarta i vuoti.
    class function Normalize(const Names: TArray<string>): TArray<string>; static;
    class function Contains(const Names: TArray<string>; const Name: string): Boolean; static;
    // True se una regola con le etichette RuleNames va eseguita quando sono
    // richiesti i RuleSet Requested (entrambi gia' normalizzati). Nessuna
    // etichetta equivale a 'default', e cosi' nessuna richiesta.
    class function Matches(const RuleNames, Requested: TArray<string>): Boolean; static;
  end;

  // 1. Validatore base come interfaccia
  IPropertyValidator = interface
  ['{8E4F2D1A-3B5C-4E7F-9A1B-2C3D4E5F6A7B}']
  function IsValid(const Value: TValue): Boolean;
  function GetErrorMessage(const PropertyName: string): string;
  procedure SetCustomMessage(const Message: string);
  function GetCustomMessage: string;
  procedure SetSeverity(Severity: TValidationSeverity);
  function GetSeverity: TValidationSeverity;
end;

  // 2. Interfaccia per type erasure (nasconde il TProp)
  IValidationRule = interface
    ['{F9E8D7C6-B5A4-4938-8F7E-6D5C4B3A2F1E}']
    function Validate(Entity: TObject; out ErrorMessage: string): Boolean; overload;
    function ValidateAll(Entity: TObject; Errors: TList<IValidationError>): Boolean; overload;
    function GetPropertyName: string;
  end;

  // 3. Builder principale che accumula le regole
  IRuleBuilder<T, TProp> = interface
    ['{A1B2C3D4-E5F6-4A7B-8C9D-0E1F2A3B4C5D}']
    // Validatori di base
    function NotNull: IRuleBuilderOptions<T, TProp>;
    function NotEmpty: IRuleBuilderOptions<T, TProp>;
    function Null: IRuleBuilderOptions<T, TProp>;
    function Empty: IRuleBuilderOptions<T, TProp>;
    function Matches(const Pattern: string): IRuleBuilderOptions<T, TProp>;
    function Must(Predicate: TPredicate<TProp>; const ErrorMessage: string): IRuleBuilderOptions<T, TProp>;
    function PrecisionScale(Precision, Scale: Integer): IRuleBuilderOptions<T, TProp>;

    // Validazione nidificata: applica un IValidator<TProp> alla proprieta'
    // (oggetto complesso) e "appiattisce" gli errori figli nel risultato padre
    // con prefisso sul nome (es. CedentePrestatore.Sede.CAP).
    function SetValidator(Validator: IValidator<TProp>): IRuleBuilderOptions<T, TProp>;
    
    // Validatori custom (esempi)
    function StartsWithUpperCase: IRuleBuilderOptions<T, TProp>;
    function StartsWithUpperCaseWithMessage(const Message: string): IRuleBuilderOptions<T, TProp>;

    // Validatori stringa
    function Equal(const Value: string): IRuleBuilderOptions<T, TProp>; overload;
    function Equal(Value: Integer): IRuleBuilderOptions<T, TProp>; overload;
    function NotEqual(const Value: string): IRuleBuilderOptions<T, TProp>; overload;
    function NotEqual(Value: Integer): IRuleBuilderOptions<T, TProp>; overload;
    function MaxLength(MaxLength: Integer): IRuleBuilderOptions<T, TProp>;
    function MinLength(MinLength: Integer): IRuleBuilderOptions<T, TProp>;
    function Length(MinLength, MaxLength: Integer): IRuleBuilderOptions<T, TProp>;

    // Validatori Email.
    //  .Email                 -> permissivo (emSimple), stringa vuota NON valida
    //  .EmailWithAllowEmpty   -> severo (emStrict), stringa vuota valida se AllowEmpty
    //  .EmailAddress          -> scelta esplicita di modalita' e AllowEmpty
    function Email: IRuleBuilderOptions<T, TProp>;
    function EmailWithAllowEmpty(AllowEmpty: Boolean): IRuleBuilderOptions<T, TProp>;
    function EmailAddress(Mode: TEmailMode = emSimple; AllowEmpty: Boolean = False): IRuleBuilderOptions<T, TProp>;

    // Carta di credito (algoritmo di Luhn)
    function CreditCard: IRuleBuilderOptions<T, TProp>;

    // Validatori di enumerazioni
    function IsInEnum(EnumTypeInfo: PTypeInfo): IRuleBuilderOptions<T, TProp>;
    function IsEnumName(EnumTypeInfo: PTypeInfo; CaseSensitive: Boolean = False): IRuleBuilderOptions<T, TProp>;

    // Validatori di collezioni
    function NotEmptyCollection: IRuleBuilderOptions<T, TProp>;

    // Validatori di date
    function MustBeInPast(IncludeToday: Boolean = False): IRuleBuilderOptions<T, TProp>;
    function MustBeInFuture(IncludeToday: Boolean = False): IRuleBuilderOptions<T, TProp>;

    // Validatori condizionali
    function When(Condition: TFunc<T, Boolean>): IRuleBuilderOptions<T, TProp>;
    function Unless(Condition: TFunc<T, Boolean>): IRuleBuilderOptions<T, TProp>;

    // Validatori numerici
    function LessThan(MaxValue: Integer): IRuleBuilderOptions<T, TProp>;
    function LessThanOrEqual(MaxValue: Integer): IRuleBuilderOptions<T, TProp>;
    function GreaterThan(MinValue: Integer): IRuleBuilderOptions<T, TProp>;
    function GreaterThanOrEqual(MinValue: Integer): IRuleBuilderOptions<T, TProp>;
    function InclusiveBetween(MinValue, MaxValue: Integer): IRuleBuilderOptions<T, TProp>;
    function ExclusiveBetween(MinValue, MaxValue: Integer): IRuleBuilderOptions<T, TProp>;
  end;

  // 4. Builder options (permette anche di settare messaggi custom)
  IRuleBuilderOptions<T, TProp> = interface(IRuleBuilder<T, TProp>)
    ['{F1E2D3C4-B5A6-4978-8F9E-0D1C2B3A4F5E}']
    function WithMessage(const Message: string): IRuleBuilderOptions<T, TProp>;
    function StopOnFirstFailure: IRuleBuilderOptions<T, TProp>;
    // Come StopOnFirstFailure, ma esplicito e simmetrico: cmStop equivale a
    // StopOnFirstFailure, cmContinue e' il comportamento di default.
    function Cascade(Mode: TCascadeMode): IRuleBuilderOptions<T, TProp>;
    // Imposta la gravita' dell'ultima regola aggiunta (default svError).
    function WithSeverity(Severity: TValidationSeverity): IRuleBuilderOptions<T, TProp>;
    // Aggiunti nella 1.1.
    // Nome leggibile usato nei messaggi al posto di quello della proprieta'.
    // Vale per tutta la regola; il PropertyName dell'errore non cambia.
    function WithName(const Name: string): IRuleBuilderOptions<T, TProp>;
    // Cambia il PropertyName dell'errore (e il nome nei messaggi, se non c'e'
    // un WithName). Vale per tutta la regola.
    function OverridePropertyName(const Name: string): IRuleBuilderOptions<T, TProp>;
    // Codice d'errore dell'ultimo validatore aggiunto. Senza, il codice e' la
    // chiave del messaggio ('NotEmpty', 'MaxLength', ...).
    function WithErrorCode(const Code: string): IRuleBuilderOptions<T, TProp>;
  end;

  // 5. Validator per l'entity
  IValidator<T> = interface
    ['{C5D4E3F2-A1B2-4C3D-9E8F-7A6B5C4D3E2F}']
    function Validate(Entity: T): IValidationResult; overload;
  end;

  // Come IValidator<T>, con la scelta dei RuleSet. E' un'interfaccia separata
  // perche' aggiungere un metodo a IValidator<T> romperebbe chi la implementa a
  // mano. Va usata come tipo della variabile; per interrogare un validatore a
  // runtime c'e' IValidatorWithRuleSets, che non e' generica.
  IRuleSetValidator<T> = interface(IValidator<T>)
    ['{960628EF-644D-44B1-AB3A-28365B3715C7}']
    function Validate(Entity: T; const RuleSets: TArray<string>): IValidationResult; overload;
    // Sollevano EValidationException (unit FluentValidator) se ci sono errori.
    procedure ValidateAndThrow(Entity: T); overload;
    procedure ValidateAndThrow(Entity: T; const RuleSets: TArray<string>); overload;
  end;

  // Lato non generico della scelta dei RuleSet: il motore lo cerca con Supports
  // nei validatori figli, per passare loro i RuleSet richiesti al padre. Un
  // IValidator<T> che non la implementa viene eseguito con Validate(Entity).
  IValidatorWithRuleSets = interface
    ['{F3B6B77B-8EA7-41A0-9F95-33FA3F60CF53}']
    function ValidateValue(const Entity: TValue; const RuleSets: TArray<string>): IValidationResult;
  end;

  // 6. Risultato validazione
  IValidationError = interface
    ['{D6E5F4A3-B2C1-4D5E-9F8A-7B6C5D4E3F2A}']
    function GetPropertyName: string;
    function GetErrorMessage: string;
    function GetSeverity: TValidationSeverity;
    property PropertyName: string read GetPropertyName;
    property ErrorMessage: string read GetErrorMessage;
    property Severity: TValidationSeverity read GetSeverity;
  end;

  // Errore che porta anche un codice stabile, indipendente dalla lingua. E'
  // un'interfaccia separata per non rompere chi implementa IValidationError.
  IValidationErrorWithCode = interface(IValidationError)
    ['{AFEB2FB8-47B3-4A19-8F0F-2F6BDD63F237}']
    function GetErrorCode: string;
    property ErrorCode: string read GetErrorCode;
  end;

  // Validatore che dichiara un codice d'errore. Facoltativa: senza, l'errore ha
  // il codice vuoto.
  IErrorCodeProvider = interface
    ['{CF673849-588B-4CD6-ADFF-2FD090B9FD09}']
    procedure SetErrorCode(const Code: string);
    function GetErrorCode: string;
  end;

  IValidationResult = interface
    ['{E7F6A5B4-C3D2-4E5F-8A9B-6C7D5E4F3A2B}']
    function GetIsValid: Boolean;
    function GetErrors: TArray<IValidationError>;
    procedure AddError(const PropertyName, ErrorMessage: string); overload;
    procedure AddError(const PropertyName, ErrorMessage: string; Severity: TValidationSeverity); overload;
    property IsValid: Boolean read GetIsValid;
    property Errors: TArray<IValidationError> read GetErrors;
  end;

  IValidationRuleWithStop = interface(IValidationRule)
    ['{CD6EB63D-064D-4AD4-9098-2A29F6E944A7}']
    function GetStopOnFirstFailure: Boolean;
    property StopOnFirstFailureEnabled: Boolean read GetStopOnFirstFailure;
  end;

  // Regola che sa propagare i RuleSet richiesti ai propri validatori figli.
  IValidationRuleWithRuleSets = interface(IValidationRule)
    ['{B5127504-8638-4F0D-9E9A-9B844458046E}']
    function ValidateAll(Entity: TObject; Errors: TList<IValidationError>;
      const RuleSets: TArray<string>): Boolean; overload;
  end;

  // Regola che ne racchiude altre (IncludeRules) e decide da sola che cosa
  // eseguire: il motore la chiama sempre, qualunque siano i RuleSet richiesti.
  IIncludeRule = interface(IValidationRuleWithRuleSets)
    ['{EEBCEE13-5617-47D7-A8E3-21CB7BB40F05}']
  end;

implementation

{ TRuleSets }

class function TRuleSets.Normalize(const Names: TArray<string>): TArray<string>;
var
  Item, Part, Name: string;
begin
  Result := nil;
  for Item in Names do
    for Part in Item.Split([',', ';']) do
    begin
      Name := Part.Trim;
      if Name <> '' then
        Result := Result + [Name];
    end;
end;

class function TRuleSets.Contains(const Names: TArray<string>; const Name: string): Boolean;
var
  Item: string;
begin
  for Item in Names do
    if AnsiSameText(Item, Name) then
      Exit(True);
  Result := False;
end;

class function TRuleSets.Matches(const RuleNames, Requested: TArray<string>): Boolean;
var
  Name: string;
begin
  if Contains(Requested, All) then
    Exit(True);

  if (Requested = nil) or Contains(Requested, Default) then
    if (RuleNames = nil) or Contains(RuleNames, Default) then
      Exit(True);

  for Name in RuleNames do
    if Contains(Requested, Name) then
      Exit(True);
  Result := False;
end;

end.