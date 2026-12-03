unit Day03;
{$mode objfpc}
{$H+}
{$modeswitch advancedrecords}

interface

uses
  Classes;

function SolvePart1(const InputLines: TStrings): String;
function SolvePart2(const InputLines: TStrings): String;

implementation

uses
  SysUtils, Math, Generics.Collections, Types;



type
  TTreeSet = specialize THashSet<TPoint>;
  TMaps = specialize TList<TStrings>;
  TSquare = record
    TopLeft: TPoint;
    Size: Integer;
    Rotation: Integer;
    class function Create(const ATopLeft: TPoint; ASize: Integer; ARotation: Integer): TSquare; static;
  end;
  TSquares = specialize THashSet<TSquare>;

class function TSquare.Create(const ATopLeft: TPoint; ASize: Integer; ARotation: Integer): TSquare;
begin
  Result.TopLeft := ATopLeft;
  Result.Size := ASize;
  Result.Rotation := ARotation;
end;

procedure PrintSquares(const Squares: TSquares);
var
  Square: TSquare;
begin
  for Square in Squares do
    Writeln(Format('TopLeft: (%d, %d), Size: %d, Rotation: %d', [Square.TopLeft.X, Square.TopLeft.Y, Square.Size, Square.Rotation]));
end;

function ParseTrees(const InputLines: TStrings; out Bounds: TPoint): TTreeSet;
var
  y, x: Integer;
  Line: String;
begin
  Result := TTreeSet.Create;
  Bounds := Point(0, InputLines.Count);
  for y := 0 to InputLines.Count - 1 do
  begin
    Line := InputLines[y];
    Bounds.X := Max(Bounds.X, Line.Length);
    for x := 0 to Line.Length - 1 do
      if Line[x + 1] = '#' then
        Result.Add(Point(x, y));
  end;
end;

function FindSquares(const TreeSet: TTreeSet; const Bounds: TPoint; withRotation: Boolean): TSquares;
  function IsTree(const P: TPoint; Size: Integer; Rotation: Integer): Boolean; 
  begin
    Result := TreeSet.Contains(Point(P.X + Size - Rotation, P.Y + Rotation)) and
              TreeSet.Contains(Point(P.X - Rotation, P.Y + Size - Rotation)) and
              TreeSet.Contains(Point(P.X + Size - 2*Rotation, P.Y + Size ));
    //WriteLn('Checking if tree at (', P.X, ', ', P.Y, ') with size ', Size, ' and rotation ', Rotation, ' forms a square: ', Result);
  end;

var
  Tree: TPoint;
  Size: Integer;
  Rotation: Integer;
  MaxBound: Integer;
begin
  Result := TSquares.Create;
  for Tree in TreeSet do
  begin
    if (withRotation = false) then
      MaxBound := Min(Bounds.X - Tree.X-1, Bounds.Y - Tree.Y - 1)
    else
      MaxBound := Ceil(Sqrt(Sqr(Bounds.X - Tree.X) + Sqr(Bounds.Y - Tree.Y)));

    for Size := 1 to MaxBound do
    begin
      if IsTree(Tree, Size, 0) then
        Result.Add(TSquare.Create(Tree, Size, 0));
      if (withRotation) then
       for Rotation := 1 to Size-1 do
       begin
         if IsTree(Tree, Size, Rotation) then
         begin
           Result.Add(TSquare.Create(Tree, Size, Rotation));
         end;
       end;
    end;
  end;
end;

function GetMaps(const InputLines: TStrings): TMaps;
var
  i: Integer;
  CurrentMap: TStrings;
begin
  Result := TMaps.Create;
  CurrentMap := TStringList.Create;
  for i := 0 to InputLines.Count - 1 do
  begin
    if InputLines[i].Trim = '' then
    begin
      if CurrentMap.Count > 0 then
        Result.Add(CurrentMap);
      CurrentMap := TStringList.Create;
    end
    else
      CurrentMap.Add(InputLines[i]);
  end;
  if CurrentMap.Count > 0 then
    Result.Add(CurrentMap)
  else
    CurrentMap.Free;
end;

function SolvePart1(const InputLines: TStrings): String;
var
  TreeSet: TTreeSet;
  Squares: TSquares;
  Bounds: TPoint;
  Maps: TMaps;
  Map: TStrings;
begin
  Maps := GetMaps(InputLines);
  WriteLn('Found ', Maps.Count, ' maps');
  for Map in Maps do
  try
    TreeSet := ParseTrees(Map, Bounds);
    Squares := FindSquares(TreeSet, Bounds, false);
    // PrintSquares(Squares);
    try
      Result := IntToStr(Squares.Count);
      WriteLn('Squares found: ', Squares.Count);
    finally
      TreeSet.Free;
      Squares.Free;
    end;
  finally
    Map.Free;  
  end;
  Maps.Free;
end;

function SolvePart2(const InputLines: TStrings): String;
var
  TreeSet: TTreeSet;
  Squares: TSquares;
  Bounds: TPoint;
  Maps: TMaps;
  Map: TStrings;
begin
  Maps := GetMaps(InputLines);
  WriteLn('Found ', Maps.Count, ' maps');
  for Map in Maps do
  try
    TreeSet := ParseTrees(Map, Bounds);
    Squares := FindSquares(TreeSet, Bounds, true);
    //PrintSquares(Squares);
    try
      Result := IntToStr(Squares.Count);
      WriteLn('Squares found: ', Squares.Count);
    finally
      TreeSet.Free;
      Squares.Free;
    end;
  finally
    Map.Free;  
  end;
  Maps.Free;
end;

end.
