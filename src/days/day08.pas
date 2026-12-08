unit Day08;
{$mode objfpc}{$H+}

interface

uses
  Classes;

function SolvePart1(const InputLines: TStrings): String;
function SolvePart2(const InputLines: TStrings): String;

implementation

uses
  SysUtils, Math;

type
  Problem = record
    Seed: string;
    PWStart, PWLength: Int64;
  end;

function GetProblem(const InputLines: TStrings): Problem;
begin
  Result.Seed := Copy(InputLines[0], Length('Seed: ') + 1, MaxInt);
  Result.PWStart := StrToInt(Copy(InputLines[1], Length('Password start: ') + 1, MaxInt));
  Result.PWLength := StrToInt(Copy(InputLines[2], Length('Password length: ') + 1, MaxInt));
end;

function GetPassword(const P: Problem): String;
  function FlipString(const S: string): string;
  var
    i, Len: SizeInt;
  begin
    Len := Length(S);
    SetLength(Result, Len);
    for i := 1 to Len do
      Result[i] := S[Len - i + 1];
  end;
var
  CurPass: String;
  Idx: Integer=1;
  Len: Integer;
begin
  CurPass := P.Seed;
  Len := Length(CurPass);
  while Len < P.PWStart + P.PWLength do
  begin
    CurPass := CurPass + FlipString(Copy(CurPass, Idx, Idx));
    Len := Len + Idx;
    Inc(Idx);
  end;
  Result := Copy(CurPass, P.PWStart, P.PWLength);
end;

function GetLongPassword(const P: Problem): String;
  function LengthAfterStep(const N, L0: Int64): Int64;
  begin
    Result := L0 + N * (N + 1) div 2;
  end;

  function StepThatWrote(const P, L0: Int64): Int64;
  var
    K: Int64;
  begin
    K := P - L0;
    Result := Ceil((-1 + Sqrt(1 + 8 * K)) / 2);
    while LengthAfterStep(Result, L0) < P do
      Inc(Result);
    while LengthAfterStep(Result - 1, L0) >= P do
      Dec(Result);
  end;

  function CharAt(const Seed: String; const P: Int64): Char;
  var
    L0, N, J, Source: Int64;
  begin
    L0 := Length(Seed);
    if P <= L0 then
      Exit(Seed[P]);                          

    N := StepThatWrote(P, L0);
    J := P - LengthAfterStep(N - 1, L0) - 1;  
    Source := 2 * N - 1 - J;                  
    Result := CharAt(Seed, Source);
  end;

var
  Idx: Int64;
begin
  Result := '';
  for Idx := P.PWStart to P.PWStart + P.PWLength - 1 do
    Result := Result + CharAt(P.Seed, Idx);
end;

function SolvePart1(const InputLines: TStrings): String;
var
  P: Problem;
  Password: String;
begin
  P := GetProblem(InputLines);
  Password := GetPassword(P);
  Result := 'The password is: '+ Password;
end;

function SolvePart2(const InputLines: TStrings): String;
var
  P: Problem;
  Password: String;
begin
  P := GetProblem(InputLines);
  P.PWStart := P.PWStart + 100000000000000;
  Password := GetLongPassword(P);
  Result := 'The password is: '+ Password;
end;

end.
