unit Day04;
{$mode objfpc}{$H+}

interface

uses
  Classes;

function SolvePart1(const InputLines: TStrings): String;
function SolvePart2(const InputLines: TStrings): String;

implementation

uses
  SysUtils;

function ShortestRepeat(const Line: String): Integer;
  function CheckRepeat(const LengthToCheck: Integer): Boolean;
  var
    SubStr: String;
    subStrPos: Integer;
    n: Integer;
  begin
    SubStr := Copy(Line, 1, LengthToCheck);
    n := 1;
    while (n <= Length(Line)) do
    begin
      subStrPos := (n-1) mod LengthToCheck + 1;
      if (SubStr[subStrPos] = '?') and (Line[n] <> '?') then SubStr[subStrPos] := Line[n];
      if (SubStr[subStrPos] <> '?') and (Line[n] <> SubStr[subStrPos]) and (Line[n] <> '?') then 
      begin
        Exit(False);
      end;
      inc(n);
    end;
    Result := True;
  end;

var
  i: Integer=1;
begin
  repeat
    if (CheckRepeat(i)) then Exit(i);
    inc(i);
  until i > Length(Line);
  Result := Length(Line); // If no shorter repeat is found, the whole line is the shortest repeat
end;

procedure PrintResult(const Line: String; const Result: Integer);
begin
  Writeln('Line: ', Line, ' Result: ', Result);
end;

function SolvePart1(const InputLines: TStrings): String;
var
  Line: String;
  i: Integer;
  Total: Integer=0;
begin
  for Line in InputLines do
  begin
    i := ShortestRepeat(Line);
    PrintResult(Line, i);
    Total := Total + i;
  end;
  Result := IntToStr(Total);
end;

function SolvePart2(const InputLines: TStrings): String;
var
  Line, Joined: string;
begin
  Joined := '';
  for Line in InputLines do
    Joined := Joined + Line;

  Result := IntToStr(ShortestRepeat(Joined));
end;

end.
