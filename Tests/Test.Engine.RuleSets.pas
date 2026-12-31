{-----------------------------------------------------------------------------
 Project: FluentValidator - Test Suite
 Unit Name: Test.Engine.RuleSets
 Purpose: Test dei RuleSet: scelta delle regole da eseguire, nomi speciali
          ('default' e '*'), etichettatura (nomi multipli, annidamento,
          eccezioni) e propagazione ai validatori figli. Quest'ultima e' la
          parte critica: un RuleSet perso fra padre e figlio darebbe un esito
          valido falso, senza alcun errore visibile.
-----------------------------------------------------------------------------}

unit Test.Engine.RuleSets;

interface

uses
  DUnitX.TestFramework,
  System.SysUtils, System.Generics.Collections,
  FluentValidator.Validators,
  FluentValidator,
  FluentValidator.Intf,
  Test.Fixtures;

type
  // Regole sempre violate da una TPersona vuota: Nome fuori gruppo, Cognome in
  // 'Inserimento', Email in 'Aggiornamento'.
  TPersonaRuleSetValidator = class(TValidator<TPersona>)
  public
    constructor Create;
  end;

  [TestFixture]
  TTestRuleSets = class
  private
    FValidator: TValidator<TPersona>;
    FPersona: TPersona;
    function Violate(const RuleSets: TArray<string>): string;
  public
    [Setup] procedure Setup;
    [TearDown] procedure TearDown;

    [Test] procedure SenzaRuleSet_SoloRegoleFuoriGruppo;
    [Test] procedure ElencoVuoto_ComeSenzaRuleSet;
    [Test] procedure UnRuleSet_SoloQuelGruppo;
    [Test] procedure DueRuleSet_EntrambiIGruppi;
    [Test] procedure DefaultPiuGruppo_RegoleFuoriGruppoEGruppo;
    [Test] procedure Asterisco_TutteLeRegole;
    [Test] procedure NomeInesistente_NessunaRegolaNessunaEccezione;
    [Test] procedure MaiuscoleMinuscole_NonContano;
    [Test] procedure NomiMultipliNellaRichiesta_VengonoSeparati;
    [Test] procedure ViaInterfaccia_IRuleSetValidator_SceglieIlGruppo;
  end;

  [TestFixture]
  TTestRuleSetDefinizione = class
  private
    FValidator: TValidator<TPersona>;
    FPersona: TPersona;
    procedure NonVuoto(const Campo: string);
    function Violate(const RuleSets: TArray<string>): string;
  public
    [Setup] procedure Setup;
    [TearDown] procedure TearDown;

    [Test] procedure RegolaInDueGruppi_EseguitaUnaVoltaSola;
    [Test] procedure EtichettaDefaultEsplicita_GiraAncheSenzaRuleSet;
    [Test] procedure Annidato_ValeIlNomePiuInternoEPoiSiRipristina;
    [Test] procedure EccezioneNellaDefinizione_EtichettaRipristinata;
    [Test] procedure NomeVuoto_SollevaEccezione;
    [Test] procedure WhenNelGruppo_CondizioneRispettata;
    [Test] procedure StopGlobale_SiFermaAllaPrimaRegolaDelGruppo;
    [Test] procedure PreValidateFalse_FermaAncheConRuleSet;
  end;

  [TestFixture]
  TTestRuleSetNidificati = class
  private
    FPersona: TPersona;
    function PadreConFiglio(const Figlio: IValidator<TIndirizzo>): TValidator<TPersona>;
    function Violate(Validator: TValidator<TPersona>; const RuleSets: TArray<string>): string;
  public
    [Setup] procedure Setup;
    [TearDown] procedure TearDown;

    [Test] procedure SetValidator_IlFiglioEreditaIlRuleSet;
    [Test] procedure SetValidator_DuePassaggi_IlNipoteEreditaIlRuleSet;
    [Test] procedure RuleForEach_IlFiglioEreditaIlRuleSet;
    [Test] procedure FiglioScrittoAMano_UsaValidateStorico;
    [Test] procedure FiglioConValidateRidefinito_RispettatoSenzaRuleSet;
  end;

implementation

type
  // IValidator<T> scritto a mano, come avrebbe potuto fare un utente della 1.0:
  // non conosce i RuleSet.
  TIndirizzoValidatorAMano = class(TInterfacedObject, IValidator<TIndirizzo>)
  public
    function Validate(Entity: TIndirizzo): IValidationResult;
  end;

  // Sottoclasse in stile 1.0 che ridefinisce Validate(Entity).
  TIndirizzoValidateRidefinito = class(TValidator<TIndirizzo>)
  public
    function Validate(Entity: TIndirizzo): IValidationResult; override;
  end;

  TPersonaPreValidateFalse = class(TValidator<TPersona>)
  protected
    function PreValidate(Entity: TPersona; AResult: IValidationResult): Boolean; override;
  end;

// Nomi delle proprieta' in errore, nell'ordine, separati da virgola.
function NomiErrori(const Esito: IValidationResult): string;
var
  Errore: IValidationError;
begin
  Result := '';
  for Errore in Esito.Errors do
  begin
    if Result <> '' then
      Result := Result + ',';
    Result := Result + Errore.PropertyName;
  end;
end;

// Citta fuori gruppo, CAP in 'Inserimento'.
function NuovoIndirizzoValidator: IValidator<TIndirizzo>;
var
  V: TValidator<TIndirizzo>;
begin
  V := TValidator<TIndirizzo>.Create;
  V.RuleFor<string>('Citta').NotEmpty;
  V.RuleSet('Inserimento',
    procedure
    begin
      V.RuleFor<string>('CAP').NotEmpty;
    end);
  Result := V;
end;

{ TPersonaRuleSetValidator }

constructor TPersonaRuleSetValidator.Create;
begin
  inherited Create;
  RuleFor<string>('Nome').NotEmpty;

  RuleSet('Inserimento',
    procedure
    begin
      RuleFor<string>('Cognome').NotEmpty;
    end);

  RuleSet('Aggiornamento',
    procedure
    begin
      RuleFor<string>('Email').NotEmpty;
    end);
end;

{ TIndirizzoValidatorAMano }

function TIndirizzoValidatorAMano.Validate(Entity: TIndirizzo): IValidationResult;
begin
  Result := TValidationResult.Create;
  Result.AddError('AMano', 'x');
end;

{ TIndirizzoValidateRidefinito }

function TIndirizzoValidateRidefinito.Validate(Entity: TIndirizzo): IValidationResult;
begin
  Result := inherited Validate(Entity);
  Result.AddError('Ridefinito', 'x');
end;

{ TPersonaPreValidateFalse }

function TPersonaPreValidateFalse.PreValidate(Entity: TPersona; AResult: IValidationResult): Boolean;
begin
  AResult.AddError('Pre', 'x');
  Result := False;
end;

{ TTestRuleSets }

procedure TTestRuleSets.Setup;
begin
  FValidator := TPersonaRuleSetValidator.Create;
  FPersona := TPersona.Create;
end;

procedure TTestRuleSets.TearDown;
begin
  FPersona.Free;
  FValidator.Free;
end;

function TTestRuleSets.Violate(const RuleSets: TArray<string>): string;
begin
  Result := NomiErrori(FValidator.Validate(FPersona, RuleSets));
end;

procedure TTestRuleSets.SenzaRuleSet_SoloRegoleFuoriGruppo;
begin
  Assert.AreEqual('Nome', NomiErrori(FValidator.Validate(FPersona)));
end;

procedure TTestRuleSets.ElencoVuoto_ComeSenzaRuleSet;
begin
  Assert.AreEqual('Nome', Violate([]));
  Assert.AreEqual('Nome', Violate(['  ']));
end;

procedure TTestRuleSets.UnRuleSet_SoloQuelGruppo;
begin
  Assert.AreEqual('Cognome', Violate(['Inserimento']));
  Assert.AreEqual('Email', Violate(['Aggiornamento']));
end;

procedure TTestRuleSets.DueRuleSet_EntrambiIGruppi;
begin
  Assert.AreEqual('Cognome,Email', Violate(['Aggiornamento', 'Inserimento']));
end;

procedure TTestRuleSets.DefaultPiuGruppo_RegoleFuoriGruppoEGruppo;
begin
  Assert.AreEqual('Nome,Cognome', Violate(['Inserimento', 'default']));
  Assert.AreEqual('Nome,Cognome', Violate(['Inserimento', TRuleSets.Default]));
end;

procedure TTestRuleSets.Asterisco_TutteLeRegole;
begin
  Assert.AreEqual('Nome,Cognome,Email', Violate(['*']));
  Assert.AreEqual('Nome,Cognome,Email', Violate([TRuleSets.All]));
end;

procedure TTestRuleSets.NomeInesistente_NessunaRegolaNessunaEccezione;
begin
  // Come in .NET: nessun errore, quindi l'esito e' valido.
  Assert.IsTrue(FValidator.Validate(FPersona, ['NonEsiste']).IsValid);
end;

procedure TTestRuleSets.MaiuscoleMinuscole_NonContano;
begin
  Assert.AreEqual('Nome,Cognome', Violate(['INSERIMENTO', 'Default']));
end;

procedure TTestRuleSets.NomiMultipliNellaRichiesta_VengonoSeparati;
begin
  Assert.AreEqual('Cognome,Email', Violate(['Inserimento, Aggiornamento']));
end;

procedure TTestRuleSets.ViaInterfaccia_IRuleSetValidator_SceglieIlGruppo;
var
  V: IRuleSetValidator<TPersona>;
begin
  V := TPersonaRuleSetValidator.Create;
  Assert.AreEqual('Cognome', NomiErrori(V.Validate(FPersona, ['Inserimento'])));
  Assert.AreEqual('Nome', NomiErrori(V.Validate(FPersona)));
end;

{ TTestRuleSetDefinizione }

procedure TTestRuleSetDefinizione.Setup;
begin
  FValidator := TValidator<TPersona>.Create;
  FPersona := TPersona.Create;
end;

procedure TTestRuleSetDefinizione.TearDown;
begin
  FPersona.Free;
  FValidator.Free;
end;

procedure TTestRuleSetDefinizione.NonVuoto(const Campo: string);
begin
  FValidator.RuleFor<string>(Campo).NotEmpty;
end;

function TTestRuleSetDefinizione.Violate(const RuleSets: TArray<string>): string;
begin
  Result := NomiErrori(FValidator.Validate(FPersona, RuleSets));
end;

procedure TTestRuleSetDefinizione.RegolaInDueGruppi_EseguitaUnaVoltaSola;
begin
  FValidator.RuleSet('A, B', procedure begin NonVuoto('Nome'); end);
  Assert.AreEqual('Nome', Violate(['A']));
  Assert.AreEqual('Nome', Violate(['B']));
  Assert.AreEqual('Nome', Violate(['A', 'B']));
  Assert.AreEqual('Nome', Violate(['*']));
  Assert.AreEqual('', Violate([]));
end;

procedure TTestRuleSetDefinizione.EtichettaDefaultEsplicita_GiraAncheSenzaRuleSet;
begin
  FValidator.RuleSet('default,A', procedure begin NonVuoto('Nome'); end);
  Assert.AreEqual('Nome', NomiErrori(FValidator.Validate(FPersona)));
  Assert.AreEqual('Nome', Violate(['A']));
end;

procedure TTestRuleSetDefinizione.Annidato_ValeIlNomePiuInternoEPoiSiRipristina;
begin
  FValidator.RuleSet('Esterno',
    procedure
    begin
      FValidator.RuleSet('Interno', procedure begin NonVuoto('Nome'); end);
      NonVuoto('Cognome');
    end);
  NonVuoto('Email');
  Assert.AreEqual('Nome', Violate(['Interno']));
  Assert.AreEqual('Cognome', Violate(['Esterno']));
  Assert.AreEqual('Email', Violate([]));
end;

procedure TTestRuleSetDefinizione.EccezioneNellaDefinizione_EtichettaRipristinata;
begin
  Assert.WillRaise(
    procedure
    begin
      FValidator.RuleSet('A', procedure begin raise EProgrammerNotFound.Create('x'); end);
    end, EProgrammerNotFound);
  NonVuoto('Nome');
  Assert.AreEqual('Nome', Violate([]));
  Assert.AreEqual('', Violate(['A']));
end;

procedure TTestRuleSetDefinizione.NomeVuoto_SollevaEccezione;
begin
  Assert.WillRaise(
    procedure
    begin
      FValidator.RuleSet(' , ', procedure begin NonVuoto('Nome'); end);
    end, EArgumentException);
end;

procedure TTestRuleSetDefinizione.WhenNelGruppo_CondizioneRispettata;
begin
  FValidator.RuleSet('A',
    procedure
    begin
      FValidator.RuleFor<string>('Nome')
        .When(function(P: TPersona): Boolean begin Result := P.Eta > 18; end)
        .NotEmpty;
    end);
  FPersona.Eta := 10;
  Assert.AreEqual('', Violate(['A']));
  FPersona.Eta := 20;
  Assert.AreEqual('Nome', Violate(['A']));
  Assert.AreEqual('', Violate([]));
end;

procedure TTestRuleSetDefinizione.StopGlobale_SiFermaAllaPrimaRegolaDelGruppo;
begin
  NonVuoto('Email');
  FValidator.RuleSet('A',
    procedure
    begin
      NonVuoto('Nome');
      NonVuoto('Cognome');
    end);
  FValidator.StopOnFirstFailure;
  // La regola fuori gruppo, saltata, non deve fermare il ciclo.
  Assert.AreEqual('Nome', Violate(['A']));
end;

procedure TTestRuleSetDefinizione.PreValidateFalse_FermaAncheConRuleSet;
var
  V: TPersonaPreValidateFalse;
begin
  V := TPersonaPreValidateFalse.Create;
  try
    V.RuleSet('A', procedure begin V.RuleFor<string>('Nome').NotEmpty; end);
    Assert.AreEqual('Pre', NomiErrori(V.Validate(FPersona, ['A'])));
  finally
    V.Free;
  end;
end;

{ TTestRuleSetNidificati }

procedure TTestRuleSetNidificati.Setup;
begin
  FPersona := TPersona.Create;
  FPersona.Indirizzo := TIndirizzo.Create;
end;

procedure TTestRuleSetNidificati.TearDown;
begin
  FPersona.Free;
end;

// La regola sull'indirizzo sta sia fuori gruppo sia in 'Inserimento'.
function TTestRuleSetNidificati.PadreConFiglio(const Figlio: IValidator<TIndirizzo>): TValidator<TPersona>;
var
  V: TValidator<TPersona>;
  F: IValidator<TIndirizzo>;
begin
  V := TValidator<TPersona>.Create;
  F := Figlio;
  V.RuleSet('default,Inserimento',
    procedure
    begin
      V.RuleFor<TIndirizzo>('Indirizzo').SetValidator(F);
    end);
  Result := V;
end;

function TTestRuleSetNidificati.Violate(Validator: TValidator<TPersona>;
  const RuleSets: TArray<string>): string;
begin
  Result := NomiErrori(Validator.Validate(FPersona, RuleSets));
end;

procedure TTestRuleSetNidificati.SetValidator_IlFiglioEreditaIlRuleSet;
var
  V: TValidator<TPersona>;
begin
  V := PadreConFiglio(NuovoIndirizzoValidator);
  try
    Assert.AreEqual('Indirizzo.Citta', Violate(V, []));
    Assert.AreEqual('Indirizzo.CAP', Violate(V, ['Inserimento']));
    Assert.AreEqual('Indirizzo.Citta,Indirizzo.CAP', Violate(V, ['default', 'Inserimento']));
    Assert.AreEqual('Indirizzo.Citta,Indirizzo.CAP', Violate(V, ['*']));
  finally
    V.Free;
  end;
end;

procedure TTestRuleSetNidificati.SetValidator_DuePassaggi_IlNipoteEreditaIlRuleSet;
var
  V: TValidator<TPersona>;
  Medio: IValidator<TPersona>;
begin
  Medio := PadreConFiglio(NuovoIndirizzoValidator);
  V := TValidator<TPersona>.Create;
  try
    V.RuleSet('Inserimento',
      procedure
      begin
        V.RuleForObject('Persona').SetValidator(Medio);
      end);
    Assert.AreEqual('Persona.Indirizzo.CAP', Violate(V, ['Inserimento']));
  finally
    V.Free;
  end;
end;

procedure TTestRuleSetNidificati.RuleForEach_IlFiglioEreditaIlRuleSet;
var
  V: TValidator<TPersona>;
  Amico: TPersona;
begin
  Amico := TPersona.Create;
  V := TValidator<TPersona>.Create;
  try
    FPersona.Amici.Add(Amico);
    V.RuleSet('Inserimento',
      procedure
      begin
        V.RuleForEach<TPersona>('Amici',
          function(P: TPersona): TEnumerable<TPersona> begin Result := P.Amici; end)
          .SetValidator(TPersonaRuleSetValidator.Create);
      end);
    Assert.AreEqual('Amici[0].Cognome', Violate(V, ['Inserimento']));
    Assert.AreEqual('', Violate(V, []));
  finally
    V.Free;
    Amico.Free;
  end;
end;

procedure TTestRuleSetNidificati.FiglioScrittoAMano_UsaValidateStorico;
var
  V: TValidator<TPersona>;
begin
  V := PadreConFiglio(TIndirizzoValidatorAMano.Create);
  try
    Assert.AreEqual('Indirizzo.AMano', Violate(V, []));
    Assert.AreEqual('Indirizzo.AMano', Violate(V, ['Inserimento']));
  finally
    V.Free;
  end;
end;

procedure TTestRuleSetNidificati.FiglioConValidateRidefinito_RispettatoSenzaRuleSet;
var
  V: TValidator<TPersona>;
begin
  V := PadreConFiglio(TIndirizzoValidateRidefinito.Create);
  try
    Assert.AreEqual('Indirizzo.Ridefinito', Violate(V, []));
  finally
    V.Free;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestRuleSets);
  TDUnitX.RegisterTestFixture(TTestRuleSetDefinizione);
  TDUnitX.RegisterTestFixture(TTestRuleSetNidificati);

end.
