unit Day01;
{$mode objfpc}{$H+}

interface

uses
  Classes;


function SolvePart1(const InputLines: TStrings): String;
function SolvePart2(const InputLines: TStrings): String;

implementation
uses
  SysUtils, Generics.Collections, Generics.Defaults, Math;

type
 TCount = specialize TDictionary<String, Int64>;
 TCountPair = TCount.TDictionaryPair;
 TPairHelper = specialize TArrayHelper<TCountPair>;
 TPairComparer = specialize TComparer<TCountPair>;
 TPairs = array of TCountPair;

function ByCountDesc(constref Left, Right: TCountPair): Integer;
begin
  Result := Right.Value - Left.Value;
end;

function ByCountAsc(constref Left, Right: TCountPair): Integer;
begin
  Result := Left.Value - Right.Value;
end;

function GetResultThree(const Pairs: array of TCountPair): String;
var
  Total: Int64;
  I: Integer;
begin
  Total := 1;
  Result := 'The result is (';
  for I := 0 to Min(3, Length(Pairs)) - 1 do
  begin
    if I > 0 then
      Result := Result + ', ';
    Result := Result + Pairs[I].Key + ' @ ' + IntToStr(Pairs[I].Value);
    Total := Total * StrToInt(Pairs[I].Key);
  end;
  Result :=  Result + ') ' + IntToStr(Total);
end;

function GetPairs(const InputLines: TStrings): TPairs;
var
  Count: TCount;
  Line: String;
begin
  Count := TCount.Create;
  try
    for Line in InputLines do
    begin
      if Count.ContainsKey(Line) then
        Count[Line] := Count[Line] + 1
      else
        Count.Add(Line, 1);
    end;

    Result := Count.ToArray;
  finally
    Count.Free;
  end;
end;

function SolvePart1(const InputLines: TStrings): String;
var
  Pairs: array of TCountPair;
begin
    Pairs := GetPairs(InputLines);
    TPairHelper.Sort(Pairs, TPairComparer.Construct(@ByCountDesc));

    Result := GetResultThree(Pairs);
end;

function SolvePart2(const InputLines: TStrings): String;
var
  Pairs: array of TCountPair;
begin
  Pairs := GetPairs(InputLines);
  TPairHelper.Sort(Pairs, TPairComparer.Construct(@ByCountAsc));

  Result := GetResultThree(Pairs);
end;

end.