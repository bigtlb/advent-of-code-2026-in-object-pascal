unit Day05;
{$mode objfpc}{$H+}
{$modeswitch advancedrecords}

interface

uses
  Classes;

function SolvePart1(const InputLines: TStrings): String;
function SolvePart2(const InputLines: TStrings): String;

implementation

uses
  SysUtils, Generics.Collections, RegExpr, TypInfo, StrUtils;

type
  TButtonKind = (bkAppend, bkMul, bkDiv, bkReplace, bkOct, bkBksp);

type
  TButton = record
    Kind: TButtonKind;
    A: Integer;
    B: Integer;
    class function Create(AKind: TButtonKind; AA: Integer = 0; AB: Integer = 0): TButton; static;
    function ToStr: string;
  end;
  TButtons = array of TButton;
  TNumbers = specialize TList<Int64>;

class function  TButton.Create(AKind: TButtonKind; AA: Integer; AB: Integer): TButton;
begin
  Result.Kind := AKind;
  Result.A := AA;
  Result.B := AB;
end;

function TButton.ToStr: string;
begin
  Result := Format('Kind=%s'#9'A=%d,'#9'B=%d', [GetEnumName(TypeInfo(TButtonKind), Ord(Kind)), A, B]);
end;

function ParseButtons(const Line:String): TButtons;
  function ParseButton(const Button: String): TButton;
  var
    MatchPos: Integer;
  begin
    if (Button[1] = '*') then Exit(TButton.Create(bkMul, StrToInt(Button[2..Length(Button)])));
    if (Button[1] = '/') then Exit(TButton.Create(bkDiv, StrToInt(Button[2..Length(Button)])));
    if (Button = 'oct') then Exit(TButton.Create(bkOct));
    if (Button = 'bksp') then Exit(TButton.Create(bkBksp));
    MatchPos := Pos('->', Button);
    if MatchPos > 0 then
    begin
      Exit(TButton.Create(bkReplace, StrToInt(Button[1..MatchPos-1]), StrToInt(Button[MatchPos+2..Length(Button)])));
    end;
    Result := TButton.Create(bkAppend, StrToInt(Button));
  end;

var
  Re : TRegExpr;
  i: Integer;
begin
  Result := nil;
  i := 0;

  Re := TRegExpr.Create;
  try
    Re.Expression := '\[([^\]]+)\]';
    if Re.Exec(Line) then
    repeat
      SetLength(Result, i + 1);
      Result[i] := ParseButton(Re.Match[1]);
      //WriteLn('Parsed button: ', Result[i].ToStr);
      Inc(i);
    until not Re.ExecNext;
  finally
    Re.Free;
  end;
end;

function FindNumbers(const PriorWave: TNumbers; Buttons: TButtons): TNumbers;
  function Compute(const Val: string; const Button: TButton): Integer;
  begin
    case Button.Kind of
      bkAppend: Result := StrToInt(Val + IntToStr(Button.A));
      bkMul: Result := StrToInt(Val) * Button.A;
      bkDiv: Result := StrToInt(Val) div Button.A;
      bkReplace: Result := StrToInt(ReplaceStr(Val, IntToStr(Button.A), IntToStr(Button.B)));
      bkOct: Result := StrToInt(OctStr(StrToInt(Val),11));
      bkBksp: Result := StrToInt('0'+Val[1..Length(Val)-1]);
    else Result := 0;
    end;
    If (IntToStr(Result).Length > 4) then Result := 0;
  end;

var
  i, n: Integer;
  Button: TButton;
  val: string;
begin
  Result := TNumbers.Create;
  for i in PriorWave do
  begin
    val := IntToStr(i);
    for Button in Buttons do
    begin
      n := Compute(val, Button);
      if (Not Result.Contains(n)) then 
      begin
        WriteLn('Adding number ', n, ' from button ', Button.ToStr);
        Result.Add(n);
      end;
    end;
  end;
end;

procedure CombineNumbers(AllNumbers: TNumbers; const WaveNumbers: TNumbers);
var
  Num: Integer;
begin
  for Num in WaveNumbers do
  begin
    if (Not AllNumbers.Contains(Num)) then
      AllNumbers.Add(Num);
  end;
end;

procedure PrintNumbers(const Numbers: TNumbers);
var
  Num: Integer;
begin
  Numbers.Sort;
  for Num in Numbers do
    WriteLn(Num);
  Writeln;
end;

function SolvePart1(const InputLines: TStrings): String;
var
  Buttons : TButtons;
  AllNumbers, WaveNumbers, PriorWave: TNumbers;
  Wave, i: Integer;
  Total: Int64;
begin
  Buttons := ParseButtons(InputLines[0]);
  AllNumbers := TNumbers.Create;
  PriorWave := TNumbers.Create;
  PriorWave.Add(0);
  try
    for Wave := 1 to 3 do
    begin
      WriteLn('Wave: ', Wave);
      WaveNumbers := FindNumbers(PriorWave, Buttons);
      PriorWave.Free;
      PriorWave := WaveNumbers;
      //PrintNumbers(WaveNumbers);
      CombineNumbers(AllNumbers, WaveNumbers);
    end;
    Write('All Numbers:');
    PrintNumbers(AllNumbers);
    
    Total := 0;
    for i := 0 to AllNumbers.Count-1 do
      total := Total + AllNumbers[i];

    Result := IntToStr(Total);
  finally
    AllNumbers.Free;
    PriorWave.Free;
  end;
end;

function SolvePart2(const InputLines: TStrings): String;

var
  Buttons : TButtons;
  AllNumbers, WaveNumbers, PriorWave: TNumbers;
  cnt, i: Integer;
  Total: Int64;
begin
  Buttons := ParseButtons(InputLines[0]);
  AllNumbers := TNumbers.Create;
  PriorWave := TNumbers.Create;
  PriorWave.Add(0);
  
  try
    repeat
      cnt := AllNumbers.Count;
      WriteLn('Wave...');
      WaveNumbers := FindNumbers(PriorWave, Buttons);
      PriorWave.Free;
      PriorWave := WaveNumbers;
      //PrintNumbers(WaveNumbers);
      CombineNumbers(AllNumbers, WaveNumbers);
    until cnt = AllNumbers.Count;
    Write('All Numbers:');
    PrintNumbers(AllNumbers);
    
    Total := 0;
    for i := 0 to AllNumbers.Count-1 do
      total := Total + AllNumbers[i];

    Result := IntToStr(Total);
  finally
    AllNumbers.Free;
    PriorWave.Free;
  end;
end;

end.
