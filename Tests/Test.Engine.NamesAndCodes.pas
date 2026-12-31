{-----------------------------------------------------------------------------
 Project: FluentValidator - Test Suite
 Unit Name: Test.Engine.NamesAndCodes
 Purpose: Test di WithName (nome leggibile nei messaggi), OverridePropertyName
          (nome riportato nell'errore) e WithErrorCode (codice stabile), con
          la propagazione del codice attraverso When, RuleForEach e i
          validatori nidificati.
-----------------------------------------------------------------------------}

unit Test.Engine.NamesAndCodes;

interface

uses
  DUnitX.TestFramework,
  System.SysUtils, System.Rtti, System.Generics.Collections,
  FluentValidator.Validators,
  FluentValidator.Messages,
  FluentValidator,
  FluentValidator.Intf,
  Test.Fixtures;

type
  TTestNomiECodiciBase = class
  protected
    FValidator: TValidator<TPersona>;
    FPersona: TPersona;
    // Valida e restituisce l'unico errore atteso.
    function UnicoErrore: IValidationError;
    function UnicoCodice: string;
  public
    [Setup] procedure Setup;
    [TearDown] procedure TearDown;
  end;

  [TestFixture]
  TTestWithName = class(TTestNomiECodiciBase)
  public
    [Test] procedure NomeNelMessaggio_PropertyNameInvariato;
    [Test] procedure ValePerTuttaLaRegola_AnchePerIValidatoriPrecedenti;
    [Test] procedure ConWithMessage_SostituisceNeiDueStili;
    [Test] procedure RuleForEach_NomeNelMessaggio_IndiceNelPropertyName;
    [Test] procedure NomeVuoto_SollevaEccezione;
  end;

  [TestFixture]
  TTestOverridePropertyName = class(TTestNomiECodiciBase)
  public
    [Test] procedure CambiaPropertyNameEMessaggio;
    [Test] procedure ConWithName_OgnunoIlSuo;
    [Test] procedure Nidificato_CambiaIlPrefisso;
    [Test] procedure RuleForEach_CambiaIlNomeIndicizzato;
    [Test] procedure NomeVuoto_SollevaEccezione;
  end;

  [TestFixture]
  TTestWithErrorCode = class(TTestNomiECodiciBase)
  public
    [Test] procedure SenzaCodice_UsaLaChiaveDelMessaggio;
    [Test] procedure CodiceEsplicito_RiportatoNellErrore;
    [Test] procedure ValeSoloPerLUltimoValidatore;
    [Test] procedure DentroWhen_RaggiungeIlValidatoreInterno;
    [Test] procedure DentroWhen_SenzaCodice_ChiaveDelValidatoreInterno;
    [Test] procedure CambioLingua_CodiceInvariato;
    [Test] procedure EnumFuoriIntervallo_CodiceStabile;
    [Test] procedure Nidificato_CodicePropagato;
    [Test] procedure RuleForEach_CodicePropagato;
    [Test] procedure Interfaccia_IValidationErrorWithCode_Supportata;
    [Test] procedure ErroreAggiuntoAMano_CodiceVuoto;
    [Test] procedure ValidatoreScrittoAMano_CodiceVuotoSenzaEccezioni;
    [Test] procedure SenzaValidatori_NessunaEccezione;
  end;

implementation

type
  // IPropertyValidator scritto a mano, in stile 1.0: non conosce i codici.
  TValidatoreAMano = class(TInterfacedObject, IPropertyValidator)
  public
    function IsValid(const Value: TValue): Boolean;
    function GetErrorMessage(const PropertyName: string): string;
    procedure SetCustomMessage(const Message: string);
    function GetCustomMessage: string;
    procedure SetSeverity(Severity: TValidationSeverity);
    function GetSeverity: TValidationSeverity;
  end;

{ TValidatoreAMano }

function TValidatoreAMano.IsValid(const Value: TValue): Boolean;
begin
  Result := False;
end;

function TValidatoreAMano.GetErrorMessage(const PropertyName: string): string;
begin
  Result := PropertyName;
end;

procedure TValidatoreAMano.SetCustomMessage(const Message: string);
begin
end;

function TValidatoreAMano.GetCustomMessage: string;
begin
  Result := '';
end;

procedure TValidatoreAMano.SetSeverity(Severity: TValidationSeverity);
begin
end;

function TValidatoreAMano.GetSeverity: TValidationSeverity;
begin
  Result := svError;
end;

{ TTestNomiECodiciBase }

procedure TTestNomiECodiciBase.Setup;
begin
  FValidator := TValidator<TPersona>.Create;
  FPersona := TPersona.Create;
end;

procedure TTestNomiECodiciBase.TearDown;
begin
  FPersona.Free;
  FValidator.Free;
end;

function TTestNomiECodiciBase.UnicoErrore: IValidationError;
var
  Esito: IValidationResult;
begin
  Esito := FValidator.Validate(FPersona);
  Assert.AreEqual(1, Integer(Length(Esito.Errors)));
  Result := Esito.Errors[0];
end;

function TTestNomiECodiciBase.UnicoCodice: string;
begin
  Result := TValidationError.CodeOf(UnicoErrore);
end;

{ TTestWithName }

procedure TTestWithName.NomeNelMessaggio_PropertyNameInvariato;
var
  Errore: IValidationError;
begin
  FValidator.RuleFor<string>('Nome').NotEmpty.WithName('Nome di battesimo');
  Errore := UnicoErrore;
  Assert.AreEqual('Nome', Errore.PropertyName);
  Assert.AreEqual('Nome di battesimo must not be empty', Errore.ErrorMessage);
end;

procedure TTestWithName.ValePerTuttaLaRegola_AnchePerIValidatoriPrecedenti;
var
  Esito: IValidationResult;
begin
  FValidator.RuleFor<string>('Nome').NotEmpty.WithName('X').MinLength(3);
  Esito := FValidator.Validate(FPersona);
  Assert.AreEqual(2, Integer(Length(Esito.Errors)));
  Assert.StartsWith('X ', Esito.Errors[0].ErrorMessage);
  Assert.StartsWith('X ', Esito.Errors[1].ErrorMessage);
end;

procedure TTestWithName.ConWithMessage_SostituisceNeiDueStili;
var
  Esito: IValidationResult;
begin
  FValidator.RuleFor<string>('Nome').NotEmpty.WithMessage('{PropertyName}!').WithName('X');
  FValidator.RuleFor<string>('Cognome').NotEmpty.WithMessage('%s?').WithName('Y');
  Esito := FValidator.Validate(FPersona);
  Assert.AreEqual('X!', Esito.Errors[0].ErrorMessage);
  Assert.AreEqual('Y?', Esito.Errors[1].ErrorMessage);
end;

procedure TTestWithName.RuleForEach_NomeNelMessaggio_IndiceNelPropertyName;
var
  Errore: IValidationError;
begin
  FPersona.Amici.Add(nil);
  FValidator.RuleForEach<TPersona>('Amici',
    function(P: TPersona): TEnumerable<TPersona> begin Result := P.Amici; end)
    .NotNull.WithName('Amico');
  Errore := UnicoErrore;
  Assert.AreEqual('Amici[0]', Errore.PropertyName);
  Assert.StartsWith('Amico ', Errore.ErrorMessage);
end;

procedure TTestWithName.NomeVuoto_SollevaEccezione;
begin
  Assert.WillRaise(
    procedure begin FValidator.RuleFor<string>('Nome').WithName(' '); end,
    EArgumentException);
end;

{ TTestOverridePropertyName }

procedure TTestOverridePropertyName.CambiaPropertyNameEMessaggio;
var
  Errore: IValidationError;
begin
  FValidator.RuleFor<string>('Nome').NotEmpty.OverridePropertyName('first_name');
  Errore := UnicoErrore;
  Assert.AreEqual('first_name', Errore.PropertyName);
  Assert.AreEqual('first_name must not be empty', Errore.ErrorMessage);
end;

procedure TTestOverridePropertyName.ConWithName_OgnunoIlSuo;
var
  Errore: IValidationError;
begin
  FValidator.RuleFor<string>('Nome').NotEmpty.WithName('X').OverridePropertyName('first_name');
  Errore := UnicoErrore;
  Assert.AreEqual('first_name', Errore.PropertyName);
  Assert.AreEqual('X must not be empty', Errore.ErrorMessage);
end;

procedure TTestOverridePropertyName.Nidificato_CambiaIlPrefisso;
var
  Figlio: TValidator<TIndirizzo>;
begin
  Figlio := TValidator<TIndirizzo>.Create;
  Figlio.RuleFor<string>('CAP').NotEmpty.OverridePropertyName('zip');
  FValidator.RuleFor<TIndirizzo>('Indirizzo').SetValidator(Figlio).OverridePropertyName('address');
  FPersona.Indirizzo := TIndirizzo.Create;
  Assert.AreEqual('address.zip', UnicoErrore.PropertyName);
end;

procedure TTestOverridePropertyName.RuleForEach_CambiaIlNomeIndicizzato;
begin
  FPersona.Amici.Add(nil);
  FValidator.RuleForEach<TPersona>('Amici',
    function(P: TPersona): TEnumerable<TPersona> begin Result := P.Amici; end)
    .NotNull.OverridePropertyName('friends');
  Assert.AreEqual('friends[0]', UnicoErrore.PropertyName);
end;

procedure TTestOverridePropertyName.NomeVuoto_SollevaEccezione;
begin
  Assert.WillRaise(
    procedure begin FValidator.RuleFor<string>('Nome').OverridePropertyName(''); end,
    EArgumentException);
end;

{ TTestWithErrorCode }

procedure TTestWithErrorCode.SenzaCodice_UsaLaChiaveDelMessaggio;
begin
  FValidator.RuleFor<string>('Nome').NotEmpty;
  Assert.AreEqual('NotEmpty', UnicoCodice);
end;

procedure TTestWithErrorCode.CodiceEsplicito_RiportatoNellErrore;
begin
  FValidator.RuleFor<string>('Nome').NotEmpty.WithErrorCode('NOME_REQ');
  Assert.AreEqual('NOME_REQ', UnicoCodice);
end;

procedure TTestWithErrorCode.ValeSoloPerLUltimoValidatore;
var
  Esito: IValidationResult;
begin
  FValidator.RuleFor<string>('Nome').NotEmpty.MinLength(3).WithErrorCode('CORTO');
  Esito := FValidator.Validate(FPersona);
  Assert.AreEqual('NotEmpty', TValidationError.CodeOf(Esito.Errors[0]));
  Assert.AreEqual('CORTO', TValidationError.CodeOf(Esito.Errors[1]));
end;

procedure TTestWithErrorCode.DentroWhen_RaggiungeIlValidatoreInterno;
begin
  FValidator.RuleFor<string>('Nome')
    .When(function(P: TPersona): Boolean begin Result := True; end)
    .NotEmpty.WithErrorCode('NOME_REQ');
  Assert.AreEqual('NOME_REQ', UnicoCodice);
end;

procedure TTestWithErrorCode.DentroWhen_SenzaCodice_ChiaveDelValidatoreInterno;
begin
  FValidator.RuleFor<string>('Nome')
    .Unless(function(P: TPersona): Boolean begin Result := False; end)
    .NotEmpty;
  Assert.AreEqual('NotEmpty', UnicoCodice);
end;

procedure TTestWithErrorCode.CambioLingua_CodiceInvariato;
var
  Precedente: string;
begin
  FValidator.RuleFor<string>('Nome').NotEmpty;
  Precedente := TValidationLanguages.Culture;
  TValidationLanguages.Culture := 'it';
  try
    Assert.AreEqual('NotEmpty', UnicoCodice);
  finally
    TValidationLanguages.Culture := Precedente;
  end;
end;

procedure TTestWithErrorCode.EnumFuoriIntervallo_CodiceStabile;
var
  Enum: IPropertyValidator;
begin
  // Il messaggio cambia chiave quando c'e' un valore da mostrare; il codice no.
  Enum := TEnumVal.Create(TypeInfo(TStatoOrdine));
  Assert.IsFalse(Enum.IsValid(TValue.From<Integer>(99)));
  Assert.AreEqual('EnumValue', (Enum as IErrorCodeProvider).GetErrorCode);

  Enum := TEnumName.Create(TypeInfo(TStatoOrdine), False);
  Assert.IsFalse(Enum.IsValid(TValue.From<string>('nessuno')));
  Assert.AreEqual('EnumName', (Enum as IErrorCodeProvider).GetErrorCode);
end;

procedure TTestWithErrorCode.Nidificato_CodicePropagato;
var
  Figlio: TValidator<TIndirizzo>;
begin
  Figlio := TValidator<TIndirizzo>.Create;
  Figlio.RuleFor<string>('CAP').NotEmpty.WithErrorCode('CAP_REQ');
  FValidator.RuleFor<TIndirizzo>('Indirizzo').SetValidator(Figlio);
  FPersona.Indirizzo := TIndirizzo.Create;
  Assert.AreEqual('CAP_REQ', UnicoCodice);
end;

procedure TTestWithErrorCode.RuleForEach_CodicePropagato;
begin
  FPersona.Amici.Add(nil);
  FValidator.RuleForEach<TPersona>('Amici',
    function(P: TPersona): TEnumerable<TPersona> begin Result := P.Amici; end)
    .NotNull.WithErrorCode('AMICO_REQ');
  Assert.AreEqual('AMICO_REQ', UnicoCodice);
end;

procedure TTestWithErrorCode.Interfaccia_IValidationErrorWithCode_Supportata;
var
  Errore: IValidationErrorWithCode;
begin
  FValidator.RuleFor<string>('Nome').NotEmpty.WithErrorCode('NOME_REQ');
  Assert.IsTrue(Supports(UnicoErrore, IValidationErrorWithCode, Errore));
  Assert.AreEqual('NOME_REQ', Errore.ErrorCode);
  Assert.AreEqual('Nome', Errore.PropertyName);
end;

procedure TTestWithErrorCode.ErroreAggiuntoAMano_CodiceVuoto;
var
  Esito: IValidationResult;
begin
  Esito := TValidationResult.Create;
  Esito.AddError('Nome', 'x');
  Assert.AreEqual('', TValidationError.CodeOf(Esito.Errors[0]));
end;

procedure TTestWithErrorCode.ValidatoreScrittoAMano_CodiceVuotoSenzaEccezioni;
var
  Condizionale: IPropertyValidator;
begin
  // Decorato da When, che deve interrogare un interno privo di codice.
  Condizionale := TWhen.Create(
    function(Entity: TObject): Boolean begin Result := True; end,
    TValidatoreAMano.Create);
  Assert.AreEqual('', (Condizionale as IErrorCodeProvider).GetErrorCode);
end;

procedure TTestWithErrorCode.SenzaValidatori_NessunaEccezione;
begin
  FValidator.RuleFor<string>('Nome').WithErrorCode('X');
  Assert.IsTrue(FValidator.Validate(FPersona).IsValid);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestWithName);
  TDUnitX.RegisterTestFixture(TTestOverridePropertyName);
  TDUnitX.RegisterTestFixture(TTestWithErrorCode);

end.
