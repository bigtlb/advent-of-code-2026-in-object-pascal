unit Day02;
{$mode objfpc}{$H+}

interface

uses
  Classes;

function SolvePart1(const InputLines: TStrings): String;
function SolvePart2(const InputLines: TStrings): String;

implementation

uses
  SysUtils;

type 
 TPair = record
   Char: Char;
   Distance: Integer;
 end;
 TPairs = array of TPair;

 var
   waypoints: String = 'roygbv';

function ComputeDistance(const currentPos: Integer; const nextPos: Integer): Integer;
begin
  if (nextPos = currentPos) then
    Result := Length(waypoints)
  else if (nextPos > currentPos) then
    Result := nextPos - currentPos
  else
    Result := 6 - (currentPos - nextPos);
end;

function ComputeDistances(const Line: String): TPairs;
var 
  c: Char;
  idx: integer;
  currentPos: Integer = 0;
  nextPos: Integer;
  Pairs: TPairs;
begin
  SetLength(Pairs, Length(Line));
  for idx := 1 to Length(Line) do
  begin
    c := Line[idx];
    nextPos := Pos(c, waypoints)-1;
    Pairs[idx-1].Char := c;
    Pairs[idx-1].Distance := ComputeDistance(currentpos, nextPos);
    currentPos := nextPos;
  end;
  Result := Pairs;
end;

function GetLetterCounts(const Line: String): TPairs;
var
  idx: Integer;
  Counts: TPairs;
begin
  SetLength(Counts, Length(waypoints));
  for idx := 1 to Length(waypoints) do
  begin
    Counts[idx-1].Char := waypoints[idx];
    Counts[idx-1].Distance := 0;
  end;
  for idx := 1 to Length(Line) do
    Inc(Counts[Pos(Line[idx], waypoints)-1].Distance);
  Result := Counts;
end;

function ComputeDistances2(const Line: String): TPairs;
var 
  Counts: TPairs;
  Pairs: TPairs;
  pos: Integer;
  idx: Integer;
  ndx: Integer;
  curPos: Integer = 0;
  pdx: Integer = 0;
begin
  Counts := GetLetterCounts(Line);
  SetLength(Pairs, Length(Line));

  for idx := Length(Counts)-1 downto 0 do
  begin
    // Start at r and wrap arround
    if idx = 5 then pos := 0 else pos := idx + 1;
    for ndx:= 1 to Counts[pos].Distance do
    begin
      Pairs[pdx].Char := Counts[pos].Char;
      Pairs[pdx].Distance := ComputeDistance(curPos, pos);
      curPos := pos;
      pdx := pdx + 1;
    end;
  end;
  Result := Pairs;
end;

procedure PrintDistances(const Pairs: TPairs);
var
  idx: Integer;
begin
  for idx := 0 to Length(Pairs) - 1 do
    WriteLn('Char: ', Pairs[idx].Char, ' Distance: ', Pairs[idx].Distance);
end;

function GetResult(const Pairs: TPairs): String;
var
  idx: Integer;
  total: Int64 = 0;
begin
  for idx := 0 to Length(Pairs) - 1 do
    total := total + Pairs[idx].Distance;
  Result := IntToStr(total);
end;

function SolvePart1(const InputLines: TStrings): String;
var
  Distances: TPairs;
  Line: String;
begin
  for Line in InputLines do
  begin
    Distances := ComputeDistances(Line);
    PrintDistances(Distances);
    Result := GetResult(Distances);
    WriteLn('Result for line: ', Line, ' is ', Result);
  end;
end;

function SolvePart2(const InputLines: TStrings): String;
var
  Distances: TPairs;
  Line: String;
begin
  for Line in InputLines do
  begin
    Distances := ComputeDistances2(Line);
    PrintDistances(Distances);
    Result := GetResult(Distances);
    WriteLn('Result for line: ', Line, ' is ', Result);
  end;
end;

end.
