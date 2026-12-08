unit Day07;
{$mode objfpc}{$H+}

interface

uses
  Classes;

function SolvePart1(const InputLines: TStrings): String;
function SolvePart2(const InputLines: TStrings): String;

implementation

uses
  Types, SysUtils, Generics.Collections;

type
  TInstructionType = (itAt, itFrom, itBetween);
  TInstruction = record
    ID: string;
    Op: TInstructionType;
    Point: TPoint;
    A,B: string;
  end;
  TInstructions = array of TInstruction;
  TLocations = specialize TDictionary<String, TPoint>;

function GetPoint(const S: String): TPoint;
var
  Parts: TStringArray;
begin
  Parts := S.Split([','], TStringSplitOptions.ExcludeEmpty);
  Result.X := StrToInt(Parts[0]);
  Result.Y := StrToInt(Parts[1]);
end;

function ParseInstructions(const InputLines: TStrings): TInstructions;
var
  Line: String;
  Words: TStringArray;
  Ins: TInstruction;
  I: Integer=0;
begin
  SetLength(Result, InputLines.Count);
  for Line in InputLines do
  begin
    Ins := Default(TInstruction);
    Words := Line.Split([' '], TStringSplitOptions.ExcludeEmpty);
    Ins.ID := Words[0];
    case Words[2] of
      'at': 
      begin
        Ins.Op := itAt;
        Ins.Point := GetPoint(Words[3]);
      end;
      'between': 
      begin
        Ins.Op := itBetween;
        Ins.A := Words[3];
        Ins.B := Words[5];
      end;
      else 
      begin
        Ins.Op := itFrom;
        Ins.Point := GetPoint(Words[2]);
        Ins.A := Words[4];
      end;
    end;

    Result[I] := Ins;
    Inc(I);
  end;
end;

procedure PrintInstructions(const Instructions: TInstructions);
var
  Ins: TInstruction;
begin
  for Ins in Instructions do
  begin
    WriteLn(Format('ID: %s, Op: %d, Point: (%d, %d), A: %s, B: %s', [Ins.ID, Ord(Ins.Op), Ins.Point.X, Ins.Point.Y, Ins.A, Ins.B]));
  end;
end;

function FindMarkerSimple(const Locations: TLocations; const Marker: String; const Instructions: TInstructions): TPoint;
var
  Ins: TInstruction;
  Unprocessed: TInstructions;
begin
  Unprocessed := TInstructions.Create;
  for Ins in Instructions do
  begin
    case Ins.op of
      itAt:
      begin
        Locations.Add(Ins.ID, Ins.Point);
        WriteLn(Format('Calculated location for %s: (%d, %d)', [Ins.ID, Locations[Ins.ID].X, Locations[Ins.ID].Y]));
      end;
      itBetween:
      begin
        if Locations.ContainsKey(Ins.A) and Locations.ContainsKey(Ins.B) then
        begin
          Locations.Add(Ins.ID, Types.Point(
            (Locations[Ins.A].X + Locations[Ins.B].X) div 2,
            (Locations[Ins.A].Y + Locations[Ins.B].Y) div 2
          ));
          WriteLn(Format('Calculated location for %s: (%d, %d)', [Ins.ID, Locations[Ins.ID].X, Locations[Ins.ID].Y]));
        end
        else
        begin
          SetLength(Unprocessed, Length(Unprocessed) + 1);
          Unprocessed[High(Unprocessed)] := Ins;
        end;
      end;
      itFrom:
      begin
        if Locations.ContainsKey(Ins.A) then
        begin
          Locations.Add(Ins.ID, Types.Point(
            Locations[Ins.A].X + Ins.Point.X,
            Locations[Ins.A].Y + Ins.Point.Y
          ));
          WriteLn(Format('Calculated location for %s: (%d, %d)', [Ins.ID, Locations[Ins.ID].X, Locations[Ins.ID].Y]));
        end
        else
        begin
          SetLength(Unprocessed, Length(Unprocessed) + 1);
          Unprocessed[High(Unprocessed)] := Ins;
        end;
      end;
    end;
  end;
  if (Locations.TryGetValue(Marker, Result)) then
    Exit
    else if (Length(Unprocessed) > 0) then
        Result := FindMarkerSimple(Locations, Marker, Unprocessed)
      else
        raise Exception.Create('Shovel not found');
end;

{ Gaussian elimination: every location name is an unknown and every
  instruction is a linear equation in those unknowns. X and Y share the same
  coefficients, so they are solved together as two right-hand-side columns.
    ID is at P            =>   ID          = P
    ID is P from A        =>   ID - A      = P
    ID is between A and B =>   2ID - A - B = 0
  Solving the whole system at once handles names that are defined twice and
  names that can only be found by working backwards from a known result. }
function FindMarkerGaussian(const Locations: TLocations; const Marker: String; const Instructions: TInstructions): TPoint;
const
  Eps = 1e-9;
type
  TVarIndex = specialize TDictionary<String, Integer>;
  TRow = array of Double;
var
  VarIndex: TVarIndex;
  Names: array of String;
  M: array of TRow; // rows = equations, columns = unknowns, then X and Y constants
  RowCount, ColCount, VarCount, XCol, YCol: Integer;
  PivotRowOfVar: array of Integer;
  Ins: TInstruction;
  Row, Col, R, C, PivotRow, BestRow: Integer;
  Factor, Pivot: Double;
  Solved: Boolean;
  Tmp: TRow;

  function IndexOf(const Name: String): Integer;
  begin
    if not VarIndex.TryGetValue(Name, Result) then
    begin
      Result := VarIndex.Count;
      VarIndex.Add(Name, Result);
      SetLength(Names, Result + 1);
      Names[Result] := Name;
    end;
  end;

begin
  VarIndex := TVarIndex.Create;
  try
    // Number every location name.
    for Ins in Instructions do
    begin
      IndexOf(Ins.ID);
      if Ins.A <> '' then IndexOf(Ins.A);
      if Ins.B <> '' then IndexOf(Ins.B);
    end;
    if not VarIndex.ContainsKey(Marker) then
      raise Exception.CreateFmt('%s is never mentioned', [Marker]);

    VarCount := VarIndex.Count;
    XCol := VarCount;
    YCol := VarCount + 1;
    ColCount := VarCount + 2;
    RowCount := Length(Instructions);

    // Build one equation (row) per instruction.
    SetLength(M, RowCount);
    for Row := 0 to RowCount - 1 do
    begin
      SetLength(M[Row], ColCount); // zero-filled
      Ins := Instructions[Row];
      case Ins.Op of
        itAt:
        begin
          M[Row][VarIndex[Ins.ID]] := 1;
          M[Row][XCol] := Ins.Point.X;
          M[Row][YCol] := Ins.Point.Y;
        end;
        itFrom:
        begin
          M[Row][VarIndex[Ins.ID]] := M[Row][VarIndex[Ins.ID]] + 1;
          M[Row][VarIndex[Ins.A]] := M[Row][VarIndex[Ins.A]] - 1;
          M[Row][XCol] := Ins.Point.X;
          M[Row][YCol] := Ins.Point.Y;
        end;
        itBetween:
        begin
          M[Row][VarIndex[Ins.ID]] := M[Row][VarIndex[Ins.ID]] + 2;
          M[Row][VarIndex[Ins.A]] := M[Row][VarIndex[Ins.A]] - 1;
          M[Row][VarIndex[Ins.B]] := M[Row][VarIndex[Ins.B]] - 1;
        end;
      end;
    end;

    // Gauss-Jordan elimination with partial pivoting.
    SetLength(PivotRowOfVar, VarCount);
    PivotRow := 0;
    for Col := 0 to VarCount - 1 do
    begin
      PivotRowOfVar[Col] := -1;
      if PivotRow >= RowCount then Continue;

      // Swap: bring the equation with the largest coefficient for this unknown up.
      BestRow := PivotRow;
      for R := PivotRow + 1 to RowCount - 1 do
        if Abs(M[R][Col]) > Abs(M[BestRow][Col]) then
          BestRow := R;
      if Abs(M[BestRow][Col]) < Eps then Continue; // no equation left for this unknown
      if BestRow <> PivotRow then
      begin
        Tmp := M[PivotRow];
        M[PivotRow] := M[BestRow];
        M[BestRow] := Tmp;
      end;

      // Scale: make the pivot coefficient 1.
      Pivot := M[PivotRow][Col];
      for C := Col to ColCount - 1 do
        M[PivotRow][C] := M[PivotRow][C] / Pivot;

      // Add/subtract: remove this unknown from every other equation.
      for R := 0 to RowCount - 1 do
      begin
        if R = PivotRow then Continue;
        Factor := M[R][Col];
        if Abs(Factor) < Eps then Continue;
        for C := Col to ColCount - 1 do
          M[R][C] := M[R][C] - Factor * M[PivotRow][C];
      end;

      PivotRowOfVar[Col] := PivotRow;
      Inc(PivotRow);
    end;

    // An unknown is solved when its row has no other unknown left in it.
    for Col := 0 to VarCount - 1 do
    begin
      Row := PivotRowOfVar[Col];
      if Row < 0 then Continue;
      Solved := True;
      for C := 0 to VarCount - 1 do
        if (C <> Col) and (Abs(M[Row][C]) > Eps) then
        begin
          Solved := False;
          Break;
        end;
      if Solved then
        Locations.AddOrSetValue(Names[Col],
          Types.Point(Round(M[Row][XCol]), Round(M[Row][YCol])));
    end;
  finally
    VarIndex.Free;
  end;

  if not Locations.TryGetValue(Marker, Result) then
    raise Exception.CreateFmt('%s cannot be determined from the instructions', [Marker]);
end;


function SolvePart1(const InputLines: TStrings): String;
var
  Instructions: TInstructions;
  Locations: TLocations;
  Shovel: TPoint;
begin
  Instructions := ParseInstructions(InputLines);
  //PrintInstructions(Instructions);
  Locations := TLocations.Create;
  try
    Shovel := FindMarkerSimple(Locations, 'SHOVEL', Instructions);
  finally
    Locations.Free;
  end;
  Result := Format('Shovel found at (%d, %d)', [Shovel.X, Shovel.Y]);
end;

function SolvePart2(const InputLines: TStrings): String;
var
  Instructions: TInstructions;
  Locations: TLocations;
  BigX: TPoint;
begin
  Instructions := ParseInstructions(InputLines);
  //PrintInstructions(Instructions);
  Locations := TLocations.Create;
  try
    BigX := FindMarkerGaussian(Locations, 'X', Instructions);
  finally
    Locations.Free;
  end;
  Result := Format('BigX found at (%d, %d)', [BigX.X, BigX.Y]);
end;

end.
