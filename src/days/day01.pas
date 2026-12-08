unit Day01;
{$mode objfpc}{$H+}

interface

uses
  Classes;


function SolvePart1(const InputLines: TStrings): String;
function SolvePart2(const InputLines: TStrings): String;

implementation
{$IF FPC_FULLVERSION >= 30301}
  {$DEFINE CMP_CONST}
{$ENDIF}
uses
  SysUtils, Generics.Collections, Generics.Defaults, Math;

type
 TCount = specialize TDictionary<String, Int64>;
 TCountPair = TCount.TDictionaryPair;
 TPairHelper = specialize TArrayHelper<TCountPair>;
 TPairComparer = specialize TComparer<TCountPair>;
 TPairs = array of TCountPair;
 TPairCompare = function({$IFDEF CMP_CONST}const{$ELSE}constref{$ENDIF} Left, Right: TCountPair): Integer;
 TSortDir = (Ascending, Descending);


function ByCountAsc({$IFDEF CMP_CONST}const{$ELSE}constref{$ENDIF} Left, Right: TCountPair): Integer;
begin
  Result := CompareValue(Left.Value, Right.Value);
end;

function ByCountDesc({$IFDEF CMP_CONST}const{$ELSE}constref{$ENDIF} Left, Right: TCountPair): Integer;
begin
  Result := ByCountAsc(Right, Left);
end;

const
  Comparers: array[TSortDir] of TPairCompare = (@ByCountAsc, @ByCountDesc);

procedure Sort(var Pairs: TPairs; Direction: TSortDir);
begin
  TPairHelper.Sort(Pairs, TPairComparer.Construct(Comparers[Direction]));
end;

function GetResult(const Pairs: TPairs): String;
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
    Total := Total * StrToInt64(Pairs[I].Key);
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
  Pairs: TPairs;
begin
    Pairs := GetPairs(InputLines);
    Sort(Pairs, Descending);
    Result := GetResult(Pairs);
end;

function SolvePart2(const InputLines: TStrings): String;
var
  Pairs: TPairs;
begin
  Pairs := GetPairs(InputLines);
  Sort(Pairs, Ascending);
  Result := GetResult(Pairs);
end;

end.